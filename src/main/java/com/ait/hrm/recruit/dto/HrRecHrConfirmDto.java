package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Dòng chờ nhân sự xác nhận cuối (REC_INTERVIEW + REC_EMPLOYEE) - trang /hrm/recruit/recHrConfirm.
 * Cũng dùng làm item khi gửi kết quả xác nhận (recInterviewNo / empName / finalRemark).
 */
@Data
@NoArgsConstructor
public class HrRecHrConfirmDto {

    private String recInterviewNo;
    private String recEmployeeNo;
    private String empName;
    private String finalSchool;
    private String finalEdu;
    private String postType;
    private String sex;
    private String age;
    private String nationality;
    private String empTelphone;
    /** Kết quả phỏng vấn (REC_INTERVIEW.INTERVIEW_STATUS): 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
    private String interviewStatus;
    /** Nhân sự xác nhận (REC_INTERVIEW.FINAL_CONFIRM): 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
    private String finalConfirm;
    private String finalRemark;
    /** Điểm trung bình các người phỏng vấn (REC_AFFIRM.SCORE). */
    private String score;
}
