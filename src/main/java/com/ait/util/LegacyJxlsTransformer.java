package com.ait.util;

import org.apache.commons.jexl3.JexlBuilder;
import org.apache.commons.jexl3.JexlEngine;
import org.apache.commons.jexl3.JexlExpression;
import org.apache.commons.jexl3.JexlFeatures;
import org.apache.commons.jexl3.JexlContext;
import org.apache.commons.jexl3.introspection.JexlPermissions;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.CreationHelper;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.ss.util.CellReference;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Collection;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Engine điền dữ liệu vào file mẫu Excel (.xlsx) viết theo cú pháp jXLS 1.0 - thay cho
 * {@code ExcelTemplateUtil.transformXLS / XLSTransformer} của dự án Hanwha_HTSV (bản cũ chạy jXLS 1.0 + POI 3.8 trên
 * .xls rồi mới đổi sang .xlsx). Các file mẫu trong {@code resources/templates/} đã được chuyển sẵn sang .xlsx, giữ
 * nguyên markup nên dùng trực tiếp được:
 * <ul>
 *   <li>{@code ${expr}}: biểu thức JEXL (vd {@code ${item.LOCAL_NAME}}, {@code ${i.index+1}},
 *       {@code ${ValueList[0].X}}, {@code ${item['VALUE1']}}, {@code ${a.X + a.Y}}). Ô chỉ có 1 biểu thức thì ghi
 *       đúng kiểu (số / ngày / chuỗi); ô trộn chữ + biểu thức thì ghép chuỗi.</li>
 *   <li>{@code <jx:forEach items="${list}" var="x" varStatus="i">} ... {@code </jx:forEach>}: thẻ nằm ở dòng riêng
 *       -> lặp các dòng ở giữa (lồng nhiều cấp, items có thể là {@code map[key]}); thẻ mở và đóng cùng 1 dòng -> lặp
 *       theo cột (các ô phía sau dồn sang phải).</li>
 *   <li>{@code <jx:if test="${...}">} ... {@code </jx:if>}: theo dòng hoặc theo cột (nhánh sai bị bỏ, ô phía sau
 *       dồn sang trái) - giống jXLS 1.0.</li>
 *   <li>{@code $[công thức]}: công thức Excel; tham chiếu ô tự điều chỉnh theo dòng sinh ra: cùng vòng lặp -> ô của
 *       cùng lượt lặp, từ ngoài vòng lặp tham chiếu vào ô trong vòng lặp -> mở rộng thành vùng (vd
 *       {@code $[SUM(C4)]} -> {@code SUM(C4:C20)}). Công thức Excel gốc trong mẫu cũng được điều chỉnh như vậy.</li>
 * </ul>
 * Dòng chứa thẻ mở/đóng theo dòng bị xóa khỏi kết quả (như jXLS 1.0). Style, chiều cao dòng, độ rộng cột, vùng gộp ô
 * (merged region) được giữ / nhân bản theo dòng sinh ra.
 */
public final class LegacyJxlsTransformer {

    private static final Logger log = LoggerFactory.getLogger(LegacyJxlsTransformer.class);

    /**
     * JEXL không strict (null trong phép tính = 0, biến/thuộc tính không có = null) giống JEXL của jXLS 1.0; tắt phép
     * gán / vòng lặp / tạo đối tượng để biểu thức trong file mẫu không gây side effect lên dữ liệu.
     */
    private static final JexlEngine JEXL = new JexlBuilder()
            .strict(false)
            .silent(true)
            .safe(true)
            .cache(2048)
            .permissions(JexlPermissions.RESTRICTED)
            .features(new JexlFeatures()
                    .sideEffect(false)
                    .sideEffectGlobal(false)
                    .newInstance(false)
                    .loops(false)
                    .lambda(false)
                    .pragma(false)
                    .annotation(false))
            .create();

    private static final Pattern TAG = Pattern.compile("<(/?)jx:(forEach|if)((?:\\s+\\w+\\s*=\\s*\"[^\"]*\")*)\\s*>");
    private static final Pattern ATTR = Pattern.compile("(\\w+)\\s*=\\s*\"([^\"]*)\"");
    private static final Pattern EXPR = Pattern.compile("\\$\\{([^}]*)}");
    private static final Pattern SINGLE_EXPR = Pattern.compile("^\\$\\{([^}]*)}$");
    private static final Pattern EMP_ID_EXPR = Pattern.compile("^\\s*\\w+\\s*\\.\\s*(EMPID|EMP_ID)\\s*$", Pattern.CASE_INSENSITIVE);
    /** Tham chiếu ô / vùng A1 trong công thức - bỏ qua tên hàm (LOG10(...)), tham chiếu sheet khác (Sheet!A1), chuỗi. */
    private static final Pattern CELL_REF = Pattern.compile(
            "(?<![A-Za-z0-9_.!$'\"])(\\$?)([A-Z]{1,3})(\\$?)(\\d+)(?::(\\$?)([A-Z]{1,3})(\\$?)(\\d+))?(?![A-Za-z0-9_(!])");

