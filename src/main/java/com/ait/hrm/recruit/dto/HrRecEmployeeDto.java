package com.ait.hrm.recruit.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Hồ sơ ứng viên (bảng REC_EMPLOYEE) - dùng chung cho các trang tuyển dụng /hrm/recruit/*.
 * Ngày (empBirthday, finalGradDate, idcardStartDate, interviewPeriod) trao đổi với frontend dạng dd/MM/yyyy;
 * trong DB các cột này là VARCHAR định dạng YYYY/MM/DD (giữ nguyên cách lưu của hệ thống cũ).
 * interviewTime dạng dd/MM/yyyy HH:mm.
 */
@Data
@NoArgsConstructor
public class HrRecEmployeeDto {

    /** REC_TYPE: 0 = Hồ sơ mới, 1 = Sắp xếp phỏng vấn, 2 = Dự phòng, 3 = Đã lên lịch phỏng vấn. */
    public static final String REC_TYPE_NEW = "0";
    public static final String REC_TYPE_ARRANGE = "1";
    public static final String REC_TYPE_BACKUP = "2";
    public static final String REC_TYPE_SCHEDULED = "3";

    private String recEmployeeNo;

    @NotBlank(message = "EMP_NAME_REQUIRED")
    @Size(max = 200, message = "EMP_NAME_TOO_LONG")
    private String empName;
    private String deptName;
    private String certTypeCode;
    private String certTypeName;
    private String certNumber;
    private String empTelphone;
    private String empAddress;
    private String sexCode;
    private String sexName;
    private String nationalityCode;
    private String nationalityName;
    private String maritalStatusCode;
    private String maritalStatusName;
    private String empBirthday;
    private String age;
    private String finalSchool;
    private String finalEduCode;
    private String finalEduName;
    private String subject;
    private String finalGradDate;
    private String empEmail;
    private String postTypeCode;
    private String postTypeName;
    private String workExperience;
    private String oldCompany;
    private String interviewPeriod;
    private String idcardStartDate;
    private String idcardAddress;
    private String graduationAchievement;
    private String graduationAchievementName;
    private String averageScore;
    private String languageAbility;
    private String languageAbilityName;
    private String filePath;
    private String fileName;
    private String recType;

    // ── Thông tin phỏng vấn ──
    private String recInterviewNo;
    private String finalConfirm;
    private String interviewTime;
    private String interviewAddress;
    /** 0 = Chưa xác nhận lịch phỏng vấn, 1 = Đã xác nhận. */
    private String confirm;

    // ── Thông tin người tạo / cập nhật ──
    private String createDate;
    private String createdBy;
    private String createdName;
    private String updateDate;
    private String updatedBy;
    private String updatedName;
}
