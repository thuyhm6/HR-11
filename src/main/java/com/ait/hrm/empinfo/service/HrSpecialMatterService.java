package com.ait.hrm.empinfo.service;

import com.ait.hrm.empinfo.dto.HrSpecialMatterSearch;
import com.ait.hrm.empinfo.model.HrSpecialMatter;
import com.ait.sy.sys.dto.DataTablesResponse;

import java.util.List;

/** Hạng mục đặc biệt (HR_SPECIAL_MATTER): thai kỳ, thai sản, nuôi con nhỏ... */
public interface HrSpecialMatterService {

    DataTablesResponse<HrSpecialMatter> getPage(HrSpecialMatterSearch search);

    List<HrSpecialMatter> getByPersonId(String personId);

    /**
     * Thêm mới (personId = PERSON_ID, không phải mã nhân viên).
     * @return SPECIAL_NO vừa tạo, null nếu nhân viên không thuộc công ty hiện tại
     */
    String insertSpecialMatter(HrSpecialMatter matter);

    /** Sửa đúng 1 bản ghi theo specialNo + personId. otFlag = null thì giữ nguyên giá trị cũ. */
    boolean updateSpecialMatter(HrSpecialMatter matter);

    /** Xóa mềm nhiều bản ghi; personId = null: không giới hạn theo nhân viên. @return số dòng đã xóa */
    int deleteSpecialMatters(String personId, List<String> specialNos);

    /** Dùng cho ess/viewDept. @return true nếu thêm thành công */
    boolean addSpecialMatter(HrSpecialMatter matter);
}
