package com.ait.ar.attendanceMintenance.service.impl;

import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSaveDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSearchDto;
import com.ait.ar.attendanceMintenance.mapper.ArOverTimeLimitMapper;
import com.ait.ar.attendanceMintenance.service.ArOverTimeLimitService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.interceptor.TransactionAspectSupport;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class ArOverTimeLimitServiceImpl implements ArOverTimeLimitService {

    private static final Logger log = LoggerFactory.getLogger(ArOverTimeLimitServiceImpl.class);

    @Autowired
    private ArOverTimeLimitMapper mapper;

    @Override
    public List<ArOverTimeLimitDto> getList(ArOverTimeLimitSearchDto params) {
        try {
            return mapper.selectOverTimeLimitList(params);
        } catch (Exception e) {
            log.error("Lỗi khi tải danh sách giới hạn tăng ca: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int updateList(List<ArOverTimeLimitSaveDto> items) {
        try {
            int count = 0;
            for (ArOverTimeLimitSaveDto item : items) {
                if (item.getPersonId() == null || item.getPersonId().isBlank()) {
                    continue;
                }
                item.setOtLimit(normalizeFlag(item.getOtLimit()));
                item.setOtLimit100(normalizeFlag(item.getOtLimit100()));
                count += mapper.updateOverTimeLimitByPersonId(item);
            }
            log.info("Cập nhật giới hạn tăng ca: {} dòng", count);
            return count;
        } catch (Exception e) {
            log.error("Lỗi khi cập nhật giới hạn tăng ca: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Map<String, Object> importList(List<ArOverTimeLimitSaveDto> items) {
        Map<String, Object> result = new LinkedHashMap<>();
        List<String> errors = new ArrayList<>();
        try {
            // 1. Kiểm tra dữ liệu: mã nhân viên bắt buộc, cờ khóa chỉ nhận 0/1 (hoặc để trống = không đổi).
            for (ArOverTimeLimitSaveDto item : items) {
                String rowLabel = String.valueOf(item.getRowNo() == null ? "?" : item.getRowNo());
                if (item.getEmpId() == null || item.getEmpId().isBlank()) {
                    errors.add(rowLabel + "|EMPTY_EMP");
                    continue;
                }
                if (!isValidFlag(item.getOtLimit()) || !isValidFlag(item.getOtLimit100())) {
                    errors.add(rowLabel + "|INVALID_FLAG|" + item.getEmpId());
                }
            }
            if (!errors.isEmpty()) {
                result.put("updated", 0);
                result.put("errors", errors);
                return result;
            }

            // 2. Cập nhật theo EMPID; không tìm thấy nhân viên -> lỗi, rollback toàn bộ.
            int count = 0;
            for (ArOverTimeLimitSaveDto item : items) {
                item.setOtLimit(normalizeFlag(item.getOtLimit()));
                item.setOtLimit100(normalizeFlag(item.getOtLimit100()));
                int affected = mapper.updateOverTimeLimitByEmpId(item);
                if (affected == 0) {
                    errors.add(item.getRowNo() + "|NOT_FOUND|" + item.getEmpId());
                }
                count += affected;
            }
            if (!errors.isEmpty()) {
                TransactionAspectSupport.currentTransactionStatus().setRollbackOnly();
                count = 0;
            }
            log.info("Import giới hạn tăng ca: {} dòng, {} lỗi", count, errors.size());
            result.put("updated", count);
            result.put("errors", errors);
            return result;
        } catch (Exception e) {
            log.error("Lỗi khi import giới hạn tăng ca: {}", e.getMessage(), e);
            throw e;
        }
    }

    private static boolean isValidFlag(String v) {
        String s = normalizeFlag(v);
        return s == null || "0".equals(s) || "1".equals(s);
    }

    /** '1.0' (ô số Excel) -> '1'; rỗng -> null (không cập nhật cột đó). */
    private static String normalizeFlag(String v) {
        if (v == null) return null;
        String s = v.trim();
        if (s.isEmpty()) return null;
        if (s.endsWith(".0")) s = s.substring(0, s.length() - 2);
        return s;
    }
}
