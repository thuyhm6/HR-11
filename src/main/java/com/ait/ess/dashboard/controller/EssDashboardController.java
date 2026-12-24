package com.ait.ess.dashboard.controller;

import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import com.ait.ess.dashboard.dto.EssDashboardHomeDto;
import com.ait.ess.dashboard.dto.EssDashboardParamDto;
import com.ait.ess.dashboard.service.EssDashboardService;

import jakarta.servlet.http.HttpSession;

/**
 * API trang chủ ESS (Angular route /dashboard) - thay cho LoginCtroller.home + main_partner.jsp
 * của dự án Hanwha_HTSV.
 */
@Controller
@RequestMapping("/ess/dashboard")
public class EssDashboardController {

    private static final Logger log = LoggerFactory.getLogger(EssDashboardController.class);

    @Autowired
    private EssDashboardService essDashboardService;

    /** Vai trò được xem (MyHome / Coordinator / Management) + công ty đăng nhập. */
    @GetMapping("/api/roles")
    @ResponseBody
    public ResponseEntity<?> getRoles(HttpSession session) {
        try {
            Object cpnyId = session.getAttribute("cpnyId");
            return ResponseEntity.ok(Map.of(
                    "roles", essDashboardService.getAvailableRoles(),
                    "cpnyId", cpnyId == null ? "" : cpnyId.toString()));
        } catch (Exception e) {
            log.error("Lỗi lấy vai trò trang chủ: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/api/home")
    @ResponseBody
    public ResponseEntity<?> getHome(@RequestParam(required = false) String role, HttpSession session) {
        try {
            EssDashboardHomeDto home = essDashboardService.getHome(role);
            Object cpnyId = session.getAttribute("cpnyId");
            home.setCpnyId(cpnyId == null ? "" : cpnyId.toString());
            return ResponseEntity.ok(home);
        } catch (Exception e) {
            log.error("Lỗi tải trang chủ: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }

    @GetMapping("/api/abnormalDetail")
    @ResponseBody
    public ResponseEntity<?> getAbnormalDetail(EssDashboardParamDto param) {
        try {
            List<?> rows = essDashboardService.getAbnormalDetail(param);
            return ResponseEntity.ok(rows);
        } catch (Exception e) {
            log.error("Lỗi tải chi tiết bất thường: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }
}
