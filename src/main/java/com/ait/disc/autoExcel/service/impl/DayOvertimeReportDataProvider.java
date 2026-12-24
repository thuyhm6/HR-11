package com.ait.disc.autoExcel.service.impl;

import com.ait.disc.autoExcel.dto.AutoExcelSessionContext;
import com.ait.disc.autoExcel.mapper.AutoExcelSpecialMapper;
import com.ait.disc.autoExcel.service.AutoExcelSpecialDataProvider;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Báo cáo 315 "Day_Overtime" (Bảng tổng hợp tăng ca ngày) - bản gốc RetrieveMasterListCtroller.runForSqlWrite nhánh
 * "315": mỗi biến xxx_OtList là kết quả ess.tempEmp.getDateDetailPersonOtList cho một nhóm phòng ban cố định.
 * Mẫu templates/report/315.xlsx đọc ${AR_DATE} và ${reports.STAFF_DAY / STAFF_NIGHT / WORKER_DAY / WORKER_NIGHT}.
 */
@Component
public class DayOvertimeReportDataProvider implements AutoExcelSpecialDataProvider {
    private static final Logger log = LoggerFactory.getLogger(DayOvertimeReportDataProvider.class);

    private static final DateTimeFormatter DMY = DateTimeFormatter.ofPattern("dd/MM/uuuu");

    /** Tên biến trong file mẫu -> danh sách mã phòng ban (giữ nguyên thứ tự/nhóm như bản gốc). */
    private static final Map<String, List<String>> DEPT_GROUPS = new LinkedHashMap<>();

    static {
        DEPT_GROUPS.put("Main_Innovation_OtList", List.of("D11EV110", "D11EV130"));
        DEPT_GROUPS.put("VLC_OtList", List.of("D11EV120"));
        DEPT_GROUPS.put("SMD_OtList", List.of("D11EV140"));
        DEPT_GROUPS.put("PBA_OtList", List.of("D11EV150"));
        DEPT_GROUPS.put("Sum_Manu_OtList", List.of("D11EV110", "D11EV130", "D11EV120", "D11EV140", "D11EV150"));
        DEPT_GROUPS.put("Circuit_OtList", List.of("D11EV210"));
        DEPT_GROUPS.put("Mecha_OtList", List.of("D11EV220"));
        DEPT_GROUPS.put("Engineering_OtList", List.of("D11EV230"));
        DEPT_GROUPS.put("Sum_Manu_Tech_OtList", List.of("D11EV210", "D11EV220", "D11EV230"));
        DEPT_GROUPS.put("Product_Assurance_OtList", List.of("D11EV310"));
        DEPT_GROUPS.put("Component_Assurance_OtList", List.of("D11EV320"));
        DEPT_GROUPS.put("CS_OtList", List.of("D11EV330"));
        DEPT_GROUPS.put("Sum_Qua_As_OtList", List.of("D11EV310", "D11EV320", "D11EV330"));
        DEPT_GROUPS.put("CS_Operation_OtList", List.of("D11EV331"));
        DEPT_GROUPS.put("Manufacturing_Management_OtList", List.of("D11EV410"));
        DEPT_GROUPS.put("Finish_Warehouse_OtList", List.of("D11EV440"));
        DEPT_GROUPS.put("Outsourcing_Management_OtList", List.of("D11EV420"));
        DEPT_GROUPS.put("Material_OtList", List.of("D11EV530"));
        DEPT_GROUPS.put("Sum_Manu_Mana_OtList", List.of("D11EV410", "D11EV440", "D11EV420", "D11EV530"));
        DEPT_GROUPS.put("Procurement_OtList", List.of("D11EV520"));
        DEPT_GROUPS.put("HR_OtList", List.of("D11EV811"));
        DEPT_GROUPS.put("GA_OtList", List.of("D11EV821"));
        DEPT_GROUPS.put("Environment_Safety_OtList", List.of("D11EV831"));
        DEPT_GROUPS.put("Utility_OtList", List.of("D11EV640"));
        DEPT_GROUPS.put("Sum_HR_Team_OtList", List.of("D11EV811", "D11EV821", "D11EV831", "D11EV640"));
        DEPT_GROUPS.put("Finance_OtList", List.of("D11EV911"));
        DEPT_GROUPS.put("IT_OtList", List.of("D11EV921"));
        DEPT_GROUPS.put("Logistics_OtList", List.of("D11EV430"));
        DEPT_GROUPS.put("Sum_Admin_OtList", List.of("D11EV911", "D11EV921", "D11EV430"));
        DEPT_GROUPS.put("Sum_ALL_OtList", List.of("D11EV110", "D11EV130", "D11EV120", "D11EV140", "D11EV150",
                "D11EV210", "D11EV220", "D11EV230", "D11EV310", "D11EV320", "D11EV330", "D11EV410", "D11EV440",
                "D11EV420", "D11EV530", "D11EV520", "D11EV811", "D11EV821", "D11EV831", "D11EV640", "D11EV911",
                "D11EV921", "D11EV430"));
    }

    @Autowired
    private AutoExcelSpecialMapper mapper;

    @Override
    public Set<String> sqlSeqs() {
        return Set.of("315");
    }

    @Override
    public void contribute(String sqlSeq, Map<String, String> params, AutoExcelSessionContext ctx,
                           Map<String, Object> data) throws Exception {
        String arDate = normalizeDate(params.get("AR_DATE"));
        log.info("contribute - sqlSeq={}, AR_DATE={}", sqlSeq, arDate);
        if (arDate == null) {
            // Bản gốc: không nhập ngày thì để trống danh sách (file mẫu chỉ còn khung).
            return;
        }
        data.put("AR_DATE", arDate);
        try {
            for (Map.Entry<String, List<String>> group : DEPT_GROUPS.entrySet()) {
                Map<String, Object> param = new HashMap<>();
                param.put("arDate", arDate);
                param.put("deptNos", group.getValue());
                data.put(group.getKey(), mapper.selectDayOvertimeSummary(param));
            }
        } catch (Exception e) {
            log.error("contribute - sqlSeq={}, AR_DATE={} failed: {}", sqlSeq, arDate, e.getMessage(), e);
            throw e;
        }
    }

    /** AR_DATE nhập dạng DD/MM/YYYY (như bản gốc) hoặc YYYY-MM-DD; sai định dạng -> null. */
    static String normalizeDate(String value) {
        if (!StringUtils.hasText(value)) {
            return null;
        }
        String v = value.trim();
        try {
            if (v.matches("\\d{4}-\\d{1,2}-\\d{1,2}")) {
                return LocalDate.parse(v, DateTimeFormatter.ofPattern("uuuu-M-d")).format(DMY);
            }
            return LocalDate.parse(v, DateTimeFormatter.ofPattern("d/M/uuuu")).format(DMY);
        } catch (DateTimeParseException e) {
            log.warn("normalizeDate - AR_DATE không hợp lệ: {}", v);
            return null;
        }
    }
}
