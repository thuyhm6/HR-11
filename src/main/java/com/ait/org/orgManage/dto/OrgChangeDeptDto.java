package com.ait.org.orgManage.dto;

import lombok.Data;

/** Kiểm tra thay đổi - tab Thông tin tổ chức (viewChangeDetailInfoList). */
@Data
public class OrgChangeDeptDto {
    private String deptNo;
    private String deptName;
    private String deptType;
    private String costCenter;
    private String costCenterName;
    private String headDepartment;
}
