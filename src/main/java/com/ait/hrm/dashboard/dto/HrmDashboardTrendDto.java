package com.ait.hrm.dashboard.dto;

import lombok.Data;

/** Số nhân viên nghỉ phép / tăng ca / chấm công bất thường theo ngày. */
@Data
public class HrmDashboardTrendDto {
    /** Ngày dạng DD/MM. */
    private String arDate;
    private Integer leaveCount;
    private Integer otCount;
    private Integer abnormalCount;
}
