package com.ait.org.orgManage.dto;

import lombok.Data;

/** Một phòng ban trong cây tổ chức theo phiên bản (viewCommonOrgTreeInfo). */
@Data
public class OrgCommonTreeNodeDto {
    private String deptNo;
    private String parentDeptNo;
    private String deptName;
    private Integer deptLevel;
}
