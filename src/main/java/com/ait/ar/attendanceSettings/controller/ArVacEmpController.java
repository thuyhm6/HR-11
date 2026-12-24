package com.ait.ar.attendanceSettings.controller;

import com.ait.ar.attendanceSettings.dto.ArVacEmpDto;
import com.ait.ar.attendanceSettings.service.ArVacEmpService;
import com.ait.exception.BusinessException;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.Map;

/**
 * Quản lý sử dụng phép năm - API JSON cho trang Angular /view-vac-emp-list (thay JSP
 * /ar/attendanceSettings/viewVacEmpList + viewVacClearInfo của Hanwha_HTSV, xem MIGRATED_ROUTES).
 */
@Controller
@RequestMapping("/ar/attendanceSettings")
public class ArVacEmpController {

    private static final Logger log = LoggerFactory.getLogger(ArVacEmpController.class);

    @Autowired
    private ArVacEmpService arVacEmpService;

    /** Danh sách phép năm (viewVacEmpList bản gốc - tham số seach_*). */
    @GetMapping("/api/vacEmp/list")
    @ResponseBody
    public ResponseEntity<?> getVacEmpList(
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String year,
            @RequestParam(required = false) String deptNo,
            @RequestParam(required = false) String sonFlag,
            @RequestParam(required = false) String empOffice,
            @RequestParam(required = false) String postGradeNo) {
        try {
            ArVacEmpDto params = new ArVacEmpDto();
            params.setKeyword(keyword == null ? null : keyword.trim());
            params.setYear(year);
            params.setDeptNo(deptNo);
            params.setSonFlag(sonFlag);
            params.setEmpOffice(empOffice);
            params.setPostGradeNo(postGradeNo);
            return ResponseEntity.ok(arVacEmpService.getVacEmpList(params));
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách phép năm: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", I18nUtil.getMessage("common.loadFail")));
        }
    }

    /** Lưu phép đặc biệt + ghi chú các dòng đã sửa (saveEmpVacInfo bản gốc). */
    @PostMapping("/api/vacEmp/save")
    @ResponseBody
    public ResponseEntity<?> saveEmpVacInfo(@RequestBody List<ArVacEmpDto> rows) {
        try {
            if (rows == null || rows.isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(Map.of("error", I18nUtil.getMessage("ess.message.NO_NEED_TO_SAVE_DATA")));
            }
            arVacEmpService.saveEmpVacInfo(rows);
            return ResponseEntity.ok(Map.of("success", true, "message", I18nUtil.getMessage("alert.message.add_success")));
        } catch (Exception e) {
            log.error("Lỗi khi lưu thông tin phép năm: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError().body(Map.of("error", I18nUtil.getMessage("alert.message.add_fail")));
        }
    }

    /** Thanh toán phép năm còn lại năm ngoái (executeVacClear bản gốc). Body: payScheduleNo, clearYear. */
    @PostMapping("/api/vacEmp/clear")
    @ResponseBody
    public ResponseEntity<?> executeVacClear(@RequestBody ArVacEmpDto params) {
        try {
            arVacEmpService.executeVacClear(params);
            return ResponseEntity.ok(Map.of("success", true,
                    "message", I18nUtil.getMessage("pa.salary.canShu.caozuo_success")));
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi khi thanh toán phép năm: {}", e.getMessage(), e);
            return ResponseEntity.internalServerError()
                    .body(Map.of("error", I18nUtil.getMessage("pa.salary.canShu.caozuo_fail")));
        }
    }
}
