package com.ait.org.orgManage.service;

import java.util.List;

import com.ait.exception.BusinessException;
import com.ait.org.orgManage.model.OrgCostCenter;

public interface OrgCostCenterService {
    List<OrgCostCenter> getList(String codeNo, String codeName);

    OrgCostCenter getDetail(String seq);

    int save(OrgCostCenter obj);

    int delete(String seq);

    /** Danh sách của trang viewCostCenterManagerInfo (theo công ty đăng nhập, không gồm dòng đã xóa). */
    List<OrgCostCenter> getManagerList(String codeNo, String codeName, String activity);

    /** Thêm mới (seq rỗng) hoặc cập nhật; trả về SEQ của dòng vừa lưu. */
    String saveManager(OrgCostCenter obj) throws BusinessException;

    void deleteManager(String seq) throws BusinessException;
}
