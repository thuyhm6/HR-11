package com.ait.ess.empinfo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Thông báo tăng lương của nhân viên đang đăng nhập theo 1 đợt quyết định (HR_EMPLOYEE_Y join
 * HR_EMPLOYEE) - bản gốc: getGoAbroadList trong sqlEmpInfo.xml (ESS) của Hanwha_HTSV.
 * Các khoản lương đã được format sẵn dạng 999,999,999 ở SQL.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class EssGoAbroadDto {
    private String seq;
    private String registerSeq;
    private String empId;
    private String personId;
    private String localName;
    private String basicSalary;
    private String positionSalary;
    private String transportSalary;
    private String deptName;
    private String postFamilyName;
    private String postGradeName;
    private String positionName;
    private String empTypeCodeName;
    private String remarks;
}
