package com.ait.org.orgManage.dto;

import lombok.Data;

/** Lý lịch tổ chức - tab Phòng ban và tab Trưởng phòng (viewOrgChangeList). */
@Data
public class OrgDeptHistoryDto {
    private String changeDate;
    private String experienceTypeName;
    private String deptNo;
    private String deptName;
    private String localName;
    private String empId;
    private String empOfficeName;
}
