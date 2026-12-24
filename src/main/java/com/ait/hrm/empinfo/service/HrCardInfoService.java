package com.ait.hrm.empinfo.service;

import com.ait.hrm.empinfo.dto.HrCardInfoDto;

import java.util.List;

/**
 * Trang Thẻ nhân sự (Angular /hr-card-info) - bản gốc EmpInfoSerImpl.viewCardInfoList1 (dự án HTSV).
 */
public interface HrCardInfoService {

    /** Danh sách nhân viên thỏa điều kiện tìm kiếm (trong phạm vi phòng ban được phân quyền). */
    List<HrCardInfoDto.Employee> searchEmployees(HrCardInfoDto.SearchCriteria criteria);

    /** Dữ liệu thẻ nhân sự của các nhân viên (giữ đúng thứ tự personIds truyền vào). */
    List<HrCardInfoDto.Card> getCards(List<String> personIds);
}
