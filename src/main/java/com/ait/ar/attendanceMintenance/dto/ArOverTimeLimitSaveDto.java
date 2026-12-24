package com.ait.ar.attendanceMintenance.dto;

import lombok.Data;

/**
 * 1 dòng cập nhật giới hạn tăng ca - dùng chung cho nút "Lưu" (theo personId)
 * và "Import Excel" (theo empId, tương ứng file mẫu Over_Time_Limit bản gốc).
 */
@Data
public class ArOverTimeLimitSaveDto {
    private String personId;
    private String empId;
    /** '1' hoặc '0'; rỗng = không đổi. */
    private String otLimit;
    /** '1' hoặc '0'; rỗng = không đổi. */
    private String otLimit100;
    /** Số dòng trong file Excel (chỉ dùng để báo lỗi khi import). */
    private Integer rowNo;
}