    private LegacyJxlsTransformer() {
    }

    /** Đọc file mẫu .xlsx, điền dữ liệu cho mọi sheet và trả về workbook kết quả (người gọi tự đóng). */
    public static Workbook transform(InputStream template, Map<String, ?> data) throws IOException {
        XSSFWorkbook wb = new XSSFWorkbook(template);
        try {
            transform(wb, data);
            return wb;
        } catch (RuntimeException e) {
            wb.close();
            throw e;
        }
    }

    /** Điền dữ liệu trực tiếp vào workbook đã mở (mọi sheet có markup). */
    public static void transform(Workbook wb, Map<String, ?> data) {
        for (int s = 0; s < wb.getNumberOfSheets(); s++) {
            Sheet sheet = wb.getSheetAt(s);
            if (hasMarkup(sheet)) {
                new SheetRenderer(sheet, data).render();
            }
        }
        wb.setForceFormulaRecalculation(true);
    }

    /** Điền dữ liệu vào 1 sheet. */
    public static void transformSheet(Sheet sheet, Map<String, ?> data) {
        if (hasMarkup(sheet)) {
            new SheetRenderer(sheet, data).render();
            sheet.getWorkbook().setForceFormulaRecalculation(true);
        }
    }

    private static boolean hasMarkup(Sheet sheet) {
        for (Row row : sheet) {
            for (Cell cell : row) {
                if (cell.getCellType() == CellType.STRING) {
                    String v = cell.getStringCellValue();
                    if (v.contains("${") || v.contains("$[") || v.contains("jx:")) {
                        return true;
                    }
                }
            }
        }
        return false;
    }

    // ============================================================ Model file mẫu

    /** Ô của file mẫu (đã chụp lại trước khi xóa dòng). */
    private record TCell(int col, CellStyle style, CellType type, String text, double number, boolean bool) {
    }

    /** Dòng của file mẫu. */
    private static final class TRow {
        final int index;
        final short height;
        final boolean customHeight;
        final boolean zeroHeight;
        final CellStyle rowStyle;
        final TCell[] cells; // theo cột, null = ô trống
        /** Cấu trúc theo cột khi dòng có thẻ cùng dòng; null nếu dòng bình thường. */
        List<HNode> horizontal;

        TRow(Row row, int lastCol) {
            this.index = row.getRowNum();
            this.height = row.getHeight();
            this.customHeight = row.isFormatted() || row.getHeight() != row.getSheet().getDefaultRowHeight();
            this.zeroHeight = row.getZeroHeight();
            this.rowStyle = row.isFormatted() ? row.getRowStyle() : null;
            this.cells = new TCell[Math.max(lastCol, 0)];
            for (Cell c : row) {
                if (c.getColumnIndex() >= cells.length) {
                    continue;
                }
                CellType t = c.getCellType();
                cells[c.getColumnIndex()] = switch (t) {
                    case STRING -> new TCell(c.getColumnIndex(), c.getCellStyle(), t, c.getStringCellValue(), 0, false);
                    case NUMERIC -> new TCell(c.getColumnIndex(), c.getCellStyle(), t, null, c.getNumericCellValue(), false);
                    case BOOLEAN -> new TCell(c.getColumnIndex(), c.getCellStyle(), t, null, 0, c.getBooleanCellValue());
                    case FORMULA -> new TCell(c.getColumnIndex(), c.getCellStyle(), t, c.getCellFormula(), 0, false);
                    default -> new TCell(c.getColumnIndex(), c.getCellStyle(), CellType.BLANK, null, 0, false);
                };
            }
        }

        String text(int col) {
            TCell c = col < cells.length ? cells[col] : null;
            return c != null && c.type == CellType.STRING ? c.text : null;
        }
    }

    /** Thẻ jx đã phân tích. */
    private record Tag(boolean closing, String name, Map<String, String> attrs) {
    }

    /** Khối theo dòng. */
    private sealed interface VNode permits VRow, VLoop, VIf {
    }

    private record VRow(TRow row) implements VNode {
    }

