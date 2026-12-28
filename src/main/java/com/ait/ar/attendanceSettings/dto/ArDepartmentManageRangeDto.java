package com.ait.ar.attendanceSettings.dto;

import lombok.Data;

import java.util.List;

/**
 * Yêu cầu mở/đóng xin phép theo khoảng ngày cho nhiều phòng ban.
 * Mỗi cờ: '1' = đóng, '0' = mở, null = giữ nguyên giá trị hiện có.
 */
@Data
public class ArDepartmentManageRangeDto {
    private String startDate; // yyyy-MM-dd
    private String endDate; // yyyy-MM-dd
    private List<String> deptNos;

    private String lockAttenAnnualFlag;
    private String lockAttenAnnualNightFlag;
    private String lockAttenFlag;
    private String lockAttenNightFlag;
    private String lockOtFlag;
    private String lockOtNightFlag;
    private String lockAttenExFlag;
    private String lockAttenExNightFlag;
}
