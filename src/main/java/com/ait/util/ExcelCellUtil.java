package com.ait.util;

import java.util.regex.Pattern;

import org.apache.poi.ss.usermodel.Cell;

/**
 * Tiện ích ghi ô Excel (Apache POI) dùng chung khi xuất file.
 * <p>
 * Mã nhân viên lưu VARCHAR2 trong DB nhưng khi xuất Excel phải ghi dạng number
 * (tránh cảnh báo "Number stored as text", lọc/sắp xếp/VLOOKUP được như số).
 */
public final class ExcelCellUtil {

    /** Toàn chữ số, không có số 0 ở đầu (tránh mất số 0), tối đa 15 chữ số (giới hạn độ chính xác của Excel). */
    private static final Pattern EMP_ID_NUMBER = Pattern.compile("^[1-9]\\d{0,14}$");

    private ExcelCellUtil() {
    }

    /** Tên cột (label SQL / key Map) là mã nhân viên: EMPID, EMP_ID, "EMP ID" (không phân biệt hoa thường). */
    public static boolean isEmpIdColumn(String columnName) {
        if (columnName == null) {
            return false;
        }
        String normalized = columnName.replace("_", "").replace(" ", "").trim();
        return "EMPID".equalsIgnoreCase(normalized);
    }

    /** Mã nhân viên dạng số (Long) nếu chuyển được, ngược lại {@code null}. */
    public static Long toEmpIdNumber(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof Number n) {
            return n.longValue();
        }
        String s = value.toString().trim();
        return EMP_ID_NUMBER.matcher(s).matches() ? Long.valueOf(s) : null;
    }

    /**
     * Ghi mã nhân viên vào ô: dạng number nếu là chuỗi số hợp lệ, ngược lại giữ nguyên dạng chuỗi
     * (mã có chữ / có số 0 ở đầu); {@code null} -> ô trống.
     */
    public static void setEmpIdCell(Cell cell, Object value) {
        if (value == null) {
            cell.setBlank();
            return;
        }
        Long number = toEmpIdNumber(value);
        if (number != null) {
            cell.setCellValue(number.doubleValue());
        } else {
            cell.setCellValue(value.toString());
        }
    }
}
