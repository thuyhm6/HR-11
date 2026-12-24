package com.ait.hrm.empinfo.service.impl;

import com.ait.hrm.empinfo.mapper.HrComplianceMapper;
import com.ait.hrm.empinfo.model.HrCompliance;
import com.ait.hrm.empinfo.service.HrComplianceService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class HrComplianceServiceImpl implements HrComplianceService {

    private static final Logger log = LoggerFactory.getLogger(HrComplianceServiceImpl.class);

    @Autowired
    private HrComplianceMapper mapper;

    @Override
    @Transactional(readOnly = true)
    public List<HrCompliance> searchCompliance(String keyword, String complianceContent, String year) {
        log.info("searchCompliance - keyword={}, content={}, year={}", keyword, complianceContent, year);
        try {
            return mapper.searchCompliance(keyword, complianceContent, year);
        } catch (Exception e) {
            log.error("Lỗi searchCompliance: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveCompliance(HrCompliance info) {
        boolean isNew = info.getComplianceNo() == null;
        log.info("saveCompliance - complianceNo={}, personId={}", info.getComplianceNo(), info.getPersonId());
        try {
            int affected = isNew ? mapper.insert(info) : mapper.update(info);
            if (affected == 0) {
                throw new IllegalStateException("Không có bản ghi nào được lưu");
            }
        } catch (Exception e) {
            log.error("Lỗi saveCompliance complianceNo={}: {}", info.getComplianceNo(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteCompliance(Long complianceNo) {
        log.info("deleteCompliance - complianceNo={}", complianceNo);
        try {
            if (mapper.delete(complianceNo) == 0) {
                throw new IllegalStateException("Không tìm thấy bản ghi cần xóa");
            }
        } catch (Exception e) {
            log.error("Lỗi deleteCompliance complianceNo={}: {}", complianceNo, e.getMessage(), e);
            throw e;
        }
    }
}
