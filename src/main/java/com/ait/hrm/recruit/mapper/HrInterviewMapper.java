package com.ait.hrm.recruit.mapper;

import com.ait.hrm.recruit.dto.HrInterviewCandidateDto;
import com.ait.hrm.recruit.dto.HrInterviewProcessDto;
import com.ait.hrm.recruit.dto.HrInterviewerDto;
import com.ait.hrm.recruit.dto.HrRecAffirmDto;
import com.ait.hrm.recruit.dto.HrRecEmployeeDto;
import com.ait.hrm.recruit.dto.HrRecHrConfirmDto;
import com.ait.hrm.recruit.dto.HrRecSearchDto;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

/** Lịch phỏng vấn / xác nhận lịch / tiến hành phỏng vấn (REC_EMPLOYEE, REC_INTERVIEW, REC_AFFIRM). */
@Mapper
public interface HrInterviewMapper {

    // ── interviewSchedule ──
    List<HrRecEmployeeDto> selectScheduleList(HrRecSearchDto criteria);

    String selectNextRecInterviewNo();

    int insertRecInterview(@Param("recInterviewNo") String recInterviewNo,
                           @Param("recEmployeeNo") String recEmployeeNo);

    int insertRecAffirm(@Param("recInterviewNo") String recInterviewNo,
                        @Param("affirmLevel") int affirmLevel,
                        @Param("affirmorId") String affirmorId);

    int updateRecScheduled(HrInterviewCandidateDto candidate);

    List<HrInterviewerDto> searchInterviewer(@Param("keyword") String keyword);

    // ── interviewScheduleConfirm ──
    List<HrRecEmployeeDto> selectConfirmList(HrRecSearchDto criteria);

    int countInterviewStarted(@Param("recEmployeeNo") String recEmployeeNo);

    int updateInterviewConfirm(HrInterviewCandidateDto candidate);

    // ── interviewProcess ──
    List<HrInterviewProcessDto> selectProcessList(HrRecSearchDto criteria);

    int updateAffirmApproval(@Param("recAffirmNo") String recAffirmNo,
                             @Param("affirmFlag") String affirmFlag,
                             @Param("score") String score,
                             @Param("affirmRemark") String affirmRemark);

    int isMaxAffirmLevel(@Param("recInterviewNo") String recInterviewNo);

    int updateInterviewStatus(@Param("recInterviewNo") String recInterviewNo,
                              @Param("interviewStatus") String interviewStatus);

    // ── Popup tình hình phỏng vấn ──
    List<HrRecAffirmDto> selectAffirmList(@Param("recInterviewNo") String recInterviewNo,
                                          @Param("recEmployeeNo") String recEmployeeNo);

    // ── recHrConfirm (nhân sự xác nhận cuối) ──
    List<HrRecHrConfirmDto> selectHrConfirmList(HrRecSearchDto criteria);

    /** Số lần phỏng vấn KHÁC của cùng ứng viên đã được nhân sự xác nhận Thông qua. */
    int countOtherFinalPassed(@Param("recInterviewNo") String recInterviewNo);

    /** Chỉ cập nhật khi còn chờ xác nhận (FINAL_CONFIRM = 0) - trả 0 nếu đã được xử lý. */
    int updateFinalConfirm(@Param("recInterviewNo") String recInterviewNo,
                           @Param("affirmFlag") String affirmFlag,
                           @Param("finalRemark") String finalRemark);

    /** PKG_RECRUIT_MANAGE.HR_GET_EMP_NO - params: dateStarted, empType, postFamily, workArea; OUT message = EMPID. */
    void callGetEmpNo(Map<String, Object> params);

    int countExistingEmpId(@Param("empId") String empId);

    String selectNextPersonId();

    /** Tạo hồ sơ nhận việc (DATA_SOURCES = 0 "Tuyển dụng") từ REC_EMPLOYEE của cuộc phỏng vấn. */
    int insertEmployeeRecruitFromRec(@Param("recInterviewNo") String recInterviewNo,
                                     @Param("personId") String personId,
                                     @Param("empId") String empId);

    int insertEducationRecruitFromRec(@Param("recInterviewNo") String recInterviewNo,
                                      @Param("personId") String personId);
}
