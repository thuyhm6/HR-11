package com.ait.hrm.empPicker.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/** Điều kiện tìm của popup tìm nhân viên dùng chung. */
@Data
@NoArgsConstructor
public class EmpPickerSearchDto {
    /** Mã nhân viên / Họ tên. */
    private String keyword;
    /** Bộ phận (tìm cả bộ phận con). */
    private String deptNo;
    /** Trạng thái làm việc - EMP_OFFICE (code cha 15118). */
    private String empOffice;
    /** true = được tìm cả tài khoản admin (EMPID 111111xx) - chỉ dùng cho module Cài đặt hệ thống. */
    private boolean includeAdmin;
    /** Giới hạn số dòng trả về. */
    private int maxRows;
}
