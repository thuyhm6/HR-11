package com.ait.ess.viewDept.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Chi tiết chấm công của 1 nhân viên theo 1 loại (AR_DETAIL_HTSV) - bản chuyển đổi của
 * /ess/viewDept/viewArPersonalSingleList (sqlDeptPer.xml "viewArPersonalSingleList") dự án Hanwha_HTSV.
 */
@Data
@NoArgsConstructor
public class ArPersonalSingleDto {

    // ===== Điều kiện (ITEM_NO, PERSON_ID, STIME, ETIME) =====
    private String itemNo;
    private String personId;
    /** dd/MM/yyyy */
    private String startDate;
    /** dd/MM/yyyy */
    private String endDate;

    // ===== Kết quả =====
    private String empId;
    private String localName;
    private String shiftName;
    private String shiftStartTime;
    private String shiftEndTime;
    /** dd/MM/yyyy */
    private String arDateStr;
    private String itemName;
    private String inDoorTime;
    private String outDoorTime;
    private String fromTime;
    private String toTime;
    private String applyLength;
    private String remark;
}