    private record VLoop(int id, String items, String var, String status, List<VNode> body) implements VNode {
    }

    private record VIf(String test, List<VNode> body) implements VNode {
    }

    /** Khối theo cột (trong 1 dòng). */
    private sealed interface HNode permits HCell, HLoop, HIf {
    }

    private record HCell(int col) implements HNode {
    }

    private record HLoop(String items, String var, String status, List<HNode> body) implements HNode {
    }

    private record HIf(String test, List<HNode> body) implements HNode {
    }

    /**
     * Trạng thái vòng lặp - {@code varStatus} của jXLS 1.0 ({@code ${i.index}} bắt đầu từ 0). Dùng Map để JEXL đọc
     * thuộc tính qua {@code get} (không phụ thuộc quyền introspection lớp).
     */
    private static Map<String, Object> loopStatus(int index, int count) {
        Map<String, Object> st = new HashMap<>(4);
        st.put("index", index);
        st.put("count", count);
        st.put("first", index == 0);
        st.put("last", index == count - 1);
        return st;
    }

    // ============================================================ Render 1 sheet

    private static final class SheetRenderer {
        private final Sheet sheet;
        private final Map<String, ?> data;
        private final Workbook wb;
        private final List<TRow> tRows = new ArrayList<>();
        private final List<CellRangeAddress> merged = new ArrayList<>();
        private final Map<Integer, Integer> tplColWidth = new HashMap<>();
        private int loopSeq;

        /** Dòng kết quả sinh ra từ mỗi dòng mẫu. */
        private final Map<Integer, List<OutRow>> outByTpl = new HashMap<>();
        private final List<PendingFormula> formulas = new ArrayList<>();
        /** Cột kết quả -> cột mẫu (chỉ khi có lặp/if theo cột) để chỉnh độ rộng cột. */
        private final Map<Integer, Integer> shiftedCols = new HashMap<>();
        private final Map<CellStyle, CellStyle> dateStyles = new HashMap<>();
        private final Map<CellStyle, CellStyle> dateTimeStyles = new HashMap<>();
        private int outRowIdx;

        SheetRenderer(Sheet sheet, Map<String, ?> data) {
            this.sheet = sheet;
            this.wb = sheet.getWorkbook();
            this.data = data;
        }

        void render() {
            snapshot();
            List<VNode> tree = buildRowTree();
            clearSheet();

            outRowIdx = tRows.isEmpty() ? 0 : tRows.get(0).index;
            Ctx root = new Ctx(null, new HashMap<>(data));
            renderNodes(tree, root, "");

            for (PendingFormula f : formulas) {
                writeFormula(f);
            }
            restoreMergedRegions();
            for (Map.Entry<Integer, Integer> e : shiftedCols.entrySet()) {
                Integer w = tplColWidth.get(e.getValue());
                if (w != null) {
                    sheet.setColumnWidth(e.getKey(), w);
                }
            }
        }

        // ---------- chụp lại file mẫu

        private void snapshot() {
            int maxCol = 0;
            for (Row row : sheet) {
                maxCol = Math.max(maxCol, row.getLastCellNum());
            }
            for (int c = 0; c < maxCol; c++) {
                tplColWidth.put(c, sheet.getColumnWidth(c));
            }
            for (Row row : sheet) {
                tRows.add(new TRow(row, row.getLastCellNum()));
            }
            merged.addAll(sheet.getMergedRegions());
        }

        private void clearSheet() {
            for (int i = sheet.getNumMergedRegions() - 1; i >= 0; i--) {
                sheet.removeMergedRegion(i);
            }
            List<Row> rows = new ArrayList<>();
            sheet.forEach(rows::add);
            for (Row r : rows) {
                sheet.removeRow(r);
            }
        }

        // ---------- phân tích thẻ theo dòng

