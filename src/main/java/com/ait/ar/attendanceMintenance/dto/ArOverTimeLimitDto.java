package com.ait.ar.attendanceMintenance.dto;

import lombok.Data;

import java.math.BigDecimal;

/**
 * 1 dòng của màn hình Giới hạn tăng ca (/ar/attendanceMintenance/viewOverTimeLimit).
 * Bản gốc: hrm.empinfo.getEmpInfoList (sqlEmpInfo.xml) với OT_LIMIT_PARAM=1.
 */
@Data
public class ArOverTimeLimitDto {
    private String personId;
    private String empId;
    private String localName;
    private String deptName;
    /** Khóa tăng ca 40 giờ (1: khóa, 0: mở khóa) - HR_EMPLOYEE.OT_LIMIT. */
    private String otLimit;
    /** Khóa tăng ca 300 giờ (1: khóa, 0: mở khóa) - HR_EMPLOYEE.OT_LIMIT_100. */
    private String otLimit100;
    /** Tăng ca lũy kế năm nay (GET_AR_OT_TOTAIL ... '200'). */
    private BigDecimal otTotal;
    /** Tăng ca lũy kế tháng này (GET_AR_OT_TOTAIL ... '30'). */
    private BigDecimal otTotalMonth;
    /** Tăng ca ngày thường (141444). */
    private BigDecimal weekdayOtTotal;
    /** Tăng ca cuối tuần (141445). */
    private BigDecimal weekendOtTotal;
    /** Tăng ca ngày lễ (141446). */
    private BigDecimal holidayOtTotal;
    private String updatedOtLimitById;
    private String updatedOtLimitByName;
    /** DD/MM/YYYY HH24:MI. */
    private String updateOtLimitDate;
}
