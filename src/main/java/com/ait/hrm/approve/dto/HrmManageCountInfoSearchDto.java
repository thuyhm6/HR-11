package com.ait.hrm.approve.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;

/**
 * Điều kiện tìm kiếm trang "Quản lý thống kê nhân sự" (/hrm/approve/ManageCountInfoList).
 * cpnyId / lang được LanguageParameterInterceptor tự inject - không khai báo ở đây.
 */
@Data
@NoArgsConstructor
public class HrmManageCountInfoSearchDto {

    /** Mã NV / họ tên (tìm không dấu). */
    private String keyword;
    /** Danh sách DEPTNO phân tách bởi dấu phẩy (client đã mở rộng xuống phòng ban con). */
    private String deptNos;
    /** Trạng thái làm việc (EMP_OFFICE, code cha 15118). Rỗng = tất cả. */
    private String empOffice;
    /** Loại nhân viên (EMP_TYPE_CODE, code cha 13864). */
    private String empTypeCode;
    /** Khoảng ngày vào công ty - DD/MM/YYYY. */
    private String dateStartedFrom;
    private String dateStartedTo;
    /** Khoảng ngày nghỉ việc - DD/MM/YYYY. */
    private String dateLeftFrom;
    private String dateLeftTo;

    /**
     * Các cột hiển thị thêm do người dùng chọn (key theo HrmManageCountInfoServiceImpl.EXTRA_COLUMNS).
     * Mapper chỉ tính các cột có trong danh sách này để tránh gọi hàm/subquery không cần thiết.
     */
    private List<String> extraColumns = new ArrayList<>();

    // Phân trang (length <= 0 = lấy toàn bộ, dùng cho xuất Excel)
    private int draw;
    private int start;
    private int length;
}
