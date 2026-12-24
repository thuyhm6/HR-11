package com.ait.org.orgManage.service.impl;

import com.ait.org.orgManage.mapper.OrgCostCenterMapper;
import com.ait.org.orgManage.model.OrgCostCenter;
import com.ait.org.orgManage.service.OrgCostCenterService;

import com.ait.exception.BusinessException;
import com.ait.util.I18nUtil;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;

@Service
public class OrgCostCenterServiceImpl implements OrgCostCenterService {
    private static final Logger log = LoggerFactory.getLogger(OrgCostCenterServiceImpl.class);

    @Autowired
    private OrgCostCenterMapper mapper;

    @Override
    public List<OrgCostCenter> getList(String codeNo, String codeName) {
        return mapper.selectList(codeNo, codeName);
    }

    @Override
    public OrgCostCenter getDetail(String seq) {
        return mapper.selectBySeq(seq);
    }

    @Override
    @Transactional
    public int save(OrgCostCenter obj) {
        if (obj.getSeq() == null || obj.getSeq().isEmpty()) {
            return mapper.insert(obj);
        } else {
            return mapper.update(obj);
        }
    }

    @Override
    @Transactional
    public int delete(String seq) {
        return mapper.delete(seq);
    }

    @Override
    public List<OrgCostCenter> getManagerList(String codeNo, String codeName, String activity) {
        try {
            return mapper.selectManagerList(codeNo, codeName, activity);
        } catch (Exception e) {
            log.error("Lỗi tải danh sách mã chi phí: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public String saveManager(OrgCostCenter obj) throws BusinessException {
        try {
            if (obj.getSeq() != null && !obj.getSeq().isBlank()) {
                if (mapper.updateManager(obj) == 0) {
                    throw new BusinessException("ORG_COST_CENTER_NOT_FOUND", I18nUtil.getMessage("common.saveFail"));
                }
                return obj.getSeq();
            }
            if (obj.getCodeNo() == null || obj.getCodeNo().isBlank()) {
                throw new BusinessException("ORG_COST_CENTER_CODE_REQUIRED",
                        I18nUtil.getMessage("orgCostCenter.msg.pleaseEnterCodeNo"));
            }
            obj.setCodeNo(obj.getCodeNo().trim());
            if (mapper.countManagerCodeNo(obj.getCodeNo()) > 0) {
                throw new BusinessException("ORG_COST_CENTER_REPEAT",
                        I18nUtil.getMessage("liang.alert.message.org.cost_center_repeat"));
            }
            // Lấy SEQ trước khi insert: LanguageParameterInterceptor bọc bean vào Map nên selectKey không ghi ngược
            // được về bean.
            obj.setSeq(mapper.selectNextSeq());
            mapper.insertManager(obj);
            return obj.getSeq();
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Lỗi lưu mã chi phí codeNo={}: {}", obj.getCodeNo(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteManager(String seq) throws BusinessException {
        try {
            if (mapper.deleteManager(seq) == 0) {
                throw new BusinessException("ORG_COST_CENTER_NOT_FOUND", I18nUtil.getMessage("common.deleteFail"));
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Lỗi xóa mã chi phí seq={}: {}", seq, e.getMessage(), e);
            throw e;
        }
    }
}
