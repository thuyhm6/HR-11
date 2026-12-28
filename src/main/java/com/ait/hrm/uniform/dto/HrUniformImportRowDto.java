package com.ait.hrm.uniform.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

/** 1 dòng dữ liệu đọc từ file Excel upload (hoặc 1 bản ghi nhập tay) kèm kết quả kiểm tra. */
@Data
public class HrUniformImportRowDto {
    /** Số dòng trong file Excel (bắt đầu từ 1), null nếu nhập tay. */
    private Integer rowNum;
    private Long changeNo;
    private String empId;
    /** Họ tên trong file (chỉ để đối chiếu). */
    private String fileLocalName;
    private String personId;
    private String localName;
    private String deptName;
    /** DD/MM/YYYY */
    private String changeDate;
    private String reason;
    private String remark;
    private List<HrUniformChangeDetailDto> details = new ArrayList<>();
    /** Y = người quản lý vẫn cho đổi dù vượt Số lượng tối đa trong 6 tháng. */
    private String forceAllow;
    /** Lỗi giá trị ô khi đọc file - giữ lại để kiểm tra lại dòng không làm mất lỗi. */
    private List<String> parseErrors = new ArrayList<>();
    private List<String> errors = new ArrayList<>();
    /** Lỗi vượt Số lượng tối đa - được bỏ qua khi forceAllow = Y. */
    private List<String> limitErrors = new ArrayList<>();
}
