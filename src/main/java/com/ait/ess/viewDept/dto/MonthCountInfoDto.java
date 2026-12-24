package com.ait.ess.viewDept.dto;

import lombok.Data;

/**
 * Thống kê nhân viên vào làm / nghỉ việc theo từng tháng của 1 năm (trang /ess/viewDept/monthCountInfoList).
 * Vừa là tham số tìm kiếm, vừa là 1 dòng kết quả (1 tháng).
 */
@Data
public class MonthCountInfoDto {

    // ===== Kết quả (1 dòng / 1 tháng) =====
    /** Tháng 1..12 */
    private Integer month;
    /** Số NV vào làm trong tháng (DATE_STARTED thuộc tháng) */
    private Integer joinCount;
    /** Số NV nghỉ việc trong tháng (DATE_LEFT thuộc tháng) */
    private Integer leaveCount;
    /** Số NV đang làm việc tại đầu tháng - null nếu tháng chưa tới */
    private Integer startCount;
    /** Số NV đang làm việc tại cuối tháng - null nếu tháng chưa tới */
    private Integer endCount;

    // ===== Tham số tìm kiếm =====
    private Integer year;
    private String deptNos;
    private String postFamily;
    private String empTypeCode;
}
