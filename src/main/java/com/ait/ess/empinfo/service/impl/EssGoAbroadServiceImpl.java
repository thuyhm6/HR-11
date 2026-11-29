package com.ait.ess.empinfo.service.impl;

import com.ait.ess.empinfo.dto.EssGoAbroadDto;
import com.ait.ess.empinfo.dto.EssGoAbroadRegisterDto;
import com.ait.ess.empinfo.mapper.EssGoAbroadMapper;
import com.ait.ess.empinfo.service.EssGoAbroadService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class EssGoAbroadServiceImpl implements EssGoAbroadService {

    private static final Logger log = LoggerFactory.getLogger(EssGoAbroadServiceImpl.class);

    @Autowired
    private EssGoAbroadMapper mapper;

    @Override
    public List<EssGoAbroadRegisterDto> getRegisterList() {
        try {
            return mapper.selectRegisterList();
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách đợt quyết định tăng lương ESS: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public EssGoAbroadDto getGoAbroadDetail(String seq) {
        try {
            // Giống EssEmpInfoSerImpl.getGoAbroadList bản gốc: chỉ cho xem các đợt thuộc về chính
            // nhân viên đang đăng nhập; không truyền seq thì lấy đợt mới nhất.
            List<EssGoAbroadRegisterDto> registers = mapper.selectRegisterList();
            if (registers == null || registers.isEmpty()) {
                return null;
            }
            String targetSeq;
            if (seq == null || seq.isBlank()) {
                targetSeq = registers.get(0).getSeq();
            } else {
                targetSeq = registers.stream()
                        .map(EssGoAbroadRegisterDto::getSeq)
                        .filter(seq.trim()::equals)
                        .findFirst()
                        .orElse(null);
                if (targetSeq == null) {
                    return null;
                }
            }
            return mapper.selectGoAbroadDetail(targetSeq);
        } catch (Exception e) {
            log.error("Lỗi lấy thông báo tăng lương ESS seq={}: {}", seq, e.getMessage(), e);
            throw e;
        }
    }
}
