package com.ait.pa.workManagement.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;

/**
 * Upload danh sách nhân viên tham gia tính lương (PA_PAY_OBJECT) từ file Excel.
 * Request: kế hoạch trả lương + các dòng (mã NV, tên NV) đọc từ file ở client.
 * Response: số dòng thêm mới / bỏ qua và danh sách lỗi dạng "rowNo|CODE|empId".
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaPayObjImportDto {

    private String payScheduleNo;
    private List<Row> rows = new ArrayList<>();

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Row {
        /** Số dòng trong file Excel (để báo lỗi). */
        private int rowNo;
        private String empId;
        /** Tên nhân viên - chỉ để người dùng đối chiếu trong file, không dùng để lưu. */
        private String empName;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Result {
        private boolean success;
        private int inserted;
        private int skipped;
        private List<String> errors = new ArrayList<>();
    }
}
