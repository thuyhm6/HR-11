package com.ait.hrm.uniform.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Số lượng 1 loại đồng phục nhân viên đã đổi trong 1 ngày (dùng kiểm tra Số lượng tối đa trong 6 tháng). */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HrUniformItemQtyDto {
    private Long itemNo;
    /** DD/MM/YYYY */
    private String changeDate;
    private Integer quantity;
}
