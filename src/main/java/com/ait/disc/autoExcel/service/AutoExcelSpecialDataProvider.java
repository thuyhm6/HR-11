package com.ait.disc.autoExcel.service;

import com.ait.disc.autoExcel.dto.AutoExcelSessionContext;

import java.util.Map;
import java.util.Set;

/**
 * Bổ sung dữ liệu cho báo cáo đặc biệt (IS_SPECIAL = 'Y') mà file mẫu cần thêm danh sách ngoài kết quả câu SQL - tương
 * ứng các nhánh {@code if ("<mã>".equals(jspname)) datamap.put(...)} trong RetrieveMasterListCtroller.runForSqlWrite
 * của dự án Hanwha_HTSV (vd 213/232: thông tin nhân sự, gia đình, học vấn...; 131/132: danh sách nghỉ phép/tăng ca).
 * Khai báo bean {@code @Component} implement interface này là AutoExcelExportServiceImpl tự gọi.
 */
public interface AutoExcelSpecialDataProvider {

    /**
     * Khóa tùy chọn trong {@code data}: chuỗi nối thêm vào tên file tải về, trước ".xlsx" (bản gốc đổi biến name, vd
     * báo cáo 312: "312_SALARY 05.2026").
     */
    String FILE_NAME_SUFFIX = "__fileNameSuffix";

    /**
     * Khóa tùy chọn trong {@code data}: Boolean.TRUE = dữ liệu chính của báo cáo rỗng -> không xuất file (API trả 204,
     * màn hình báo "Không có dữ liệu"). Dùng khi câu SQL chính chỉ là SELECT SYSDATE FROM DUAL (luôn có 1 dòng).
     */
    String NO_DATA = "__noData";

    /** Mã báo cáo (SQL_SEQ) mà provider phục vụ. */
    Set<String> sqlSeqs();

    /**
     * Thêm biến vào {@code data} (vd {@code data.put("leaveCoordList", list)}).
     *
     * @param params giá trị tham số báo cáo: mặc định + mọi giá trị client gửi (kể cả tham số không có trong câu SQL
     *               chính, vd bộ lọc màn hình) + tham số hệ thống lấy từ phiên (interCpnyID, interLanguage...) - tương
     *               ứng ObjectBindUtil.getRequestParamData(request, "seach_") của bản gốc
     */
    void contribute(String sqlSeq, Map<String, String> params, AutoExcelSessionContext ctx, Map<String, Object> data)
            throws Exception;
}
