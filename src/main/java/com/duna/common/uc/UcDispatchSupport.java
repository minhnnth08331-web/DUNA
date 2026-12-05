package com.duna.common.uc;

import com.duna.common.util.DBConnection;
import com.duna.common.util.FileUploadUtil;
import com.duna.common.util.RequestUtil;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Tien ich ho tro thuc thi Use Case & chuan hoa ket qua cho Giao dien / JSON.
 */
public final class UcDispatchSupport {

    private UcDispatchSupport() {
    }

    public static String str(HttpServletRequest req, String name, String def) {
        String v = req.getParameter(name);
        return (v == null || v.trim().isEmpty()) ? def : v.trim();
    }

    public static String safeDate(HttpServletRequest req, String name, String def) {
        return RequestUtil.getSafeDate(req, name, def);
    }

    public static int numInt(HttpServletRequest req, String name, int def) {
        String v = req.getParameter(name);
        if (v == null || v.trim().isEmpty()) return def;
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    public static long numLong(HttpServletRequest req, String name, long def) {
        String v = req.getParameter(name);
        if (v == null || v.trim().isEmpty()) return def;
        try {
            return Long.parseLong(v.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    public static double numDouble(HttpServletRequest req, String name, double def) {
        String v = req.getParameter(name);
        if (v == null || v.trim().isEmpty()) return def;
        try {
            return Double.parseDouble(v.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    public static boolean bool(HttpServletRequest req, String name, boolean def) {
        String v = req.getParameter(name);
        if (v == null || v.trim().isEmpty()) return def;
        return "true".equalsIgnoreCase(v.trim()) || "1".equals(v.trim()) || "on".equalsIgnoreCase(v.trim());
    }

    public static int sessionUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s != null && s.getAttribute("userId") instanceof Number) {
            return ((Number) s.getAttribute("userId")).intValue();
        }
        return 1;
    }

    public static List<Map<String, Object>> wrapMap(Map<String, Object> m, String ucCode, String emptyNote) {
        if (m == null || m.isEmpty()) {
            return wrapScalar(ucCode, emptyNote, "Không có dữ liệu phù hợp");
        }
        List<Map<String, Object>> list = new ArrayList<>();
        list.add(m);
        return list;
    }

    public static List<Map<String, Object>> wrapScalar(String ucCode, Object resultValue, String note) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("maUC", ucCode);
        row.put("ketQua", resultValue);
        row.put("trangThai", note);
        return Collections.singletonList(row);
    }

    public static List<Map<String, Object>> wrapAffected(String ucCode, long affected, String okMsg, String skipMsg) {
        Map<String, Object> row = new LinkedHashMap<>();
        row.put("maUC", ucCode);
        row.put("banGhiAnhHuong", affected);
        row.put("status", affected > 0 ? "COMPLETED" : "SKIPPED");
        row.put("ghiChu", affected > 0 ? okMsg : skipMsg);
        return Collections.singletonList(row);
    }

    /**
     * Thuc thi truc tiep cau lenh SQL co gan tham so tu nguoi dung chon/nhap qua PreparedStatement.
     */
    public static List<Map<String, Object>> executeUcSql(UcRegistry.UcMeta meta, HttpServletRequest req) {
        if (meta == null) {
            return wrapScalar("UC", "NO_META", "Không tìm thấy Use Case");
        }
        String tpl = (meta.getExecSql() != null && !meta.getExecSql().trim().isEmpty())
                ? meta.getExecSql()
                : meta.getSql();
        if (tpl == null || tpl.trim().isEmpty()) {
            return wrapScalar(meta.getCode(), "NO_SQL", "Chưa có câu lệnh SQL cho Use Case");
        }
        Map<String, String> values = collectParamValues(meta, req);
        try (Connection conn = DBConnection.getConnection()) {
            return runParameterized(meta, conn, tpl, values);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi SQL " + meta.getCode() + ": " + e.getMessage(), e);
        }
    }

    /**
     * Giu tuong thich chu ky cu khi chi truyen keyword.
     */
    public static List<Map<String, Object>> executeUcSql(UcRegistry.UcMeta meta, String keyword) {
        if (meta == null) {
            return wrapScalar("UC", "NO_META", "Không tìm thấy Use Case");
        }
        Map<String, String> values = collectParamValues(meta, null);
        if (keyword != null && !keyword.trim().isEmpty()) {
            values.put("keyword", keyword.trim());
        }
        String tpl = (meta.getExecSql() != null && !meta.getExecSql().trim().isEmpty())
                ? meta.getExecSql()
                : meta.getSql();
        try (Connection conn = DBConnection.getConnection()) {
            return runParameterized(meta, conn, tpl, values);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi SQL " + meta.getCode() + ": " + e.getMessage(), e);
        }
    }

    /**
     * Kiem thu thuc thi SQL cua mot UC (ca cau lenh tham so hoa) trong giao dich rollback.
     */
    public static void verifyUcSqlInRollback(UcRegistry.UcMeta meta) throws SQLException {
        String tpl = (meta.getExecSql() != null && !meta.getExecSql().trim().isEmpty())
                ? meta.getExecSql()
                : meta.getSql();
        Map<String, String> values = collectParamValues(meta, null);
        Map<String, List<Map<String, String>>> lookups = loadLookupOptions();
        if (meta.getParams() != null) {
            for (UcRegistry.ParamSpec p : meta.getParams()) {
                String lk = p.getLookupKey();
                if (!lk.isEmpty() && lookups.containsKey(lk) && !lookups.get(lk).isEmpty()) {
                    List<Map<String, String>> opts = lookups.get(lk);
                    String cur = values.get(p.getName());
                    boolean found = false;
                    for (Map<String, String> opt : opts) {
                        if (cur != null && cur.equals(opt.get("value"))) {
                            found = true;
                            break;
                        }
                    }
                    if (!found) {
                        values.put(p.getName(), opts.get(0).get("value"));
                    }
                }
            }
        }
        try (Connection conn = DBConnection.getConnection()) {
            boolean origAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                runParameterized(meta, conn, tpl, values);
            } finally {
                conn.rollback();
                conn.setAutoCommit(origAutoCommit);
            }
        }
    }

    /**
     * Nap danh sach gia tri chon san (dropdown) tu SQL Server de nguoi dung chon truc tiep tren UI.
     */
    public static Map<String, List<Map<String, String>>> loadLookupOptions() {
        Map<String, List<Map<String, String>>> out = new LinkedHashMap<>();
        try (Connection conn = DBConnection.getConnection()) {
            out.put("categories", queryPairs(conn, "SELECT TOP 50 CAST(category_id AS VARCHAR(20)) AS v, CAST(category_id AS VARCHAR(20)) + N' - ' + category_name AS l FROM categories ORDER BY category_id"));
            out.put("collections", queryPairs(conn, "SELECT TOP 50 CAST(collection_id AS VARCHAR(20)) AS v, CAST(collection_id AS VARCHAR(20)) + N' - ' + collection_name AS l FROM collections ORDER BY collection_id"));
            out.put("colors", queryPairs(conn, "SELECT TOP 50 CAST(color_id AS VARCHAR(20)) AS v, CAST(color_id AS VARCHAR(20)) + N' - ' + color_name AS l FROM colors ORDER BY color_id"));
            out.put("sizes", queryPairs(conn, "SELECT TOP 50 CAST(size_id AS VARCHAR(20)) AS v, size_code + N' (' + category_type + N')' AS l FROM sizes ORDER BY category_type, display_order"));
            out.put("products", queryPairs(conn, "SELECT TOP 60 CAST(product_id AS VARCHAR(20)) AS v, N'[' + product_code + N'] ' + product_name AS l FROM products ORDER BY product_id"));
            out.put("variants", queryPairs(conn, "SELECT TOP 60 CAST(variant_id AS VARCHAR(20)) AS v, CAST(variant_id AS VARCHAR(20)) + N' - ' + sku AS l FROM product_variants ORDER BY variant_id"));
            out.put("users", queryPairs(conn, "SELECT TOP 60 CAST(user_id AS VARCHAR(20)) AS v, CAST(user_id AS VARCHAR(20)) + N' - ' + full_name + N' (' + ISNULL(phone, email) + N')' AS l FROM users ORDER BY user_id"));
            out.put("roles", queryPairs(conn, "SELECT TOP 30 CAST(role_id AS VARCHAR(20)) AS v, role_code + N' - ' + role_name AS l FROM roles ORDER BY role_id"));
            out.put("customers", queryPairs(conn, "SELECT TOP 60 CAST(customer_id AS VARCHAR(20)) AS v, N'[' + customer_code + N'] ' + full_name AS l FROM customers ORDER BY customer_id"));
            out.put("orders", queryPairs(conn, "SELECT TOP 60 CAST(order_id AS VARCHAR(20)) AS v, order_code + N' — ' + REPLACE(CONVERT(VARCHAR(30), CAST(total_amount AS MONEY), 1), '.00', '') + N' đ [' + status + N' - ' + payment_status + N']' AS l FROM orders ORDER BY CASE WHEN payment_status = 'UNPAID' THEN 0 ELSE 1 END, order_id DESC"));
            out.put("vouchers", queryPairs(conn, "SELECT TOP 40 CAST(voucher_id AS VARCHAR(20)) AS v, voucher_code + N' - ' + voucher_name AS l FROM vouchers ORDER BY voucher_id"));
            out.put("payments", queryPairs(conn, "SELECT TOP 50 CAST(p.payment_id AS VARCHAR(20)) AS v, N'TT #' + CAST(p.payment_id AS VARCHAR(20)) + N' (' + o.order_code + N') - ' + pm.method_code + N' - ' + REPLACE(CONVERT(VARCHAR(30), CAST(p.amount AS MONEY), 1), '.00', '') + N' đ [' + p.status + N']' AS l FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id ORDER BY CASE WHEN p.status = 'PENDING' THEN 0 ELSE 1 END, p.payment_id DESC"));
            out.put("returns", queryPairs(conn, "SELECT TOP 40 CAST(return_id AS VARCHAR(20)) AS v, return_code + N' [' + request_type + N' - ' + status + N']' AS l FROM return_requests ORDER BY return_id DESC"));
            out.put("occasions", queryPairs(conn, "SELECT TOP 30 CAST(occasion_id AS VARCHAR(20)) AS v, occasion_name + N' (Mức ' + CAST(formal_level AS VARCHAR(5)) + N')' AS l FROM occasions ORDER BY formal_level"));
            out.put("body_shapes", queryPairs(conn, "SELECT TOP 20 CAST(body_shape_id AS VARCHAR(20)) AS v, shape_name AS l FROM body_shapes ORDER BY body_shape_id"));
            out.put("outfits", queryPairs(conn, "SELECT TOP 40 CAST(outfit_id AS VARCHAR(20)) AS v, outfit_code + N' - ' + outfit_name AS l FROM outfits ORDER BY outfit_id"));
            out.put("outfit_items", queryPairs(conn, "SELECT TOP 50 CAST(oi.outfit_item_id AS VARCHAR(20)) AS v, N'#' + CAST(oi.outfit_item_id AS VARCHAR(10)) + N' [' + o.outfit_code + N'] ' + p.product_name + N' (' + oi.item_role + N')' AS l FROM outfit_items oi JOIN outfits o ON oi.outfit_id = o.outfit_id JOIN products p ON oi.product_id = p.product_id ORDER BY oi.outfit_item_id"));
            out.put("color_rules", queryPairs(conn, "SELECT TOP 50 CAST(cmr.rule_id AS VARCHAR(20)) AS v, N'#' + CAST(cmr.rule_id AS VARCHAR(10)) + N' ' + c1.color_name + N' + ' + c2.color_name + N' (' + CAST(cmr.matching_harmony_score AS VARCHAR(5)) + N' điểm)' AS l FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id JOIN colors c2 ON cmr.bottom_color_id = c2.color_id ORDER BY cmr.rule_id"));
            out.put("size_rules", queryPairs(conn, "SELECT TOP 50 CAST(srr.rule_id AS VARCHAR(20)) AS v, N'#' + CAST(srr.rule_id AS VARCHAR(10)) + N' ' + c.category_name + N' | ' + srr.form_fit + N' -> Size ' + s.size_code AS l FROM size_recommendation_rules srr JOIN categories c ON srr.category_id = c.category_id JOIN sizes s ON srr.recommended_size_id = s.size_id ORDER BY srr.rule_id"));
            out.put("tickets", queryPairs(conn, "SELECT TOP 40 CAST(ticket_id AS VARCHAR(20)) AS v, ticket_code + N' - ' + subject AS l FROM support_tickets ORDER BY ticket_id DESC"));
            out.put("posts", queryPairs(conn, "SELECT TOP 40 CAST(post_id AS VARCHAR(20)) AS v, CAST(post_id AS VARCHAR(20)) + N' - ' + title AS l FROM blog_posts ORDER BY post_id DESC"));
        } catch (Exception ignored) {
        }
        return out;
    }

    private static List<Map<String, String>> queryPairs(Connection conn, String sql) {
        List<Map<String, String>> list = new ArrayList<>();
        try (Statement st = conn.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String, String> m = new LinkedHashMap<>();
                m.put("value", rs.getString(1));
                m.put("label", rs.getString(2));
                list.add(m);
            }
        } catch (Exception ignored) {
        }
        return list;
    }

    private static Map<String, String> collectParamValues(UcRegistry.UcMeta meta, HttpServletRequest req) {
        Map<String, String> values = new LinkedHashMap<>();
        if (meta.getParams() != null) {
            for (UcRegistry.ParamSpec p : meta.getParams()) {
                String val = null;
                if (req != null && "file".equalsIgnoreCase(p.getType())) {
                    val = FileUploadUtil.saveUploadedFile(req, p.getName(), "outfits");
                }
                if (val == null) {
                    val = req != null ? req.getParameter(p.getName()) : null;
                }
                if (val == null || val.trim().isEmpty()) {
                    val = p.getDefaultValue() != null ? p.getDefaultValue() : "";
                } else {
                    val = val.trim();
                }
                values.put(p.getName(), val);
            }
        }
        return values;
    }

    /**
     * Xem truoc ban ghi muc tieu truoc khi sua/xoa (UC169, UC170, UC179, UC181, UC188, v.v.).
     */
    public static List<Map<String, Object>> previewTarget(UcRegistry.UcMeta meta, HttpServletRequest req) {
        if (meta == null) {
            return wrapScalar("PREVIEW", "NO_META", "Không tìm thấy Use Case");
        }
        String code = meta.getCode();
        String previewSql = null;
        if ("UC169".equals(code)) {
            previewSql = "SELECT oi.outfit_item_id, o.outfit_code, o.outfit_name, p.product_code, p.product_name, oi.item_role, oi.is_optional FROM outfit_items oi JOIN outfits o ON oi.outfit_id = o.outfit_id JOIN products p ON oi.product_id = p.product_id WHERE oi.outfit_item_id = :itemId;";
        } else if ("UC170".equals(code)) {
            previewSql = "SELECT o.outfit_id, o.outfit_code, o.outfit_name, occ.occasion_name, o.style_type, bs.shape_name, (SELECT COUNT(*) FROM outfit_items oi WHERE oi.outfit_id = o.outfit_id) AS total_items FROM outfits o LEFT JOIN occasions occ ON o.occasion_id = occ.occasion_id LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id WHERE o.outfit_id = :outfitId;";
        } else if ("UC179".equals(code) || "UC163".equals(code)) {
            previewSql = "SELECT o.outfit_id, o.outfit_code, o.outfit_name, o.style_type, occ.occasion_name, bs.shape_name, o.description FROM outfits o JOIN occasions occ ON o.occasion_id = occ.occasion_id LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id WHERE o.occasion_id = :occasionId;";
        } else if ("UC181".equals(code)) {
            previewSql = "SELECT o.outfit_id, o.outfit_code, o.outfit_name, occ.occasion_name, o.style_type FROM outfits o JOIN occasions occ ON o.occasion_id = occ.occasion_id WHERE o.outfit_id = :outfitId;";
        } else if ("UC188".equals(code)) {
            previewSql = "SELECT occ.occasion_id, occ.occasion_code, occ.occasion_name, occ.formal_level, occ.season, COUNT(o.outfit_id) AS total_outfits FROM occasions occ LEFT JOIN outfits o ON occ.occasion_id = o.occasion_id WHERE occ.occasion_id = :occasionId GROUP BY occ.occasion_id, occ.occasion_code, occ.occasion_name, occ.formal_level, occ.season;";
        } else if ("UC150".equals(code) || "UC151".equals(code) || "UC152".equals(code) || "UC153".equals(code) || "UC154".equals(code) || "UC155".equals(code)) {
            previewSql = "SELECT rr.return_id, rr.return_code, o.order_code, c.full_name, rr.request_type, rr.reason, rr.status, rr.created_at FROM return_requests rr JOIN orders o ON rr.order_id = o.order_id JOIN customers c ON rr.customer_id = c.customer_id WHERE rr.return_id = :returnId;";
        } else if ("UC130".equals(code) || "UC132".equals(code) || "UC136".equals(code) || "UC140".equals(code)) {
            previewSql = "SELECT p.payment_id, o.order_code, o.total_amount, o.payment_status, pm.method_code, pm.method_name, p.transaction_ref, p.amount, p.status, p.paid_at FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.payment_id = :paymentId;";
        } else if ("UC127".equals(code) || "UC131".equals(code)) {
            previewSql = "SELECT o.order_id, o.order_code, o.receiver_name, o.total_amount, o.status, o.payment_status, o.created_at FROM orders o WHERE o.order_id = :orderId;";
        } else if ("UC161".equals(code) || "UC162".equals(code)) {
            previewSql = "SELECT occasion_id, occasion_code, occasion_name, formal_level, season, weather_condition FROM occasions WHERE occasion_id = :occasionId;";
        } else if ("UC167".equals(code) || "UC168".equals(code)) {
            previewSql = "SELECT outfit_id, outfit_code, outfit_name, target_body_shape_id, thumbnail_url, banner_url, description FROM outfits WHERE outfit_id = :outfitId;";
        } else if ("UC173".equals(code)) {
            previewSql = "SELECT body_shape_id, shape_code, shape_name, description, styling_tip FROM body_shapes WHERE body_shape_id = :bodyShapeId;";
        } else if ("UC176".equals(code) || "UC177".equals(code) || "UC178".equals(code)) {
            previewSql = "SELECT cmr.rule_id, c1.color_name AS top_color, c2.color_name AS bottom_color, cmr.matching_harmony_score, cmr.style_note FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id JOIN colors c2 ON cmr.bottom_color_id = c2.color_id WHERE cmr.rule_id = :ruleId;";
        } else if (meta.getSql() != null && meta.getSql().trim().toUpperCase(Locale.ROOT).startsWith("SELECT")) {
            previewSql = meta.getExecSql() != null && !meta.getExecSql().trim().isEmpty() ? meta.getExecSql() : meta.getSql();
        }
        if (previewSql == null) {
            return wrapScalar(code, "PREVIEW_UNAVAILABLE", "Không có truy vấn xem trước cho " + code);
        }
        Map<String, String> values = collectParamValues(meta, req);
        UcRegistry.UcMeta readMeta = new UcRegistry.UcMeta(
                meta.getCode(), meta.getModule(), meta.getOwner(), meta.getRoute(), meta.getJspView(),
                meta.getTitle(), previewSql, previewSql, "READ", meta.getParams());
        try (Connection conn = DBConnection.getConnection()) {
            return runParameterized(readMeta, conn, previewSql, values);
        } catch (Exception e) {
            return wrapScalar(code, "PREVIEW_ERROR", "Lỗi xem trước: " + e.getMessage());
        }
    }

    private static final Pattern NAMED_PARAM_RE = Pattern.compile("('(?:''|[^'])*')|:([a-zA-Z_][a-zA-Z0-9_]*)");

    private static List<Map<String, Object>> runParameterized(
            UcRegistry.UcMeta meta, Connection conn, String templateSql, Map<String, String> values) throws SQLException {
        List<String> paramOrder = new ArrayList<>();
        Matcher m = NAMED_PARAM_RE.matcher(templateSql);
        StringBuffer sb = new StringBuffer();
        while (m.find()) {
            if (m.group(1) != null) {
                m.appendReplacement(sb, Matcher.quoteReplacement(m.group(1)));
            } else {
                paramOrder.add(m.group(2));
                m.appendReplacement(sb, "?");
            }
        }
        m.appendTail(sb);
        String jdbcSql = sb.toString();

        try (PreparedStatement ps = conn.prepareStatement(jdbcSql)) {
            for (int i = 0; i < paramOrder.size(); i++) {
                String pname = paramOrder.get(i);
                String rawVal = values.get(pname);
                bindValue(ps, i + 1, meta, pname, rawVal);
            }
            return readExecutionResult(meta, ps, values.get("keyword"));
        }
    }

    private static void bindValue(PreparedStatement ps, int index, UcRegistry.UcMeta meta, String pname, String rawVal) throws SQLException {
        String pType = "text";
        if (meta.getParams() != null) {
            for (UcRegistry.ParamSpec p : meta.getParams()) {
                if (pname.equals(p.getName())) {
                    pType = p.getType();
                    break;
                }
            }
        }
        if (rawVal == null) rawVal = "";
        if ("number".equalsIgnoreCase(pType) || (isIdParam(pname) && rawVal.matches("-?\\d+"))) {
            try {
                if (rawVal.contains(".")) {
                    ps.setBigDecimal(index, new BigDecimal(rawVal));
                } else {
                    ps.setLong(index, Long.parseLong(rawVal));
                }
                return;
            } catch (NumberFormatException ignored) {
            }
        }
        ps.setString(index, rawVal);
    }

    private static boolean isIdParam(String name) {
        return name != null && (name.endsWith("Id") || name.equals("quantity") || name.equals("formalLevel") || name.equals("rating") || name.equals("score"));
    }

    private static List<Map<String, Object>> readExecutionResult(UcRegistry.UcMeta meta, PreparedStatement ps, String keyword) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();
        long totalAffected = 0;
        boolean hasResult = ps.execute();
        while (true) {
            if (hasResult) {
                try (ResultSet rs = ps.getResultSet()) {
                    ResultSetMetaData md = rs.getMetaData();
                    int cols = md.getColumnCount();
                    int count = 0;
                    while (rs.next() && count < 100) {
                        Map<String, Object> row = new LinkedHashMap<>();
                        for (int i = 1; i <= cols; i++) {
                            String colLabel = md.getColumnLabel(i);
                            if (colLabel == null || colLabel.trim().isEmpty()) {
                                colLabel = "col" + i;
                            }
                            row.put(colLabel, rs.getObject(i));
                        }
                        rows.add(row);
                        count++;
                    }
                }
            } else {
                int updateCount = ps.getUpdateCount();
                if (updateCount == -1) {
                    break;
                }
                totalAffected += updateCount;
            }
            hasResult = ps.getMoreResults();
        }

        String kw = keyword == null ? "" : keyword.trim().toLowerCase(Locale.ROOT);
        if (!kw.isEmpty() && !rows.isEmpty() && (meta.getExecSql() == null || !meta.getExecSql().contains(":keyword"))) {
            List<Map<String, Object>> filtered = new ArrayList<>();
            for (Map<String, Object> row : rows) {
                for (Object val : row.values()) {
                    if (val != null && String.valueOf(val).toLowerCase(Locale.ROOT).contains(kw)) {
                        filtered.add(row);
                        break;
                    }
                }
            }
            rows = filtered;
        }

        if ("WRITE".equalsIgnoreCase(meta.getMode())) {
            if (!rows.isEmpty()) {
                return rows;
            }
            Map<String, Object> summary = new LinkedHashMap<>();
            summary.put("maUC", meta.getCode());
            summary.put("banGhiAnhHuong", totalAffected);
            summary.put("status", totalAffected > 0 ? "COMPLETED" : "SKIPPED");
            summary.put("ghiChu", totalAffected > 0
                    ? meta.getTitle() + " (tác động " + totalAffected + " dòng trong SQL Server)"
                    : meta.getTitle() + " (đã kiểm tra điều kiện an toàn, dữ liệu giữ nguyên)");
            return Collections.singletonList(summary);
        }

        if (rows.isEmpty()) {
            return wrapScalar(meta.getCode(), "0 bản ghi", "Truy vấn thành công (0 kết quả phù hợp)");
        }
        return rows;
    }
}
