package com.ait.ess.empinfo.controller;

import com.ait.ess.empinfo.service.EssEmpEduService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.Map;

/**
 * Thông tin đào tạo cá nhân (ESS) - menu /ess/empinfo/essViewEmpEdu được chuyển sang Angular route
 * /ess-view-emp-edu (frontend-ng/src/app/ess-view-emp-edu/, MIGRATED_ROUTES trong app-shell.component.ts).
 * Chỉ trả dữ liệu của chính nhân viên đang đăng nhập (PERSON_ID lấy từ session qua #{adminID}).
 */
@Controller
@RequestMapping("/ess/empinfo/api/empEdu")
public class EssEmpEduController {

    private static final Logger log = LoggerFactory.getLogger(EssEmpEduController.class);

    @Autowired
    private EssEmpEduService essEmpEduService;

    /** {employee: {...}, data: [...]} */
    @GetMapping("/list")
    @ResponseBody
    public ResponseEntity<?> getList() {
        try {
            Map<String, Object> result = new HashMap<>();
            result.put("employee", essEmpEduService.getEmployee());
            result.put("data", essEmpEduService.getTrainingList());
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            log.error("Lỗi API danh sách đào tạo cá nhân: {}", e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", "Lỗi hệ thống"));
        }
    }
}
