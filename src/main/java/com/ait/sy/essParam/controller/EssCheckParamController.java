package com.ait.sy.essParam.controller;

import com.ait.cleverse.dto.CleverseSyncTraceResultDto;
import com.ait.cleverse.service.CleverseApprovalService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

/**
 * Kiểm tra / đồng bộ thủ công trạng thái phê duyệt Cleverse -> VHR theo MISDOCID
 * (menu /sys/essParam/viewEssCheckParamList -> route Angular /view-ess-check-param-list).
 * Nằm dưới "/sys/api/**" nên chỉ ADMIN/SYS gọi được (xem SecurityConfig).
 * Toàn bộ quy trình nằm ở CleverseApprovalService để dùng chung logic với scheduler đồng bộ.
 */
@Controller
@RequestMapping("/sys/api/essCheckParam")
public class EssCheckParamController {

    private static final Logger log = LoggerFactory.getLogger(EssCheckParamController.class);

    @Autowired
    private CleverseApprovalService cleverseApprovalService;

    /** Body: {"misDocId": "..."} - chạy đủ quy trình đồng bộ cho 1 văn bản, trả về nhật ký từng bước. */
    @PostMapping("/sync")
    @ResponseBody
    public ResponseEntity<?> sync(@RequestBody Map<String, String> body) {
        String misDocId = body == null ? null : body.get("misDocId");
        if (misDocId == null || misDocId.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Vui lòng nhập MISDOCID."));
        }
        try {
            CleverseSyncTraceResultDto result = cleverseApprovalService.traceSynchronizationByMisDocId(misDocId.trim());
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            log.error("[EssCheckParam] sync error, misDocId={}: {}", misDocId, e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", "Lỗi hệ thống khi đồng bộ MISDOCID " + misDocId + ": " + e.getMessage()));
        }
    }

    /**
     * Body: {"misDocId": "..."} - duyệt trên VHR tất cả các cấp còn chờ của đơn (khi kết quả trên Cleverse không đồng bộ
     * về được), không gọi Cleverse; trả về nhật ký từng bước.
     */
    @PostMapping("/forceApprove")
    @ResponseBody
    public ResponseEntity<?> forceApprove(@RequestBody Map<String, String> body) {
        String misDocId = body == null ? null : body.get("misDocId");
        if (misDocId == null || misDocId.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Vui lòng nhập MISDOCID."));
        }
        try {
            CleverseSyncTraceResultDto result = cleverseApprovalService.forceApproveRemainingByMisDocId(misDocId.trim());
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            log.error("[EssCheckParam] forceApprove error, misDocId={}: {}", misDocId, e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", "Lỗi hệ thống khi duyệt các cấp còn lại, MISDOCID " + misDocId + ": " + e.getMessage()));
        }
    }
}
