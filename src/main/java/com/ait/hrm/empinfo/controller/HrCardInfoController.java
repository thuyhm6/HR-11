package com.ait.hrm.empinfo.controller;

import com.ait.hrm.empinfo.dto.HrCardInfoDto;
import com.ait.hrm.empinfo.service.HrCardInfoService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.Map;

/**
 * API cho trang Thẻ nhân sự - bản gốc hrm/empinfo/viewHTSVCardInfoList (JSP, dự án HTSV), nay là Angular route
 * /hr-card-info (HrCardInfoComponent).
 */
@Controller
@RequestMapping("/hrm/empinfo/api/hrCardInfo")
public class HrCardInfoController {

    private static final Logger log = LoggerFactory.getLogger(HrCardInfoController.class);

    @Autowired
    private HrCardInfoService service;

    /** Danh sách nhân viên theo điều kiện tìm kiếm. */
    @PostMapping("/list")
    @ResponseBody
    public ResponseEntity<?> list(@RequestBody(required = false) HrCardInfoDto.SearchCriteria criteria) {
        try {
            return ResponseEntity.ok(service.searchEmployees(criteria));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(500).body(Map.of("error", e.getMessage()));
        }
    }

    /** Dữ liệu thẻ nhân sự của các nhân viên được chọn - body: ["personId1", "personId2", ...]. */
    @PostMapping("/cards")
    @ResponseBody
    public ResponseEntity<?> cards(@RequestBody(required = false) List<String> personIds) {
        try {
            return ResponseEntity.ok(service.getCards(personIds));
        } catch (IllegalArgumentException e) {
            log.warn("cards - {}", e.getMessage());
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(500).body(Map.of("error", e.getMessage()));
        }
    }
}
