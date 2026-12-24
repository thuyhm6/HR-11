package com.ait.ess.viewDept.dto;

import lombok.Data;

@Data
public class ManageCountInfoEmpDto {

    // Kết quả truy vấn
    private String empId;
    private String localName;
    private String deptName;
    private String postFamilyName;
    private String postGradeNo;
    private String empTypeName;
    private String dob;
    private String sexName;
    private String dateStarted;
    private String empOfficeName;

    // Tham số tìm kiếm
    private String keyword;
    private String deptNos;
    private String postFamily;
    private String empTypeCode;
    private String empOffice;
    private String asOfDate;

    /**
     * true = bỏ điều kiện giới hạn theo cây phòng ban mà adminID quản lý (xem toàn công ty) - dùng cho
     * trang HR /hrm/empinfo/employeeSearch. KHÔNG nhận từ request: controller luôn tự set lại giá trị
     * (EssViewDeptController = false, HrEmployeeSearchController = true) để tránh vượt quyền.
     */
    private boolean allCompany;
}
