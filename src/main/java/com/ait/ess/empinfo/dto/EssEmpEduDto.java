package com.ait.ess.empinfo.dto;

import lombok.Data;

/**
 * Thông tin đào tạo cá nhân (ESS) - trang Angular /ess-view-emp-edu (menu /ess/empinfo/essViewEmpEdu).
 */
public class EssEmpEduDto {

    private EssEmpEduDto() {
    }

    /** Thông tin nhân viên đang đăng nhập (đầu trang). */
    @Data
    public static class Employee {
        private String empId;
        private String localName;
        private String deptName;
        private String positionName;
    }

    /** 1 khóa/lớp đào tạo mà nhân viên tham gia (EDU_FREE_EMPLOYEE + EDU_BASIC_INFORMATION...). */
    @Data
    public static class Training {
        private String basicNo;
        private String courseNumber;
        private String courseName;
        private String trainDiffName;
        private String trainTypeName;
        private String trainFormName;
        private String trainAddress;
        private String impleStartDate;
        private String impleEndDate;
        private String impleClassHour;
        private String impleClassUnit;
        private String periodTime;
        private String evaResult;
    }
}
