package com.ait.org.orgManage.service.impl;

import java.util.List;
import java.util.function.Supplier;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.ait.exception.BusinessException;
import com.ait.org.orgManage.dto.*;
import com.ait.org.orgManage.mapper.OrgCommonTreeMapper;
import com.ait.org.orgManage.model.OrgResumeInfo;
import com.ait.org.orgManage.service.OrgCommonTreeService;
import com.ait.util.I18nUtil;

@Service
public class OrgCommonTreeServiceImpl implements OrgCommonTreeService {
    private static final Logger log = LoggerFactory.getLogger(OrgCommonTreeServiceImpl.class);

    @Autowired
    private OrgCommonTreeMapper mapper;

    @Override
    public List<OrgResumeInfo> getResumeList() {
        return query("getResumeList", () -> mapper.selectResumeList());
    }

    @Override
    public List<OrgCommonTreeNodeDto> getDeptTree(String resumeNo) {
        return query("getDeptTree", () -> mapper.selectDeptTree(resumeNo));
    }

    @Override
    public List<OrgChangeDeptDto> getChangeDeptList(String resumeNo, String deptNo) {
        return query("getChangeDeptList", () -> mapper.selectChangeDeptList(resumeNo, deptNo));
    }

    @Override
    public List<OrgChangeEmpDto> getChangeEmpList(String resumeNo, String deptNo) {
        return query("getChangeEmpList", () -> mapper.selectChangeEmpList(resumeNo, deptNo));
    }

    @Override
    public List<OrgDeptHistoryDto> getDeptHistoryList(String resumeNo, String deptNo) {
        return query("getDeptHistoryList", () -> mapper.selectDeptHistoryList(resumeNo, deptNo));
    }

    @Override
    public List<OrgDeptHistoryDto> getManagerHistoryList(String resumeNo, String deptNo) {
        return query("getManagerHistoryList", () -> mapper.selectManagerHistoryList(resumeNo, deptNo));
    }

    @Override
    public List<OrgDeptBusinessDto> getBusinessList(String resumeNo, String deptNo) {
        return query("getBusinessList", () -> mapper.selectBusinessList(resumeNo, deptNo));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void saveBusiness(OrgDeptBusinessSaveRequest request) throws BusinessException {
        try {
            if (isBlank(request.getResumeNo()) || isBlank(request.getDeptNo()) || request.getRows() == null
                    || request.getRows().isEmpty()) {
                throw new BusinessException("ORG_BUSINESS_NO_DATA", I18nUtil.getMessage("org.title.NOTSAVE_DATA"));
            }
            for (OrgDeptBusinessDto row : request.getRows()) {
                if (isBlank(row.getCodeNo())) {
                    throw new BusinessException("ORG_BUSINESS_CODE_REQUIRED",
                            I18nUtil.getMessage("orgCommonTree.msg.pleaseSelectBusiness"));
                }
                String isDefault = "1".equals(row.getIsDefault()) ? "1" : "0";
                if (isBlank(row.getSeq())) {
                    mapper.insertBusiness(request.getResumeNo(), request.getDeptNo(), row.getCodeNo(), isDefault);
                } else if (mapper.updateBusiness(row.getSeq(), row.getCodeNo(), isDefault) == 0) {
                    throw new BusinessException("ORG_BUSINESS_NOT_FOUND", I18nUtil.getMessage("common.saveFail"));
                }
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Lỗi lưu nghiệp vụ phòng ban resumeNo={} deptNo={}: {}", request.getResumeNo(),
                    request.getDeptNo(), e.getMessage(), e);
            throw e;
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteBusiness(String seq) throws BusinessException {
        try {
            if (mapper.deleteBusiness(seq) == 0) {
                throw new BusinessException("ORG_BUSINESS_NOT_FOUND", I18nUtil.getMessage("common.deleteFail"));
            }
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Lỗi xóa nghiệp vụ phòng ban seq={}: {}", seq, e.getMessage(), e);
            throw e;
        }
    }

    private <T> T query(String name, Supplier<T> action) {
        try {
            return action.get();
        } catch (RuntimeException e) {
            log.error("Lỗi truy vấn cây tổ chức ({}): {}", name, e.getMessage(), e);
            throw e;
        }
    }

    private static boolean isBlank(String s) {
        return s == null || s.isBlank();
    }
}
