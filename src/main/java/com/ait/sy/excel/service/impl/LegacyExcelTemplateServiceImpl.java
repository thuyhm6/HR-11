package com.ait.sy.excel.service.impl;

import com.ait.exception.BusinessException;
import com.ait.sy.excel.dto.TemplateCodeItemDto;
import com.ait.sy.excel.mapper.LegacyExcelTemplateMapper;
import com.ait.sy.excel.service.LegacyExcelTemplateService;
import com.ait.util.LegacyJxlsTransformer;
import jakarta.servlet.http.HttpSession;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Name;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellReference;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.BiFunction;
import java.util.regex.Pattern;

/**
 * Chuyển các endpoint tải file mẫu import của ExcelExportCtroller (Hanwha_HTSV). Mọi endpoint bản gốc cùng 1 khuôn:
 * đọc {@code template/<cpnyId>/<file>.xls}, transformXLS với tham số request, ghi từng danh mục vào sheet thứ 2
 * ("TemplateCode") - mỗi danh mục 3 cột DESCRIPTION / CODE_NO / CODENAME, danh mục thứ k bắt đầu ở cột k*4, từ dòng 2
 * - rồi đặt Named range (vd "dept" = TemplateCode!$A$2:$A$n) mà Data Validation của sheet nhập liệu tham chiếu.
 * Ở đây khai báo khuôn đó thành bảng {@link #TEMPLATES} thay vì 1 method cho mỗi file. Chỉ chuyển bản HTSV (bỏ nhánh
 * riêng HAE / SPC_*).
 */
@Service
public class LegacyExcelTemplateServiceImpl implements LegacyExcelTemplateService {
    private static final Logger log = LoggerFactory.getLogger(LegacyExcelTemplateServiceImpl.class);

    private static final String BASE = "templates/";
    private static final String DEFAULT_CPNY_DIR = "HTSV";
    private static final String COMMON_DIR = "common";
    private static final Pattern SAFE_NAME = Pattern.compile("[A-Za-z0-9_]+");
    private static final Pattern SAFE_PATH = Pattern.compile("[A-Za-z0-9_]+(/[A-Za-z0-9_]+)*");
    private static final String CODE_SHEET = "TemplateCode";

    /** Nguồn 1 danh mục. */
    private record CodeList(String rangeName, BiFunction<LegacyExcelTemplateMapper, Map<String, List<String>>, List<TemplateCodeItemDto>> loader) {
    }

    /** Định nghĩa 1 file mẫu import: thư mục (null = theo công ty) + danh mục theo thứ tự cột. */
    private record TemplateDef(String folder, List<CodeList> lists) {
    }

    private static final Map<String, TemplateDef> TEMPLATES = new LinkedHashMap<>();

