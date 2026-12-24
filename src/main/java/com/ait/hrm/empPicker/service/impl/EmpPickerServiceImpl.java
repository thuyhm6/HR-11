package com.ait.hrm.empPicker.service.impl;

import com.ait.exception.BusinessException;
import com.ait.hrm.empPicker.dto.EmpPickerDto;
import com.ait.hrm.empPicker.dto.EmpPickerSearchDto;
import com.ait.hrm.empPicker.mapper.EmpPickerMapper;
import com.ait.hrm.empPicker.service.EmpPickerService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;

/**
 * Popup tìm nhân viên dùng chung cho mọi ô "Mã nhân viên/Họ tên" (component app-emp-keyword-input).
 * Mặc định loại tài khoản admin (EMPID 111111xx); chỉ module Cài đặt hệ thống truyền includeAdmin=true.
 */
@Service
public class EmpPickerServiceImpl implements EmpPickerService {
    private static final Logger log = LoggerFactory.getLogger(EmpPickerServiceImpl.class);

    /** Giới hạn số dòng trả về để tránh tải toàn bộ nhân viên khi không nhập điều kiện. */
    private static final int MAX_ROWS = 500;

    @Autowired
    private EmpPickerMapper mapper;

    @Override
    @Transactional(readOnly = true, rollbackFor = Exception.class)
    public List<EmpPickerDto> searchEmployees(EmpPickerSearchDto search) throws BusinessException {
        log.info("searchEmployees - keyword={}, deptNo={}, empOffice={}, includeAdmin={}",
                search.getKeyword(), search.getDeptNo(), search.getEmpOffice(), search.isIncludeAdmin());
        try {
            search.setKeyword(StringUtils.hasText(search.getKeyword()) ? search.getKeyword().trim() : null);
            search.setDeptNo(StringUtils.hasText(search.getDeptNo()) ? search.getDeptNo().trim() : null);
            search.setEmpOffice(StringUtils.hasText(search.getEmpOffice()) ? search.getEmpOffice().trim() : null);
            search.setMaxRows(MAX_ROWS);
            List<EmpPickerDto> rows = mapper.searchEmployees(search);
            log.info("searchEmployees - found {} rows", rows.size());
            return rows;
        } catch (Exception e) {
            log.error("searchEmployees failed - keyword={}: {}", search.getKeyword(), e.getMessage(), e);
            throw new BusinessException("EMP_PICKER_SEARCH", "common.loadFail", e);
        }
    }
}
