package com.ait.hrm.empinfo.controller;

import com.ait.ess.viewDept.dto.ManageCountInfoEmpDto;
import com.ait.ess.viewDept.dto.ManageCountInfoSummaryDto;
import com.ait.ess.viewDept.service.ManageCountInfoService;
import com.ait.ess.viewDept.service.WeeklyHrReportService;
import com.ait.util.I18nUtil;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.io.IOException;
import java.util.Map;

/**
 * Trang HR "Tra cứu nhân viên" (/hrm/empinfo/employeeSearch → Angular route /employee-search).
 * Giao diện/chức năng giống /ess/viewDept/ManageCountInfoList nhưng phạm vi là TOÀN CÔNG TY (cho người
 * phụ trách HR) thay vì chỉ cây phòng ban mà người dùng quản lý.
 *
 * Tái dùng nguyên ManageCountInfoService / WeeklyHrReportService (+ mapper XML) - chỉ bật cờ
 * allCompany = true để mapper bỏ điều kiện EXISTS theo MANAGER_EMP_ID / AR_SUPERVISOR_INFO, tránh nhân
 * bản ~200 dòng SQL thống kê. Cờ này luôn được set ở server, không nhận từ request.
 *
 * Chỉ user thuộc role group có SYS_TYPE = 0 (HR Management System, session "hasSysTypeZeroMenus" - xem
 * AuthController) mới được gọi; phía Angular route cũng chặn bằng hrmAccessGuard.
 */
@Controller
@RequestMapping("/hrm/empinfo/api/employeeSearch")
public class HrEmployeeSearchController {

    private static final Logger log = LoggerFactory.getLogger(HrEmployeeSearchController.class);

    @Autowired
    private ManageCountInfoService manageCountInfoService;

    @Autowired
    private WeeklyHrReportService weeklyHrReportService;

    @GetMapping("/summary")
    @ResponseBody
    public ResponseEntity<?> getSummary(ManageCountInfoEmpDto params, HttpSession session) {
        if (!hasHrAccess(session)) {
            return forbidden();
        }
        try {
            params.setAllCompany(true);
            ManageCountInfoSummaryDto summary = manageCountInfoService.getSummary(params);
            return ResponseEntity.ok(summary);
        } catch (Exception e) {
            log.error("Lỗi lấy thống kê nhân sự toàn công ty: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("mci.msg.loadFailed")));
        }
    }

    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> getList(ManageCountInfoEmpDto params, HttpSession session) {
        if (!hasHrAccess(session)) {
            return forbidden();
        }
        try {
            params.setAllCompany(true);
            return ResponseEntity.ok(manageCountInfoService.getList(params));
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách nhân viên toàn công ty: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("mci.msg.loadFailed")));
        }
    }

    /** Báo cáo nhân sự theo tuần toàn công ty - ghi file .xlsx trực tiếp vào response. */
    @GetMapping("/weeklyReport")
    public void exportWeeklyReport(@RequestParam(required = false) String asOfDate,
                                   HttpSession session,
                                   HttpServletResponse response) throws IOException {
        if (!hasHrAccess(session)) {
            response.sendError(HttpStatus.FORBIDDEN.value());
            return;
        }
        weeklyHrReportService.exportWeeklyReport(asOfDate, true, response);
    }

    private boolean hasHrAccess(HttpSession session) {
        return session != null && Boolean.TRUE.equals(session.getAttribute("hasSysTypeZeroMenus"));
    }

    private ResponseEntity<Map<String, String>> forbidden() {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(Map.of("error", I18nUtil.getMessage("topbar.hrmAccessDenied")));
    }
}
