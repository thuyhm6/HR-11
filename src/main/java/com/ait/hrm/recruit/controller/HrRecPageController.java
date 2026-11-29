package com.ait.hrm.recruit.controller;

import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import com.ait.hrm.recruit.dto.HrRecTypeUpdateDto;
import com.ait.hrm.recruit.service.HrRecPageService;
import com.ait.sy.sys.dto.ApiResponse;
import jakarta.servlet.http.HttpSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * API JSON cho các trang Angular tuyển dụng (hồ sơ ứng viên):
 *  - /hrm/recruit/addRecPageHub    → route Angular /rec-page-hub
 *  - /hrm/recruit/resumeSelection  → route Angular /resume-selection
 *  - /hrm/recruit/resumeSearch     → route Angular /resume-search
 */
@RestController
@RequestMapping("/hrm/recruit/api")
public class HrRecPageController {

    private static final Logger log = LoggerFactory.getLogger(HrRecPageController.class);

    @Autowired
    private HrRecPageService service;

    /** Mã công ty của người đăng nhập - frontend dùng để hiển thị mẫu nhập/cột theo HTSV hoặc HAE (giống JSP gốc). */
    @GetMapping("/context")
    public ApiResponse<Map<String, String>> getContext(HttpSession session) {
        Object cpnyId = session.getAttribute("cpnyId");
        return ApiResponse.success(Map.of("cpnyId", cpnyId == null ? "" : cpnyId.toString()));
    }

    // ── addRecPageHub ──

    @PostMapping("/recPage/list")
    public ApiResponse<List<HrRecEmployeeDto>> getRecPageList(@RequestBody HrRecSearchDto criteria) {
        return service.getRecPageList(criteria);
    }

    @GetMapping("/recPage/detail")
    public ApiResponse<HrRecEmployeeDto> getRecPageDetail(@RequestParam("recEmployeeNo") String recEmployeeNo) {
        return service.getRecPageDetail(recEmployeeNo);
    }

    @PostMapping("/recPage/save")
    public ApiResponse<String> saveRecPage(@RequestBody HrRecEmployeeDto dto, HttpSession session) {
        Object cpnyId = session.getAttribute("cpnyId");
        return service.saveRecPage(dto, cpnyId == null ? "" : cpnyId.toString());
    }

    @PostMapping("/recPage/delete")
    public ApiResponse<Void> deleteRecPage(@RequestParam("recEmployeeNo") String recEmployeeNo) {
        return service.deleteRecPage(recEmployeeNo);
    }

    @PostMapping("/recPage/import")
    public ApiResponse<Integer> importRecPages(@RequestBody List<HrRecEmployeeDto> list) {
        return service.importRecPages(list);
    }

    @PostMapping(value = "/recPage/uploadCv", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<Map<String, String>> uploadCv(@RequestParam("file") MultipartFile file) {
        return service.uploadCv(file);
    }

    @PostMapping(value = "/recPage/uploadCvBatch", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<Map<String, Object>> uploadCvBatch(@RequestParam("files") List<MultipartFile> files) {
        return service.uploadCvBatch(files);
    }

    @GetMapping("/recPage/downloadCv")
    public ResponseEntity<?> downloadCv(@RequestParam("recEmployeeNo") String recEmployeeNo) {
        HrRecPageService.CvFile cv = service.loadCv(recEmployeeNo);
        if (cv == null) {
            log.warn("downloadCv - không có file CV cho hồ sơ {}", recEmployeeNo);
            return ResponseEntity.notFound().build();
        }
        ContentDisposition disposition = ContentDisposition.attachment()
                .filename(cv.fileName(), StandardCharsets.UTF_8).build();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(cv.resource());
    }

    // ── resumeSelection ──

    @PostMapping("/resumeSelection/list")
    public ApiResponse<List<HrRecEmployeeDto>> getResumeSelectionList(@RequestBody HrRecSearchDto criteria) {
        return service.getResumeSelectionList(criteria);
    }

    @PostMapping("/resumeSelection/updateType")
    public ApiResponse<Integer> updateRecType(@RequestBody HrRecTypeUpdateDto dto) {
        return service.updateRecType(dto);
    }

    // ── resumeSearch ──

    @PostMapping("/resumeSearch/list")
    public ApiResponse<List<HrRecEmployeeDto>> getResumeSearchList(@RequestBody HrRecSearchDto criteria) {
        return service.getResumeSearchList(criteria);
    }
}
