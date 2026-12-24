package com.ait.cleverse.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 1 bước trong quy trình đồng bộ thủ công 1 văn bản Cleverse (màn hình /view-ess-check-param-list). */
@Data
public class CleverseSyncTraceStepDto {

    public static final String SUCCESS = "SUCCESS";
    public static final String WARNING = "WARNING";
    public static final String ERROR = "ERROR";
    public static final String INFO = "INFO";
    public static final String SKIPPED = "SKIPPED";

    private int no;
    private String code;
    private String title;
    /** SUCCESS / WARNING / ERROR / INFO / SKIPPED */
    private String status = INFO;
    private String message;
    private long durationMs;
    /** Các dòng chi tiết (thông số, kết quả từng thao tác) */
    private List<String> details = new ArrayList<>();
    /** Bảng dữ liệu kèm theo (vd. tuyến duyệt VHR, người ký trên Cleverse) */
    private List<Table> tables = new ArrayList<>();
    /** Lỗi kỹ thuật chi tiết (exception, SOAP fault, gợi ý kiểm tra mạng) */
    private String errorDetail;

    @Data
    public static class Table {
        private String title;
        /** key cột -> tiêu đề cột (giữ thứ tự) */
        private Map<String, String> columns = new LinkedHashMap<>();
        private List<Map<String, Object>> rows = new ArrayList<>();
    }
}
