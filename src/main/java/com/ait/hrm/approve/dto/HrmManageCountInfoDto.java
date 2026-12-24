package com.ait.hrm.approve.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 1 dòng nhân viên trang "Quản lý thống kê nhân sự" (/hrm/approve/ManageCountInfoList).
 * Các cột cố định luôn có giá trị; các cột chọn thêm chỉ có giá trị khi được yêu cầu (null thì bỏ khỏi JSON).
 */
@Data
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class HrmManageCountInfoDto {

    // ===== Cột cố định =====
    private String personId;
    private String empId;
    private String localName;
    private String postGradeName;     // Chức vụ (POST_GRADE_NO)
    private String teamName;          // Phòng ban cấp 2
    private String partName;          // Phòng ban cấp 3
    private String cellName;          // Phòng ban cấp 4
    private String dateLeft;
    private String dateStarted;
    private String contractTypeName;  // Loại hợp đồng hiện tại

    // ===== HR_EMPLOYEE =====
    private String englishName;
    private String deptName;
    private String postFamilyName;
    private String positionName;
    private String empTypeName;
    private String empOfficeName;
    private String mainBusinessName;
    private String costCenterName;
    private String shiftName;
    private String dateGroupEntry;
    private String endProbationDate;
    private String seniority;

    // ===== HR_PERSONAL_INFO =====
    private String sexName;
    private String dob;
    private String age;
    private String idcardNo;
    private String idcardStartDate;
    private String issuingAuthority;
    private String nationalityName;
    private String nationName;
    private String religion;
    private String origin;
    private String regPlace;
    private String maritalStatusName;
    private String cellphone;
    private String homePhone;
    private String email;
    private String emailSecond;

    // ===== HR_EDUCATION (bằng cấp cao nhất/mới nhất) =====
    private String degreeName;
    private String institutionName;
    private String subject;
    private String graduationDate;

    // ===== HR_ADDRESS_MATTERS =====
    private String currentAddress;
    private String permanentAddress;

    // ===== HR_EMERGENCY_ADDRESS (liên hệ khẩn cấp đầu tiên) =====
    private String emerName;
    private String emerRelation;
    private String emerPhone;
    private String emerAddress;

    // ===== HR_FAMILY =====
    private String familyCount;
    private String familyMembers;

    // ===== HR_CONTRACT (hợp đồng hiện tại) =====
    private String contractStartDate;
    private String contractEndDate;
}
