package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/** Ứng viên được lên lịch / xác nhận lịch phỏng vấn. interviewTime dạng dd/MM/yyyy HH:mm. */
@Data
@NoArgsConstructor
public class HrInterviewCandidateDto {
    private String recEmployeeNo;
    private String interviewTime;
    private String interviewAddress;
}
