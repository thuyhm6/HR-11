package com.ait.hrm.empinfo.model;

import lombok.Data;

import java.time.LocalDate;

/** Cam kết tuân thủ của nhân viên (bảng HR_COMPLIANCE - xem sql/create_hr_compliance.sql). */
@Data
public class HrCompliance {
    private Long complianceNo;
    private String personId;
    /** Nội dung cam kết. */
    private String complianceContent;
    /** Ngày xác nhận cam kết. */
    private LocalDate signedDate;
    private String remarks;

    // Joined fields
    private String empId;
    private String localName;
    private String deptName;
    private String postGradeName;
}
