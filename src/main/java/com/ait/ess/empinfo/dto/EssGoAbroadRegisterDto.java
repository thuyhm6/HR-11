package com.ait.ess.empinfo.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * Đợt quyết định tăng lương (HR_RECRUIT_REGISTER_INFO, REGISTER_TYPE = '80000058') mà nhân viên đang
 * đăng nhập có dữ liệu trong HR_EMPLOYEE_Y - dùng cho dropdown "Quyết định" ở trang
 * /ess-view-go-abroad (bản gốc: viewRegisterInfoListESS trong sqlEmpInfo.xml của Hanwha_HTSV).
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class EssGoAbroadRegisterDto {
    private String seq;
    private String registerType;
    private String registerTypeName;
    private String registerDate;
}
