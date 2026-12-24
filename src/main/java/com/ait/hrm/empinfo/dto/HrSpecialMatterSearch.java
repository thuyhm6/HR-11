package com.ait.hrm.empinfo.dto;

import lombok.Data;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDate;

/** Điều kiện tìm kiếm + phân trang của trang Quản lý nhân viên nữ mang thai / thai sản (/view-temp-emp-info-list). */
@Data
public class HrSpecialMatterSearch {
    private int draw;
    private int start;
    private int length = 25;
    /** Mã NV / Họ tên / Tên tiếng Anh. */
    private String keyword;
    /** Bộ phận (gồm cả bộ phận con). */
    private String deptNo;
    /** Phân loại thông tin - SY_CODE nhóm 14014361. */
    private String inforDisCode;
    /** Khoảng lọc theo NGÀY KẾT THÚC (giống bản gốc). */
    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate endDateFrom;
    @DateTimeFormat(iso = DateTimeFormat.ISO.DATE)
    private LocalDate endDateTo;
}
