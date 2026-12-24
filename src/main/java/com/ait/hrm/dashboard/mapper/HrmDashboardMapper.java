package com.ait.hrm.dashboard.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;

import com.ait.hrm.dashboard.dto.HrmDashboardEmpDto;
import com.ait.hrm.dashboard.dto.HrmDashboardKpiDto;
import com.ait.hrm.dashboard.dto.HrmDashboardParamDto;
import com.ait.hrm.dashboard.dto.HrmDashboardStatDto;
import com.ait.hrm.dashboard.dto.HrmDashboardTrendDto;

/**
 * SQL thống kê cho Dashboard HR Management System (HrmDashboardMapper.xml).
 * cpnyId / lang do LanguageParameterInterceptor tự inject.
 */
@Mapper
public interface HrmDashboardMapper {

    HrmDashboardKpiDto selectKpi(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByDept(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByGender(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByAge(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByTenure(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByEmpType(HrmDashboardParamDto param);

    List<HrmDashboardStatDto> selectByDegree(HrmDashboardParamDto param);

    List<HrmDashboardTrendDto> selectAttendanceTrend(HrmDashboardParamDto param);

    List<HrmDashboardEmpDto> selectExpiringContracts(HrmDashboardParamDto param);

    List<HrmDashboardEmpDto> selectProbationEnding(HrmDashboardParamDto param);

    List<HrmDashboardEmpDto> selectBirthdays(HrmDashboardParamDto param);
}
