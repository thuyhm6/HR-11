package com.ait.ess.empinfo.service.impl;

import com.ait.ess.empinfo.dto.EssEmpEduDto;
import com.ait.ess.empinfo.mapper.EssEmpEduMapper;
import com.ait.ess.empinfo.service.EssEmpEduService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class EssEmpEduServiceImpl implements EssEmpEduService {

    private static final Logger log = LoggerFactory.getLogger(EssEmpEduServiceImpl.class);

    @Autowired
    private EssEmpEduMapper mapper;

    @Override
    public EssEmpEduDto.Employee getEmployee() {
        try {
            return mapper.selectEmployee();
        } catch (Exception e) {
            log.error("Lỗi lấy thông tin nhân viên (ESS đào tạo): {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public List<EssEmpEduDto.Training> getTrainingList() {
        try {
            List<EssEmpEduDto.Training> list = mapper.selectTrainingList();
            log.debug("getTrainingList - {} dòng", list == null ? 0 : list.size());
            return list;
        } catch (Exception e) {
            log.error("Lỗi lấy danh sách đào tạo cá nhân (ESS): {}", e.getMessage(), e);
            throw e;
        }
    }
}
