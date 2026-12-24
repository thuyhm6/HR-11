package com.ait.hrm.empinfo.controller;

import com.ait.hrm.empinfo.dto.HrSpecialMatterSearch;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.hrm.empinfo.service.HrSpecialMatterService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.List;
import java.util.Map;

/**
 * API trang hrm/empinfo/viewTempEmpInfoList (Angular /view-temp-emp-info-list) - danh sách hạng mục đặc biệt của
 * nhân viên (mang thai, thai sản, nuôi con nhỏ...).
 */
@Controller
@RequestMapping("/hrm/empinfo/api/tempEmpInfo")
public class HrTempEmpInfoController {

    private static final Logger log = LoggerFactory.getLogger(HrTempEmpInfoController.class);

    @Autowired
    private HrSpecialMatterService service;

    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> getList(@ModelAttribute HrSpecialMatterSearch search) {
        try {
            return ResponseEntity.ok(service.getPage(search));
        } catch (Exception e) {
            return serverError("getList", e);
        }
    }

    @PostMapping("/insert")
    @ResponseBody
    public ResponseEntity<?> insert(@RequestBody HrSpecialMatter matter) {
        if (!StringUtils.hasText(matter.getPersonId())) {
            return ResponseEntity.badRequest().body(Map.of("error", "Thiếu personId"));
        }
        try {
            String specialNo = service.insertSpecialMatter(matter);
            return specialNo != null
                    ? ResponseEntity.ok(Map.of("success", true, "specialNo", specialNo))
                    : ResponseEntity.status(404).body(Map.of("error", "Không tìm thấy nhân viên"));
        } catch (Exception e) {
            return serverError("insert", e);
        }
    }

    @PutMapping("/update")
    @ResponseBody
    public ResponseEntity<?> update(@RequestBody HrSpecialMatter matter) {
        if (!StringUtils.hasText(matter.getPersonId()) || !StringUtils.hasText(matter.getSpecialNo())) {
            return ResponseEntity.badRequest().body(Map.of("error", "Thiếu personId / specialNo"));
        }
        try {
            return service.updateSpecialMatter(matter)
                    ? ResponseEntity.ok(Map.of("success", true))
                    : ResponseEntity.status(404).body(Map.of("error", "Không tìm thấy dữ liệu"));
        } catch (Exception e) {
            return serverError("update", e);
        }
    }

    /** Xóa nhiều dòng đã chọn - body: danh sách SPECIAL_NO. */
    @PostMapping("/delete")
    @ResponseBody
    public ResponseEntity<?> delete(@RequestBody List<String> specialNos) {
        if (specialNos == null || specialNos.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("error", "Chưa chọn dữ liệu cần xóa"));
        }
        try {
            return ResponseEntity.ok(Map.of("success", true, "count", service.deleteSpecialMatters(null, specialNos)));
        } catch (Exception e) {
            return serverError("delete", e);
        }
    }

    private ResponseEntity<?> serverError(String action, Exception e) {
        log.error("tempEmpInfo.{} lỗi: {}", action, e.getMessage());
        return ResponseEntity.status(500).body(Map.of("error", "Lỗi hệ thống. Vui lòng thử lại."));
    }
}