        private List<VNode> buildRowTree() {
            List<VNode> root = new ArrayList<>();
            Deque stack = new Deque();
            stack.push(new Frame(null, root));

            for (TRow row : tRows) {
                List<int[]> rowTagCols = new ArrayList<>();
                List<Tag> rowTags = new ArrayList<>();
                List<int[]> unmatched = classifyRowTags(row, rowTags, rowTagCols);
                if (unmatched.isEmpty()) {
                    if (!rowTagCols.isEmpty()) {
                        row.horizontal = buildHorizontal(row);
                    }
                    stack.peek().children.add(new VRow(row));
                    continue;
                }
                // Dòng thẻ theo dòng: không xuất ra; mở / đóng khối theo thứ tự cột.
                for (int[] u : unmatched) {
                    Tag tag = rowTags.get(u[1]);
                    if (tag.closing) {
                        if (stack.size() > 1) {
                            stack.pop();
                        } else {
                            log.warn("Thẻ đóng </jx:{}> thừa ở dòng {} sheet {}", tag.name, row.index + 1, sheet.getSheetName());
                        }
                    } else {
                        List<VNode> body = new ArrayList<>();
                        VNode node = "forEach".equals(tag.name)
                                ? new VLoop(++loopSeq, expr(tag.attrs.get("items")), tag.attrs.get("var"), tag.attrs.get("varStatus"), body)
                                : new VIf(expr(tag.attrs.get("test")), body);
                        stack.peek().children.add(node);
                        stack.push(new Frame(node, body));
                    }
                }
            }
            if (stack.size() > 1) {
                log.warn("File mẫu sheet {} còn {} thẻ jx chưa đóng", sheet.getSheetName(), stack.size() - 1);
            }
            return root;
        }

        /**
         * Tìm các thẻ trong dòng; ghép cặp mở/đóng trong cùng dòng (= thẻ theo cột). Trả về các thẻ không ghép được
         * (= thẻ theo dòng) dạng {col, chỉ số trong rowTags}.
         */
        private List<int[]> classifyRowTags(TRow row, List<Tag> rowTags, List<int[]> horizontalCols) {
            List<int[]> open = new ArrayList<>();
            List<int[]> unmatched = new ArrayList<>();
            for (int c = 0; c < row.cells.length; c++) {
                String text = row.text(c);
                if (text == null || !text.contains("jx:")) {
                    continue;
                }
                Matcher m = TAG.matcher(text);
                while (m.find()) {
                    Tag tag = new Tag(!m.group(1).isEmpty(), m.group(2), attrs(m.group(3)));
                    rowTags.add(tag);
                    int[] ref = {c, rowTags.size() - 1};
                    if (!tag.closing) {
                        open.add(ref);
                    } else {
                        int matchIdx = -1;
                        for (int k = open.size() - 1; k >= 0; k--) {
                            if (rowTags.get(open.get(k)[1]).name.equals(tag.name)) {
                                matchIdx = k;
                                break;
                            }
                        }
                        if (matchIdx >= 0) {
                            horizontalCols.add(open.remove(matchIdx));
                            horizontalCols.add(ref);
                        } else {
                            unmatched.add(ref);
                        }
                    }
                }
            }
            unmatched.addAll(open);
            unmatched.sort((a, b) -> a[0] != b[0] ? Integer.compare(a[0], b[0]) : Integer.compare(a[1], b[1]));
            return unmatched;
        }

        /** Dựng cây theo cột cho dòng có thẻ cùng dòng. */
        private List<HNode> buildHorizontal(TRow row) {
            List<HNode> root = new ArrayList<>();
            List<List<HNode>> stack = new ArrayList<>();
            stack.add(root);
            for (int c = 0; c < row.cells.length; c++) {
                String text = row.text(c);
                if (text != null && text.trim().startsWith("<") && TAG.matcher(text).find()) {
                    Matcher m = TAG.matcher(text);
                    while (m.find()) {
                        boolean closing = !m.group(1).isEmpty();
                        if (closing) {
                            if (stack.size() > 1) {
                                stack.remove(stack.size() - 1);
                            }
                        } else {
                            Map<String, String> a = attrs(m.group(3));
                            List<HNode> body = new ArrayList<>();
                            HNode node = "forEach".equals(m.group(2))
                                    ? new HLoop(expr(a.get("items")), a.get("var"), a.get("varStatus"), body)
                                    : new HIf(expr(a.get("test")), body);
                            stack.get(stack.size() - 1).add(node);
                            stack.add(body);
                        }
                    }
                    continue;
                }
                stack.get(stack.size() - 1).add(new HCell(c));
            }
            return root;
        }

        // ---------- render

        private void renderNodes(List<VNode> nodes, Ctx ctx, String key) {
            for (VNode node : nodes) {
                if (node instanceof VRow r) {
                    renderRow(r.row, ctx, key);
                } else if (node instanceof VLoop loop) {
                    List<?> items = toList(eval(loop.items, ctx));
                    for (int i = 0; i < items.size(); i++) {
                        Ctx child = childContext(ctx, loop.var, items.get(i), loop.status, loopStatus(i, items.size()));
                        renderNodes(loop.body, child, key + loop.id + "." + i + "/");
                    }
                } else if (node instanceof VIf vif) {
                    if (truthy(eval(vif.test, ctx))) {
                        renderNodes(vif.body, ctx, key);
                    }
                }
            }
        }

