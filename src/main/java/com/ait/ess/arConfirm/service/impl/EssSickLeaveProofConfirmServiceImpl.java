package com.ait.ess.arConfirm.service.impl;

import com.ait.ess.arConfirm.dto.EssSickLeaveProofConfirmDto;
import com.ait.ess.arConfirm.mapper.EssSickLeaveProofConfirmMapper;
import com.ait.ess.arConfirm.service.EssSickLeaveProofConfirmService;
import com.ait.sy.sys.dto.DataTablesResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Collections;
import java.util.List;

@Service
public class EssSickLeaveProofConfirmServiceImpl implements EssSickLeaveProofConfirmService {

    private static final Logger log = LoggerFactory.getLogger(EssSickLeaveProofConfirmServiceImpl.class);

    @Autowired
    private EssSickLeaveProofConfirmMapper mapper;

    @Override
    public DataTablesResponse<EssSickLeaveProofConfirmDto> getPageList(EssSickLeaveProofConfirmDto dto) {
        try {
            int total = mapper.countList(dto);
            List<EssSickLeaveProofConfirmDto> data = total > 0
                    ? mapper.selectListPage(dto)
                    : Collections.emptyList();
            return new DataTablesResponse<>(dto.getDraw(), total, total, data);
        } catch (Exception e) {
            log.error("[EssSickLeaveProofConfirmService] getPageList error: {}", e.getMessage(), e);
            return new DataTablesResponse<>(dto.getDraw(), "Lỗi hệ thống khi tải danh sách xác nhận nộp giấy khám bệnh.");
        }
    }

    /** Bản gốc cập nhật toàn bộ danh sách trong 1 giao dịch - lỗi 1 đơn thì rollback tất cả. */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public int confirmProof(List<String> applyNos, String flag) {
        if (applyNos == null || applyNos.isEmpty()) {
            throw new IllegalArgumentException("Không có đơn nào được chọn.");
        }
        try {
            int count = 0;
            for (String applyNo : applyNos) {
                if (applyNo == null || applyNo.isBlank()) continue;
                count += mapper.updateProofConfirm(applyNo, flag);
            }
            log.info("[EssSickLeaveProofConfirmService] confirmProof flag={}, requested={}, updated={}",
                    flag, applyNos.size(), count);
            return count;
        } catch (Exception e) {
            log.error("[EssSickLeaveProofConfirmService] confirmProof error, applyNos={}: {}", applyNos, e.getMessage(), e);
            throw e;
        }
    }
}
