package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/** Phê duyệt kết quả phỏng vấn: affirmFlag 1 = Thông qua, 2 = Phủ quyết; items mang recInterviewNo/recAffirmNo/score/affirmRemark. */
@Data
@NoArgsConstructor
public class HrInterviewApprovalDto {
    private String affirmFlag;
    private List<HrInterviewProcessDto> items;
}
