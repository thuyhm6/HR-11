package com.ait.hrm.dashboard.dto;

import lombok.Data;

/** 1 nhân viên trong các danh sách cảnh báo (hợp đồng sắp hết hạn, hết thử việc, sinh nhật). */
@Data
public class HrmDashboardEmpDto {
    private String personId;
    private String empId;
    private String localName;
    private String deptName;
    /** Ngày liên quan (hết hạn HĐ / hết thử việc / sinh nhật) dạng DD/MM/YYYY. */
    private String dateValue;
    /** Số ngày còn lại tính từ hôm nay. */
    private Integer daysLeft;
    /** Thông tin bổ sung (vd. loại hợp đồng). */
    private String extra;
}
