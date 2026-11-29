package com.ait.hrm.recruit.service;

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
import com.ait.sy.sys.dto.ApiResponse;

import java.util.List;

/** Lịch phỏng vấn (interviewSchedule), xác nhận lịch (interviewScheduleConfirm), tiến hành phỏng vấn (interviewProcess). */
public interface HrInterviewService {

    ApiResponse<List<HrRecEmployeeDto>> getScheduleList(HrRecSearchDto criteria);

    ApiResponse<Integer> saveSchedule(HrInterviewScheduleSaveDto dto);

    ApiResponse<List<HrInterviewerDto>> searchInterviewer(String keyword);

    ApiResponse<List<HrRecEmployeeDto>> getConfirmList(HrRecSearchDto criteria);

    ApiResponse<Integer> saveConfirm(List<HrInterviewCandidateDto> candidates);

    ApiResponse<List<HrInterviewProcessDto>> getProcessList(HrRecSearchDto criteria);

    ApiResponse<Integer> approve(HrInterviewApprovalDto dto);

    ApiResponse<List<HrRecAffirmDto>> getAffirmList(String recInterviewNo, String recEmployeeNo);

    /** Danh sách chờ nhân sự xác nhận cuối (recHrConfirm). */
    ApiResponse<List<HrRecHrConfirmDto>> getHrConfirmList(HrRecSearchDto criteria);

    /** Nhân sự xác nhận cuối - Thông qua thì tạo hồ sơ nhận việc; trả về danh sách EMPID đã tạo. */
    ApiResponse<List<String>> saveHrConfirm(HrRecHrConfirmSaveDto dto);
}
