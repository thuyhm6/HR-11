package com.ait.hrm.empinfo.dto;

import lombok.Data;

import java.time.LocalDate;

/**
 * DTO cho các chức năng "Cập nhật" mở từ trang Tổng hợp thông tin nhân viên (/view-personal-info) - chuyển từ
 * viewEmpInfo / viewHrPersonalInfo / viewForeignLanguage / viewPassportPerson (dự án HTSV). Khác PersonalInfoViewDto
 * (chỉ đọc, đã dịch tên), các class ở đây giữ MÃ code để đổ vào form.
 */
public final class PersonalInfoEditDto {

    private PersonalInfoEditDto() {
    }

    /** Thông tin cơ bản (HR_EMPLOYEE) - bản gốc chỉ cho sửa ngày kết thúc thử việc. */
    @Data
    public static class Basic {
        private String personId;
        private LocalDate endProbationDate;
        // Chỉ đọc
        private String updatedByName;
        private String updatedIp;
        private String updateDate;
    }

    /** Thông tin cá nhân (HR_PERSONAL_INFO + họ tên ở HR_EMPLOYEE). */
    @Data
    public static class Profile {
        private String personId;
        private String localName;
        private String englishName;
        private String armyOrNot;
        private String obstacleOrNot;
        private String idcardNo;
        /** Cột VARCHAR2 trong DB, lưu dạng chữ DD/MM/YYYY. */
        private String idcardStartDate;
        private String issuingAuthority;
        private String cvUpdateStatus;
        private LocalDate dob;
        private String origin;
        private String sexcode;
        private String nationalityCode;
        private String nationCode;
        private String religion;
        private String cellphone;
        private String maritalStatusCode;
        private LocalDate weddingDate;
        private String politicalOutlook;
        private String existSingle;
        private String singId;
        private String homePhone;
        private String officePhone;
        private String residentialDistinction;
        private String regPlace;
        private String emailSecond;
        private String email;
        // Chỉ đọc
        private String updatedByName;
        private String updatedIp;
        private String updateDate;
    }

    /** Trình độ ngoại ngữ (HR_LANGUAGE_LEVEL). */
    @Data
    public static class Language {
        private String languageNo;
        private String personId;
        private String languageType;
        /** Ngôn ngữ chính: Y / N. */
        private String basicLanguage;
        private String combined;
        private String say;
        private String read;
        private String write;
        private String remark;
        // Chỉ đọc
        private String combinedName;
        private String sayName;
        private String readName;
        private String writeName;
        private String changedBy;
        private String changedDate;
    }

    /** Thông tin bằng cấp / giấy tờ (HR_PASSPORT_PERSON). */
    @Data
    public static class Document {
        private String passperNo;
        private String personId;
        private String relationName;
        private String relation;
        private String certificateTypeCode;
        private String certificateNum;
        private LocalDate certificateDate;
        private String officeCode;
        private String remark;
        // Chỉ đọc
        private String relationCodeName;
        private String certificateTypeName;
        private String officeName;
        private String changedBy;
        private String changedDate;
    }
}
