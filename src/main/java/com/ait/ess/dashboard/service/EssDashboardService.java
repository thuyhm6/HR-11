package com.ait.ess.dashboard.service;

import java.util.List;

import com.ait.ess.dashboard.dto.EssDashboardAbnormalDetailDto;
import com.ait.ess.dashboard.dto.EssDashboardHomeDto;
import com.ait.ess.dashboard.dto.EssDashboardParamDto;

/** Trang chủ ESS - port main_partner.jsp (Hanwha_HTSV). */
public interface EssDashboardService {

    String ROLE_MY_HOME = "MyHome";
    String ROLE_COORDINATOR = "Coordinator";
    String ROLE_MANAGEMENT = "Management";

    /** Các vai trò user hiện tại được xem trên trang chủ (MyHome luôn có). */
    List<String> getAvailableRoles();

    /** Dữ liệu trang chủ theo vai trò (giống nhánh defaultRoleGroupName ở LoginCtroller bản gốc). */
    EssDashboardHomeDto getHome(String role);

    /** Popup chi tiết NV bất thường / nghỉ phép / tăng ca của Management. */
    List<EssDashboardAbnormalDetailDto> getAbnormalDetail(EssDashboardParamDto param);
}
