package com.ait.ess.dashboard.dto;

import lombok.Data;

/** 1 dòng khối "Attendance Status" (viewAttendanceEx / viewAttendanceExCoor / viewAttendanceManagement / viewOTManagement). */
@Data
public class EssDashboardAttExDto {
    private String pkNo;
    private String itemNo;
    private String itemName;
    private String arDateStr;
    private Integer empNum;
    /** Nhóm item cho popup chi tiết của Management: 218197 / 21 / 31 (gán ở service). */
    private String itemType;
}
