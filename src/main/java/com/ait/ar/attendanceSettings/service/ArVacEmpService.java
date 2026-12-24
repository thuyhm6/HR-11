package com.ait.ar.attendanceSettings.service;

import com.ait.ar.attendanceSettings.dto.ArVacEmpDto;
import com.ait.exception.BusinessException;

import java.util.List;

public interface ArVacEmpService {

    List<ArVacEmpDto> getVacEmpList(ArVacEmpDto params);

    /** Lưu phép đặc biệt (ADD_VAC) + ghi chú các dòng đã sửa. Trả về số dòng đã cập nhật. */
    int saveEmpVacInfo(List<ArVacEmpDto> rows);

    /** Thanh toán phép còn lại năm ngoái vào kế hoạch trả lương. */
    void executeVacClear(ArVacEmpDto params) throws BusinessException;
}
