package com.ait.hrm.recruit.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/** Cập nhật REC_TYPE hàng loạt (trang Chọn lọc hồ sơ: Sắp xếp phỏng vấn = 1 / Để dự phòng = 2). */
@Data
@NoArgsConstructor
public class HrRecTypeUpdateDto {
    private List<String> recEmployeeNos;
    private String recType;
}
