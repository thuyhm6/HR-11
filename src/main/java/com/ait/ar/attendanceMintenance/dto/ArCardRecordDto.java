package com.ait.ar.attendanceMintenance.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ArCardRecordDto {

    private Long recordNo;
    private String cardNo;
    private String personId;
    private String doorType;
    private String insertBy;
    private String dataSourceName;
    private String remark;
    private String arDateStr;
    private String swipeDate;
    private String swipeTime;
    private String activity;

    // Từ HR_EMPLOYEE
    private String empId;
    private String localName;
    private String deptNo;
    private String deptName;
    private String postGradeNo;
    private String postGradeName;

    // Từ AR_SCHEDULE_HTSV
    private String shiftNo;
    private String shiftName;

    // Tham số tìm kiếm
    private String keyword;
    private String deptNos;
    private String fromDate;
    private String toDate;

    // Dùng cho form thêm/sửa (YYYY/MM/DD HH24:MI)
    private String swipeDatetime;

    // Dùng cho xóa nhiều bản ghi (comma-separated recordNos)
    private String recordNos;

    // ===== Phê duyệt dữ liệu quẹt thẻ nhập tay (INSERT_BY 'P' -> 'H') =====
    /** Lọc màn hình phê duyệt: PENDING (mặc định, INSERT_BY='P') / APPROVED (INSERT_BY='H') */
    private String approveStatus;
    /** Danh sách RECORD_NO cần phê duyệt */
    private java.util.List<Long> recordNoList;
    private String createdByName;
    private String createDate;
    private String updatedByName;
    private String updateDate;

    // Phân trang
    private int draw;
    private int start;
    private int length;
}
