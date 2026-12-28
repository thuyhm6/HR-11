package com.ait.cleverse.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

/** Kết quả đồng bộ thủ công 1 văn bản Cleverse theo MISDOCID, gồm nhật ký từng bước. */
@Data
public class CleverseSyncTraceResultDto {
    /** MISDOCID người dùng nhập */
    private String inputMisDocId;
    /** SYNC: đồng bộ; FORCE_APPROVE: duyệt các cấp còn lại */
    private String action;
    /** MISDOCID lưu trong VHR (đã bỏ tiền tố) */
    private String misDocId;
    /** MISDOCID trên Cleverse (tiền tố + MISDOCID) */
    private String cleverseMisDocId;
    private String applyNo;
    private String applySource;
    /** SUCCESS: không có bước lỗi; WARNING: có cảnh báo; ERROR: có bước lỗi */
    private String overallStatus;
    private String summary;
    private String startedAt;
    private long durationMs;
    private List<CleverseSyncTraceStepDto> steps = new ArrayList<>();
}
