package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Dòng phỏng vấn của người phỏng vấn đang đăng nhập (REC_INTERVIEW + REC_EMPLOYEE + REC_AFFIRM)
 * - trang /hrm/recruit/interviewProcess. Cũng dùng làm item khi gửi kết quả phê duyệt.
 */
@Data
@NoArgsConstructor
public class HrInterviewProcessDto {

    /** AFFIRM_FLAG / INTERVIEW_STATUS: 0 = Đang xử lý, 1 = Thông qua, 2 = Phủ quyết. */
    public static final String FLAG_PENDING = "0";
    public static final String FLAG_PASS = "1";
    public static final String FLAG_REJECT = "2";

    private String recInterviewNo;
    private String recAffirmNo;
    private String recEmployeeNo;
    private String empName;
    private String finalEdu;
    private String postType;
    private String sex;
    private String age;
    private String nationality;
    private String empTelphone;
    private String interviewStatus;
    private String score;
    private String affirmFlag;
    private String affirmRemark;
}
