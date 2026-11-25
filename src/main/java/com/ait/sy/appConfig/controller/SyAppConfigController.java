package com.ait.sy.appConfig.controller;

import com.ait.exception.BusinessException;
import com.ait.sy.appConfig.dto.SyAppConfigDto;
import com.ait.sy.appConfig.service.SyAppConfigService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

/**
 * Cấu hình hệ thống lưu DB (route Angular /view-app-config - ViewAppConfigComponent).
 * Nằm dưới "/sys/api/**" nên chỉ ADMIN/SYS gọi được (xem SecurityConfig).
 */
@Controller
@RequestMapping("/sys/api/appConfig")
public class SyAppConfigController {

    private static final Logger log = LoggerFactory.getLogger(SyAppConfigController.class);

    @Autowired
    private SyAppConfigService appConfigService;

    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> list(@RequestParam(required = false) String keyword,
                                  @RequestParam(required = false) String configGroup) {
        try {
            return ResponseEntity.ok(appConfigService.getList(keyword, configGroup));
        } catch (Exception e) {
            log.error("[AppConfig] list error: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Không tải được danh sách cấu hình: " + e.getMessage()));
        }
    }

    @PostMapping("/save")
    @ResponseBody
    public ResponseEntity<?> save(@RequestBody SyAppConfigDto dto) {
        try {
            appConfigService.save(dto);
            return ResponseEntity.ok(Map.of("success", true, "message", "Lưu thành công!"));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("[AppConfig] save error, key={}: {}", dto.getConfigKey(), e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Lỗi hệ thống khi lưu cấu hình."));
        }
    }

    @PostMapping("/delete")
    @ResponseBody
    public ResponseEntity<?> delete(@RequestParam String configKey) {
        try {
            appConfigService.delete(configKey);
            return ResponseEntity.ok(Map.of("success", true, "message", "Xóa thành công!"));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("[AppConfig] delete error, key={}: {}", configKey, e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Lỗi hệ thống khi xóa cấu hình."));
        }
    }

    /** Đọc lại SY_APP_CONFIG vào runtime (khi sửa trực tiếp trong DB). */
    @PostMapping("/reload")
    @ResponseBody
    public ResponseEntity<?> reload() {
        try {
            int count = appConfigService.reload();
            return ResponseEntity.ok(Map.of("success", true, "count", count));
        } catch (Exception e) {
            log.error("[AppConfig] reload error: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", "Lỗi tải lại cấu hình: " + e.getMessage()));
        }
    }
}
