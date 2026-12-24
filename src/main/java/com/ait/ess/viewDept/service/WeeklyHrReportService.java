package com.ait.ess.viewDept.service;

import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

public interface WeeklyHrReportService {

    /** Báo cáo theo phạm vi phòng ban người dùng quản lý (ESS - /ess/viewDept/ManageCountInfoList). */
    void exportWeeklyReport(String asOfDate, HttpServletResponse response) throws IOException;

    /** allCompany = true: báo cáo toàn công ty (HR - /hrm/empinfo/employeeSearch). */
    void exportWeeklyReport(String asOfDate, boolean allCompany, HttpServletResponse response) throws IOException;
}
