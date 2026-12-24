package com.ait.ess.arConfirm.service;

import com.ait.ess.arConfirm.dto.EssSickLeaveProofConfirmDto;
import com.ait.sy.sys.dto.DataTablesResponse;

import java.util.List;

public interface EssSickLeaveProofConfirmService {

    DataTablesResponse<EssSickLeaveProofConfirmDto> getPageList(EssSickLeaveProofConfirmDto dto);

    /**
     * Xác nhận nộp giấy khám bệnh cho danh sách đơn (bản gốc: sickLeaveProofConfirm).
     * @return số đơn đã cập nhật
     */
    int confirmProof(List<String> applyNos, String flag);
}
