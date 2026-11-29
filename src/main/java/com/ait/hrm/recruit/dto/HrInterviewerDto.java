package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/** Nhân viên được chọn làm người phỏng vấn (tra cứu theo mã NV / họ tên). */
@Data
@NoArgsConstructor
public class HrInterviewerDto {
    private String personId;
    private String empId;
    private String localName;
    private String deptName;
    private String postGradeName;
    private String officePhone;
}
