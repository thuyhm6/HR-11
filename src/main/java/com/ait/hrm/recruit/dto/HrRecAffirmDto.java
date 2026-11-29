package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/** Ý kiến từng người phỏng vấn (REC_AFFIRM) - popup "Xem chi tiết" tình hình phỏng vấn. */
@Data
@NoArgsConstructor
public class HrRecAffirmDto {
    private String affirmLevel;
    private String empId;
    private String localName;
    private String deptName;
    private String postGradeName;
    /** 0 = Đang phê duyệt, 1 = Thông qua, 2 = Phủ quyết. */
    private String affirmFlag;
    private String score;
    private String affirmRemark;
}
