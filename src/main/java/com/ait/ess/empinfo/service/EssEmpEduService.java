package com.ait.ess.empinfo.service;

import com.ait.ess.empinfo.dto.EssEmpEduDto;

import java.util.List;

/** Thông tin đào tạo cá nhân (ESS) của nhân viên đang đăng nhập. */
public interface EssEmpEduService {

    EssEmpEduDto.Employee getEmployee();

    List<EssEmpEduDto.Training> getTrainingList();
}