    static {
        // downloadExcelTemplate - nhận việc hàng loạt
        TEMPLATES.put("MassNewAction_Hire", new TemplateDef(null, List.of(
                code("rs", "1359"), codeIn("rsxj", "400414", "400435", "400429"), dept("dept"),
                codeIn("dj", "14015813", "14015815"), code("zyyw", "400098"), code("zz", "14014036"),
                code("yglx", "13864"), code("zq", "14015812"), code("zzxl", "13769"), code("xb", "1324"),
                code("gj", "870"), code("minzu", "210942"), code("jhqf", "1709"))));
        // downloadExcelExpTemplate - điều động / thay đổi lương hàng loạt (cùng danh mục)
        List<CodeList> expLists = List.of(
                code("rs", "14013956"), new CodeList("rsxj", (m, p) -> m.selectCodeByGrandParent("14013956")),
                dept("dept"), code("zq", "14015812"), codeIn("zj", "14015813", "14015815"), code("zz", "14014036"),
                code("yglx", "13864"), code("zyyw", "400098"), new CodeList("cbzx", (m, p) -> m.selectCostCenterList()));
        TEMPLATES.put("MassAction_DeptChange", new TemplateDef(null, expLists));
        TEMPLATES.put("MassAction_SalaryChange", new TemplateDef(null, expLists));
        // downloadExcelAddRecTemplate (nhánh không phải HAE) - ứng viên hàng loạt
        TEMPLATES.put("AddBatch_RecPage", new TemplateDef(null, List.of(
                code("xb", "1324"), code("gj", "870"), code("gwqf", "90000339"), code("xl", "13769"),
                code("zjlx", "4575"), code("jhqf", "1709"))));
        // downloadTempEmpExcelTemplate - nhân viên thời vụ
        TEMPLATES.put("MassNewAction_Hire_Temp", new TemplateDef(null, List.of(dept("dept"), code("xb", "1324"))));
        // downloadExcelAttendanceApply - đăng ký chấm công hàng loạt (loại công: mã cha 21)
        TEMPLATES.put("AttendanceApply_add", new TemplateDef(null, List.of(dept("dept"), code("xb", "21"))));
        // downloadExcelOtApply - đăng ký tăng ca hàng loạt
        TEMPLATES.put("OtApply_add", new TemplateDef(null, List.of(dept("dept"))));
        // downloadExcelPaEmp - tài khoản lương
        TEMPLATES.put("paEmp", new TemplateDef(null, List.of(dept("dept"), code("bankType", "14015883"))));
        // downloadExcelTrain - đào tạo (getCodeList1: mô tả = NVL(DESCRIPTION, CODE_NO))
        TEMPLATES.put("train", new TemplateDef(null, List.of(
                codeDesc("dept", "123271"), codeDesc("bankType", "123459"), codeDesc("trainType", "14015534"))));
        // downloadExcelDeptTemplate - thêm phòng ban
        TEMPLATES.put("DpetAction_Add", new TemplateDef(null, List.of(
                dept("dept"), new CodeList("gzd", (m, p) -> m.selectWorkAreaList()), code("zzlx", "14013950"))));
        // downloadTempEmpSalExcelTemplate - lương nhân viên thời vụ
        TEMPLATES.put("tempEmpSalary", new TemplateDef(null, List.of(dept("dept"))));
        // downloadShopShiftExcelTemplate - xếp ca cửa hàng / nhà máy (EMP_TYPE = SHOP / FACTORY / HOUQIN / WULIU)
        CodeList shopItems = new CodeList("item", (m, p) -> m.selectShopShiftItemList(first(p, "EMP_TYPE")));
        TEMPLATES.put("ShopShiftAction_Add", new TemplateDef(null, List.of(shopItems)));
        TEMPLATES.put("FactoryShiftAction_Add", new TemplateDef(null, List.of(shopItems)));
        // downloadExcelEmpCalendarTemplate - lịch làm việc (loại ngày mã cha 1439 + ca) - tên range giữ như bản gốc
        TEMPLATES.put("EmpCalendar_Temp", new TemplateDef(null, List.of(
                code("dept", "1439"), new CodeList("xb", (m, p) -> m.selectShiftList()))));
        // downloadExcelArSummary - không có danh mục
        TEMPLATES.put("AR_Summary_HTSV", new TemplateDef(null, List.of()));
        // downloadChangeShopTemplate - thư mục template gốc (không theo công ty)
        TEMPLATES.put("ChangeShop", new TemplateDef(COMMON_DIR, List.of(dept("dept"))));
        // downloadPaExcelTemplate (file=wage_upload) - tham số lương theo PARAM_NO đã chọn
        TEMPLATES.put("wage_upload", new TemplateDef(COMMON_DIR, List.of(
                new CodeList("pa", (m, p) -> {
                    List<String> nos = p.getOrDefault("PARAM_NO", List.of());
                    return nos.isEmpty() ? List.of() : m.selectPaParamItemList(nos);
                }))));
    }

    @Autowired
    private LegacyExcelTemplateMapper mapper;

    @Override
    public List<String> importTemplateNames() {
        return new ArrayList<>(TEMPLATES.keySet());
    }

    @Override
    public Workbook buildImportTemplate(String file, Map<String, List<String>> params) throws BusinessException {
        log.info("buildImportTemplate - file={}", file);
        TemplateDef def = file == null ? null : TEMPLATES.get(file);
        if (def == null) {
            throw new BusinessException("EXCEL_TEMPLATE_NOT_FOUND", "excel.template.notFound");
        }
        ClassPathResource resource = resolve(def.folder, file);
        if (resource == null) {
            log.error("buildImportTemplate - thiếu file mẫu {}.xlsx", file);
            throw new BusinessException("EXCEL_TEMPLATE_NOT_FOUND", "excel.template.notFound");
        }
        Workbook wb = null;
        try (InputStream is = resource.getInputStream()) {
            Map<String, Object> data = new HashMap<>();
            params.forEach((k, v) -> data.put(k, v.size() == 1 ? v.get(0) : v));
            wb = LegacyJxlsTransformer.transform(is, data);
            for (int i = 0; i < def.lists.size(); i++) {
                CodeList list = def.lists.get(i);
                List<TemplateCodeItemDto> items = list.loader.apply(mapper, params);
                writeCodeList(wb, items == null ? List.of() : items, i * 4, list.rangeName);
            }
            return wb;
        } catch (Exception e) {
            log.error("buildImportTemplate - lỗi dựng file mẫu {}: {}", file, e.getMessage(), e);
            closeQuietly(wb);
            throw new BusinessException("EXCEL_TEMPLATE_BUILD", "common.loadFail", e);
        }
    }

