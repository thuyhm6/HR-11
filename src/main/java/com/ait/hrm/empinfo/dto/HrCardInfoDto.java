package com.ait.hrm.empinfo.dto;

import java.util.ArrayList;
import java.util.List;

import lombok.Data;

/**
 * DTO cho trang Thẻ nhân sự (Angular /hr-card-info) - chuyển từ hrm/empinfo/viewHTSVCardInfoList.jsp
 * (dự án HTSV, EmpInfoSerImpl.viewCardInfoList1). Mỗi class con ứng với 1 truy vấn của bản gốc
 * (viewCardInfoList1 / viewBaseInfoList / viewJiaoyuInfoList / viewJiatingInfoList / viewJingliInfoList /
 * viewPingjiaInfoList / viewZigeInfoList / viewPeixunInfoList / viewFalingInfoList), gom chung 1 file vì
 * đều là DTO chỉ đọc, chỉ dùng cho trang này (xem HrCardInfoMapper.xml). Ngày tháng format sẵn ở SQL.
 */
public final class HrCardInfoDto {

    private HrCardInfoDto() {
    }

    /** Điều kiện tìm kiếm (bản gốc: các tham số seach_* của form viewCardInfoListForm). */
    @Data
    public static class SearchCriteria {
        /** Mã NV / họ tên (seach_KEY). */
        private String keyword;
        /** Ngày vào làm từ/đến - dd/MM/yyyy. */
        private String startDateJoin;
        private String endDateJoin;
        /** Ngày nghỉ việc từ/đến - dd/MM/yyyy. */
        private String startDateLeft;
        private String endDateLeft;
        /** Phòng ban (seach_DEPTNO) + cờ bao gồm phòng ban cấp dưới (seach_SON_FLAG). */
        private String deptNo;
        private Boolean sonFlag;
        /** Tình trạng làm việc (seach_EMP_OFFICE - code cha 15118). */
        private List<String> empOffices;
        /** Chức cấp (GRADE_NO - code con của 14015813/14015815). */
        private List<String> gradeNos;
        /** Loại nhân viên (seach_EMP_TYPE_CODE - code cha 13864). */
        private List<String> empTypeCodes;
    }

    /** Dòng danh sách nhân viên thỏa điều kiện (viewCardInfoList1). */
    @Data
    public static class Employee {
        private String personId;
        private String empId;
        private String localName;
        private String deptName;
        private String postGradeNoName;
        private String dutyNoName;
        private String dateStarted;
        private String statusCodeName;
        private String empOfficeName;
    }

    /** Thông tin cơ bản trên thẻ (viewBaseInfoList). */
    @Data
    public static class Base {
        private String personId;
        private String empId;
        private String localName;
        private String englishName;
        private String deptName;
        private String postGradeName;
        private String positionNoName;
        private String empOffice;
        private String costCenter;
        private String gender;
        private String nationName;
        private String personEmail;
        private String eaglemId;
        private String companyEmail;
        private String mainBusiness;
        private String dateGroupEntry;
        private String dateStarted;
        private String dateLeft;
        private String photoPath;
        private String nationalityName;
        private String dob;
        private String regPlace;
        private String homePhone;
        private String cellphone;
        private String maritalStatus;
        private String weddingDate;
        private String degreeName;
        private String graduationDate;
        private String major;
        private String graduateSchool;
        private String language1;
        private String language2;
        private String currentAddress;
    }

    /** Education Information (viewJiaoyuInfoList). */
    @Data
    public static class Education {
        private String startDate;
        private String endDate;
        private String degreeName;
        private String institutionName;
        private String subject;
    }

    /** Family Information (viewJiatingInfoList). */
    @Data
    public static class Family {
        private String famTypeName;
        private String famName;
        private String famBorndate;
        private String famEducation;
        private String famPhone;
    }

    /** Experience Information (viewJingliInfoList). */
    @Data
    public static class Experience {
        private String startDate;
        private String endDate;
        private String cpnyName;
        private String deptName;
        private String remark;
    }

    /** Evaluation Record (viewPingjiaInfoList) - xếp loại 12 tháng + năng lực theo năm. */
    @Data
    public static class Evaluation {
        private String evsYear;
        private String month1;
        private String month2;
        private String month3;
        private String month4;
        private String month5;
        private String month6;
        private String month7;
        private String month8;
        private String month9;
        private String month10;
        private String month11;
        private String month12;
        private String ability;
    }

    /** Qualification Information (viewZigeInfoList). */
    @Data
    public static class Qualification {
        private String qualName;
        private String qualLevel;
        private String qualInstitute;
        private String dateObtained;
        private String validityDate;
    }

    /** Training Content (viewPeixunInfoList). */
    @Data
    public static class Training {
        private String courseName;
        private String impleStartDate;
        private String impleEndDate;
        private String evaResult;
    }

    /** Order Information + Main Business (viewFalingInfoList - quá trình nội bộ HR_EXPERIENCE_INSIDE). */
    @Data
    public static class Order {
        private String startDate;
        private String transReason;
        private String deptName;
        private String mainBusiness;
        private String postGradeName;
        private String positionName;
        private String empOffice;
        private String empTypeName;
    }

    /** Toàn bộ dữ liệu của 1 thẻ nhân sự (bản gốc: 1 phần tử personMap của viewCardInfoList1). */
    @Data
    public static class Card {
        private Base base;
        private List<Education> educations = new ArrayList<>();
        private List<Family> families = new ArrayList<>();
        private List<Experience> experiences = new ArrayList<>();
        private List<Evaluation> evaluations = new ArrayList<>();
        private List<Qualification> qualifications = new ArrayList<>();
        private List<Training> trainings = new ArrayList<>();
        private List<Order> orders = new ArrayList<>();
    }
}
