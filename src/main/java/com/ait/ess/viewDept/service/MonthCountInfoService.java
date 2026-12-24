package com.ait.ess.viewDept.service;

import com.ait.ess.viewDept.dto.MonthCountInfoDto;
import com.ait.ess.viewDept.dto.MonthCountInfoEmpDto;
import com.ait.exception.ValidationException;

import java.util.List;

public interface MonthCountInfoService {

    List<MonthCountInfoDto> getMonthSummary(MonthCountInfoDto params) throws ValidationException;

    List<MonthCountInfoEmpDto> getEmpList(MonthCountInfoEmpDto params) throws ValidationException;
}
