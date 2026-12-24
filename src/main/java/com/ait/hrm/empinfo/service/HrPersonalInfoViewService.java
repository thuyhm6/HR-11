package com.ait.hrm.empinfo.service;

import com.ait.hrm.empinfo.dto.PersonalInfoViewDto;

import java.util.Map;

/**
 * Trang Tổng hợp thông tin nhân viên (Angular /view-personal-info) - bản gốc hrm/empinfo/viewPersonalInfo (HTSV).
 * Dữ liệu chia theo tab giống trang gốc, frontend chỉ tải tab khi người dùng mở tab đó.
 */
public interface HrPersonalInfoViewService {

    /** Mã tab hợp lệ - trùng với tab của trang gốc (menuThirdList, đã bỏ tab "Thông tin đánh giá" bị ẩn). */
    String TAB_BASIC = "basic";
    String TAB_WORK = "work";
    String TAB_ABILITY = "ability";
    String TAB_REWARD = "reward";
    String TAB_SPECIAL = "special";
    String TAB_DOCUMENT = "document";

    /**
     * Thông tin đầu trang + thông tin cá nhân. Cả 2 method ném AccessDeniedException nếu user không có quyền xem
     * (xem HrPersonalInfoAccess).
     * @return null nếu không tìm thấy nhân viên trong công ty hiện tại
     */
    PersonalInfoViewDto.Info getInfo(String personId);

    /**
     * Dữ liệu các bảng con của 1 tab.
     * @throws IllegalArgumentException nếu mã tab không hợp lệ
     */
    Map<String, Object> getTabData(String personId, String tab);
}
