package com.ait.hrm.dashboard.service;

import com.ait.hrm.dashboard.dto.HrmDashboardSummaryDto;

public interface HrmDashboardService {

    /**
     * Tổng hợp toàn bộ số liệu cho Dashboard HR Management System.
     *
     * @param contractDays  số ngày tới cảnh báo hợp đồng sắp hết hạn
     * @param probationDays số ngày tới cảnh báo hết thử việc
     * @param trendDays     số ngày gần nhất cho biểu đồ xu hướng chấm công
     */
    HrmDashboardSummaryDto getSummary(int contractDays, int probationDays, int trendDays);
}
