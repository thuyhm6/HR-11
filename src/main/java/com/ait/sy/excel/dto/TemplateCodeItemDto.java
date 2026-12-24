package com.ait.sy.excel.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 1 dòng danh mục ghi vào sheet "TemplateCode" của file mẫu import (bản gốc: map DESCRIPTION / CODE_NO / CODENAME
 * trả về từ empInfoSer.getCodeList / getCodeListBySql trong ExcelExportCtroller - dự án Hanwha_HTSV).
 */
@Data
@NoArgsConstructor
public class TemplateCodeItemDto {
    /** "mã > tên" - giá trị hiển thị trong dropdown (Named range trỏ vào cột này). */
    private String description;
    private String codeNo;
    private String codeName;
}
