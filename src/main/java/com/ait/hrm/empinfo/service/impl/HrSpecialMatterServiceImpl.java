package com.ait.hrm.empinfo.service.impl;

import com.ait.hrm.empinfo.dto.HrSpecialMatterSearch;
import com.ait.hrm.empinfo.mapper.HrSpecialMatterMapper;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.hrm.empinfo.service.HrSpecialMatterService;
import com.ait.sy.sys.dto.DataTablesResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class HrSpecialMatterServiceImpl implements HrSpecialMatterService {

    private static final Logger log = LoggerFactory.getLogger(HrSpecialMatterServiceImpl.class);

    /** Giới hạn phần tử mệnh đề IN của Oracle. */
    private static final int IN_LIMIT = 1000;

    @Autowired
    private HrSpecialMatterMapper hrSpecialMatterMapper;

    @Override
    @Transactional(readOnly = true)
    public DataTablesResponse<HrSpecialMatter> getPage(HrSpecialMatterSearch search) {
        log.info("Tìm hạng mục đặc biệt: {}", search);
        try {
            long total = hrSpecialMatterMapper.countSpecialMatter(search);
            List<HrSpecialMatter> rows = total == 0 ? List.of() : hrSpecialMatterMapper.selectSpecialMatterPage(search);
            return new DataTablesResponse<>(search.getDraw(), total, total, rows);
        } catch (Exception e) {
            log.error("Lỗi tìm hạng mục đặc biệt: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<HrSpecialMatter> getByPersonId(String personId) {
        try {
            return hrSpecialMatterMapper.searchByPersonId(personId);
        } catch (Exception e) {
            log.error("Lỗi lấy hạng mục đặc biệt personId={}: {}", personId, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String insertSpecialMatter(HrSpecialMatter matter) {
        log.info("Thêm hạng mục đặc biệt personId={}, inforDisCode={}", matter.getPersonId(), matter.getInforDisCode());
        try {
            matter.setSpecialNo(hrSpecialMatterMapper.selectNextSpecialNo());
            return hrSpecialMatterMapper.insertSpecialMatter(matter) > 0 ? matter.getSpecialNo() : null;
        } catch (Exception e) {
            log.error("Lỗi thêm hạng mục đặc biệt personId={}: {}", matter.getPersonId(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean updateSpecialMatter(HrSpecialMatter matter) {
        log.info("Sửa hạng mục đặc biệt specialNo={}, personId={}", matter.getSpecialNo(), matter.getPersonId());
        try {
            return hrSpecialMatterMapper.updateSpecialMatter(matter) > 0;
        } catch (Exception e) {
            log.error("Lỗi sửa hạng mục đặc biệt specialNo={}: {}", matter.getSpecialNo(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int deleteSpecialMatters(String personId, List<String> specialNos) {
        log.info("Xóa hạng mục đặc biệt personId={}, specialNos={}", personId, specialNos);
        try {
            int count = 0;
            for (int i = 0; i < specialNos.size(); i += IN_LIMIT) {
                count += hrSpecialMatterMapper.deleteSpecialMatters(personId,
                        specialNos.subList(i, Math.min(i + IN_LIMIT, specialNos.size())));
            }
            return count;
        } catch (Exception e) {
            log.error("Lỗi xóa hạng mục đặc biệt specialNos={}: {}", specialNos, e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public boolean addSpecialMatter(HrSpecialMatter matter) {
        return insertSpecialMatter(matter) != null;
    }
}
