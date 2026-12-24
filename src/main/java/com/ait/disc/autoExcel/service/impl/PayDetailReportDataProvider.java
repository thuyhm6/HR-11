package com.ait.disc.autoExcel.service.impl;

import com.ait.disc.autoExcel.dto.AutoExcelSessionContext;
import com.ait.disc.autoExcel.mapper.AutoExcelSpecialMapper;
import com.ait.disc.autoExcel.service.AutoExcelSpecialDataProvider;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Báo cáo 312 "SALARY" (bảng lương chi tiết HTSV) - bản gốc RetrieveMasterListCtroller.runForSqlWrite nhánh "312":
 * payDetailList = viewPaParamSer.getPayDetailList, monthStr = getPayScheduleArDate, tên file thêm " " + monthStr.
 * Mẫu templates/report/312.xlsx đọc ${monthStr} và ${reports.&lt;cột PA_SUMMARY_HTSV&gt;}.
 */
@Component
public class PayDetailReportDataProvider implements AutoExcelSpecialDataProvider {
    private static final Logger log = LoggerFactory.getLogger(PayDetailReportDataProvider.class);

    @Autowired
    private AutoExcelSpecialMapper mapper;

    @Override
    public Set<String> sqlSeqs() {
        return Set.of("312");
    }

    @Override
    public void contribute(String sqlSeq, Map<String, String> params, AutoExcelSessionContext ctx,
                           Map<String, Object> data) throws Exception {
        String payScheduleNo = params.get("PAY_SCHEDULE_NO");
        List<String> deptNos = splitCodes(StringUtils.hasText(params.get("DEPTNO_Multi"))
                ? params.get("DEPTNO_Multi") : params.get("DEPTNO"));
        log.info("contribute - sqlSeq={}, PAY_SCHEDULE_NO={}, deptNos={}", sqlSeq, payScheduleNo, deptNos);
        if (!StringUtils.hasText(payScheduleNo)) {
            // Bản gốc: chưa chọn kỳ lương thì danh sách rỗng.
            data.put("payDetailList", List.of());
            data.put("monthStr", "");
            return;
        }
        try {
            Map<String, Object> param = new HashMap<>();
            param.put("payScheduleNo", payScheduleNo.trim());
            param.put("deptNos", deptNos);
            data.put("payDetailList", mapper.selectPayDetailList(param));
            String monthStr = mapper.selectPayScheduleArMonth(param);
            data.put("monthStr", monthStr == null ? "" : monthStr);
            if (StringUtils.hasText(monthStr)) {
                data.put(FILE_NAME_SUFFIX, " " + monthStr);
            }
        } catch (Exception e) {
            log.error("contribute - sqlSeq={}, PAY_SCHEDULE_NO={} failed: {}", sqlSeq, payScheduleNo, e.getMessage(), e);
            throw e;
        }
    }

    /** "D1,D2" hoặc "'D1','D2'" (kiểu $DEPTNO_Multi$ bản gốc) -> [D1, D2]. */
    static List<String> splitCodes(String value) {
        List<String> codes = new ArrayList<>();
        if (!StringUtils.hasText(value)) {
            return codes;
        }
        for (String part : value.split(",")) {
            String code = part.trim().replace("'", "");
            if (!code.isEmpty()) {
                codes.add(code);
            }
        }
        return codes;
    }
}
