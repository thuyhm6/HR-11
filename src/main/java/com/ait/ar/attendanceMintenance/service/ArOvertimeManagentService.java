package com.ait.ar.attendanceMintenance.service;

import com.ait.ar.attendanceMintenance.dto.ArOvertimeImportTempDto;
import com.ait.ar.attendanceMintenance.dto.ArOvertimeManagentDto;

import java.util.List;
import java.util.Map;

public interface ArOvertimeManagentService {

    List<ArOvertimeManagentDto> getList(ArOvertimeManagentDto dto);

    Map<String, Object> getDetail(String applyNo, String applyType);

    ArOvertimeManagentDto getDefaultOtInfo(ArOvertimeManagentDto dto);

    ArOvertimeManagentDto getAutoFillOtInfo(ArOvertimeManagentDto dto);

    List<ArOvertimeImportTempDto> getImportTempList(String errorOnly);

    String importTempToOfficial();

    void save(ArOvertimeManagentDto dto);

    void saveBatch(List<ArOvertimeManagentDto> dtos);

    void cancelOvertimeApply(String applyNo);

    Map<String, Object> cancelBatchOvertimeApply(List<String> applyNos);

    void resubmitOvertimeApply(ArOvertimeManagentDto dto);

    ArOvertimeManagentDto getOtTotals(String personId, String applyOtDate);

    /**
     * Thông báo khi AR_GET_OT_CLASH trả về -3, phân biệt vượt giới hạn tháng (40h) hay năm (300h).
     * Tham số phải giống lúc gọi hàm: giờ dạng 'YYYY-MM-DD HH24:MI', offsetYn là IN_OFFSET.
     */
    String getOtLimitMessage(String personId, String otFromTime, String otToTime, String offsetYn);
}
