package com.ait.ess.viewDept.dto;

import lombok.Data;

/**
 * Danh sách nhân viên chi tiết khi bấm vào 1 ô thống kê ở trang /ess/viewDept/monthCountInfoList.
 */
@Data
public class MonthCountInfoEmpDto {

    // ===== Kết quả =====
    private String empId;
    private String localName;
    private String deptName;
    private String postFamilyName;
    private String postGradeName;
    private String empTypeName;
    private String sexName;
    private String dateStarted;
    private String dateLeft;
    private String empOfficeName;

    // ===== Tham số tìm kiếm =====
    private Integer year;
    /** 1..12; null = cả năm */
    private Integer month;
    /** JOIN = vào làm, LEAVE = nghỉ việc, END = đang làm việc cuối kỳ */
    private String type;
    private String deptNos;
    private String postFamily;
    private String empTypeCode;
}
