package com.ait.pa.workManagement.service;

import com.ait.exception.BusinessException;
import com.ait.pa.workManagement.dto.PaWorkerSalaryTableDto;

import java.util.List;

public interface PaWorkerSalaryTableService {

    /** Danh sách theo tháng chuẩn (YYYYMM) và trạng thái (1: đang hiệu lực, 0: đã hủy). */
    List<PaWorkerSalaryTableDto> getList(String paMonth, Integer activity);

    /** Update And Save: cập nhật các dòng được chọn theo SEQ. */
    int updateList(List<PaWorkerSalaryTableDto> rows) throws BusinessException;

    /** Add And Save: hủy (ACTIVITY=0) toàn bộ bảng hiện hành rồi thêm mới các dòng gửi lên. */
    int addList(List<PaWorkerSalaryTableDto> rows) throws BusinessException;
}
