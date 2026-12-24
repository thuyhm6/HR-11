package com.ait.ess.infoApply.service;

import com.ait.ar.attendanceMintenance.dto.ArOvertimeManagentDto;
import com.ait.ess.infoApply.dto.EssOtApplyListDto;

import java.util.List;
import java.util.Map;

public interface EssOtApplyService {
    Map<String, Object> getOtDateInfo(String applyDate);
    Map<String, Object> getOtDuration(String applyOtDate, String otFromTime, String otToTime, String deductYn);
    List<EssOtApplyListDto> getMyOtApplyList(EssOtApplyListDto dto);
    int cancelMyOtApplyList(List<String> applyNos);

    /**
     * Sửa đơn tăng ca đã gửi (chưa ai duyệt) của chính người đăng nhập: kiểm tra quyền/khóa công rồi dùng lại
     * ArOvertimeManagentService.resubmitOvertimeApply (xóa đơn cũ, tạo đơn mới). dto.applyNo = số đơn cũ.
     */
    void resubmitMyOtApply(ArOvertimeManagentDto dto);
}
