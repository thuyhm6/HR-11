package com.ait.hrm.empinfo.dto;

import lombok.Data;

/**
 * DTO cho trang Tổng hợp thông tin nhân viên (Angular /view-personal-info) - chuyển từ
 * hrm/empinfo/viewPersonalInfo.jsp (dự án HTSV). Mỗi class con ứng với 1 khối dữ liệu của trang gốc,
 * gom chung 1 file vì đều là DTO chỉ đọc, chỉ dùng cho trang này (xem HrPersonalInfoViewMapper.xml).
 * Ngày tháng đã được format sẵn ở SQL (DD/MM/YYYY) giống bản gốc.
 */
public final class PersonalInfoViewDto {

    private PersonalInfoViewDto() {
    }

    /** Thông tin đầu trang + "Thông tin cá nhân" (bản gốc getPersonalInfoByPidNew). */
    @Data
    public static class Info {
        // ===== Thông tin cơ bản (đầu trang) =====
        private String personId;
        private String empId;
        private String localName;
        private String englishName;
        private String deptName;
        private String postGradeNoName;
        private String mainBusinessName;
        private String mainBusinessDes;
        private String positionNoName;
        private String costCenterName;
        private String shiftNoName;
        private String empTypeName;
        private String headDepartment;
        private String dateStarted;
        private String empOfficeName;
        private String experience;
        private Integer workYears;
        private Integer workMonths;
        private String photoPath;
        // ===== Thông tin cá nhân =====
        private String idcardNo;
        private String idcardStartDate;
        private String issuingAuthority;
        private String cvUpdateStatusName;
        private String dob;
        private Integer ageYears;
        private Integer ageMonths;
        private String origin;
        private String sexName;
        private String degreeName;
        private String nationalityName;
        private String nationName;
        private String religion;
        private String cellphone;
        private String maritalStatusName;
        private String weddingDate;
        private String politicalOutlookName;
        private String existSingleName;
        private String homePhone;
        private String officePhone;
        private String residentialDistinctionName;
        private String singId;
        private String regPlace;
        private String emailSecond;
        private String email;
        private String armyOrNot;
        private String obstacleOrNot;
        /** User đăng nhập có được sửa nhân viên này không (hiện các nút "Cập nhật") - service gán, không lấy từ SQL. */
        private boolean canEdit;
    }

    /** Liên hệ khẩn cấp (HR_EMERGENCY_ADDRESS - bản gốc gethrEmergencyAddressList). */
    @Data
    public static class Emergency {
        private Long emergencyNo;
        private String emerTypeName;
        private String emerName;
        private String emerPhone;
        private String emerPhoneSecond;
        private String emerEmail;
        private String mainLiaisonOffice;
        private String emerAddress;
    }

    /** Loại địa chỉ (HR_ADDRESS_MATTERS - bản gốc gethrAddressMattersLists). */
    @Data
    public static class Address {
        private Long addressNo;
        private String addressTypeName;
        private String effectiveStartDate;
        private String addressContent;
    }

    /** Thông tin gia đình (HR_FAMILY - bản gốc gethrFamilyList). */
    @Data
    public static class Family {
        private Long familyNo;
        private String famTypeName;
        private String famName;
        private String famBorndate;
        private String famPhone;
        private String famEmail;
        private String famCompanyName;
        private String famEducationName;
        private String famAddress;
    }

    /** Quyết định nhân sự (HR_EXPERIENCE_INSIDE - bản gốc getStartPointList). */
    @Data
    public static class StartPoint {
        private Long seq;
        private String startDate;
        private String transCodeName;
        private String transResourceName;
        private String deptName;
        private String postGradeNoName;
        private String mainBusinessName;
        private String empOfficeName;
        private String empTypeName;
        private String headDepartmentName;
        private String positionNoName;
        private String costCenterName;
        private String remark;
    }

    /** Quá trình làm việc trước khi vào công ty (HR_WORK_EXPERIENCE - bản gốc getExperiencePointList). */
    @Data
    public static class Experience {
        private Long workExperNo;
        private String cpnyName;
        private String startDate;
        private String endDate;
        private String deptName;
        private String payYear;
        private String resignReason;
        private String remark;
    }

    /** Thông tin giáo dục (HR_EDUCATION - bản gốc viewEducationMatter). */
    @Data
    public static class Education {
        private Long educNo;
        private String institutionName;
        private String degreeName;
        private String subject;
        private String startDate;
        private String endDate;
    }

    /** Thông tin chứng chỉ (HR_QUALIFICATION - bản gốc viewBidMatter). */
    @Data
    public static class Qualification {
        private Long qualNo;
        private String qualName;
        private String qualLevel;
        private String dateObtained;
        private String validityDate;
        private String qualCardNo;
        private String qualInstitute;
    }

    /** Trình độ ngoại ngữ (HR_LANGUAGE_LEVEL - bản gốc viewForeignLanguage). */
    @Data
    public static class Language {
        private Long languageNo;
        private String languageType;
        private String combinedName;
        private String sayName;
        private String readName;
        private String writeName;
    }

    /** Thông tin đào tạo (EDU_FREE_EMPLOYEE... - bản gốc viewTrain). */
    @Data
    public static class Training {
        private String trainAddress;
        private String trainDiffName;
        private String courseName;
        private String trainFormName;
        private String impleStartDate;
        private String impleEndDate;
        private String evaResult;
    }

    /** Thông tin khen thưởng (HR_REWARD - bản gốc viewRecognition). */
    @Data
    public static class Reward {
        private Long rewardNo;
        private String rewardTypeName;
        private String rewardDate;
        private String rewardCnpy;
        private String reward;
    }

    /** Thông tin kỷ luật (HR_PUNISHMENT - bản gốc viewPunishment). */
    @Data
    public static class Punishment {
        private Long punishNo;
        private String punishDate;
        private String punishCodeName;
        private String releaseDate;
        private String punishDepartment;
        private String paycutStartDate;
        private String paycutEndDate;
    }

    /** Hạng mục đặc biệt (HR_SPECIAL_MATTER - bản gốc viewSpecialMatter). */
    @Data
    public static class SpecialMatter {
        private String specialNo;
        private String registrationDate;
        private String inforDisName;
        private String generationTitle;
        /** Người thay đổi: UPDATED_BY (+IP) nếu có, ngược lại CREATED_BY (+IP) - giống bản gốc. */
        private String changedBy;
        private String changedDate;
    }

    /** Thông tin bằng cấp / giấy tờ (HR_PASSPORT_PERSON - bản gốc viewPassportPerson). */
    @Data
    public static class Passport {
        private Long passperNo;
        private String relationName;
        private String relation;
        private String certificateTypeName;
        private String certificateNum;
        private String certificateDate;
        private String officeName;
        private String remark;
    }
}
