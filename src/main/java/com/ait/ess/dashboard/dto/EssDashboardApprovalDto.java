package com.ait.ess.dashboard.dto;

import lombok.Data;

/** 1 dòng khối "Approval Status" của Management - đơn chờ duyệt trong SY_AFFIRM_EMAIL (viewApprovalInfo). */
@Data
public class EssDashboardApprovalDto {
    private String seq;
    private String applyNo;
    private String title;
    private String applyPersonInfo;
    private String applyAffirmFlag;
    private String updateDate;
    private String empid;
    private String deptName;
}
