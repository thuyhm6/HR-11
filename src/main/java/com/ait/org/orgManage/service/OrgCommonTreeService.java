package com.ait.org.orgManage.service;

import java.util.List;

import com.ait.exception.BusinessException;
import com.ait.org.orgManage.dto.*;
import com.ait.org.orgManage.model.OrgResumeInfo;

/** Trang viewCommonOrgTreeInfo: cây tổ chức theo phiên bản + 3 màn hình con theo targetRel. */
public interface OrgCommonTreeService {
    List<OrgResumeInfo> getResumeList();

    List<OrgCommonTreeNodeDto> getDeptTree(String resumeNo);

    List<OrgChangeDeptDto> getChangeDeptList(String resumeNo, String deptNo);

    List<OrgChangeEmpDto> getChangeEmpList(String resumeNo, String deptNo);

    List<OrgDeptHistoryDto> getDeptHistoryList(String resumeNo, String deptNo);

    List<OrgDeptHistoryDto> getManagerHistoryList(String resumeNo, String deptNo);

    List<OrgDeptBusinessDto> getBusinessList(String resumeNo, String deptNo);

    void saveBusiness(OrgDeptBusinessSaveRequest request) throws BusinessException;

    void deleteBusiness(String seq) throws BusinessException;
}
