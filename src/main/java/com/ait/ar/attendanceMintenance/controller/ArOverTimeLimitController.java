package com.ait.ar.attendanceMintenance.controller;

import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSaveDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSearchDto;
import com.ait.ar.attendanceMintenance.service.ArOverTimeLimitService;
import com.ait.util.I18nUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.Map;

/**
 * Giới hạn tăng ca - bản Angular route /over-time-limit (menu cũ /ar/attendanceMintenance/viewOverTimeLimit).
 * Bản gốc: ArDetailCtroller.viewOverTimeLimit / updateOverTimeLimit + ExcelImportCtroller.importOTLimitExcel.
 * File mẫu import và xuất Excel tạo ở client bằng SheetJS.
 */
@Controller
@RequestMapping("/ar/attendanceMintenance")
public class ArOverTimeLimitController {

    private static final Logger log = LoggerFactory.getLogger(ArOverTimeLimitController.class);

    @Autowired
    private ArOverTimeLimitService service;

    @GetMapping("/api/overTimeLimit/list")
    @ResponseBody
    public ResponseEntity<?> getList(ArOverTimeLimitSearchDto params) {
        try {
            List<ArOverTimeLimitDto> list = service.getList(params);
            return ResponseEntity.ok(list);
        } catch (Exception e) {
            log.error("API /api/overTimeLimit/list lỗi: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("common.loadFail")));
        }
    }

    @PostMapping("/api/overTimeLimit/update")
    @ResponseBody
    public ResponseEntity<?> update(@RequestBody List<ArOverTimeLimitSaveDto> items) {
        if (items == null || items.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", I18nUtil.getMessage("ar.overTimeLimit.msg.selectRow")));
        }
        try {
            int count = service.updateList(items);
            return ResponseEntity.ok(Map.of("success", true, "count", count,
                    "message", I18nUtil.getMessage("common.saveSuccess")));
        } catch (Exception e) {
            log.error("API /api/overTimeLimit/update lỗi: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("common.saveFail")));
        }
    }

    @PostMapping("/api/overTimeLimit/import")
    @ResponseBody
    public ResponseEntity<?> importExcel(@RequestBody List<ArOverTimeLimitSaveDto> items) {
        if (items == null || items.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(Map.of("error", I18nUtil.getMessage("ar.overTimeLimit.msg.importEmpty")));
        }
        try {
            Map<String, Object> result = service.importList(items);
            List<?> errors = (List<?>) result.get("errors");
            return ResponseEntity.ok(Map.of("success", errors.isEmpty(),
                    "updated", result.get("updated"), "errors", errors));
        } catch (Exception e) {
            log.error("API /api/overTimeLimit/import lỗi: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("common.saveFail")));
        }
    }
}
