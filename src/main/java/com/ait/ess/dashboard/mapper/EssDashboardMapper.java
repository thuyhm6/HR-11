package com.ait.ess.dashboard.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;

import com.ait.ess.dashboard.dto.EssDashboardAbnormalDetailDto;
import com.ait.ess.dashboard.dto.EssDashboardApplyDto;
import com.ait.ess.dashboard.dto.EssDashboardApprovalDto;
import com.ait.ess.dashboard.dto.EssDashboardAttExDto;
import com.ait.ess.dashboard.dto.EssDashboardNoticeDto;
import com.ait.ess.dashboard.dto.EssDashboardParamDto;

/**
 * Port các câu SQL trang chủ partner (sqlLogin.xml bản gốc HTSV) - main_partner.jsp.
 * cpnyId / adminID / lang do LanguageParameterInterceptor tự inject.
 */
@Mapper
public interface EssDashboardMapper {

    /** User có được phân công điều phối (AR_SUPERVISOR_INFO) không - quyết định vai trò Coordinator. */
    int countSupervisorDept(EssDashboardParamDto param);

    /** User có là trưởng phòng (HR_DEPARTMENT.MANAGER_EMP_ID) không - quyết định vai trò Management. */
    int countManagedDept(EssDashboardParamDto param);

    /** MyHome: chấm công bất thường của bản thân 30 ngày gần nhất (viewAttendanceEx). */
    List<EssDashboardAttExDto> selectAttendanceEx(EssDashboardParamDto param);

    /** Coordinator / Management: số NV bất thường theo ngày + item 7 ngày gần nhất (viewAttendanceExCoor). */
    List<EssDashboardAttExDto> selectAttendanceExCoor(EssDashboardParamDto param);

    /** Management: số NV nghỉ phép ngày hôm trước (viewAttendanceManagement). */
    List<EssDashboardAttExDto> selectAttendanceManagement(EssDashboardParamDto param);

    /** Management: số NV tăng ca ngày hôm trước (viewOTManagement). */
    List<EssDashboardAttExDto> selectOtManagement(EssDashboardParamDto param);

    /** MyHome: đơn nghỉ phép / tăng ca / bất thường của bản thân 30 ngày gần nhất (viewApplyList). */
    List<EssDashboardApplyDto> selectApplyList(EssDashboardParamDto param);

    /** Management: đơn đang chờ mình duyệt (viewApprovalInfo). */
    List<EssDashboardApprovalDto> selectApprovalInfo(EssDashboardParamDto param);

    /** Thông báo còn hiệu lực (getNoticeList). */
    List<EssDashboardNoticeDto> selectNoticeList(EssDashboardParamDto param);

    /** Popup chi tiết NV theo ngày / nhóm item thuộc cây phòng ban quản lý (viewAbnormalDetailInfo). */
    List<EssDashboardAbnormalDetailDto> selectAbnormalDetail(EssDashboardParamDto param);
}
