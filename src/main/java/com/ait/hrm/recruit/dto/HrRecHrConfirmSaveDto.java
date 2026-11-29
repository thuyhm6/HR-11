package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/** Nhân sự xác nhận cuối: affirmFlag 1 = Thông qua (chuyển sang Quản lý nhận việc), 2 = Phủ quyết. */
@Data
@NoArgsConstructor
public class HrRecHrConfirmSaveDto {
    private String affirmFlag;
    private List<HrRecHrConfirmDto> items;
}
