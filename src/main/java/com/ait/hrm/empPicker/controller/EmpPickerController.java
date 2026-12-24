package com.ait.hrm.empPicker.controller;

import com.ait.exception.BusinessException;
import com.ait.hrm.empPicker.dto.EmpPickerSearchDto;
import com.ait.hrm.empPicker.service.EmpPickerService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

/** API của popup tìm nhân viên dùng chung (frontend: shared/emp-keyword-input). */
@Controller
@RequestMapping("/hrm/empPicker")
public class EmpPickerController {

    @Autowired
    private EmpPickerService empPickerService;

    /** GET /hrm/empPicker/api/search?keyword=&deptNo=&empOffice=&includeAdmin= */
    @GetMapping("/api/search")
    @ResponseBody
    public ResponseEntity<?> search(@ModelAttribute EmpPickerSearchDto search) {
        try {
            return ResponseEntity.ok(empPickerService.searchEmployees(search));
        } catch (BusinessException e) {
            return ResponseEntity.internalServerError().body(Map.of("error", e.getUserMessage()));
        }
    }
}
