package com.ait.ess.arConfirm.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Xác nhận nộp giấy khám bệnh (giấy chứng nhận nghỉ ốm) - bản migrate của
 * /ess/arConfirm/viewSickLeaveProofConfirmList (Hanwha_HTSV: sqlAttendanceExConfirm.xml
 * viewSickLeaveProofConfirmList / sickLeaveProofConfirm).
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class EssSickLeaveProofConfirmDto {

    // Dữ liệu từ SQL
    private String applyNo;
    private String applyTime;
    private String personId;
    private String dayHours;
    private String leaveFromTime;
    private String leaveToTime;
    private String overDay;
    private String overHour;
    private String leaveReason;
    private String leaveTypeCode;
    private String leaveTypeCodeName;
    private String applyLength;
    private String confirmFlag;
    private String createdBy;
    private String createdName;
    private String localName;
    private String deptNo;
    private String empId;
    private String deptName;
    private String postGradeName;
    private String postFamilyName;
    private String confirmBy;
    private String proofYn;

    // Tham số tìm kiếm
    private String searchDeptNo;
    private String searchKey;
    private String startDate;   // yyyy-MM-dd
    private String endDate;     // yyyy-MM-dd
    private String searchEmpTypeCode;
    private String searchProofYn;

    // Phân trang DataTables
    private int draw;
    private int start;
    private int length;
}
