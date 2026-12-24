package com.ait.hrm.empinfo.controller;

import com.ait.hrm.empinfo.dto.PersonalInfoViewDto;
import com.ait.hrm.empinfo.service.HrPersonalInfoViewService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

/**
 * API cho trang Tổng hợp thông tin nhân viên - bản gốc hrm/empinfo/viewPersonalInfo (JSP, dự án HTSV), nay là
 * Angular route /view-personal-info (ViewPersonalInfoComponent). Chọn nhân viên dùng lại API
 * GET /hrm/empinfo/api/startpoint/employee/search (HrEmpinfoController).
 */
@Controller
@RequestMapping("/hrm/empinfo/api/personalInfoView")
public class HrPersonalInfoViewController {

    private static final Logger log = LoggerFactory.getLogger(HrPersonalInfoViewController.class);

    @Autowired
    private HrPersonalInfoViewService service;

    /** Thông tin đầu trang (Thông tin cơ bản) + Thông tin cá nhân. */
    @GetMapping("/info")
    @ResponseBody
    public ResponseEntity<?> getInfo(@RequestParam("personId") String personId) {
        if (personId == null || personId.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Thiếu personId"));
        }
        try {
            PersonalInfoViewDto.Info info = service.getInfo(personId.trim());
            if (info == null) {
                return ResponseEntity.status(404).body(Map.of("error", "Không tìm thấy nhân viên"));
            }
            return ResponseEntity.ok(info);
        } catch (IllegalStateException e) {
            return ResponseEntity.status(500).body(Map.of("error", e.getMessage()));
        }
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, Object>> handleDenied(AccessDeniedException e) {
        log.warn("{}", e.getMessage());
        return ResponseEntity.status(403).body(Map.of("error", "Không có quyền xem nhân viên này"));
    }

    /** Dữ liệu các bảng con của 1 tab: basic | work | ability | reward | special | document. */
    @GetMapping("/tab/{tab}")
    @ResponseBody
    public ResponseEntity<?> getTabData(@PathVariable("tab") String tab, @RequestParam("personId") String personId) {
        if (personId == null || personId.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Thiếu personId"));
        }
        try {
            return ResponseEntity.ok(service.getTabData(personId.trim(), tab));
        } catch (IllegalArgumentException e) {
            log.warn("Tab không hợp lệ: {}", tab);
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(500).body(Map.of("error", e.getMessage()));
        }
    }
}
