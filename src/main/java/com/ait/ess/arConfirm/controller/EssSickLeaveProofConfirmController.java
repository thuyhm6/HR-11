package com.ait.ess.arConfirm.controller;

import com.ait.ess.arConfirm.dto.EssSickLeaveProofConfirmDto;
import com.ait.ess.arConfirm.service.EssSickLeaveProofConfirmService;
import com.ait.sy.sys.dto.DataTablesResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Xác nhận nộp giấy khám bệnh (nghỉ ốm) - bản migrate của Hanwha_HTSV
 * ArConfirmCtroller.viewSickLeaveProofConfirmList / sickLeaveProofConfirm.
 * Giao diện: Angular route /sick-leave-proof-confirm.
 */
@Controller
@RequestMapping("/ess/arConfirm/api/sickLeaveProofConfirm")
public class EssSickLeaveProofConfirmController {

    private static final Logger log = LoggerFactory.getLogger(EssSickLeaveProofConfirmController.class);

    /** Bản gốc chỉ có thao tác "Xác nhận nộp" (FLAG = 1). */
    private static final String FLAG_SUBMITTED = "1";

    @Autowired
    private EssSickLeaveProofConfirmService service;

    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<DataTablesResponse<EssSickLeaveProofConfirmDto>> getList(
            @RequestParam(required = false) String deptNo,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            @RequestParam(required = false) String empTypeCode,
            @RequestParam(required = false) String proofYn,
            @RequestParam(defaultValue = "1") int draw,
            @RequestParam(defaultValue = "0") int start,
            @RequestParam(defaultValue = "50") int length) {

        EssSickLeaveProofConfirmDto dto = new EssSickLeaveProofConfirmDto();
        dto.setSearchDeptNo(deptNo);
        dto.setSearchKey(keyword != null ? keyword.trim() : null);
        dto.setStartDate(startDate);
        dto.setEndDate(endDate);
        dto.setSearchEmpTypeCode(empTypeCode);
        dto.setSearchProofYn(proofYn);
        dto.setDraw(draw);
        dto.setStart(start);
        dto.setLength(length);
        return ResponseEntity.ok(service.getPageList(dto));
    }

    @PostMapping("/confirm")
    @ResponseBody
    public ResponseEntity<?> confirm(@RequestBody Map<String, Object> body) {
        Object raw = body.get("applyNos");
        List<String> applyNos = raw instanceof List<?> list
                ? list.stream().filter(o -> o != null).map(String::valueOf).collect(Collectors.toList())
                : List.of();
        if (applyNos.isEmpty()) {
            return ResponseEntity.ok(Map.of("success", false, "error", "Không có đơn nào được chọn."));
        }
        try {
            int count = service.confirmProof(applyNos, FLAG_SUBMITTED);
            return ResponseEntity.ok(Map.of("success", true, "count", count));
        } catch (Exception e) {
            log.error("[EssSickLeaveProofConfirmController] confirm error, applyNos={}: {}", applyNos, e.getMessage(), e);
            return ResponseEntity.ok(Map.of("success", false, "error", "Lỗi hệ thống khi xác nhận nộp giấy khám bệnh."));
        }
    }
}
