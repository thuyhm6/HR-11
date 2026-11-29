package com.ait.hrm.recruit.controller;

import com.ait.hrm.recruit.dto.HrInterviewApprovalDto;
import com.ait.hrm.recruit.dto.HrInterviewCandidateDto;
import com.ait.hrm.recruit.dto.HrInterviewProcessDto;
import com.ait.hrm.recruit.dto.HrInterviewScheduleSaveDto;
import com.ait.hrm.recruit.dto.HrInterviewerDto;
import com.ait.hrm.recruit.dto.HrRecAffirmDto;
import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecHrConfirmDto;
import com.ait.hrm.recruit.dto.HrRecHrConfirmSaveDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import com.ait.hrm.recruit.service.HrInterviewService;
import com.ait.sy.sys.dto.ApiResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * API JSON cho các trang Angular phỏng vấn:
 *  - /hrm/recruit/interviewSchedule        → route Angular /interview-schedule
 *  - /hrm/recruit/interviewScheduleConfirm → route Angular /interview-schedule-confirm
 *  - /hrm/recruit/interviewProcess         → route Angular /interview-process
 *  - /hrm/recruit/recHrConfirm             → route Angular /rec-hr-confirm
 */
@RestController
@RequestMapping("/hrm/recruit/api")
public class HrInterviewController {

    @Autowired
    private HrInterviewService service;

    // ── interviewSchedule ──

    @PostMapping("/interviewSchedule/list")
    public ApiResponse<List<HrRecEmployeeDto>> getScheduleList(@RequestBody HrRecSearchDto criteria) {
        return service.getScheduleList(criteria);
    }

    @PostMapping("/interviewSchedule/save")
    public ApiResponse<Integer> saveSchedule(@RequestBody HrInterviewScheduleSaveDto dto) {
        return service.saveSchedule(dto);
    }

    @GetMapping("/interviewer/search")
    public ApiResponse<List<HrInterviewerDto>> searchInterviewer(@RequestParam(value = "keyword", required = false) String keyword) {
        return service.searchInterviewer(keyword);
    }

    // ── interviewScheduleConfirm ──

    @PostMapping("/interviewConfirm/list")
    public ApiResponse<List<HrRecEmployeeDto>> getConfirmList(@RequestBody HrRecSearchDto criteria) {
        return service.getConfirmList(criteria);
    }

    @PostMapping("/interviewConfirm/save")
    public ApiResponse<Integer> saveConfirm(@RequestBody List<HrInterviewCandidateDto> candidates) {
        return service.saveConfirm(candidates);
    }

    // ── interviewProcess ──

    @PostMapping("/interviewProcess/list")
    public ApiResponse<List<HrInterviewProcessDto>> getProcessList(@RequestBody HrRecSearchDto criteria) {
        return service.getProcessList(criteria);
    }

    @PostMapping("/interviewProcess/approve")
    public ApiResponse<Integer> approve(@RequestBody HrInterviewApprovalDto dto) {
        return service.approve(dto);
    }

    // ── Popup tình hình phỏng vấn (dùng chung resumeSearch / interviewScheduleConfirm / interviewProcess) ──

    @GetMapping("/interview/affirmList")
    public ApiResponse<List<HrRecAffirmDto>> getAffirmList(
            @RequestParam(value = "recInterviewNo", required = false) String recInterviewNo,
            @RequestParam(value = "recEmployeeNo", required = false) String recEmployeeNo) {
        return service.getAffirmList(recInterviewNo, recEmployeeNo);
    }

    // ── recHrConfirm (nhân sự xác nhận cuối → chuyển sang Quản lý nhận việc) ──

    @PostMapping("/hrConfirm/list")
    public ApiResponse<List<HrRecHrConfirmDto>> getHrConfirmList(@RequestBody HrRecSearchDto criteria) {
        return service.getHrConfirmList(criteria);
    }

    @PostMapping("/hrConfirm/save")
    public ApiResponse<List<String>> saveHrConfirm(@RequestBody HrRecHrConfirmSaveDto dto) {
        return service.saveHrConfirm(dto);
    }
}
