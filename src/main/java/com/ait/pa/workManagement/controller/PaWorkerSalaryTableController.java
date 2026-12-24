package com.ait.pa.workManagement.controller;

import com.ait.exception.BusinessException;
import com.ait.pa.workManagement.dto.PaWorkerSalaryTableDto;
import com.ait.pa.workManagement.service.PaWorkerSalaryTableService;
import com.ait.util.I18nUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * API Bảng lương công nhân (Worker Salary Table) - migrate từ Hanwha_HTSV PaWorkerSalaryTableCtroller.
 * Trang JSP viewPaWorkerSalaryTable.jsp đã được thay bằng Angular route /view-pa-worker-salary-table.
 */
@Controller
@RequestMapping("/pa/workManagement/api/workerSalaryTable")
public class PaWorkerSalaryTableController {

    private static final Logger log = LoggerFactory.getLogger(PaWorkerSalaryTableController.class);

    @Autowired
    private PaWorkerSalaryTableService paWorkerSalaryTableService;

    /** paMonth: 'YYYYMM'; activity: 1 (đang tiến hành) / 0 (đã hủy). */
    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> getList(@RequestParam(required = false) String paMonth,
                                     @RequestParam(required = false, defaultValue = "1") Integer activity) {
        try {
            return ResponseEntity.ok(paWorkerSalaryTableService.getList(paMonth, activity));
        } catch (Exception e) {
            log.error("Lỗi khi lấy bảng lương công nhân: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", I18nUtil.getMessage("common.loadFail")));
        }
    }

    /** Update And Save */
    @PostMapping("/update")
    @ResponseBody
    public ResponseEntity<?> update(@RequestBody List<PaWorkerSalaryTableDto> rows) {
        try {
            int count = paWorkerSalaryTableService.updateList(rows);
            return ResponseEntity.ok(Map.of("success", true, "message", I18nUtil.getMessage("common.saveSuccess"), "count", count));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi khi cập nhật bảng lương công nhân: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", I18nUtil.getMessage("alert.message.add_fail")));
        }
    }

    /** Add And Save */
    @PostMapping("/add")
    @ResponseBody
    public ResponseEntity<?> add(@RequestBody List<PaWorkerSalaryTableDto> rows) {
        try {
            int count = paWorkerSalaryTableService.addList(rows);
            return ResponseEntity.ok(Map.of("success", true, "message", I18nUtil.getMessage("common.saveSuccess"), "count", count));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi khi thêm mới bảng lương công nhân: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", I18nUtil.getMessage("alert.message.add_fail")));
        }
    }
}
