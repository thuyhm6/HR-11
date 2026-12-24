package com.ait.cleverse.dto;

import lombok.Data;

/** Đơn tìm theo MISDOCID / APPLY_NO cho màn hình kiểm tra đồng bộ Cleverse (không lọc trạng thái). */
@Data
public class CleverseSyncTraceApplyDto {
    /** LEAVE / OT / OT_OVER / CARD / TRAIN */
    private String applySource;
    private String applyNo;
    private String misDocId;
    /** CPNY_ID của đơn (đơn đào tạo không có cột này) */
    private String cpnyId;
    private String activity;
    private String affirmFlag;
    private String affirmFlagName;
    private String sendEmailFlag;
    private String personId;
    private String empId;
    private String localName;
    /** CPNY_ID của nhân viên (HR_EMPLOYEE) */
    private String empCpnyId;
    private String postFamily;
    private String applyTypeName;
    private String fromTime;
    private String toTime;
    private String applyTime;
    private String createdBy;
}
