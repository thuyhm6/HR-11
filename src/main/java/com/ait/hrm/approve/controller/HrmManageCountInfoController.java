package com.ait.hrm.approve.controller;

import com.ait.hrm.approve.dto.HrmManageCountInfoDto;
import com.ait.hrm.approve.dto.HrmManageCountInfoSearchDto;
import com.ait.hrm.approve.service.HrmManageCountInfoService;
import com.ait.sy.sys.dto.DataTablesResponse;
import com.ait.util.I18nUtil;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.Map;

/**
 * Trang HR "Quản lý thống kê nhân sự" (menu /hrm/approve/ManageCountInfoList → Angular /hrm-manage-count-info-list).
 * Danh sách nhân viên toàn công ty + cột chọn thêm + xuất Excel (client dựng file .xlsx từ /api/exportList).
 * Chỉ user có quyền HR Management System (session "hasSysTypeZeroMenus") mới được gọi - giống HrEmployeeSearchController.
 */
@Controller
@RequestMapping("/hrm/approve/api/manageCountInfo")
public class HrmManageCountInfoController {

    private static final Logger log = LoggerFactory.getLogger(HrmManageCountInfoController.class);

    @Autowired
    private HrmManageCountInfoService hrmManageCountInfoService;

    /** Danh sách phân trang server-side (draw/start/length). Tham số extraColumns=a,b,c. */
    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> getList(HrmManageCountInfoSearchDto params, HttpSession session) {
        if (!hasHrAccess(session)) {
            return forbidden();
        }
        try {
            int total = hrmManageCountInfoService.countEmployee(params);
            List<HrmManageCountInfoDto> data = hrmManageCountInfoService.getEmployeePage(params);
            return ResponseEntity.ok(new DataTablesResponse<>(params.getDraw(), total, total, data));
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách thống kê nhân sự: {}", e.getMessage(), e);
            return ResponseEntity.ok(new DataTablesResponse<>(params.getDraw(), I18nUtil.getMessage("common.loadFail")));
        }
    }

    /** Toàn bộ dữ liệu theo điều kiện lọc + cột đang chọn - để client xuất Excel. */
    @GetMapping("/exportList")
    @ResponseBody
    public ResponseEntity<?> exportList(HrmManageCountInfoSearchDto params, HttpSession session) {
        if (!hasHrAccess(session)) {
            return forbidden();
        }
        try {
            return ResponseEntity.ok(hrmManageCountInfoService.getEmployeeAll(params));
        } catch (Exception e) {
            log.error("Lỗi lấy dữ liệu xuất Excel thống kê nhân sự: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", I18nUtil.getMessage("common.loadFail")));
        }
    }

    private boolean hasHrAccess(HttpSession session) {
        return session != null && Boolean.TRUE.equals(session.getAttribute("hasSysTypeZeroMenus"));
    }

    private ResponseEntity<Map<String, String>> forbidden() {
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(Map.of("error", I18nUtil.getMessage("topbar.hrmAccessDenied")));
    }
}
