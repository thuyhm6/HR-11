package com.ait.ess.dashboard.dto;

import lombok.Data;

/**
 * Tham số truy vấn cho Dashboard ESS (main_partner bản gốc).
 * cpnyId / adminID / lang do LanguageParameterInterceptor tự inject - không set ở Java.
 */
@Data
public class EssDashboardParamDto {
    /** Chế độ tra cứu Attendance Status: COOR (theo AR_SUPERVISOR_INFO) | MANAGE (theo cây phòng ban quản lý). */
    private String mode;
    /** Ngày chấm công dạng DD/MM/YYYY - dùng cho popup chi tiết bất thường. */
    private String arDateStr;
    /** Nhóm item: 21 (nghỉ phép), 31 (tăng ca), 218197 (bất thường). */
    private String itemType;
    private String itemNo;
}
