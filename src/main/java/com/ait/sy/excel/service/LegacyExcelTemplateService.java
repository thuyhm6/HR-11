package com.ait.sy.excel.service;

import com.ait.exception.BusinessException;
import org.apache.poi.ss.usermodel.Workbook;

import java.util.List;
import java.util.Map;

/**
 * File mẫu Excel chuyển từ dự án Hanwha_HTSV ({@code WebRoot/resources/template}, đã đổi .xls -> .xlsx, nằm ở
 * {@code resources/templates/{report|HTSV|common}}):
 * <ul>
 *   <li>Tải file mẫu import có sheet danh mục "TemplateCode" + Named range cho dropdown - thay các endpoint
 *       {@code /pa/excelExport/downloadExcelXxx?file=...} của ExcelExportCtroller.</li>
 *   <li>Điền dữ liệu vào 1 file mẫu bất kỳ (cú pháp jXLS 1.0) - thay {@code ExcelTemplateUtil.transformXLS}.</li>
 * </ul>
 */
public interface LegacyExcelTemplateService {

    /**
     * Dựng file mẫu import theo tên file bản gốc (tham số {@code file}, vd OtApply_add, MassNewAction_Hire).
     *
     * @param params tham số request bản gốc (vd EMP_TYPE cho ShopShiftAction_Add, PARAM_NO cho wage_upload) - cũng
     *               được đưa vào file mẫu như datamap bản gốc
     */
    Workbook buildImportTemplate(String file, Map<String, List<String>> params) throws BusinessException;

    /** Danh sách tên file mẫu import hỗ trợ. */
    List<String> importTemplateNames();

    /**
     * Điền dữ liệu vào file mẫu {@code templates/<path>.xlsx} (path không có đuôi, vd {@code report/122}).
     */
    Workbook render(String path, Map<String, ?> data) throws BusinessException;
}
