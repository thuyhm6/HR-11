package com.ait.ess.dashboard.dto;

import lombok.Data;

/** Chi tiết nhân viên theo ngày/nhóm item - popup viewAbnormalDetailInfo bản gốc (Management). */
@Data
public class EssDashboardAbnormalDetailDto {
    private String pkNo;
    private String personId;
    private String empid;
    private String localName;
    private String deptName;
    private String itemNo;
    private String itemName;
    private String arDateStr;
    private String fromTime;
    private String toTime;
    private String quantity;
    private String indoorTime;
    private String outdoorTime;
}
