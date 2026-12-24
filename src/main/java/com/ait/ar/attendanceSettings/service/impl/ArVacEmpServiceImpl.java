package com.ait.ar.attendanceSettings.service.impl;

import com.ait.ar.attendanceSettings.dto.ArVacEmpDto;
import com.ait.ar.attendanceSettings.mapper.ArVacEmpMapper;
import com.ait.ar.attendanceSettings.service.ArVacEmpService;
import com.ait.exception.BusinessException;
import com.ait.util.I18nUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

/**
 * Quản lý sử dụng phép năm - chuyển đổi từ CompanyCalendarSerImp (viewVacEmpList / saveEmpVacInfo /
 * executeVacClear) của Hanwha_HTSV.
 */
@Service
public class ArVacEmpServiceImpl implements ArVacEmpService {

    private static final Logger log = LoggerFactory.getLogger(ArVacEmpServiceImpl.class);

    @Autowired
    private ArVacEmpMapper arVacEmpMapper;

    @Override
    public List<ArVacEmpDto> getVacEmpList(ArVacEmpDto params) {
        ArVacEmpDto safeParams = params == null ? new ArVacEmpDto() : params;
        try {
            if (isBlank(safeParams.getYear())) {
                safeParams.setYear(String.valueOf(LocalDate.now().getYear()));
            }
            return arVacEmpMapper.selectVacEmpList(safeParams);
        } catch (Exception e) {
            log.error("Lỗi khi lấy danh sách phép năm (year={}): {}", safeParams.getYear(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int saveEmpVacInfo(List<ArVacEmpDto> rows) {
        if (rows == null || rows.isEmpty()) {
            return 0;
        }
        try {
            int count = 0;
            for (ArVacEmpDto row : rows) {
                if (row == null || isBlank(row.getVacationNo())) {
                    continue;
                }
                count += arVacEmpMapper.updateEmpVacInfo(row);
            }
            log.info("Đã lưu thông tin phép năm: {} dòng", count);
            return count;
        } catch (Exception e) {
            log.error("Lỗi khi lưu thông tin phép năm: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void executeVacClear(ArVacEmpDto params) throws BusinessException {
        if (params == null || isBlank(params.getPayScheduleNo())) {
            throw new BusinessException("VAC_CLEAR_NO_PAY_SCHEDULE",
                    I18nUtil.getMessage("ar.viewVacClearInfo.QINGXUANZEZHIFUJIHUA.b"));
        }
        // Bản gốc kiểm tra ở JS: chỉ thanh toán cho năm hiện tại và trong tháng 1, 2 - kiểm tra lại ở server.
        LocalDate today = LocalDate.now();
        String currentYear = String.valueOf(today.getYear());
        if (isBlank(params.getClearYear())) {
            params.setClearYear(currentYear);
        }
        if (!currentYear.equals(params.getClearYear())) {
            throw new BusinessException("VAC_CLEAR_INVALID_YEAR",
                    I18nUtil.getMessage("alert.message.QINGXUANZEDANGQIANNIAN.b"));
        }
        if (today.getMonthValue() > 2) {
            throw new BusinessException("VAC_CLEAR_INVALID_MONTH",
                    I18nUtil.getMessage("alert.message.QINGSUANZHINENGZAIYIERYUEFEN.b"));
        }
        try {
            int inserted = arVacEmpMapper.insertVacClearIntoPaParamData(params);
            int updated = arVacEmpMapper.updateVacEmpAfterClear(params);
            log.info("Thanh toán phép năm {} (payScheduleNo={}): insert PA_PARAM_DATA {} dòng, cập nhật AR_VAC_EMP {} dòng",
                    params.getClearYear(), params.getPayScheduleNo(), inserted, updated);
        } catch (Exception e) {
            log.error("Lỗi khi thanh toán phép năm (payScheduleNo={}): {}",
                    params == null ? null : params.getPayScheduleNo(), e.getMessage(), e);
            throw e;
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
