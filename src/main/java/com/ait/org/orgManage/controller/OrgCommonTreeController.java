package com.ait.org.orgManage.controller;

import java.util.Map;
import java.util.concurrent.Callable;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import com.ait.exception.BusinessException;
import com.ait.org.orgManage.dto.OrgDeptBusinessSaveRequest;
import com.ait.org.orgManage.service.OrgCommonTreeService;
import com.ait.util.I18nUtil;

/** API của trang viewCommonOrgTreeInfo (cây tổ chức + Kiểm tra thay đổi / Lý lịch tổ chức / Quản lý nghiệp vụ). */
@Controller
@RequestMapping("/org/api/commonTree")
public class OrgCommonTreeController {
    private static final Logger log = LoggerFactory.getLogger(OrgCommonTreeController.class);

    @Autowired
    private OrgCommonTreeService service;

    @GetMapping("/resumes")
    @ResponseBody
    public ResponseEntity<?> getResumeList() {
        return execute("common.loadFail", () -> service.getResumeList());
    }

    @GetMapping("/tree")
    @ResponseBody
    public ResponseEntity<?> getDeptTree(@RequestParam String resumeNo) {
        return execute("common.loadFail", () -> service.getDeptTree(resumeNo));
    }

    @GetMapping("/change/depts")
    @ResponseBody
    public ResponseEntity<?> getChangeDeptList(@RequestParam String resumeNo,
            @RequestParam(required = false) String deptNo) {
        return execute("common.loadFail", () -> service.getChangeDeptList(resumeNo, deptNo));
    }

    @GetMapping("/change/emps")
    @ResponseBody
    public ResponseEntity<?> getChangeEmpList(@RequestParam String resumeNo,
            @RequestParam(required = false) String deptNo) {
        return execute("common.loadFail", () -> service.getChangeEmpList(resumeNo, deptNo));
    }

    @GetMapping("/history/depts")
    @ResponseBody
    public ResponseEntity<?> getDeptHistoryList(@RequestParam String resumeNo,
            @RequestParam(required = false) String deptNo) {
        return execute("common.loadFail", () -> service.getDeptHistoryList(resumeNo, deptNo));
    }

    @GetMapping("/history/managers")
    @ResponseBody
    public ResponseEntity<?> getManagerHistoryList(@RequestParam String resumeNo,
            @RequestParam(required = false) String deptNo) {
        return execute("common.loadFail", () -> service.getManagerHistoryList(resumeNo, deptNo));
    }

    @GetMapping("/business/list")
    @ResponseBody
    public ResponseEntity<?> getBusinessList(@RequestParam String resumeNo,
            @RequestParam(required = false) String deptNo) {
        return execute("common.loadFail", () -> service.getBusinessList(resumeNo, deptNo));
    }

    @PostMapping("/business/save")
    @ResponseBody
    public ResponseEntity<?> saveBusiness(@RequestBody OrgDeptBusinessSaveRequest request) {
        return execute("common.saveFail", () -> {
            service.saveBusiness(request);
            return Map.of("success", true, "message", I18nUtil.getMessage("common.saveSuccess"));
        });
    }

    @DeleteMapping("/business/delete")
    @ResponseBody
    public ResponseEntity<?> deleteBusiness(@RequestParam String seq) {
        return execute("common.deleteFail", () -> {
            service.deleteBusiness(seq);
            return Map.of("success", true, "message", I18nUtil.getMessage("common.deleteSuccess"));
        });
    }

    private ResponseEntity<?> execute(String failKey, Callable<Object> action) {
        try {
            return ResponseEntity.ok(action.call());
        } catch (BusinessException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getUserMessage()));
        } catch (Exception e) {
            log.error("Lỗi API commonTree: {}", e.getMessage(), e);
            return ResponseEntity.status(500).body(Map.of("error", I18nUtil.getMessage(failKey)));
        }
    }
}
