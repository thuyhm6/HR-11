package com.ait.hrm.empinfo.service;

import com.ait.hrm.empinfo.model.HrCompliance;

import java.util.List;

public interface HrComplianceService {

    List<HrCompliance> searchCompliance(String keyword, String complianceContent, String year);

    /** Thêm mới (complianceNo = null) hoặc cập nhật. */
    void saveCompliance(HrCompliance info);

    void deleteCompliance(Long complianceNo);
}
