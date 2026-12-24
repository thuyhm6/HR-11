package com.ait.hrm.approve.service.impl;

import com.ait.hrm.approve.dto.HrmManageCountInfoDto;
import com.ait.hrm.approve.dto.HrmManageCountInfoSearchDto;
import com.ait.hrm.approve.mapper.HrmManageCountInfoMapper;
import com.ait.hrm.approve.service.HrmManageCountInfoService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Set;

@Service
public class HrmManageCountInfoServiceImpl implements HrmManageCountInfoService {

    private static final Logger log = LoggerFactory.getLogger(HrmManageCountInfoServiceImpl.class);

    /** Giới hạn số dòng 1 trang (tránh client gửi length quá lớn). */
    private static final int MAX_PAGE_SIZE = 500;

    /**
     * Danh sách key cột chọn thêm hợp lệ - phải khớp với các nhánh &lt;if test="extraColumns.contains(...)"&gt;
     * trong HrmManageCountInfoMapper.xml và EXTRA_COLUMN_DEFS phía Angular.
     */
    public static final Set<String> EXTRA_COLUMNS = Set.of(
            // HR_EMPLOYEE
            "englishName", "deptName", "postFamilyName", "positionName", "empTypeName", "empOfficeName",
            "mainBusinessName", "costCenterName", "shiftName", "dateGroupEntry", "endProbationDate", "seniority",
            // HR_PERSONAL_INFO
            "sexName", "dob", "age", "idcardNo", "idcardStartDate", "issuingAuthority", "nationalityName",
            "nationName", "religion", "origin", "regPlace", "maritalStatusName", "cellphone", "homePhone",
            "email", "emailSecond",
            // HR_EDUCATION
            "degreeName", "institutionName", "subject", "graduationDate",
            // HR_ADDRESS_MATTERS
            "currentAddress", "permanentAddress",
            // HR_EMERGENCY_ADDRESS
            "emerName", "emerRelation", "emerPhone", "emerAddress",
            // HR_FAMILY
            "familyCount", "familyMembers",
            // HR_CONTRACT
            "contractStartDate", "contractEndDate");

    @Autowired
    private HrmManageCountInfoMapper mapper;

    @Override
    public int countEmployee(HrmManageCountInfoSearchDto params) {
        try {
            return mapper.countEmployee(params);
        } catch (Exception e) {
            log.error("Lỗi đếm danh sách thống kê nhân sự: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<HrmManageCountInfoDto> getEmployeePage(HrmManageCountInfoSearchDto params) {
        try {
            sanitizeExtraColumns(params);
            params.setStart(Math.max(params.getStart(), 0));
            int length = params.getLength();
            params.setLength(length <= 0 ? 20 : Math.min(length, MAX_PAGE_SIZE));
            return mapper.selectEmployeePage(params);
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách thống kê nhân sự: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<HrmManageCountInfoDto> getEmployeeAll(HrmManageCountInfoSearchDto params) {
        try {
            sanitizeExtraColumns(params);
            params.setStart(0);
            params.setLength(0); // length <= 0 => mapper bỏ phân trang
            List<HrmManageCountInfoDto> list = mapper.selectEmployeePage(params);
            log.info("Xuất Excel thống kê nhân sự: {} dòng, {} cột chọn thêm", list.size(), params.getExtraColumns().size());
            return list;
        } catch (Exception e) {
            log.error("Lỗi lấy dữ liệu xuất Excel thống kê nhân sự: {}", e.getMessage(), e);
            throw e;
        }
    }

    /** Chỉ giữ các key cột hợp lệ (whitelist), bỏ trùng. */
    private void sanitizeExtraColumns(HrmManageCountInfoSearchDto params) {
        List<String> cleaned = new ArrayList<>();
        if (params.getExtraColumns() != null) {
            for (String col : params.getExtraColumns()) {
                String key = col == null ? null : col.trim();
                if (key != null && EXTRA_COLUMNS.contains(key) && !cleaned.contains(key)) {
                    cleaned.add(key);
                }
            }
        }
        params.setExtraColumns(cleaned);
    }
}
