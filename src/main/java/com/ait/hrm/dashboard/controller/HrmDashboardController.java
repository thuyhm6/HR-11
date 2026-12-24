package com.ait.hrm.dashboard.controller;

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

import com.ait.hrm.dashboard.service.HrmDashboardService;

/**
 * API Dashboard HR Management System (Angular route /hrm-dashboard): KPI nhân sự, cơ cấu lao động,
 * xu hướng chấm công và các danh sách cảnh báo cho người phụ trách HR.
 */
@Controller
@RequestMapping("/hrm/dashboard")
public class HrmDashboardController {

    private static final Logger log = LoggerFactory.getLogger(HrmDashboardController.class);

    @Autowired
    private HrmDashboardService hrmDashboardService;

    @GetMapping("/api/summary")
    @ResponseBody
    public ResponseEntity<?> getSummary(
            @RequestParam(defaultValue = "30") int contractDays,
            @RequestParam(defaultValue = "30") int probationDays,
            @RequestParam(defaultValue = "14") int trendDays) {
        try {
            return ResponseEntity.ok(hrmDashboardService.getSummary(
                    clamp(contractDays, 1, 180), clamp(probationDays, 1, 180), clamp(trendDays, 7, 60)));
        } catch (Exception e) {
            log.error("Lỗi tải dashboard HRM: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", e.getMessage()));
        }
    }

    private static int clamp(int value, int min, int max) {
        return Math.max(min, Math.min(max, value));
    }
}
