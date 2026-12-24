package com.ait.org.orgManage.dto;

import lombok.Data;

/** Kiểm tra thay đổi - tab Thông tin cá nhân (viewChangeDetailInfoList). */
@Data
public class OrgChangeEmpDto {
    private String deptNo;
    private String deptName;
    private String localName;
    private String empOfficeName;
    private String empId;
    private String postGradeName;
    private String headDepartment;
    private String businessName;
    private String costCenter;
    private String costCenterName;
}
