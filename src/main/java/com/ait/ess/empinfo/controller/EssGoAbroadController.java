package com.ait.ess.empinfo.controller;

import com.ait.ess.empinfo.dto.EssGoAbroadDto;
import com.ait.ess.empinfo.dto.EssGoAbroadRegisterDto;
import com.ait.ess.empinfo.service.EssGoAbroadService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Trang JSP ess/empinfo/essViewGoAbroad (Hanwha_HTSV - thực chất là "Thông báo tăng lương") được
 * chuyển sang Angular route /ess-view-go-abroad (xem frontend-ng/src/app/ess-view-go-abroad/ và
 * MIGRATED_ROUTES trong app-shell.component.ts). Controller này chỉ cung cấp API JSON.
 */
@Controller
@RequestMapping("/ess/empinfo/api/goAbroad")
public class EssGoAbroadController {

    private static final Logger log = LoggerFactory.getLogger(EssGoAbroadController.class);

    @Autowired
    private EssGoAbroadService essGoAbroadService;

    /** Danh sách đợt quyết định (dropdown "Quyết định"). */
    @GetMapping("/registerList")
    @ResponseBody
    public ResponseEntity<?> getRegisterList() {
        try {
            List<EssGoAbroadRegisterDto> list = essGoAbroadService.getRegisterList();
            return ResponseEntity.ok(list);
        } catch (Exception e) {
            log.error("Lỗi API registerList thông báo tăng lương: {}", e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", "Lỗi hệ thống"));
        }
    }

    /** Thông báo tăng lương theo đợt quyết định; seq rỗng → đợt mới nhất. Trả {data: null} nếu không có. */
    @GetMapping("/detail")
    @ResponseBody
    public ResponseEntity<?> getDetail(@RequestParam(required = false) String seq) {
        try {
            EssGoAbroadDto dto = essGoAbroadService.getGoAbroadDetail(seq);
            Map<String, Object> result = new HashMap<>();
            result.put("data", dto);
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            log.error("Lỗi API detail thông báo tăng lương seq={}: {}", seq, e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", "Lỗi hệ thống"));
        }
    }
}
