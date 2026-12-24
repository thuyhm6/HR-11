package com.ait.hrm.dashboard.dto;

import java.util.ArrayList;
import java.util.List;

import lombok.Data;

/** Toàn bộ dữ liệu Dashboard HR Management System - trả về trong 1 lần gọi API. */
@Data
public class HrmDashboardSummaryDto {
    private Integer contractDays;
    private Integer probationDays;
    private Integer trendDays;

    private HrmDashboardKpiDto kpi = new HrmDashboardKpiDto();

    private List<HrmDashboardStatDto> byDept = new ArrayList<>();
    private List<HrmDashboardStatDto> byGender = new ArrayList<>();
    private List<HrmDashboardStatDto> byAge = new ArrayList<>();
    private List<HrmDashboardStatDto> byTenure = new ArrayList<>();
    private List<HrmDashboardStatDto> byEmpType = new ArrayList<>();
    private List<HrmDashboardStatDto> byDegree = new ArrayList<>();

    private List<HrmDashboardTrendDto> attendanceTrend = new ArrayList<>();

    private List<HrmDashboardEmpDto> expiringContracts = new ArrayList<>();
    private List<HrmDashboardEmpDto> probationEnding = new ArrayList<>();
    private List<HrmDashboardEmpDto> birthdays = new ArrayList<>();
}
