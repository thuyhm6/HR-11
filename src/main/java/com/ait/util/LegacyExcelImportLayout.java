package com.ait.util;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.ClassPathResource;

import java.io.InputStream;
import java.text.SimpleDateFormat;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Nhận dạng file người dùng upload theo bố cục file mẫu import của dự án Hanwha_HTSV ({@code templates/HTSV/*.xlsx}):
 * 4 dòng hướng dẫn, dòng 5 = tiêu đề, dòng 6 = dữ liệu mẫu (nền xám), dữ liệu nhập từ dòng 7.
 * <p>
 * Bản gốc yêu cầu người dùng xóa 4 dòng hướng dẫn + dòng mẫu trước khi upload rồi đọc từ dòng 2
 * (ExcelUtilSerImp.prepareForImportExcel). Ở đây tự dò dòng tiêu đề (so với tiêu đề trong file mẫu) và bỏ dòng mẫu
 * nếu còn, nên file giữ nguyên hay đã xóa các dòng đó đều import được. Không thấy tiêu đề mẫu cũ -> {@code -1} để
 * importer dùng bố cục mẫu hiện tại.
 */
public final class LegacyExcelImportLayout {
    private static final Logger log = LoggerFactory.getLogger(LegacyExcelImportLayout.class);

    private static final int TEMPLATE_HEADER_ROW = 4;
    private static final int MAX_SCAN_ROWS = 20;
    private static final Map<String, LegacyExcelImportLayout> CACHE = new ConcurrentHashMap<>();

    private final Map<Integer, String> header;
    private final Map<Integer, String> sample;

    private LegacyExcelImportLayout(Map<Integer, String> header, Map<Integer, String> sample) {
        this.header = header;
        this.sample = sample;
    }

    /** @param templatePath đường dẫn trong {@code templates/}, không có đuôi (vd {@code HTSV/OtApply_add}) */
    public static LegacyExcelImportLayout of(String templatePath) {
        return CACHE.computeIfAbsent(templatePath, LegacyExcelImportLayout::load);
    }

    private static LegacyExcelImportLayout load(String templatePath) {
        Map<Integer, String> header = new LinkedHashMap<>();
        Map<Integer, String> sample = new LinkedHashMap<>();
        ClassPathResource resource = new ClassPathResource("templates/" + templatePath + ".xlsx");
        try (InputStream is = resource.getInputStream(); Workbook wb = new XSSFWorkbook(is)) {
            Sheet sheet = wb.getSheetAt(0);
            read(sheet.getRow(TEMPLATE_HEADER_ROW), header);
            read(sheet.getRow(TEMPLATE_HEADER_ROW + 1), sample);
        } catch (Exception e) {
            log.error("Không đọc được file mẫu {}: {}", resource.getPath(), e.getMessage(), e);
        }
        return new LegacyExcelImportLayout(header, sample);
    }

    private static void read(Row row, Map<Integer, String> target) {
        if (row == null) {
            return;
        }
        for (Cell c : row) {
            String v = norm(text(c));
            if (!v.isEmpty()) {
                target.put(c.getColumnIndex(), v);
            }
        }
    }

    /** Dòng tiêu đề (0-based) của bố cục mẫu cũ trong sheet upload; -1 nếu file không theo mẫu cũ. */
    public int findHeaderRow(Sheet sheet) {
        if (header.isEmpty() || sheet == null) {
            return -1;
        }
        int need = Math.max(2, (int) Math.ceil(header.size() * 0.6));
        int last = Math.min(sheet.getLastRowNum(), MAX_SCAN_ROWS);
        for (int r = 0; r <= last; r++) {
            if (matches(sheet.getRow(r), header) >= need) {
                return r;
            }
        }
        return -1;
    }

    /** Dòng dữ liệu mẫu (nền xám) của file mẫu mà người dùng chưa xóa. */
    public boolean isSampleRow(Row row) {
        if (sample.isEmpty() || row == null) {
            return false;
        }
        return matches(row, sample) >= Math.max(1, (int) Math.ceil(sample.size() * 0.6));
    }

    private static int matches(Row row, Map<Integer, String> expected) {
        if (row == null) {
            return 0;
        }
        int n = 0;
        for (Map.Entry<Integer, String> e : expected.entrySet()) {
            if (e.getValue().equals(norm(text(row.getCell(e.getKey()))))) {
                n++;
            }
        }
        return n;
    }

    /** Dòng không có ô nào có giá trị. */
    public static boolean isBlankRow(Row row) {
        if (row == null) {
            return true;
        }
        for (Cell c : row) {
            if (!text(c).isEmpty()) {
                return false;
            }
        }
        return true;
    }

    /**
     * Giá trị hiển thị của ô; ô công thức (vd VLOOKUP lấy mã từ sheet TemplateCode) lấy kết quả đã lưu trong file.
     * Ô ngày trả dạng yyyy-MM-dd (có giờ thì yyyy-MM-dd HH:mm).
     */
    public static String text(Cell cell) {
        if (cell == null) {
            return "";
        }
        CellType type = cell.getCellType();
        if (type == CellType.FORMULA) {
            type = cell.getCachedFormulaResultType();
        }
        String v;
        switch (type) {
            case STRING -> v = cell.getStringCellValue();
            case BOOLEAN -> v = String.valueOf(cell.getBooleanCellValue());
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    java.util.Date d = cell.getDateCellValue();
                    double frac = cell.getNumericCellValue() % 1;
                    v = new SimpleDateFormat(frac == 0 ? "yyyy-MM-dd" : "yyyy-MM-dd HH:mm").format(d);
                } else {
                    double d = cell.getNumericCellValue();
                    v = d == Math.rint(d) && Math.abs(d) < 1e15 ? String.valueOf((long) d)
                            : new DataFormatter().formatRawCellContents(d, -1, "General");
                }
            }
            default -> v = "";
        }
        return v == null ? "" : v.trim();
    }

    /** {@link #text} rỗng -> null. */
    public static String textOrNull(Cell cell) {
        String v = text(cell);
        return v.isEmpty() ? null : v;
    }

    private static String norm(String s) {
        return s == null ? "" : s.replaceAll("[\\s`]+", " ").trim().toLowerCase(Locale.ROOT);
    }
}
