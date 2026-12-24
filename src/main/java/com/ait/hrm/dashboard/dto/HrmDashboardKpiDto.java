package com.ait.hrm.dashboard.dto;

import lombok.Data;

/** Chỉ số tổng quan (KPI) nhân sự tại thời điểm hiện tại. */
@Data
public class HrmDashboardKpiDto {
    /** Tổng nhân viên đang làm việc. */
    private Integer totalActive;
    /** Nhân viên vào làm trong tháng hiện tại. */
    private Integer newThisMonth;
    /** Nhân viên nghỉ việc trong tháng hiện tại. */
    private Integer leftThisMonth;
    /** Nhân viên vào làm từ đầu năm đến nay. */
    private Integer newYtd;
    /** Nhân viên nghỉ việc từ đầu năm đến nay. */
    private Integer leftYtd;
    /** Số nhân viên tại ngày đầu năm - dùng tính tỷ lệ nghỉ việc. */
    private Integer headcountYearStart;
    /** Nhân viên đang trong thời gian thử việc. */
    private Integer probationCount;
    /** Thâm niên bình quân (năm). */
    private Double avgTenureYears;
    /** Tuổi bình quân (năm). */
    private Double avgAge;
    /** Hợp đồng sắp hết hạn trong contractDays ngày tới (chưa có hợp đồng nối tiếp). */
    private Integer contractExpiringCount;
    /** Nhân viên đang làm việc nhưng không có hợp đồng còn hiệu lực. */
    private Integer noContractCount;
    /** Nhân viên sắp hết thử việc trong probationDays ngày tới. */
    private Integer probationEndingCount;
    /** Nhân viên có sinh nhật trong tháng hiện tại. */
    private Integer birthdayThisMonth;
}
