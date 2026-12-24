package com.ait.ar.attendanceMintenance.dto;

import lombok.Data;

import java.math.BigDecimal;

/** Điều kiện tìm kiếm màn hình Giới hạn tăng ca. */
@Data
public class ArOverTimeLimitSearchDto {
    /** Mã nhân viên / họ tên (LOCAL_NAME, KOREAN_NAME, ENGLISH_NAME). */
    private String keyword;
    /** Danh sách mã phòng ban (đã mở rộng phòng ban con ở client), phân tách bởi dấu phẩy. */
    private String deptNos;
    /** Lọc khóa 40 giờ: '' = tất cả, '1' / '0'. */
    private String otLimit;
    /** Lọc khóa 300 giờ: '' = tất cả, '1' / '0'. */
    private String otLimit100;
    /** Nhóm nhân viên (POST_FAMILY, mã cha 14015812). */
    private String postFamily;
    /** Giờ tăng ca tháng này >= giá trị này. */
    private BigDecimal otTotalMonth;
}
