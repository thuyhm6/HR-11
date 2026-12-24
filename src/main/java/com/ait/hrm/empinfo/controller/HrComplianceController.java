package com.ait.hrm.empinfo.controller;

import com.ait.hrm.empinfo.model.HrCompliance;
import com.ait.hrm.empinfo.service.HrComplianceService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

/**
 * API trang Cam kết tuân thủ: menu /hrm/empinfo/ComplianceSearch → Angular route /compliance-info.
 * Lỗi hệ thống do GlobalApiExceptionHandler trả về dạng {error}.
 */
@Controller
@RequestMapping("/hrm/empinfo/api/compliance")
public class HrComplianceController {

    @Autowired
    private HrComplianceService service;

    @GetMapping
    @ResponseBody
    public ResponseEntity<?> search(@RequestParam(required = false) String keyword,
            @RequestParam(required = false) String complianceContent,
            @RequestParam(required = false) String year) {
        return ResponseEntity.ok(service.searchCompliance(keyword, complianceContent, year));
    }

    @PostMapping("/save")
    @ResponseBody
    public ResponseEntity<?> save(@RequestBody HrCompliance info) {
        if (isBlank(info.getPersonId()) || isBlank(info.getComplianceContent()) || info.getSignedDate() == null) {
            return ResponseEntity.badRequest().body(Map.of("error", "Thiếu thông tin bắt buộc"));
        }
        service.saveCompliance(info);
        return ResponseEntity.ok(Map.of("success", true));
    }

    @DeleteMapping("/delete/{complianceNo}")
    @ResponseBody
    public ResponseEntity<?> delete(@PathVariable Long complianceNo) {
        service.deleteCompliance(complianceNo);
        return ResponseEntity.ok(Map.of("success", true));
    }

    private static boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
