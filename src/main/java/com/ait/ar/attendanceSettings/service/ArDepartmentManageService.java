package com.ait.ar.attendanceSettings.service;

import com.ait.ar.attendanceSettings.dto.ArDepartmentManageDto;
import com.ait.ar.attendanceSettings.dto.ArDepartmentManageRangeDto;
import com.ait.ar.attendanceSettings.model.ArDepartmentManage;
import com.ait.exception.ValidationException;
import jakarta.servlet.http.HttpServletRequest;
import java.util.List;

public interface ArDepartmentManageService {
    List<ArDepartmentManageDto> getDepartmentManageList(String lockDate, String deptNo, HttpServletRequest request);

    void saveDepartmentManage(List<ArDepartmentManage> locks, HttpServletRequest request);

    /** Mở/đóng xin phép cho nhiều phòng ban trong khoảng ngày, chỉ cập nhật các cờ khác null. */
    void saveDepartmentManageRange(ArDepartmentManageRangeDto dto) throws ValidationException;
}
