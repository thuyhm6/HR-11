package com.ait.hrm.dashboard.service.impl;

import java.util.function.Consumer;
import java.util.function.Supplier;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.ait.hrm.dashboard.dto.HrmDashboardParamDto;
import com.ait.hrm.dashboard.dto.HrmDashboardSummaryDto;
import com.ait.hrm.dashboard.mapper.HrmDashboardMapper;
import com.ait.hrm.dashboard.service.HrmDashboardService;

@Service
public class HrmDashboardServiceImpl implements HrmDashboardService {

    private static final Logger log = LoggerFactory.getLogger(HrmDashboardServiceImpl.class);

    /** Số dòng tối đa của mỗi danh sách cảnh báo trên dashboard. */
    private static final int MAX_ROWS = 50;

    @Autowired
    private HrmDashboardMapper mapper;

    @Override
    @Transactional(readOnly = true)
    public HrmDashboardSummaryDto getSummary(int contractDays, int probationDays, int trendDays) {
        HrmDashboardParamDto param = new HrmDashboardParamDto();
        param.setContractDays(contractDays);
        param.setProbationDays(probationDays);
        param.setTrendDays(trendDays);
        param.setMaxRows(MAX_ROWS);

        HrmDashboardSummaryDto result = new HrmDashboardSummaryDto();
        result.setContractDays(contractDays);
        result.setProbationDays(probationDays);
        result.setTrendDays(trendDays);

        // Mỗi khối số liệu tải độc lập: 1 câu SQL lỗi chỉ làm trống khối đó (đã ghi log),
        // không làm hỏng cả dashboard.
        load("kpi", () -> mapper.selectKpi(param), v -> { if (v != null) result.setKpi(v); });
        load("byDept", () -> mapper.selectByDept(param), result::setByDept);
        load("byGender", () -> mapper.selectByGender(param), result::setByGender);
        load("byAge", () -> mapper.selectByAge(param), result::setByAge);
        load("byTenure", () -> mapper.selectByTenure(param), result::setByTenure);
        load("byEmpType", () -> mapper.selectByEmpType(param), result::setByEmpType);
        load("byDegree", () -> mapper.selectByDegree(param), result::setByDegree);
        load("attendanceTrend", () -> mapper.selectAttendanceTrend(param), result::setAttendanceTrend);
        load("expiringContracts", () -> mapper.selectExpiringContracts(param), result::setExpiringContracts);
        load("probationEnding", () -> mapper.selectProbationEnding(param), result::setProbationEnding);
        load("birthdays", () -> mapper.selectBirthdays(param), result::setBirthdays);
        return result;
    }

    private <T> void load(String section, Supplier<T> query, Consumer<T> setter) {
        try {
            T value = query.get();
            if (value != null) {
                setter.accept(value);
            }
        } catch (Exception e) {
            log.error("Lỗi tải dữ liệu dashboard HRM [{}]: {}", section, e.getMessage(), e);
        }
    }
}
