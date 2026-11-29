package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * Lưu người phỏng vấn cho các ứng viên đã chọn (trang /hrm/recruit/interviewSchedule).
 * affirmorIds: PERSON_ID người phỏng vấn theo thứ tự cấp (tối đa 5) - thứ tự trong list = AFFIRM_LEVEL.
 */
@Data
@NoArgsConstructor
public class HrInterviewScheduleSaveDto {
    private List<HrInterviewCandidateDto> candidates;
    private List<String> affirmorIds;
}
