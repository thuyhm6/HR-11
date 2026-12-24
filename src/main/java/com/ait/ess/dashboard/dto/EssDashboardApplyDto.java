package com.ait.ess.dashboard.dto;

import lombok.Data;

/** 1 dòng khối "Approval Status" của MyHome / Coordinator (viewApplyList / viewApplyListCoor). */
@Data
public class EssDashboardApplyDto {
    private String applyNo;
    private String applyTime;
    /** 21 = nghỉ phép, 31 = tăng ca, 218197 = bất thường. */
    private String typeNo;
    private String typeName;
    private String typeCode;
    private String typeCodeName;
    private String fromTime;
    private String toTime;
    private String applyLength;
    private String dayHours;
    private String personId;
    private String affirmFlag;
    private String affirmFlagName;
    private String confirmFlag;
    private String empid;
    private String localName;
    private String deptName;
}
