package com.ait.hrm.dashboard.dto;

import lombok.Data;

/**
 * Tham số truy vấn Dashboard HR Management System.
 * cpnyId / adminID / lang do LanguageParameterInterceptor tự inject - không set ở Java.
 */
@Data
public class HrmDashboardParamDto {
    /** Số ngày tới để cảnh báo hợp đồng sắp hết hạn. */
    private Integer contractDays;
    /** Số ngày tới để cảnh báo nhân viên sắp hết thử việc. */
    private Integer probationDays;
    /** Số ngày gần nhất (tính đến hôm qua) cho biểu đồ xu hướng chấm công. */
    private Integer trendDays;
    /** Số dòng tối đa cho các danh sách cảnh báo. */
    private Integer maxRows;
}
