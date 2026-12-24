package com.ait.ess.infoApply.service.impl;

import com.ait.ess.infoApply.dto.EssOtReportDto;
import com.ait.ess.infoApply.mapper.EssOtReportMapper;
import com.ait.ess.infoApply.service.EssOtReportService;
import com.ait.exception.ValidationException;
import com.ait.sy.sys.dto.DataTablesResponse;
import com.ait.util.ExcelJxForEachUtil;
import jakarta.servlet.http.HttpServletResponse;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.io.InputStream;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@Service
public class EssOtReportServiceImpl implements EssOtReportService {

    private static final Logger log = LoggerFactory.getLogger(EssOtReportServiceImpl.class);

    @Autowired
    private EssOtReportMapper mapper;

    /** Định dạng ngày UI gửi lên (fromDate/toDate). */
    private static final DateTimeFormatter UI_DATE_FMT = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter AR_DATE_FMT = DateTimeFormatter.ofPattern("yyyy/MM/dd");
    private static final DateTimeFormatter FILE_DATE_FMT = DateTimeFormatter.ofPattern("yyyyMMdd");

    @Override
    public DataTablesResponse<EssOtReportDto> getPageList(EssOtReportDto params) {
        try {
            resolvePeriod(params);
            int total = mapper.countList(params);
            List<EssOtReportDto> list = total > 0 ? mapper.selectListPage(params) : Collections.emptyList();
            return new DataTablesResponse<>(params.getDraw(), total, total, list);
        } catch (ValidationException e) {
            log.warn("Tham số báo cáo tăng ca không hợp lệ: {}", e.getTechnicalMessage());
            return new DataTablesResponse<>(params.getDraw(), e.getUserMessage());
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách báo cáo tăng ca: {}", e.getMessage(), e);
            return new DataTablesResponse<>(params.getDraw(), "Lỗi hệ thống khi tải danh sách báo cáo tăng ca.");
        }
    }

    /**
     * Xuất báo cáo "Báo cáo tăng ca": điền dữ liệu vào file mẫu templates/1_OtReport.xlsx.
     * File mẫu dùng cú pháp {@code <jx:forEach items="${viewMonthDetailList}" var="reports" varStatus="i"> ... </jx:forEach>}
     * bao quanh 1 dòng mẫu chứa các biểu thức {@code ${reports.FIELD}} - dòng này được nhân bản cho từng
     * nhân viên trong kết quả truy vấn (cùng cơ chế với {@code MonthDetailListServiceImpl}, xem
     * {@link ExcelJxForEachUtil#fillForEachBlock}).
     */
    @Override
    public void exportReport(EssOtReportDto params, HttpServletResponse response) throws IOException {
        try {
            try {
                resolvePeriod(params);
            } catch (ValidationException e) {
                throw new IllegalArgumentException(e.getUserMessage(), e);
            }
            List<Map<String, Object>> rows = mapper.selectExportReport(params);

            ClassPathResource resource = new ClassPathResource("templates/1_OtReport.xlsx");
            try (InputStream is = resource.getInputStream();
                 Workbook workbook = WorkbookFactory.create(is)) {
                Sheet sheet = workbook.getSheetAt(0);
                ExcelJxForEachUtil.fillForEachBlock(sheet, rows);

                String fileName = "BaoCaoTangCa_"
                        + LocalDate.parse(params.getFromDateStr(), AR_DATE_FMT).format(FILE_DATE_FMT) + "_"
                        + LocalDate.parse(params.getToDateStr(), AR_DATE_FMT).format(FILE_DATE_FMT) + ".xlsx";
                ExcelJxForEachUtil.writeWorkbook(workbook, response, fileName,
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            }
        } catch (Exception e) {
            log.error("Lỗi khi xuất báo cáo tăng ca: fromDate={}, toDate={}: {}",
                    params.getFromDate(), params.getToDate(), e.getMessage(), e);
            throw e;
        }
    }

    /**
     * Kiểm tra khoảng ngày người dùng chọn (fromDate/toDate dạng DD/MM/YYYY) và tính các mốc ngày
     * (YYYY/MM/DD) mà EssOtReportMapper.xml dùng để lọc V_HR_OT_REPORT:
     * <ul>
     *   <li>fromDateStr/toDateStr: khoảng báo cáo.</li>
     *   <li>prevMonthFromStr/prevMonthToStr: tháng dương lịch TRƯỚC tháng chứa toDate ("Tổng tăng ca tháng trước").</li>
     *   <li>yearFromStr: 01/01 năm của toDate ("Tổng tăng ca năm" = lũy kế đến hết toDate).</li>
     *   <li>dataFromDateStr: ngày sớm nhất trong 3 mốc fromDate / đầu tháng trước / 01-01 - phạm vi dữ liệu cần đọc.</li>
     * </ul>
     */
    private void resolvePeriod(EssOtReportDto params) throws ValidationException {
        LocalDate from;
        LocalDate to;
        try {
            from = LocalDate.parse(params.getFromDate(), UI_DATE_FMT);
            to = LocalDate.parse(params.getToDate(), UI_DATE_FMT);
        } catch (Exception e) {
            throw new ValidationException("OT_REPORT_INVALID_DATE", "Từ ngày / Đến ngày không hợp lệ.",
                    "fromDate=" + params.getFromDate() + ", toDate=" + params.getToDate());
        }
        if (from.isAfter(to)) {
            throw new ValidationException("OT_REPORT_INVALID_RANGE", "Từ ngày phải nhỏ hơn hoặc bằng Đến ngày.",
                    "fromDate=" + params.getFromDate() + ", toDate=" + params.getToDate());
        }

        YearMonth prev = YearMonth.from(to).minusMonths(1);
        LocalDate yearFrom = LocalDate.of(to.getYear(), 1, 1);
        LocalDate dataFrom = from;
        if (prev.atDay(1).isBefore(dataFrom)) dataFrom = prev.atDay(1);
        if (yearFrom.isBefore(dataFrom)) dataFrom = yearFrom;

        params.setFromDateStr(from.format(AR_DATE_FMT));
        params.setToDateStr(to.format(AR_DATE_FMT));
        params.setPrevMonthFromStr(prev.atDay(1).format(AR_DATE_FMT));
        params.setPrevMonthToStr(prev.atEndOfMonth().format(AR_DATE_FMT));
        params.setYearFromStr(yearFrom.format(AR_DATE_FMT));
        params.setDataFromDateStr(dataFrom.format(AR_DATE_FMT));
    }
}
