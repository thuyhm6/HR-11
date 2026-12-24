package com.ait.cleverse.dto;

import lombok.Data;

/** 1 dòng tuyến duyệt / người nhận (SY_AFFIRM_EMAIL) của đơn - hiển thị ở màn hình kiểm tra đồng bộ Cleverse. */
@Data
public class CleverseSyncTraceAffirmDto {
    private String seq;
    /** 1 người duyệt, 3 tham chiếu, 4 người lập/nhận */
    private String affirmType;
    private String affirmLevel;
    private String affirmPersonId;
    private String affirmEmpId;
    private String affirmName;
    private String email;
    /** 0 chờ duyệt, 1 đã duyệt, 2 từ chối */
    private String affirmFlag;
    private String affirmDate;
    private String affirmContent;
    private String applyType;
    private String applyFlag;
    private String activity;
}
