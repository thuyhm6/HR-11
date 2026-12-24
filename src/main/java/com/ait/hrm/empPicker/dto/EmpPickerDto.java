package com.ait.hrm.empPicker.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/** Một dòng kết quả của popup tìm nhân viên dùng chung (component app-emp-keyword-input). */
@Data
@NoArgsConstructor
public class EmpPickerDto {
    private String personId;
    private String empId;
    private String localName;
    private String deptNo;
    private String deptName;
    private String positionName;
    private String empOffice;
    private String empOfficeName;
}
