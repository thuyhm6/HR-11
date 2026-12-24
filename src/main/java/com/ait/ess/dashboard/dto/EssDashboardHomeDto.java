package com.ait.ess.dashboard.dto;

import java.util.ArrayList;
import java.util.List;

import lombok.Data;

/** Toàn bộ dữ liệu trang chủ ESS theo 1 vai trò (MyHome / Coordinator / Management). */
@Data
public class EssDashboardHomeDto {
    private String role;
    private String cpnyId;
    private List<EssDashboardAttExDto> attendanceStatus = new ArrayList<>();
    private List<EssDashboardApplyDto> approvalStatus = new ArrayList<>();
    private List<EssDashboardApprovalDto> approvalManage = new ArrayList<>();
    private List<EssDashboardNoticeDto> notices = new ArrayList<>();
}
