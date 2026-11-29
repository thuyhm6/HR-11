package com.ait.ess.infoApplyAttendance.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Danh sách đơn xác nhận chấm công bất thường (ESS_CARD_APPLY_TB) của nhân viên cấp dưới - bản chuyển đổi
 * của /ess/infoApplyLeave/viewCheckAttencetanceExForBatchList (sqlInfoApplyLeave.xml
 * "viewCheckAttencetanceExForBatchList") dự án Hanwha_HTSV.
 */
@Data
@NoArgsConstructor
public class EssCheckAttendanceExDto {

    // ===== Điều kiện tìm kiếm (seach_KEY, seach_DEPTNO, seach_FROM_DATE, seach_TO_DATE, seach_AFFIRM_FLAG) =====
    private String keyword;
    /** Danh sách mã phòng ban (đã mở rộng phòng ban con ở client), phân tách bằng dấu phẩy. */
    private String deptNos;
    /** dd/MM/yyyy */
    private String fromDate;
    /** dd/MM/yyyy */
    private String toDate;
    private String affirmFlag;

    // ===== Kết quả =====
    private String applyNo;
    private String seq;
    private String personId;
    private String empId;
    private String localName;
    private String deptNo;
    private String deptName;
    private String applyReason;
    private String hrComment;
    /** dd/MM/yyyy */
    private String arDateStr;
    private String shiftName;
    private String applyTime;
    private String affirmFlagName;
    private String confirmFlag;
    private String inTime;
    private String outTime;
    private String fromTime;
    private String toTime;
    private String workHour;
    private String itemNo;
    private String itemName;
    private String shiftStartTime;
    private String shiftEndTime;
    private String inDoorTime;
    private String outDoorTime;
}
