package com.ait.disc.autoExcel.service.impl;

import com.ait.ar.attendanceMintenance.dto.ArCardRecordDayDto;
import com.ait.ar.attendanceMintenance.dto.ArMacRecordEatDto;
import com.ait.ar.attendanceMintenance.service.ArCardRecordDayService;
import com.ait.ar.attendanceMintenance.service.ArMacRecordEatService;
import com.ait.ar.attendanceSettings.dto.ArVacEmpDto;
import com.ait.ar.attendanceSettings.service.ArVacEmpService;
import com.ait.disc.autoExcel.dto.AutoExcelSessionContext;
import com.ait.disc.autoExcel.service.AutoExcelSpecialDataProvider;
import com.ait.disc.autoExcel.util.AutoExcelSqlParser;
import com.ait.disc.autoExcel.util.ResultMapRowConverter;
import com.ait.ess.infoApply.dto.EssPiciOtAffirmDto;
import com.ait.ess.infoApply.service.EssPiciOtAffirmService;
import com.ait.ess.infoApplyAttendance.dto.EssPiciLeaveAffirmDto;
import com.ait.ess.infoApplyAttendance.service.EssPiciLeaveAffirmService;
import com.ait.ess.viewDept.dto.ArPersonalStatDto;
import com.ait.ess.viewDept.service.ArPersonalListService;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Báo cáo đặc biệt xuất từ màn hình (bản gốc: nút Excel của màn hình gửi form seach_* tới
 * /disc/autoExcel/exportLOtImportExcel?SQL_SEQMEAN=xxx, câu SQL chính chỉ là SELECT SYSDATE FROM DUAL và dữ liệu thật
 * do RetrieveMasterListCtroller nạp thêm bằng service của màn hình).
 *
 * Ở đây dùng lại service của màn hình mới: tham số client gửi (đúng tên field bộ lọc mà màn hình dùng cho API list)
 * -> DTO bộ lọc -> danh sách DTO -> Map theo tên cột resultMap (trùng alias SQL gốc mà file mẫu đọc).
 */
@Component
public class ScreenListReportDataProvider implements AutoExcelSpecialDataProvider {
    private static final Logger log = LoggerFactory.getLogger(ScreenListReportDataProvider.class);

    private static final ObjectMapper JSON = new ObjectMapper()
            .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false)
            .configure(DeserializationFeature.ACCEPT_EMPTY_STRING_AS_NULL_OBJECT, true);

    /** Một báo cáo: biến danh sách trong file mẫu + kiểu DTO bộ lọc + resultMap + cách lấy dữ liệu. */
    private record Report<D>(String listVar, Class<D> filterType, String resultMapId, Fetcher<D> fetcher) {
    }

    @FunctionalInterface
    private interface Fetcher<D> {
        List<?> fetch(D filter) throws Exception;
    }

    @Autowired
    private ResultMapRowConverter rowConverter;
    @Autowired
    private ArMacRecordEatService arMacRecordEatService;
    @Autowired
    private EssPiciLeaveAffirmService essPiciLeaveAffirmService;
    @Autowired
    private EssPiciOtAffirmService essPiciOtAffirmService;
    @Autowired
    private ArPersonalListService arPersonalListService;
    @Autowired
    private ArCardRecordDayService arCardRecordDayService;
    @Autowired
    private ArVacEmpService arVacEmpService;

    private Map<String, Report<?>> reports() {
        Map<String, Report<?>> m = new HashMap<>();
        // 58 Company_Meal_List - view-ar-card-record-meal (bản gốc arCardRecordSer.getArCardRecordMealList)
        m.put("58", new Report<>("getArCardRecordList", ArMacRecordEatDto.class,
                "com.ait.ar.attendanceMintenance.mapper.ArMacRecordEatMapper.DtoResultMap",
                arMacRecordEatService::getExportList));
        // 122 Batch_attendance_application - pici-leave-affirm-batch (getNullBatchLeaveAffirmInfoList)
        m.put("122", new Report<>("leaveAffirmInfoList", EssPiciLeaveAffirmDto.class,
                "com.ait.ess.infoApplyAttendance.mapper.EssPiciLeaveAffirmMapper.PiciLeaveResultMap",
                f -> essPiciLeaveAffirmService.getList(f, false)));
        // 128 Batch_overtime_application - pici-ot-affirm-batch (getNullBatchOTTSTOAffirmInfoList)
        m.put("128", new Report<>("otAffirmInfoList", EssPiciOtAffirmDto.class,
                "com.ait.ess.infoApply.mapper.EssPiciOtAffirmMapper.PiciOtAffirmResultMap",
                essPiciOtAffirmService::getList));
        // 146 Personal_attendance_status - view-ar-personal-list (viewDeptPerSer.viewArPersonalList)
        m.put("146", new Report<>("personList", ArPersonalStatDto.class,
                "com.ait.ess.viewDept.mapper.ArPersonalListMapper.ArPersonalStatResultMap",
                arPersonalListService::getStatList));
        // 152 Card_data_search - view-ar-card-record-day (arCardRecordSer.getArCardRecordDayList)
        m.put("152", new Report<>("getArCardRecordDayList", ArCardRecordDayDto.class,
                "com.ait.ar.attendanceMintenance.mapper.ArCardRecordDayMapper.DtoResultMap",
                arCardRecordDayService::getExportList));
        // 280 Annual leave management - view-vac-emp-list (companyCalendarSer.viewVacEmpList)
        m.put("280", new Report<>("viewVacEmpList", ArVacEmpDto.class,
                "com.ait.ar.attendanceSettings.mapper.ArVacEmpMapper.VacEmpResultMap",
                arVacEmpService::getVacEmpList));
        return m;
    }

    @Override
    public Set<String> sqlSeqs() {
        return Set.of("58", "122", "128", "146", "152", "280");
    }

    @Override
    public void contribute(String sqlSeq, Map<String, String> params, AutoExcelSessionContext ctx,
                           Map<String, Object> data) throws Exception {
        Report<?> report = reports().get(sqlSeq);
        if (report == null) {
            return;
        }
        try {
            List<Map<String, Object>> rows = fetch(report, filterParams(params));
            log.info("contribute - sqlSeq={}, rows={}", sqlSeq, rows.size());
            data.put(report.listVar(), rows);
            if (rows.isEmpty()) {
                data.put(NO_DATA, Boolean.TRUE);
            }
        } catch (Exception e) {
            log.error("contribute - sqlSeq={} failed: {}", sqlSeq, e.getMessage(), e);
            throw e;
        }
    }

    private <D> List<Map<String, Object>> fetch(Report<D> report, Map<String, String> params) throws Exception {
        D filter = JSON.convertValue(params, report.filterType());
        return rowConverter.toRows(report.fetcher().fetch(filter), report.resultMapId());
    }

    /**
     * Cờ khiến API list của màn hình ghi dữ liệu (xóa dòng trống khi tải lần đầu) - xuất Excel chỉ đọc nên luôn bỏ.
     */
    private static final Set<String> WRITE_FLAGS = Set.of("deleteYN", "firstLoad");

    /**
     * Chỉ giữ bộ lọc client gửi - bỏ tham số hệ thống (cpnyId, người đăng nhập... do interceptor/session cấp) và cờ
     * ghi dữ liệu.
     */
    private static Map<String, String> filterParams(Map<String, String> params) {
        Map<String, String> filter = new HashMap<>();
        params.forEach((k, v) -> {
            if (!AutoExcelSqlParser.isSystemParam(k) && !WRITE_FLAGS.contains(k)) {
                filter.put(k, v);
            }
        });
        return filter;
    }
}