        private void renderRow(TRow t, Ctx ctx, String key) {
            Row row = sheet.createRow(outRowIdx);
            if (t.customHeight) {
                row.setHeight(t.height);
            }
            row.setZeroHeight(t.zeroHeight);
            if (t.rowStyle != null) {
                row.setRowStyle(t.rowStyle);
            }
            int[] colMap = new int[t.cells.length];
            Arrays.fill(colMap, -1);
            OutRow out = new OutRow(outRowIdx, key, colMap);
            outByTpl.computeIfAbsent(t.index, k -> new ArrayList<>()).add(out);

            if (t.horizontal == null) {
                for (int c = 0; c < t.cells.length; c++) {
                    colMap[c] = c;
                    if (t.cells[c] != null) {
                        writeCell(row, c, t.cells[c], ctx, out, t.index);
                    }
                }
            } else {
                int[] next = {0};
                renderHorizontal(t.horizontal, t, row, ctx, out, next);
            }
            outRowIdx++;
        }

        private void renderHorizontal(List<HNode> nodes, TRow t, Row row, Ctx ctx, OutRow out, int[] next) {
            for (HNode node : nodes) {
                if (node instanceof HCell hc) {
                    int outCol = next[0]++;
                    if (out.colMap[hc.col] < 0) {
                        out.colMap[hc.col] = outCol;
                    }
                    if (outCol != hc.col) {
                        shiftedCols.putIfAbsent(outCol, hc.col);
                    }
                    TCell cell = t.cells[hc.col];
                    if (cell != null) {
                        writeCell(row, outCol, cell, ctx, out, t.index);
                    }
                } else if (node instanceof HLoop loop) {
                    List<?> items = toList(eval(loop.items, ctx));
                    for (int i = 0; i < items.size(); i++) {
                        Ctx child = childContext(ctx, loop.var, items.get(i), loop.status, loopStatus(i, items.size()));
                        renderHorizontal(loop.body, t, row, child, out, next);
                    }
                } else if (node instanceof HIf hif) {
                    if (truthy(eval(hif.test, ctx))) {
                        renderHorizontal(hif.body, t, row, ctx, out, next);
                    }
                }
            }
        }

        private void writeCell(Row row, int col, TCell t, Ctx ctx, OutRow out, int tplRow) {
            Cell cell = row.createCell(col);
            cell.setCellStyle(t.style);
            switch (t.type) {
                case NUMERIC -> cell.setCellValue(t.number);
                case BOOLEAN -> cell.setCellValue(t.bool);
                case FORMULA -> formulas.add(new PendingFormula(cell, t.text, out, tplRow));
                case STRING -> writeText(cell, t, ctx, out, tplRow);
                default -> {
                    // ô trống chỉ giữ style
                }
            }
        }

        private void writeText(Cell cell, TCell t, Ctx ctx, OutRow out, int tplRow) {
            String text = t.text;
            String trimmed = text.trim();
            if (trimmed.startsWith("$[") && trimmed.endsWith("]")) {
                String formula = interpolate(trimmed.substring(2, trimmed.length() - 1), ctx);
                formulas.add(new PendingFormula(cell, formula, out, tplRow));
                return;
            }
            if (!text.contains("${")) {
                cell.setCellValue(text);
                return;
            }
            Matcher single = SINGLE_EXPR.matcher(trimmed);
            if (single.matches()) {
                String e = single.group(1);
                Object value = eval(expr(e), ctx);
                if (EMP_ID_EXPR.matcher(e).matches()) {
                    ExcelCellUtil.setEmpIdCell(cell, value);
                } else {
                    setTyped(cell, value, t.style);
                }
                return;
            }
            cell.setCellValue(interpolate(text, ctx));
        }

        private String interpolate(String text, Ctx ctx) {
            Matcher m = EXPR.matcher(text);
            StringBuilder sb = new StringBuilder();
            while (m.find()) {
                Object v = eval(expr(m.group(1)), ctx);
                m.appendReplacement(sb, Matcher.quoteReplacement(v == null ? "" : display(v)));
            }
            m.appendTail(sb);
            return sb.toString();
        }

