package com.ait.org.orgManage.dto;

import lombok.Data;

/** Nghiệp vụ của phòng ban (viewBusinessManagerInfo). */
@Data
public class OrgDeptBusinessDto {
    private String seq;
    private String deptName;
    private String codeNo;
    private String codeName;
    private String isDefault;
    private String updatedEmpId;
    private String updatedName;
    private String updatedIp;
    private String updateDate;
}
