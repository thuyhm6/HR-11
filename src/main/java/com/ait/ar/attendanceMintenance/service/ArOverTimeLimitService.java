package com.ait.ar.attendanceMintenance.service;

import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSaveDto;
import com.ait.ar.attendanceMintenance.dto.ArOverTimeLimitSearchDto;

import java.util.List;
import java.util.Map;

/** Giới hạn tăng ca (/ar/attendanceMintenance/viewOverTimeLimit). */
public interface ArOverTimeLimitService {

    List<ArOverTimeLimitDto> getList(ArOverTimeLimitSearchDto params);

    /** Lưu các dòng đã chọn (theo personId). Trả về số dòng đã cập nhật. */
    int updateList(List<ArOverTimeLimitSaveDto> items);

    /**
     * Import Excel (theo empId). Trả về: updated (số dòng cập nhật), errors (danh sách lỗi theo dòng).
     * Có lỗi dữ liệu thì không cập nhật dòng nào (giống bản gốc: import lỗi là hủy cả file).
     */
    Map<String, Object> importList(List<ArOverTimeLimitSaveDto> items);
}