    @Override
    public Workbook render(String path, Map<String, ?> data) throws BusinessException {
        if (path == null || !SAFE_PATH.matcher(path).matches()) {
            throw new BusinessException("EXCEL_TEMPLATE_NOT_FOUND", "excel.template.notFound");
        }
        ClassPathResource resource = new ClassPathResource(BASE + path + ".xlsx");
        if (!resource.exists()) {
            log.error("render - thiếu file mẫu {}", resource.getPath());
            throw new BusinessException("EXCEL_TEMPLATE_NOT_FOUND", "excel.template.notFound");
        }
        try (InputStream is = resource.getInputStream()) {
            return LegacyJxlsTransformer.transform(is, data);
        } catch (Exception e) {
            log.error("render - lỗi điền dữ liệu file mẫu {}: {}", path, e.getMessage(), e);
            throw new BusinessException("EXCEL_TEMPLATE_BUILD", "common.loadFail", e);
        }
    }

    /** templates/<cpnyId>/<file>.xlsx -> templates/HTSV/... -> templates/common/... */
    private ClassPathResource resolve(String folder, String file) {
        if (!SAFE_NAME.matcher(file).matches()) {
            return null;
        }
        List<String> dirs = new ArrayList<>();
        if (folder != null) {
            dirs.add(folder);
        } else {
            String cpnyId = sessionCpnyId();
            if (cpnyId != null && SAFE_NAME.matcher(cpnyId).matches()) {
                dirs.add(cpnyId);
            }
            dirs.add(DEFAULT_CPNY_DIR);
            dirs.add(COMMON_DIR);
        }
        for (String dir : dirs) {
            ClassPathResource r = new ClassPathResource(BASE + dir + "/" + file + ".xlsx");
            if (r.exists()) {
                return r;
            }
        }
        return null;
    }

    private String sessionCpnyId() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs) {
            HttpSession session = attrs.getRequest().getSession(false);
            Object v = session == null ? null : session.getAttribute("cpnyId");
            return v == null ? null : v.toString();
        }
        return null;
    }

    /** composeTemplateCodeInfo + createName bản gốc. */
    private void writeCodeList(Workbook wb, List<TemplateCodeItemDto> items, int col, String rangeName) {
        Sheet sheet = wb.getSheet(CODE_SHEET);
        if (sheet == null) {
            sheet = wb.getNumberOfSheets() > 1 ? wb.getSheetAt(1) : wb.createSheet(CODE_SHEET);
        }
        for (int i = 0; i < items.size(); i++) {
            TemplateCodeItemDto item = items.get(i);
            Row row = sheet.getRow(i + 1);
            if (row == null) {
                row = sheet.createRow(i + 1);
            }
            cell(row, col).setCellValue(nvl(item.getDescription()));
            cell(row, col + 1).setCellValue(nvl(item.getCodeNo()));
            cell(row, col + 2).setCellValue(nvl(item.getCodeName()));
        }
        String colName = CellReference.convertNumToColString(col);
        String formula = quoteSheet(sheet.getSheetName()) + "!$" + colName + "$2:$" + colName + "$" + Math.max(2, items.size() + 1);
        Name name = wb.getName(rangeName);
        if (name == null) {
            name = wb.createName();
            name.setNameName(rangeName);
        }
        name.setRefersToFormula(formula);
    }

    private static Cell cell(Row row, int col) {
        Cell c = row.getCell(col);
        return c != null ? c : row.createCell(col);
    }

    private static String quoteSheet(String name) {
        return name.matches("[A-Za-z_][A-Za-z0-9_]*") ? name : "'" + name.replace("'", "''") + "'";
    }

    private static String nvl(String s) {
        return s == null ? "" : s;
    }

    private static String first(Map<String, List<String>> params, String key) {
        List<String> v = params.get(key);
        return v == null || v.isEmpty() ? null : v.get(0);
    }

    private static void closeQuietly(Workbook wb) {
        if (wb != null) {
            try {
                wb.close();
            } catch (Exception ignored) {
                // bỏ qua
            }
        }
    }

    private static CodeList code(String rangeName, String parentCode) {
        return new CodeList(rangeName, (m, p) -> m.selectCodeByParents(List.of(parentCode), false));
    }

    private static CodeList codeDesc(String rangeName, String parentCode) {
        return new CodeList(rangeName, (m, p) -> m.selectCodeByParents(List.of(parentCode), true));
    }

    private static CodeList codeIn(String rangeName, String... parentCodes) {
        return new CodeList(rangeName, (m, p) -> m.selectCodeByParents(List.of(parentCodes), false));
    }

    private static CodeList dept(String rangeName) {
        return new CodeList(rangeName, (m, p) -> m.selectDeptList());
    }
}