        private void setTyped(Cell cell, Object value, CellStyle style) {
            if (value == null) {
                cell.setBlank();
            } else if (value instanceof BigDecimal bd) {
                // > 15 chữ số (số tài khoản, CMND...) giữ dạng chuỗi để Excel không làm tròn
                if (bd.precision() > 15) {
                    cell.setCellValue(bd.toPlainString());
                } else {
                    cell.setCellValue(bd.doubleValue());
                }
            } else if (value instanceof Number n) {
                cell.setCellValue(n.doubleValue());
            } else if (value instanceof Boolean b) {
                cell.setCellValue(b);
            } else if (value instanceof java.util.Date d) {
                cell.setCellValue(d);
                if (!DateUtil.isADateFormat(style.getDataFormat(), style.getDataFormatString())) {
                    cell.setCellStyle(dateStyle(style, hasTime(d)));
                }
            } else if (value instanceof java.time.temporal.TemporalAccessor ta) {
                cell.setCellValue(ta.toString());
            } else if (value instanceof java.sql.Clob clob) {
                try {
                    cell.setCellValue(clob.getSubString(1, (int) Math.min(clob.length(), 32_767)));
                } catch (java.sql.SQLException e) {
                    cell.setBlank();
                }
            } else {
                String s = value.toString();
                cell.setCellValue(s.length() > 32_767 ? s.substring(0, 32_767) : s);
            }
        }

        private CellStyle dateStyle(CellStyle base, boolean withTime) {
            Map<CellStyle, CellStyle> cache = withTime ? dateTimeStyles : dateStyles;
            return cache.computeIfAbsent(base, b -> {
                CellStyle s = wb.createCellStyle();
                s.cloneStyleFrom(b);
                CreationHelper helper = wb.getCreationHelper();
                s.setDataFormat(helper.createDataFormat().getFormat(withTime ? "dd/mm/yyyy hh:mm" : "dd/mm/yyyy"));
                return s;
            });
        }

        // ---------- công thức

        private void writeFormula(PendingFormula f) {
            String translated = translateFormula(f.formula, f.out);
            try {
                f.cell.setCellFormula(translated);
            } catch (Exception e) {
                log.warn("Công thức không hợp lệ ở {}!{}: {} ({})", sheet.getSheetName(),
                        new CellReference(f.cell).formatAsString(), translated, e.getMessage());
                f.cell.setCellValue(translated);
            }
        }

        private String translateFormula(String formula, OutRow current) {
            StringBuilder sb = new StringBuilder();
            int pos = 0;
            boolean inString = false;
            for (int i = 0; i < formula.length(); i++) {
                if (formula.charAt(i) == '"') {
                    if (!inString) {
                        sb.append(translateRefs(formula.substring(pos, i), current));
                        pos = i;
                    } else {
                        sb.append(formula, pos, i + 1);
                        pos = i + 1;
                    }
                    inString = !inString;
                }
            }
            String rest = formula.substring(pos);
            sb.append(inString ? rest : translateRefs(rest, current));
            return sb.toString();
        }

        private String translateRefs(String part, OutRow current) {
            Matcher m = CELL_REF.matcher(part);
            StringBuilder sb = new StringBuilder();
            while (m.find()) {
                int c1 = CellReference.convertColStringToIndex(m.group(2));
                int r1 = Integer.parseInt(m.group(4)) - 1;
                String replacement;
                if (m.group(6) == null) {
                    Range rg = resolve(r1, c1, current);
                    if (rg == null) {
                        replacement = "0";
                    } else if (rg.first == rg.last) {
                        replacement = ref(m.group(1), rg.col, m.group(3), rg.first);
                    } else {
                        replacement = ref(m.group(1), rg.col, m.group(3), rg.first) + ":" + ref(m.group(1), rg.col, m.group(3), rg.last);
                    }
                } else {
                    int c2 = CellReference.convertColStringToIndex(m.group(6));
                    int r2 = Integer.parseInt(m.group(8)) - 1;
                    Range a = resolve(r1, c1, current);
                    Range b = resolve(r2, c2, current);
                    if (a == null && b == null) {
                        replacement = "0";
                    } else {
                        if (a == null) {
                            a = b;
                        }
                        if (b == null) {
                            b = a;
                        }
                        replacement = ref(m.group(1), a.col, m.group(3), Math.min(a.first, b.first)) + ":"
                                + ref(m.group(5), b.col, m.group(7), Math.max(a.last, b.last));
                    }
                }
                m.appendReplacement(sb, Matcher.quoteReplacement(replacement));
            }
            m.appendTail(sb);
            return sb.toString();
        }

        private static String ref(String colAbs, int col, String rowAbs, int row) {
            return colAbs + CellReference.convertNumToColString(col) + rowAbs + (row + 1);
        }

