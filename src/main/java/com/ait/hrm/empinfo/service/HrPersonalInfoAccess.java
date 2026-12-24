package com.ait.hrm.empinfo.service;

import com.ait.sy.syRole.model.SyUser;
import com.ait.sy.sys.service.HrAuthenticationService.HrUserInfo;
import com.ait.sy.sys.service.PermissionService;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.util.Set;

/**
 * Phân quyền của trang Tổng hợp thông tin nhân viên - giữ đúng quy tắc bản gốc (dự án HTSV):
 * <ul>
 *   <li>Xem: SY_USER.SPECIAL_PARAM = 'general' chỉ xem được chính mình, loại khác xem được nhân viên trong công ty
 *       (điều kiện specialParam của getPersonalInfoByPidNew).</li>
 *   <li>Sửa: chỉ user thuộc nhóm quyền super.user / super.hr.user / profile.user (authority.properties bản gốc).</li>
 * </ul>
 */
@Component
public class HrPersonalInfoAccess {

    private static final String SPECIAL_PARAM_GENERAL = "general";

    /** ROLE_GROUP_ID: super.user, super.hr.user, profile.user. */
    private static final Set<String> EDITOR_ROLE_GROUP_IDS = Set.of("00001", "14014354", "90000420");

    @Autowired
    private PermissionService permissionService;

    public boolean canView(String personId) {
        SyUser user = currentUser();
        if (user == null) {
            return false;
        }
        return !SPECIAL_PARAM_GENERAL.equalsIgnoreCase(user.getSpecialParam()) || personId.equals(user.getPersonId());
    }

    public boolean canEdit(String personId) {
        SyUser user = currentUser();
        return user != null && canView(personId)
                && permissionService.getUserRoleGroups(user.getUserNo()).stream()
                        .anyMatch(g -> g.getRoleGroupId() != null && EDITOR_ROLE_GROUP_IDS.contains(g.getRoleGroupId()));
    }

    public void requireView(String personId) {
        if (!canView(personId)) {
            throw new AccessDeniedException("Không có quyền xem nhân viên personId=" + personId);
        }
    }

    public void requireEdit(String personId) {
        if (!canEdit(personId)) {
            throw new AccessDeniedException("Không có quyền sửa nhân viên personId=" + personId);
        }
    }

    private SyUser currentUser() {
        if (!(RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs)) {
            return null;
        }
        HttpSession session = attrs.getRequest().getSession(false);
        return session != null && session.getAttribute("currentHrUser") instanceof HrUserInfo user
                ? user.getSyUser() : null;
    }
}
