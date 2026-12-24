package com.ait.org.orgManage.dto;

import java.util.List;

import lombok.Data;

/** Dữ liệu lưu nghiệp vụ phòng ban: chỉ gồm các dòng mới (seq rỗng) hoặc đã sửa. */
@Data
public class OrgDeptBusinessSaveRequest {
    private String resumeNo;
    private String deptNo;
    private List<OrgDeptBusinessDto> rows;
}