        /**
         * Ánh xạ ô mẫu (dòng, cột) sang ô kết quả nhìn từ vị trí công thức: cùng lượt lặp (hoặc lượt lặp cha) -> 1 ô;
         * công thức nằm ngoài vòng lặp chứa ô đó -> cả vùng các dòng sinh ra; dòng mẫu không sinh ra dòng nào -> null.
         * Ô nằm ngoài vùng có dữ liệu mẫu (vd tham chiếu dòng trống phía dưới) dịch theo độ lệch của dòng mẫu gần nhất.
         */
        private Range resolve(int tplRow, int tplCol, OutRow current) {
            List<OutRow> instances = outByTpl.get(tplRow);
            if (instances == null) {
                if (isTemplateRow(tplRow)) {
                    return null; // dòng thẻ hoặc dòng thuộc vòng lặp rỗng / nhánh if sai
                }
                return new Range(tplCol, tplRow + offsetBefore(tplRow), tplRow + offsetBefore(tplRow));
            }
            OutRow best = null;
            for (OutRow o : instances) {
                if (current.key.startsWith(o.key) && (best == null || o.key.length() > best.key.length())) {
                    best = o;
                }
            }
            if (best != null) {
                return new Range(best.col(tplCol), best.index, best.index);
            }
            int first = Integer.MAX_VALUE;
            int last = -1;
            OutRow sample = null;
            for (OutRow o : instances) {
                if (o.key.startsWith(current.key)) {
                    first = Math.min(first, o.index);
                    last = Math.max(last, o.index);
                    sample = o;
                }
            }
            if (sample == null) {
                sample = instances.get(0);
                first = sample.index;
                last = sample.index;
            }
            return new Range(sample.col(tplCol), first, last);
        }

        private boolean isTemplateRow(int tplRow) {
            for (TRow r : tRows) {
                if (r.index == tplRow) {
                    return true;
                }
            }
            return false;
        }

        /** Độ lệch dòng của dòng mẫu gần nhất phía trên có dòng kết quả (cho ô không có trong file mẫu). */
        private int offsetBefore(int tplRow) {
            int bestTpl = -1;
            int bestOut = 0;
            for (Map.Entry<Integer, List<OutRow>> e : outByTpl.entrySet()) {
                if (e.getKey() < tplRow && e.getKey() > bestTpl) {
                    bestTpl = e.getKey();
                    List<OutRow> l = e.getValue();
                    bestOut = l.get(l.size() - 1).index;
                }
            }
            return bestTpl < 0 ? 0 : bestOut - bestTpl;
        }

        // ---------- merged region

        private void restoreMergedRegions() {
            for (CellRangeAddress region : merged) {
                List<OutRow> starts = outByTpl.get(region.getFirstRow());
                List<OutRow> ends = outByTpl.get(region.getLastRow());
                if (starts == null || ends == null) {
                    continue;
                }
                for (OutRow s : starts) {
                    OutRow e = matchingEnd(s, ends);
                    if (e == null) {
                        continue;
                    }
                    int c1 = s.col(region.getFirstColumn());
                    int c2 = e.col(region.getLastColumn());
                    if (e.index < s.index || c2 < c1 || (e.index == s.index && c1 == c2)) {
                        continue;
                    }
                    try {
                        sheet.addMergedRegion(new CellRangeAddress(s.index, e.index, c1, c2));
                    } catch (IllegalStateException | IllegalArgumentException ex) {
                        log.debug("Bỏ qua merged region trùng ở sheet {}: {}", sheet.getSheetName(), ex.getMessage());
                    }
                }
            }
        }

        private OutRow matchingEnd(OutRow start, List<OutRow> ends) {
            if (start.colMapSameRow(ends)) {
                return start;
            }
            OutRow fallback = null;
            for (OutRow e : ends) {
                if (e.key.equals(start.key)) {
                    return e;
                }
                if (fallback == null && (start.key.startsWith(e.key) || e.key.startsWith(start.key)) && e.index >= start.index) {
                    fallback = e;
                }
            }
            return fallback;
        }
    }

    private record Range(int col, int first, int last) {
    }

    private record OutRow(int index, String key, int[] colMap) {
        int col(int tplCol) {
            if (tplCol < colMap.length && colMap[tplCol] >= 0) {
                return colMap[tplCol];
            }
            return tplCol;
        }

        boolean colMapSameRow(List<OutRow> ends) {
            for (OutRow e : ends) {
                if (e == this) {
                    return true;
                }
            }
            return false;
        }
    }

    private record PendingFormula(Cell cell, String formula, OutRow out, int tplRow) {
    }

    private record Frame(Object node, List<VNode> children) {
    }

