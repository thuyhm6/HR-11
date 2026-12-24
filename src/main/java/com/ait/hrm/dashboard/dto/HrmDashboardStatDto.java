package com.ait.hrm.dashboard.dto;

import lombok.Data;

/** 1 nhóm trong biểu đồ cơ cấu (phòng ban, giới tính, độ tuổi, thâm niên...). */
@Data
public class HrmDashboardStatDto {
    /** Mã nhóm (mã code/phòng ban, hoặc khóa khoảng như AGE_25_29) - null = chưa cập nhật. */
    private String code;
    /** Tên hiển thị theo ngôn ngữ đăng nhập (với nhóm khoảng thì FE tự dịch theo code). */
    private String name;
    private Integer value;
}
