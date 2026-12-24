package com.ait.ess.dashboard.service.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.ait.ess.dashboard.dto.EssDashboardAbnormalDetailDto;
import com.ait.ess.dashboard.dto.EssDashboardAttExDto;
import com.ait.ess.dashboard.dto.EssDashboardHomeDto;
import com.ait.ess.dashboard.dto.EssDashboardParamDto;
import com.ait.ess.dashboard.mapper.EssDashboardMapper;
import com.ait.ess.dashboard.service.EssDashboardService;

@Service
public class EssDashboardServiceImpl implements EssDashboardService {

    private static final Logger log = LoggerFactory.getLogger(EssDashboardServiceImpl.class);

    /** Số dòng tối đa mỗi khối - giống JSP gốc (Attendance Status: i.count lt 7, Approval: end="5"). */
    private static final int MAX_ATT_ROWS = 6;
    private static final int MAX_APPLY_ROWS = 6;

    @Autowired
    private EssDashboardMapper mapper;

    @Override
    public List<String> getAvailableRoles() {
        List<String> roles = new ArrayList<>();
        roles.add(ROLE_MY_HOME);
        try {
            EssDashboardParamDto param = new EssDashboardParamDto();
            if (mapper.countSupervisorDept(param) > 0) {
                roles.add(ROLE_COORDINATOR);
            }
            if (mapper.countManagedDept(param) > 0) {
                roles.add(ROLE_MANAGEMENT);
            }
        } catch (Exception e) {
            // Không chặn trang chủ - lỗi kiểm tra quyền thì chỉ giữ vai trò MyHome
            log.error("Lỗi xác định vai trò trang chủ ESS: {}", e.getMessage(), e);
        }
        return roles;
    }

    @Override
    public EssDashboardHomeDto getHome(String role) {
        String safeRole = normalizeRole(role);
        EssDashboardHomeDto home = new EssDashboardHomeDto();
        home.setRole(safeRole);
        EssDashboardParamDto param = new EssDashboardParamDto();

        try {
            switch (safeRole) {
                case ROLE_COORDINATOR -> {
                    param.setMode("COOR");
                    home.setAttendanceStatus(limit(mapper.selectAttendanceExCoor(param), MAX_ATT_ROWS));
                    // Bản gốc đã tắt viewApplyListCoor (HMT_20230424 - dữ liệu quá nặng) nên khối
                    // Approval Status của Coordinator luôn rỗng - giữ nguyên hành vi.
                }
                case ROLE_MANAGEMENT -> {
                    param.setMode("MANAGE");
                    List<EssDashboardAttExDto> att = new ArrayList<>(
                            limit(mapper.selectAttendanceExCoor(param), MAX_ATT_ROWS));
                    att.forEach(r -> r.setItemType("218197"));
                    // Chỉ lấy dòng đầu tiên của nghỉ phép / tăng ca ngày hôm trước ([0] trong JSP gốc)
                    List<EssDashboardAttExDto> leave = mapper.selectAttendanceManagement(param);
                    if (leave != null && !leave.isEmpty()) {
                        leave.get(0).setItemType("21");
                        att.add(leave.get(0));
                    }
                    List<EssDashboardAttExDto> ot = mapper.selectOtManagement(param);
                    if (ot != null && !ot.isEmpty()) {
                        ot.get(0).setItemType("31");
                        att.add(ot.get(0));
                    }
                    home.setAttendanceStatus(att);
                    home.setApprovalManage(limit(mapper.selectApprovalInfo(param), MAX_APPLY_ROWS));
                }
                default -> {
                    home.setAttendanceStatus(limit(mapper.selectAttendanceEx(param), MAX_ATT_ROWS));
                    home.setApprovalStatus(limit(mapper.selectApplyList(param), MAX_APPLY_ROWS));
                }
            }
        } catch (Exception e) {
            log.error("Lỗi tải dữ liệu trang chủ ESS (role={}): {}", safeRole, e.getMessage(), e);
            throw new RuntimeException("Không tải được dữ liệu trang chủ: " + e.getMessage(), e);
        }

        try {
            home.setNotices(mapper.selectNoticeList(param));
        } catch (Exception e) {
            // Bảng NOTICE_INFO / HR_ACTIVITY_INFO có thể chưa có ở DB mới - không chặn các khối khác
            log.error("Lỗi tải danh sách thông báo trang chủ ESS: {}", e.getMessage(), e);
        }
        return home;
    }

    @Override
    public List<EssDashboardAbnormalDetailDto> getAbnormalDetail(EssDashboardParamDto param) {
        try {
            if (!getAvailableRoles().contains(ROLE_MANAGEMENT)) {
                return new ArrayList<>();
            }
            return mapper.selectAbnormalDetail(param);
        } catch (Exception e) {
            log.error("Lỗi tải chi tiết bất thường trang chủ ESS: {}", e.getMessage(), e);
            throw new RuntimeException("Không tải được dữ liệu chi tiết: " + e.getMessage(), e);
        }
    }

    /** Chỉ chấp nhận vai trò user thực sự có - tránh gọi API với role không được phép. */
    private String normalizeRole(String role) {
        if (role == null || ROLE_MY_HOME.equals(role)) {
            return ROLE_MY_HOME;
        }
        return getAvailableRoles().contains(role) ? role : ROLE_MY_HOME;
    }

    private static <T> List<T> limit(List<T> list, int max) {
        if (list == null) {
            return new ArrayList<>();
        }
        return list.size() > max ? new ArrayList<>(list.subList(0, max)) : list;
    }
}
