package com.ait.hrm.approve.service;

import com.ait.hrm.approve.dto.HrmManageCountInfoDto;
import com.ait.hrm.approve.dto.HrmManageCountInfoSearchDto;

import java.util.List;

/** Trang HR "Quản lý thống kê nhân sự" (/hrm/approve/ManageCountInfoList). */
public interface HrmManageCountInfoService {

    int countEmployee(HrmManageCountInfoSearchDto params);

    /** Danh sách 1 trang (start/length). */
    List<HrmManageCountInfoDto> getEmployeePage(HrmManageCountInfoSearchDto params);

    /** Toàn bộ danh sách theo điều kiện lọc - dùng cho xuất Excel. */
    List<HrmManageCountInfoDto> getEmployeeAll(HrmManageCountInfoSearchDto params);
}
