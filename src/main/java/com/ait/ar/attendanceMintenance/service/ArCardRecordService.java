package com.ait.ar.attendanceMintenance.service;

import com.ait.ar.attendanceMintenance.dto.ArCardRecordDto;
import com.ait.sy.sys.dto.DataTablesResponse;

import java.util.Map;

public interface ArCardRecordService {

    DataTablesResponse<ArCardRecordDto> getPageList(ArCardRecordDto dto);

    ArCardRecordDto getByRecordNo(Long recordNo);

    Map<String, Object> insertRecord(ArCardRecordDto dto);

    Map<String, Object> updateRecord(ArCardRecordDto dto);

    Map<String, Object> deleteByRecordNo(Long recordNo);

    Map<String, Object> importFromDevice(String fromDate, String toDate);

    /** Danh sách dữ liệu quẹt thẻ nhập tay chờ duyệt (approveStatus rỗng/PENDING) hoặc đã duyệt (APPROVED) */
    DataTablesResponse<ArCardRecordDto> getApprovePageList(ArCardRecordDto dto);

    /** Phê duyệt dữ liệu quẹt thẻ nhập tay: INSERT_BY 'P' -> 'H' + ghi AR_SHIFT_CHANGE để tính lại công */
    Map<String, Object> approveRecords(java.util.List<Long> recordNoList);
}
