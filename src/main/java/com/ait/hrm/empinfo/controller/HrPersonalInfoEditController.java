package com.ait.hrm.empinfo.controller;

import com.ait.hrm.empinfo.dto.PersonalInfoEditDto;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.hrm.empinfo.service.HrPersonalInfoEditService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

/**
 * API các popup "Cập nhật" của trang Tổng hợp thông tin nhân viên (Angular /view-personal-info). type trong URL:
 * language | special | document. Quyền sửa được kiểm tra ở HrPersonalInfoEditService.
 */
@Controller
@RequestMapping("/hrm/empinfo/api/personalInfoEdit")
public class HrPersonalInfoEditController {

    private static final Logger log = LoggerFactory.getLogger(HrPersonalInfoEditController.class);

    @Autowired
    private HrPersonalInfoEditService service;

    /** Body xóa bản ghi. */
    public record DeleteRecordsRequest(String personId, List<String> recordNos) {
    }

    /** Body xóa file đính kèm. */
    public record DeleteFilesRequest(String personId, String recordNo, List<String> fileNos) {
    }

    @GetMapping("/basic")
    @ResponseBody
    public ResponseEntity<?> getBasic(@RequestParam("personId") String personId) {
        return ResponseEntity.ok(service.getBasic(personId));
    }

    @PutMapping("/basic")
    @ResponseBody
    public ResponseEntity<?> saveBasic(@RequestBody PersonalInfoEditDto.Basic basic) {
        service.saveBasic(basic);
        return ResponseEntity.ok(Map.of("success", true));
    }

    @GetMapping("/profile")
    @ResponseBody
    public ResponseEntity<?> getProfile(@RequestParam("personId") String personId) {
        return ResponseEntity.ok(service.getProfile(personId));
    }

    @PutMapping("/profile")
    @ResponseBody
    public ResponseEntity<?> saveProfile(@RequestBody PersonalInfoEditDto.Profile profile) {
        service.saveProfile(profile);
        return ResponseEntity.ok(Map.of("success", true));
    }

    @GetMapping("/{type}/list")
    @ResponseBody
    public ResponseEntity<?> getRecords(@PathVariable("type") String type, @RequestParam("personId") String personId) {
        return ResponseEntity.ok(service.getRecords(type, personId));
    }

    @PostMapping("/language/save")
    @ResponseBody
    public ResponseEntity<?> saveLanguage(@RequestBody PersonalInfoEditDto.Language language) {
        return saved(service.saveLanguage(language));
    }

    @PostMapping("/special/save")
    @ResponseBody
    public ResponseEntity<?> saveSpecial(@RequestBody HrSpecialMatter matter) {
        return saved(service.saveSpecial(matter));
    }

    @PostMapping("/document/save")
    @ResponseBody
    public ResponseEntity<?> saveDocument(@RequestBody PersonalInfoEditDto.Document document) {
        return saved(service.saveDocument(document));
    }

    @PostMapping("/{type}/delete")
    @ResponseBody
    public ResponseEntity<?> deleteRecords(@PathVariable("type") String type, @RequestBody DeleteRecordsRequest body) {
        return ResponseEntity.ok(Map.of("success", true, "count",
                service.deleteRecords(type, body.personId(), body.recordNos())));
    }

    @GetMapping("/{type}/files")
    @ResponseBody
    public ResponseEntity<?> getFiles(@PathVariable("type") String type, @RequestParam("personId") String personId,
                                      @RequestParam("recordNo") String recordNo) {
        return ResponseEntity.ok(service.getFiles(type, personId, recordNo));
    }

    @PostMapping("/{type}/files/upload")
    @ResponseBody
    public ResponseEntity<?> uploadFiles(@PathVariable("type") String type, @RequestParam("personId") String personId,
                                         @RequestParam("recordNo") String recordNo,
                                         @RequestParam("files") List<MultipartFile> files) {
        return ResponseEntity.ok(Map.of("success", true, "count",
                service.uploadFiles(type, personId, recordNo, files)));
    }

    @PostMapping("/{type}/files/delete")
    @ResponseBody
    public ResponseEntity<?> deleteFiles(@PathVariable("type") String type, @RequestBody DeleteFilesRequest body) {
        return ResponseEntity.ok(Map.of("success", true, "count",
                service.deleteFiles(type, body.personId(), body.recordNo(), body.fileNos())));
    }

    private ResponseEntity<?> saved(String recordNo) {
        return ResponseEntity.ok(Map.of("success", true, "recordNo", recordNo));
    }

    // ==================== Lỗi ====================

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, Object>> handleDenied(AccessDeniedException e) {
        log.warn("{}", e.getMessage());
        return ResponseEntity.status(403).body(Map.of("error", "Không có quyền thực hiện"));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> handleInvalid(IllegalArgumentException e) {
        return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
    }

    @ExceptionHandler(NoSuchElementException.class)
    public ResponseEntity<Map<String, Object>> handleNotFound(NoSuchElementException e) {
        return ResponseEntity.status(404).body(Map.of("error", e.getMessage()));
    }
}
