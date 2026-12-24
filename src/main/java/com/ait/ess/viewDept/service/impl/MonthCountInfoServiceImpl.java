package com.ait.ess.viewDept.service.impl;

import com.ait.ess.viewDept.dto.MonthCountInfoDto;
import com.ait.ess.viewDept.dto.MonthCountInfoEmpDto;
import com.ait.ess.viewDept.mapper.MonthCountInfoMapper;
import com.ait.ess.viewDept.service.MonthCountInfoService;
import com.ait.exception.ValidationException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.Year;
import java.util.List;
import java.util.Set;

@Service
public class MonthCountInfoServiceImpl implements MonthCountInfoService {

    private static final Logger log = LoggerFactory.getLogger(MonthCountInfoServiceImpl.class);

    private static final Set<String> VALID_TYPES = Set.of("JOIN", "LEAVE", "END");

    @Autowired
    private MonthCountInfoMapper mapper;

    @Override
    public List<MonthCountInfoDto> getMonthSummary(MonthCountInfoDto params) throws ValidationException {
        params.setYear(normalizeYear(params.getYear()));
        try {
            return mapper.selectMonthSummary(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy thống kê vào làm/nghỉ việc theo tháng (year={}): {}", params.getYear(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<MonthCountInfoEmpDto> getEmpList(MonthCountInfoEmpDto params) throws ValidationException {
        params.setYear(normalizeYear(params.getYear()));
        if (params.getMonth() != null && (params.getMonth() < 1 || params.getMonth() > 12)) {
            throw new ValidationException("MCIL_INVALID_MONTH", "Tháng không hợp lệ: " + params.getMonth());
        }
        String type = params.getType() == null ? "" : params.getType().trim().toUpperCase();
        if (!VALID_TYPES.contains(type)) {
            throw new ValidationException("MCIL_INVALID_TYPE", "Loại thống kê không hợp lệ: " + params.getType());
        }
        params.setType(type);
        try {
            return mapper.selectEmpList(params);
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách nhân viên theo tháng (year={}, month={}, type={}): {}",
                    params.getYear(), params.getMonth(), type, e.getMessage(), e);
            throw e;
        }
    }

    /** Mặc định năm hiện tại; chặn năm ngoài khoảng hợp lý để tránh TO_DATE lỗi. */
    private Integer normalizeYear(Integer year) throws ValidationException {
        if (year == null) {
            return Year.now().getValue();
        }
        if (year < 1900 || year > 2999) {
            throw new ValidationException("MCIL_INVALID_YEAR", "Năm không hợp lệ: " + year);
        }
        return year;
    }
}
