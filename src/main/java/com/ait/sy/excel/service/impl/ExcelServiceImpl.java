package com.ait.sy.excel.service.impl;

import com.ait.sy.excel.mapper.ExcelMapper;
import com.ait.sy.excel.service.ExcelService;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import com.ait.util.LegacyExcelImportLayout;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class ExcelServiceImpl implements ExcelService {
    /** Bố cục file mẫu import của dự án Hanwha_HTSV (tải qua /sy/excel/api/legacyTemplate?file=...). */
    private static final String LEGACY_OT = "HTSV/OtApply_add";
    private static final String LEGACY_ATTENDANCE = "HTSV/AttendanceApply_add";
    private static final String LEGACY_SCHEDULE = "HTSV/EmpCalendar_Temp";


    private static final Logger log = LoggerFactory.getLogger(ExcelServiceImpl.class);

    @Autowired
    private ExcelMapper mapper;

    @Override
    public Workbook buildTemplate(List<Map<String, Object>> shiftList, List<Map<String, Object>> typeList,
            String templateName) {
        try {
            ClassPathResource resource = new ClassPathResource("templates/" + templateName + ".xlsx");
            XSSFWorkbook wb = new XSSFWorkbook(resource.getInputStream());
            List<Map<String, Object>> safeTypeList = typeList == null ? new ArrayList<>() : typeList;
            List<Map<String, Object>> safeShiftList = shiftList == null ? new ArrayList<>() : shiftList;

            XSSFSheet codeSheet = wb.getSheet("TemplateCode");
            if (codeSheet != null) {
                for (int i = codeSheet.getLastRowNum(); i >= 1; i--) {
                    Row row = codeSheet.getRow(i);
                    if (row != null) {
                        codeSheet.removeRow(row);
                    }
                }

                int maxRows = Math.max(safeTypeList.size(), safeShiftList.size());
                for (int i = 0; i < maxRows; i++) {
                    Row row = codeSheet.createRow(i + 1);
                    if (i < safeTypeList.size()) {
                        row.createCell(0).setCellValue(str(safeTypeList.get(i).get("name")));
                        row.createCell(1).setCellValue(str(safeTypeList.get(i).get("code")));
                    }
                    if (i < safeShiftList.size()) {
                        row.createCell(2).setCellValue(str(safeShiftList.get(i).get("nameVi")));
                        row.createCell(3).setCellValue(str(safeShiftList.get(i).get("shiftNo")));
                    }
                }
            }

            return wb;
        } catch (IOException e) {
            log.error("Failed to load template from classpath templateName={}", templateName, e);
            throw new RuntimeException("Khong the doc file mau " + templateName + ".xlsx.", e);
        }
    }

    @Override
    @Transactional
    public List<String> importTemplate(String templateName, MultipartFile file) throws IOException {
        String normalizedTemplateName = normalizeTemplateName(templateName);
        if (normalizedTemplateName == null) {
            throw new IllegalArgumentException("templateName is required.");
        }

        if ("AR_SCHEDULE_HTSV_Template".equalsIgnoreCase(normalizedTemplateName)) {
            return importScheduleHtsvTemplate(file);
        } else if ("AttendanceApply_add_Template".equalsIgnoreCase(normalizedTemplateName)) {
            return importAttendanceApplyTemplate(file);
        } else if ("OvertimeApply_add_Template".equalsIgnoreCase(normalizedTemplateName)) {
            return importOvertimeApplyTemplate(file);
        }

        throw new IllegalArgumentException("Template import not supported: " + normalizedTemplateName);
    }

    private List<String> importScheduleHtsvTemplate(MultipartFile file) throws IOException {
        List<String> errors = new ArrayList<>();

        try (Workbook wb = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = wb.getSheet("Template");
            if (sheet == null) {
                sheet = wb.getSheetAt(0);
            }

            // Mẫu cũ EmpCalendar_Temp (importEmpCalendarExcel bản gốc): A mã NV, C ngày, E mã loại ngày, H mã ca
            // (E/H là công thức VLOOKUP từ sheet TemplateCode), L ghi chú.
            LegacyExcelImportLayout legacy = LegacyExcelImportLayout.of(LEGACY_SCHEDULE);
            int legacyHeader = legacy.findHeaderRow(sheet);
            for (int i = legacyHeader >= 0 ? legacyHeader + 1 : 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null || (legacyHeader >= 0 && legacy.isSampleRow(row))) {
                    continue;
                }

                String empId;
                String date;
                String typeCodeRaw;
                String shiftCode;
                String remark;
                if (legacyHeader >= 0) {
                    empId = LegacyExcelImportLayout.text(row.getCell(0));
                    date = toDdMmYyyy(LegacyExcelImportLayout.text(row.getCell(2)));
                    typeCodeRaw = LegacyExcelImportLayout.text(row.getCell(4));
                    shiftCode = LegacyExcelImportLayout.text(row.getCell(7));
                    remark = LegacyExcelImportLayout.text(row.getCell(11));
                } else {
                    empId = getCellStr(row.getCell(0));
                    date = getCellStr(row.getCell(2));
                    typeCodeRaw = getCellStr(row.getCell(4));
                    shiftCode = getCellStr(row.getCell(6));
                    remark = getCellStr(row.getCell(7));
                }

                if (empId.isBlank() && date.isBlank()) {
                    continue;
                }

                if (empId.isBlank()) {
                    errors.add("Dong " + (i + 1) + ": Thieu Employee ID");
                    continue;
                }
                if (date.isBlank()) {
                    errors.add("Dong " + (i + 1) + ": Thieu Date");
                    continue;
                }
                if (shiftCode.isBlank()) {
                    errors.add("Dong " + (i + 1) + ": Thieu Shift Code (cot " + (legacyHeader >= 0 ? "H" : "G") + ")");
                    continue;
                }

                String personId = mapper.getPersonIdByEmpId(empId);
                if (personId == null) {
                    errors.add("Dong " + (i + 1) + ": Khong tim thay nhan vien voi EmpId=" + empId);
                    continue;
                }

                String arDateStr = formatDateStr(date);
                if (arDateStr == null) {
                    errors.add("Dong " + (i + 1) + ": Ngay khong dung dinh dang dd/MM/yyyy: " + date);
                    continue;
                }

                Long typeid = null;
                if (!typeCodeRaw.isBlank()) {
                    try {
                        typeid = Long.parseLong(typeCodeRaw.replaceAll("\\.0$", ""));
                    } catch (NumberFormatException ignored) {
                        // ignore
                    }
                }

                Map<String, Object> rowData = new HashMap<>();
                rowData.put("personId", personId);
                rowData.put("shiftNo", shiftCode);
                rowData.put("arDateStr", arDateStr);
                rowData.put("typeid", typeid);
                rowData.put("remark", remark.isBlank() ? null : remark);

                mapper.insertScheduleHtsv(rowData);
            }
        }
        return errors;
    }

    private List<String> importAttendanceApplyTemplate(MultipartFile file) throws IOException {
        List<String> errors = new ArrayList<>();
        Map<String, Object> clearParams = new HashMap<>();
        mapper.deleteAttendanceApplyTempByUploader(clearParams);

        try (Workbook wb = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = wb.getSheet("Template");
            if (sheet == null) {
                sheet = wb.getSheetAt(0);
            }
            DataFormatter formatter = new DataFormatter();
            // Mẫu cũ AttendanceApply_add (importApplyAttenance bản gốc): A mã NV, B họ tên, C loại công,
            // D mã loại công (VLOOKUP), E/F từ ngày/giờ, G/H đến ngày/giờ, I lý do.
            LegacyExcelImportLayout legacy = LegacyExcelImportLayout.of(LEGACY_ATTENDANCE);
            int legacyHeader = legacy.findHeaderRow(sheet);

            for (int i = legacyHeader >= 0 ? legacyHeader + 1 : 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null || (legacyHeader >= 0 && legacy.isSampleRow(row))) {
                    continue;
                }

                boolean old = legacyHeader >= 0;
                String empId = getCellText(row.getCell(0), formatter);
                String applyName = getCellText(row.getCell(1), formatter);
                String attendanceDate = old ? "" : normalizeDateCell(row.getCell(2), formatter);
                String affirmFlag = "14014308";
                String leaveTypeCode = old ? LegacyExcelImportLayout.text(row.getCell(3)) : getCellStr(row.getCell(4));
                String leaveFromDate = normalizeDateCell(row.getCell(old ? 4 : 5), formatter);
                String leaveFromTime = normalizeTimeCell(row.getCell(old ? 5 : 6), formatter);
                String leaveToDate = normalizeDateCell(row.getCell(old ? 6 : 7), formatter);
                String leaveToTime = normalizeTimeCell(row.getCell(old ? 7 : 8), formatter);
                String leaveReason = getCellText(row.getCell(old ? 8 : 9), formatter);

                if (leaveFromDate.isBlank()) {
                    leaveFromDate = attendanceDate;
                }
                if (leaveToDate.isBlank()) {
                    leaveToDate = attendanceDate;
                }

                if (isAllBlank(empId, applyName, attendanceDate, affirmFlag, leaveTypeCode, leaveFromDate,
                        leaveFromTime, leaveToDate, leaveToTime, leaveReason)) {
                    continue;
                }
                if (empId.isBlank()) {
                    errors.add("Dong " + (i + 1) + ": Thieu Employee ID");
                    continue;
                }

                Map<String, Object> rowData = new HashMap<>();
                rowData.put("empId", empId.isBlank() ? null : empId);
                rowData.put("applyName", applyName.isBlank() ? null : applyName);
                rowData.put("leaveTypeCode", leaveTypeCode.isBlank() ? null : leaveTypeCode);
                rowData.put("leaveFromDate", leaveFromDate.isBlank() ? null : leaveFromDate);
                rowData.put("leaveFromTime", leaveFromTime.isBlank() ? null : leaveFromTime);
                rowData.put("leaveToDate", leaveToDate.isBlank() ? null : leaveToDate);
                rowData.put("leaveToTime", leaveToTime.isBlank() ? null : leaveToTime);
                rowData.put("applyLength", null);
                rowData.put("leaveReason", leaveReason.isBlank() ? null : leaveReason);
                rowData.put("affirmFlag", affirmFlag.isBlank() ? null : affirmFlag);
                rowData.put("lineId", String.valueOf(i));
                rowData.put("uploadErrorMsg", null);
                rowData.put("resultFlag", "N");

                try {
                    mapper.insertAttendanceApplyTemp(rowData);
                } catch (Exception ex) {
                    log.error("Failed to import attendance apply row={} empId={}", i + 1, empId, ex);
                    errors.add("Dong " + (i + 1) + ": Loi insert du lieu.");
                }
            }
        }

        Map<String, Object> validateParams = new HashMap<>();
        validateParams.put("message", "");
        mapper.callValidateAttendanceApplyTemp(validateParams);

        String validateMessage = toTrimmedString(validateParams.get("message"));
        if (isValidationErrorMessage(validateMessage)) {
            errors.add(validateMessage);
        }

        return errors;
    }

    private List<String> importOvertimeApplyTemplate(MultipartFile file) throws IOException {
        List<String> errors = new ArrayList<>();
        Map<String, Object> clearParams = new HashMap<>();
        mapper.deleteOvertimeApplyTempByUploader(clearParams);

        try (Workbook wb = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = wb.getSheet("Template");
            if (sheet == null) {
                sheet = wb.getSheetAt(0);
            }
            DataFormatter formatter = new DataFormatter();
            // Mẫu cũ OtApply_add (importApplyOt bản gốc): A mã NV, B họ tên, C ngày tăng ca, D/E giờ bắt đầu/kết
            // thúc, F ăn/nghỉ (DEDUCT_YN), G qua ngày (OFFSET_YN - PKG_ESS_OT_EXCEL_IMP bỏ kiểm tra thời lượng khi
            // OFFSET_YN = 1), H ghi chú.
            LegacyExcelImportLayout legacy = LegacyExcelImportLayout.of(LEGACY_OT);
            int legacyHeader = legacy.findHeaderRow(sheet);
            boolean old = legacyHeader >= 0;

            for (int i = old ? legacyHeader + 1 : 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null || (old && legacy.isSampleRow(row))) {
                    continue;
                }

                String empId = getCellText(row.getCell(0), formatter);
                String applyName = getCellText(row.getCell(1), formatter);
                String applyOtDate = normalizeDateCell(row.getCell(2), formatter);
                String otFromDate = old ? "" : normalizeDateCell(row.getCell(3), formatter);
                String otFromTime = normalizeTimeCell(row.getCell(old ? 3 : 4), formatter);
                String otToDate = old ? "" : normalizeDateCell(row.getCell(5), formatter);
                String otToTime = normalizeTimeCell(row.getCell(old ? 4 : 6), formatter);
                String deductYn = normalizeFlagCell(row.getCell(old ? 5 : 7), formatter);
                String acrossDayYn = normalizeFlagCell(row.getCell(old ? 6 : 8), formatter);
                String applyOtRemark = getCellText(row.getCell(old ? 7 : 9), formatter);

                if (otFromDate.isBlank()) {
                    otFromDate = applyOtDate;
                }
                if (otToDate.isBlank()) {
                    otToDate = applyOtDate;
                }

                if (isAllBlank(empId, applyName, applyOtDate, otFromDate, otFromTime, otToDate, otToTime, deductYn,
                        acrossDayYn, applyOtRemark)) {
                    continue;
                }
                if (empId.isBlank()) {
                    errors.add("Dong " + (i + 1) + ": Thieu Employee ID");
                    continue;
                }

                Map<String, Object> rowData = new HashMap<>();
                rowData.put("empId", empId.isBlank() ? null : empId);
                rowData.put("applyName", applyName.isBlank() ? null : applyName);
                rowData.put("applyOtDate", applyOtDate.isBlank() ? null : applyOtDate);
                rowData.put("otFromDate", otFromDate.isBlank() ? null : otFromDate);
                rowData.put("otFromTime", otFromTime.isBlank() ? null : otFromTime);
                rowData.put("otToDate", otToDate.isBlank() ? null : otToDate);
                rowData.put("otToTime", otToTime.isBlank() ? null : otToTime);
                rowData.put("otApplyHour", null);
                rowData.put("applyOtRemark", applyOtRemark.isBlank() ? null : applyOtRemark);
                rowData.put("affirmFlag", "14014306");
                rowData.put("lineId", String.valueOf(i));
                rowData.put("uploadErrorMsg", null);
                rowData.put("resultFlag", "N");
                rowData.put("otTypeCode", null);
                rowData.put("adjustYn", "0");
                String acrossDay = acrossDayYn.isBlank() ? "0" : acrossDayYn;
                rowData.put("specialYn", old ? "0" : acrossDay);
                rowData.put("offsetYn", old ? acrossDay : "0");
                rowData.put("deductYn", deductYn.isBlank() ? "0" : deductYn);

                try {
                    mapper.insertOvertimeApplyTemp(rowData);
                } catch (Exception ex) {
                    log.error("Failed to import overtime apply row={} empId={}", i + 1, empId, ex);
                    errors.add("Dong " + (i + 1) + ": Loi insert du lieu.");
                }
            }
        }

        Map<String, Object> validateParams = new HashMap<>();
        validateParams.put("message", "");
        mapper.callValidateOvertimeApplyTemp(validateParams);

        String validateMessage = toTrimmedString(validateParams.get("message"));
        if (isValidationErrorMessage(validateMessage)) {
            errors.add(validateMessage);
        }

        return errors;
    }

    private String str(Object o) {
        return o == null ? "" : o.toString();
    }

    private String getCellStr(Cell cell) {
        if (cell == null) {
            return "";
        }
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield new SimpleDateFormat("dd/MM/yyyy").format(cell.getDateCellValue());
                }
                double d = cell.getNumericCellValue();
                yield (d == Math.floor(d)) ? String.valueOf((long) d) : String.valueOf(d);
            }
            case FORMULA -> {
                try {
                    yield String.valueOf((long) cell.getNumericCellValue());
                } catch (Exception e) {
                    yield cell.getStringCellValue();
                }
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            default -> "";
        };
    }

    private String formatDateStr(String raw) {
        try {
            if (raw.matches("\\d{2}/\\d{2}/\\d{4}")) {
                String[] p = raw.split("/");
                return p[2] + "/" + p[1] + "/" + p[0];
            } else if (raw.matches("\\d{4}[/-]\\d{2}[/-]\\d{2}")) {
                return raw.replace("-", "/");
            }
        } catch (Exception ignored) {
            // ignore
        }
        return null;
    }

    private String normalizeTemplateName(String templateName) {
        if (templateName == null) {
            return null;
        }
        String value = templateName.trim();
        if (value.isEmpty()) {
            return null;
        }
        if (value.toLowerCase(Locale.ROOT).endsWith(".xlsx")) {
            value = value.substring(0, value.length() - 5);
        }
        return value;
    }

    private String getCellText(Cell cell, DataFormatter formatter) {
        if (cell == null) {
            return "";
        }
        String value = formatter.formatCellValue(cell);
        return value == null ? "" : value.trim();
    }

    private String normalizeDateCell(Cell cell, DataFormatter formatter) {
        if (cell == null) {
            return "";
        }
        if (cell.getCellType() == CellType.NUMERIC && DateUtil.isCellDateFormatted(cell)) {
            return new SimpleDateFormat("yyyy-MM-dd").format(cell.getDateCellValue());
        }
        String value = getCellText(cell, formatter);
        if (value.isEmpty()) {
            return "";
        }

        if (value.matches("\\d{4}[/-]\\d{1,2}[/-]\\d{1,2}")) {
            String[] parts = value.replace("/", "-").split("-");
            return parts[0] + "-" + pad2(parts[1]) + "-" + pad2(parts[2]);
        }

        if (value.matches("\\d{1,2}[/-]\\d{1,2}[/-]\\d{4}")) {
            String[] parts = value.replace("/", "-").split("-");
            return parts[2] + "-" + pad2(parts[1]) + "-" + pad2(parts[0]);
        }
        return value;
    }

    private String normalizeTimeCell(Cell cell, DataFormatter formatter) {
        if (cell == null) {
            return "";
        }
        if (cell.getCellType() == CellType.NUMERIC) {
            if (DateUtil.isCellDateFormatted(cell)) {
                return new SimpleDateFormat("HH:mm").format(cell.getDateCellValue());
            }
            double numeric = cell.getNumericCellValue();
            if (numeric >= 0 && numeric < 1) {
                int totalMinutes = (int) Math.round(numeric * 24 * 60);
                int hour = (totalMinutes / 60) % 24;
                int minute = totalMinutes % 60;
                return String.format("%02d:%02d", hour, minute);
            }
        }

        String value = getCellText(cell, formatter);
        if (value.isEmpty()) {
            return "";
        }

        if (value.matches("\\d{1,2}:\\d{1,2}(:\\d{1,2})?")) {
            String[] parts = value.split(":");
            return pad2(parts[0]) + ":" + pad2(parts[1]);
        }

        if (value.matches("\\d{3,4}")) {
            String digits = value.length() == 3 ? "0" + value : value;
            return digits.substring(0, 2) + ":" + digits.substring(2, 4);
        }
        return value;
    }

    private String normalizeFlagCell(Cell cell, DataFormatter formatter) {
        String value = getCellText(cell, formatter);
        if (value.isEmpty()) {
            return "";
        }
        if ("1".equals(value) || "0".equals(value)) {
            return value;
        }
        if ("1.0".equals(value)) {
            return "1";
        }
        if ("0.0".equals(value)) {
            return "0";
        }
        return value;
    }

    /** yyyy-MM-dd (LegacyExcelImportLayout.text của ô ngày) -> dd/MM/yyyy cho formatDateStr; dạng khác giữ nguyên. */
    private String toDdMmYyyy(String value) {
        if (value != null && value.matches("\\d{4}-\\d{2}-\\d{2}( .*)?")) {
            return value.substring(8, 10) + "/" + value.substring(5, 7) + "/" + value.substring(0, 4);
        }
        return value == null ? "" : value;
    }

    private String pad2(String raw) {
        String value = raw == null ? "" : raw.trim();
        if (value.length() >= 2) {
            return value;
        }
        return "0" + value;
    }

    private boolean isAllBlank(String... values) {
        for (String value : values) {
            if (value != null && !value.isBlank()) {
                return false;
            }
        }
        return true;
    }

    private String toTrimmedString(Object value) {
        return value == null ? "" : value.toString().trim();
    }

    private boolean isValidationErrorMessage(String message) {
        if (message == null || message.isBlank()) {
            return false;
        }
        String normalized = message.toLowerCase(Locale.ROOT);
        return normalized.contains("error")
                || normalized.contains("loi")
                || normalized.contains("ora-");
    }

    @Override
    public List<Map<String, Object>> getDeptList() {
        try {
            List<Map<String, Object>> list = mapper.getDeptList(new HashMap<>());
            return list == null ? new ArrayList<>() : list;
        } catch (Exception e) {
            log.error("Failed to load department list for template", e);
            return new ArrayList<>();
        }
    }

    @Override
    public Workbook buildStartPointTemplate(List<List<String[]>> groups, String templateName) {
        try {
            ClassPathResource resource = new ClassPathResource("templates/" + templateName + ".xlsx");
            XSSFWorkbook wb = new XSSFWorkbook(resource.getInputStream());
            XSSFSheet codeSheet = wb.getSheet("TemplateCode");
            if (codeSheet != null) {
                for (int i = codeSheet.getLastRowNum(); i >= 1; i--) {
                    Row row = codeSheet.getRow(i);
                    if (row != null) codeSheet.removeRow(row);
                }
                int maxRows = groups.stream().mapToInt(List::size).max().orElse(0);
                for (int i = 0; i < maxRows; i++) {
                    Row row = codeSheet.createRow(i + 1);
                    for (int g = 0; g < groups.size(); g++) {
                        List<String[]> group = groups.get(g);
                        if (i < group.size()) {
                            int startCol = g * 2;
                            row.createCell(startCol).setCellValue(group.get(i)[0]);
                            row.createCell(startCol + 1).setCellValue(group.get(i)[1]);
                        }
                    }
                }
            }
            return wb;
        } catch (IOException e) {
            log.error("Failed to load template from classpath templateName={}", templateName, e);
            throw new RuntimeException("Khong the doc file mau " + templateName + ".xlsx.", e);
        }
    }

    @Override
    public Workbook buildNewEmpTemplate(List<List<String[]>> groups, String templateName) {
        // groups chứa các cặp (name, code) theo thứ tự:
        // index 0  → cols A,B   (0,1)
        // index 1  → cols C,D   (2,3)
        // index 2  → cols E,F   (4,5)
        // index 3  → cols G,H   (6,7)
        // index 4  → cols I,J   (8,9)
        // index 5  → cols K,L   (10,11)
        // index 6  → cols M,N   (12,13)
        // index 7  → cols O,P   (14,15)  AND Q,R (16,17) – phòng ban (lặp 2 lần)
        // index 8  → cols S,T   (18,19)
        // index 9  → cols U,V   (20,21)
        // index 10 → cols W,X   (22,23)
        // index 11 → cols Y,Z   (24,25)
        // index 12 → cols AA,AB (26,27)
        ClassPathResource resource = new ClassPathResource("templates/" + templateName + ".xlsx");
        if (!resource.exists()) {
            // Không có file thiết kế sẵn → tự sinh file mẫu khớp cột import nhận việc hàng loạt
            log.info("Không có templates/{}.xlsx, tự sinh file mẫu nhận việc hàng loạt", templateName);
            return buildDefaultNewEmpTemplate(groups);
        }
        try {
            XSSFWorkbook wb = new XSSFWorkbook(resource.getInputStream());
            XSSFSheet codeSheet = wb.getSheet("TemplateCode");
            if (codeSheet != null) {
                for (int i = codeSheet.getLastRowNum(); i >= 1; i--) {
                    Row row = codeSheet.getRow(i);
                    if (row != null) codeSheet.removeRow(row);
                }
                fillNewEmpCodeSheet(codeSheet, groups);
            }
            return wb;
        } catch (IOException e) {
            log.error("Failed to load template from classpath templateName={}", templateName, e);
            throw new RuntimeException("Không thể đọc file mẫu " + templateName + ".xlsx.", e);
        }
    }

    /** Cột bắt đầu (name, code) của từng nhóm danh mục trên sheet TemplateCode (xem chú thích buildNewEmpTemplate). */
    private static final int[] NEW_EMP_CODE_START_COLS = { 0, 2, 4, 6, 8, 10, 12, 14, 18, 20, 22, 24, 26 };

    /** Ghi các cặp (tên, mã) vào sheet TemplateCode từ dòng 2; phòng ban (nhóm 7) lặp lại ở cột Q,R. */
    private void fillNewEmpCodeSheet(Sheet codeSheet, List<List<String[]>> groups) {
        int maxRows = groups.stream().mapToInt(List::size).max().orElse(0);
        for (int i = 0; i < maxRows; i++) {
            Row row = codeSheet.getRow(i + 1);
            if (row == null) row = codeSheet.createRow(i + 1);
            for (int g = 0; g < groups.size() && g < NEW_EMP_CODE_START_COLS.length; g++) {
                List<String[]> group = groups.get(g);
                if (i < group.size()) {
                    int col = NEW_EMP_CODE_START_COLS[g];
                    row.createCell(col).setCellValue(group.get(i)[0]);
                    row.createCell(col + 1).setCellValue(group.get(i)[1]);
                    if (g == 7) {
                        row.createCell(16).setCellValue(group.get(i)[0]);
                        row.createCell(17).setCellValue(group.get(i)[1]);
                    }
                }
            }
        }
    }

    /**
     * Sinh file mẫu nhận việc hàng loạt khớp đúng thứ tự cột HrRecruitManageServiceImpl.importRblBatchExcel
     * (dòng 1 là tiêu đề, dữ liệu từ dòng 2). Cột tên danh mục có dropdown lấy từ sheet TemplateCode,
     * cột mã bên cạnh tự VLOOKUP ra mã (import đọc giá trị mã).
     */
    private Workbook buildDefaultNewEmpTemplate(List<List<String[]>> groups) {
        final int dataRows = 500;
        XSSFWorkbook wb = new XSSFWorkbook();
        XSSFSheet sheet = wb.createSheet("Template");
        XSSFSheet codeSheet = wb.createSheet("TemplateCode");

        // ── Sheet TemplateCode ──
        String[] codeHeaders = {
            "Hình thức nhận việc", "Mã", "Chi tiết nhận việc", "Mã", "Nhóm nhân viên", "Mã", "Chức vụ", "Mã",
            "Chức danh", "Mã", "Loại nhân viên", "Mã", "Công việc", "Mã", "Phòng ban", "Mã", "Mã chi phí", "Mã",
            "Trình độ học vấn", "Mã", "Giới tính", "Mã", "Quốc tịch", "Mã", "Dân tộc", "Mã", "Tình trạng hôn nhân", "Mã"
        };
        Row codeHeaderRow = codeSheet.createRow(0);
        for (int i = 0; i < codeHeaders.length; i++) {
            codeHeaderRow.createCell(i).setCellValue(codeHeaders[i]);
            codeSheet.setColumnWidth(i, i % 2 == 0 ? 8000 : 3500);
        }
        fillNewEmpCodeSheet(codeSheet, groups);

        // ── Style ──
        org.apache.poi.ss.usermodel.CellStyle headerStyle = wb.createCellStyle();
        org.apache.poi.ss.usermodel.Font headerFont = wb.createFont();
        headerFont.setBold(true);
        headerStyle.setFont(headerFont);
        headerStyle.setFillForegroundColor(org.apache.poi.ss.usermodel.IndexedColors.GREY_25_PERCENT.getIndex());
        headerStyle.setFillPattern(org.apache.poi.ss.usermodel.FillPatternType.SOLID_FOREGROUND);
        headerStyle.setWrapText(true);
        org.apache.poi.ss.usermodel.CellStyle codeHeaderStyle = wb.createCellStyle();
        codeHeaderStyle.cloneStyleFrom(headerStyle);
        org.apache.poi.ss.usermodel.Font codeFont = wb.createFont();
        codeFont.setBold(true);
        codeFont.setColor(org.apache.poi.ss.usermodel.IndexedColors.BLUE.getIndex());
        codeHeaderStyle.setFont(codeFont);
        org.apache.poi.ss.usermodel.CellStyle textStyle = wb.createCellStyle();
        textStyle.setDataFormat(wb.createDataFormat().getFormat("@"));

        // ── Tiêu đề sheet Template (A..AS = cột 0..44, đúng thứ tự import) ──
        String[] headers = {
            "Mã nhân viên *", "Họ tên *", "Tên tiếng Anh", "Ngày sinh (YYYY/MM/DD)", "Ngày vào làm (YYYY/MM/DD)",
            "Ngày kết thúc thử việc (YYYY/MM/DD)", "Hình thức nhận việc", "Mã hình thức nhận việc",
            "Chi tiết nhận việc", "Mã chi tiết nhận việc", "Phòng ban", "Mã phòng ban", "Chức vụ", "Mã chức vụ",
            "Công việc", "Mã công việc", "Nhóm nhân viên", "Mã nhóm nhân viên", "Loại nhân viên", "Mã loại nhân viên",
            "Chức danh", "Mã chức danh", "Mã chi phí", "Mã mã chi phí", "Trình độ học vấn", "Mã trình độ học vấn",
            "Ngày tốt nghiệp (MM/YYYY)", "Trường tốt nghiệp", "Chuyên ngành", "Số CMND/CCCD",
            "Ngày cấp (YYYY/MM/DD)", "Nơi cấp", "Giới tính", "Mã giới tính", "Quốc tịch", "Mã quốc tịch",
            "Dân tộc", "Mã dân tộc", "Tình trạng hôn nhân", "Mã tình trạng hôn nhân", "Email cá nhân",
            "Điện thoại gia đình", "Điện thoại", "Địa chỉ tạm trú", "Hộ khẩu"
        };
        // {cột tên trên Template, cột tên trên TemplateCode}; cột mã = cột tên + 1 ở cả 2 sheet
        int[][] lookups = {
            {6, 0}, {8, 2}, {10, 14}, {12, 6}, {14, 12}, {16, 4}, {18, 10}, {20, 8}, {22, 16},
            {24, 18}, {32, 20}, {34, 22}, {36, 24}, {38, 26}
        };
        java.util.Set<Integer> codeCols = new java.util.HashSet<>();
        for (int[] lk : lookups) codeCols.add(lk[0] + 1);
        // Cột nhập dạng text: mã NV, ngày, CMND, điện thoại (tránh Excel tự đổi kiểu)
        int[] textCols = {0, 3, 4, 5, 26, 29, 30, 41, 42};

        Row headerRow = sheet.createRow(0);
        headerRow.setHeightInPoints(32);
        for (int i = 0; i < headers.length; i++) {
            Cell c = headerRow.createCell(i);
            c.setCellValue(headers[i]);
            c.setCellStyle(codeCols.contains(i) ? codeHeaderStyle : headerStyle);
            sheet.setColumnWidth(i, codeCols.contains(i) ? 3500 : 5500);
        }
        for (int col : textCols) sheet.setDefaultColumnStyle(col, textStyle);
        sheet.createFreezePane(2, 1);

        // ── Dropdown cột tên + công thức VLOOKUP cột mã ──
        org.apache.poi.ss.usermodel.DataValidationHelper dvHelper = sheet.getDataValidationHelper();
        for (int[] lk : lookups) {
            int tplCol = lk[0];
            int codeCol = lk[1];
            String nameColLetter = org.apache.poi.ss.util.CellReference.convertNumToColString(codeCol);
            String codeColLetter = org.apache.poi.ss.util.CellReference.convertNumToColString(codeCol + 1);
            int groupIdx = codeCol == 16 ? 7 : java.util.Arrays.binarySearch(NEW_EMP_CODE_START_COLS, codeCol);
            int groupSize = groupIdx >= 0 && groupIdx < groups.size() ? Math.max(groups.get(groupIdx).size(), 1) : 1;
            String listRef = "TemplateCode!$" + nameColLetter + "$2:$" + nameColLetter + "$" + (groupSize + 1);
            org.apache.poi.ss.usermodel.DataValidation dv = dvHelper.createValidation(
                dvHelper.createFormulaListConstraint(listRef),
                new org.apache.poi.ss.util.CellRangeAddressList(1, dataRows, tplCol, tplCol));
            dv.setShowErrorBox(false);
            sheet.addValidationData(dv);

            String tplNameLetter = org.apache.poi.ss.util.CellReference.convertNumToColString(tplCol);
            for (int r = 1; r <= dataRows; r++) {
                Row row = sheet.getRow(r);
                if (row == null) row = sheet.createRow(r);
                row.createCell(tplCol + 1).setCellFormula(
                    "IF(" + tplNameLetter + (r + 1) + "=\"\",\"\",IFERROR(VLOOKUP(" + tplNameLetter + (r + 1)
                        + ",TemplateCode!$" + nameColLetter + ":$" + codeColLetter + ",2,FALSE),\"\"))");
            }
        }
        wb.setForceFormulaRecalculation(true);
        wb.setActiveSheet(0);
        return wb;
    }

    @Override
    public Workbook buildCardRecordTemplate() {
        XSSFWorkbook wb = new XSSFWorkbook();
        XSSFSheet sheet = wb.createSheet("Template");
        Row headerRow = sheet.createRow(0);
        String[] headers = {
            "Mã nhân viên", "Họ tên", "Ngày công (YYYY/MM/DD)",
            "Ngày quẹt thẻ (YYYY/MM/DD)", "Giờ (HH:MM)", "Loại (IN/OUT)", "Ghi chú"
        };
        for (int i = 0; i < headers.length; i++) {
            headerRow.createCell(i).setCellValue(headers[i]);
            sheet.setColumnWidth(i, 6000);
        }
        // Dòng ví dụ
        Row exampleRow = sheet.createRow(1);
        exampleRow.createCell(0).setCellValue("43000001");
        exampleRow.createCell(1).setCellValue("Nguyễn Văn A");
        exampleRow.createCell(2).setCellValue("2026/01/01");
        exampleRow.createCell(3).setCellValue("2026/01/01");
        exampleRow.createCell(4).setCellValue("08:00");
        exampleRow.createCell(5).setCellValue("OUT");
        exampleRow.createCell(6).setCellValue("Ghi chú");
        return wb;
    }
}