    /** Stack nhỏ cho Frame (tránh java.util.Deque để giữ kiểu rõ ràng). */
    private static final class Deque {
        private final List<Frame> items = new ArrayList<>();

        void push(Frame f) {
            items.add(f);
        }

        Frame pop() {
            return items.remove(items.size() - 1);
        }

        Frame peek() {
            return items.get(items.size() - 1);
        }

        int size() {
            return items.size();
        }
    }

    // ============================================================ Tiện ích biểu thức

    private static Map<String, String> attrs(String s) {
        Map<String, String> map = new HashMap<>();
        Matcher m = ATTR.matcher(s == null ? "" : s);
        while (m.find()) {
            map.put(m.group(1), m.group(2));
        }
        return map;
    }

    /** Bỏ {@code ${ }} bao ngoài (thuộc tính items/test) và chuẩn hóa khoảng trắng sau dấu chấm ({@code PST. X}). */
    private static String expr(String s) {
        if (s == null) {
            return null;
        }
        String e = s.trim();
        if (e.startsWith("${") && e.endsWith("}")) {
            e = e.substring(2, e.length() - 1);
        }
        return e.replaceAll("\\.\\s+", ".").trim();
    }

    private static Object eval(String expression, Ctx ctx) {
        if (expression == null || expression.isEmpty()) {
            return null;
        }
        try {
            JexlExpression e = JEXL.createExpression(expression);
            return e.evaluate(ctx);
        } catch (Exception e) {
            log.debug("Không tính được biểu thức '{}': {}", expression, e.getMessage());
            return null;
        }
    }

    private static Ctx childContext(Ctx parent, String var, Object item, String status, Map<String, Object> st) {
        Map<String, Object> vars = new HashMap<>(4);
        if (var != null) {
            vars.put(var, item);
        }
        if (status != null) {
            vars.put(status, st);
        }
        return new Ctx(parent, vars);
    }

    /** Context JEXL theo phạm vi: biến vòng lặp ở context con, tra ngược lên context cha. */
    private static final class Ctx implements JexlContext {
        private final Ctx parent;
        private final Map<String, Object> vars;

        Ctx(Ctx parent, Map<String, Object> vars) {
            this.parent = parent;
            this.vars = vars;
        }

        @Override
        public Object get(String name) {
            for (Ctx c = this; c != null; c = c.parent) {
                if (c.vars.containsKey(name)) {
                    return c.vars.get(name);
                }
            }
            return null;
        }

        @Override
        public void set(String name, Object value) {
            vars.put(name, value);
        }

        @Override
        public boolean has(String name) {
            for (Ctx c = this; c != null; c = c.parent) {
                if (c.vars.containsKey(name)) {
                    return true;
                }
            }
            return false;
        }
    }

    private static List<?> toList(Object v) {
        if (v == null) {
            return List.of();
        }
        if (v instanceof List<?> l) {
            return l;
        }
        if (v instanceof Collection<?> c) {
            return new ArrayList<>(c);
        }
        if (v instanceof Object[] arr) {
            return Arrays.asList(arr);
        }
        if (v instanceof Map<?, ?> m) {
            return new ArrayList<>(m.values());
        }
        if (v instanceof Iterator<?> it) {
            List<Object> l = new ArrayList<>();
            it.forEachRemaining(l::add);
            return l;
        }
        return List.of(v);
    }

    private static boolean truthy(Object v) {
        if (v == null) {
            return false;
        }
        if (v instanceof Boolean b) {
            return b;
        }
        if (v instanceof Number n) {
            return n.doubleValue() != 0;
        }
        if (v instanceof String s) {
            return !s.isEmpty() && !"false".equalsIgnoreCase(s);
        }
        return true;
    }

    private static String display(Object v) {
        if (v instanceof BigDecimal bd) {
            return bd.stripTrailingZeros().toPlainString();
        }
        if (v instanceof Double d && d == Math.rint(d) && !d.isInfinite()) {
            return String.valueOf(d.longValue());
        }
        if (v instanceof java.util.Date d) {
            return new java.text.SimpleDateFormat(hasTime(d) ? "dd/MM/yyyy HH:mm" : "dd/MM/yyyy").format(d);
        }
        return v.toString();
    }

    private static boolean hasTime(java.util.Date d) {
        Calendar cal = Calendar.getInstance();
        cal.setTime(d);
        return cal.get(Calendar.HOUR_OF_DAY) != 0 || cal.get(Calendar.MINUTE) != 0 || cal.get(Calendar.SECOND) != 0;
    }
}
