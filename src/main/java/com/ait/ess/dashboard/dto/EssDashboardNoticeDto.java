package com.ait.ess.dashboard.dto;

import lombok.Data;

/** Thông báo (NOTICE_INFO + HR_ACTIVITY_INFO) - khối "announcement". */
@Data
public class EssDashboardNoticeDto {
    private String id;
    private String title;
    private String content;
    private String fromDate;
    private String toDate;
}
