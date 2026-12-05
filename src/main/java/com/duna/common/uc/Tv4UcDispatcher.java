package com.duna.common.uc;

import com.duna.common.util.DBConnection;

import jakarta.servlet.http.HttpServletRequest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dispatcher cho Thanh vien 4 (Nguyen Kieu An - TH08490): UC189 - UC250.
 */
public final class Tv4UcDispatcher {

    private Tv4UcDispatcher() {
    }

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        UcRegistry.UcMeta meta = UcRegistry.findByCode(uc);
        if (meta == null) {
            return wrapScalar(uc, "NOT_FOUND", "Không tìm thấy Use Case " + uc);
        }
        String code = meta.getCode();
        switch (code) {
            case "UC203":
                return handleUc203SizeAdvice(req);
            case "UC207":
                return handleUc207AdjustSizeRule(req);
            case "UC210":
                return handleUc210AutoTier(req);
            case "UC212":
                return handleUc212RedeemVoucher(req);
            case "UC214":
                return handleUc214AdjustPoints(req);
            case "UC244":
                return handleUc244AuditLog(req);
            default:
                return executeUcSql(meta, req);
        }
    }

    private static List<Map<String, Object>> handleUc203SizeAdvice(HttpServletRequest req) {
        int categoryId = numInt(req, "categoryId", 1);
        double hCm = numDouble(req, "hCm", 172.0);
        double wKg = numDouble(req, "wKg", 65.0);
        if (hCm < 120 || hCm > 230 || wKg < 30 || wKg > 200) {
            return wrapScalar("UC203", "INVALID", "Chiều cao (120-230cm) hoặc cân nặng (30-200kg) không hợp lệ");
        }
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> rows = new ArrayList<>();
            String sql = "SELECT srr.rule_id, c.category_name, s.size_id, s.size_code, srr.form_fit, "
                    + "srr.height_min, srr.height_max, srr.weight_min, srr.weight_max "
                    + "FROM size_recommendation_rules srr "
                    + "JOIN sizes s ON srr.recommended_size_id = s.size_id "
                    + "LEFT JOIN categories c ON srr.category_id = c.category_id "
                    + "WHERE (? <= 0 OR srr.category_id = ?) AND ? BETWEEN srr.height_min AND srr.height_max "
                    + "AND ? BETWEEN srr.weight_min AND srr.weight_max ORDER BY srr.rule_id ASC";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, categoryId);
                ps.setInt(2, categoryId);
                ps.setDouble(3, hCm);
                ps.setDouble(4, wKg);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("rule_id", rs.getInt("rule_id"));
                        m.put("category_name", rs.getString("category_name"));
                        m.put("size_code", rs.getString("size_code"));
                        m.put("form_fit", rs.getString("form_fit"));
                        m.put("height_min", rs.getDouble("height_min"));
                        m.put("height_max", rs.getDouble("height_max"));
                        m.put("weight_min", rs.getDouble("weight_min"));
                        m.put("weight_max", rs.getDouble("weight_max"));
                        rows.add(m);
                    }
                }
            }
            if (rows.isEmpty()) {
                String fallback = "SELECT TOP 3 srr.rule_id, c.category_name, s.size_code, srr.form_fit, "
                        + "srr.height_min, srr.height_max, srr.weight_min, srr.weight_max "
                        + "FROM size_recommendation_rules srr JOIN sizes s ON srr.recommended_size_id = s.size_id "
                        + "LEFT JOIN categories c ON srr.category_id = c.category_id "
                        + "ORDER BY ABS(((srr.height_min + srr.height_max) / 2.0) - ?) + ABS(((srr.weight_min + srr.weight_max) / 2.0) - ?)";
                try (PreparedStatement ps = conn.prepareStatement(fallback)) {
                    ps.setDouble(1, hCm);
                    ps.setDouble(2, wKg);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Map<String, Object> m = new LinkedHashMap<>();
                            m.put("rule_id", rs.getInt("rule_id"));
                            m.put("category_name", rs.getString("category_name"));
                            m.put("size_code", rs.getString("size_code") + " (Gợi ý gần nhất)");
                            m.put("form_fit", rs.getString("form_fit"));
                            m.put("height_min", rs.getDouble("height_min"));
                            m.put("height_max", rs.getDouble("height_max"));
                            m.put("weight_min", rs.getDouble("weight_min"));
                            m.put("weight_max", rs.getDouble("weight_max"));
                            rows.add(m);
                        }
                    }
                }
            }
            return rows.isEmpty() ? wrapScalar("UC203", "EMPTY", "Chưa có quy tắc tư vấn size phù hợp") : rows;
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC203: " + e.getMessage(), e);
        }
    }

    private static List<Map<String, Object>> handleUc207AdjustSizeRule(HttpServletRequest req) {
        int productId = numInt(req, "productId", 1);
        double hCm = numDouble(req, "hCm", 172.0);
        double wKg = numDouble(req, "wKg", 65.0);
        int oldSizeId = numInt(req, "oldSizeId", 3);
        String fitFeedback = str(req, "fitFeedback", "SLIGHTLY_TIGHT");
        double wMax = numDouble(req, "wMax", 0);

        if (hCm < 120 || hCm > 230 || wKg < 30 || wKg > 200) {
            return wrapScalar("UC207", "INVALID", "Thông số chiều cao / cân nặng không hợp lệ");
        }
        try (Connection conn = DBConnection.getConnection()) {
            String productName = "Sản phẩm DUNA";
            int categoryId = 1;
            try (PreparedStatement ps = conn.prepareStatement("SELECT product_name, category_id FROM products WHERE product_id = ?")) {
                ps.setInt(1, productId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        productName = rs.getString("product_name");
                        categoryId = rs.getInt("category_id");
                    }
                }
            }

            List<Integer> sizeIds = new ArrayList<>();
            List<String> sizeCodes = new ArrayList<>();
            try (PreparedStatement ps = conn.prepareStatement("SELECT size_id, size_code FROM sizes ORDER BY sort_order ASC, size_id ASC");
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    sizeIds.add(rs.getInt("size_id"));
                    sizeCodes.add(rs.getString("size_code"));
                }
            }
            if (sizeIds.isEmpty()) {
                return wrapScalar("UC207", "EMPTY", "Chưa có dữ liệu bảng Size");
            }

            Integer ruleId = null;
            int machineSizeId = oldSizeId;
            String findRule = "SELECT TOP 1 rule_id, recommended_size_id FROM size_recommendation_rules "
                    + "WHERE category_id = ? AND ? BETWEEN height_min AND height_max AND ? BETWEEN weight_min AND weight_max "
                    + "ORDER BY rule_id ASC";
            try (PreparedStatement ps = conn.prepareStatement(findRule)) {
                ps.setInt(1, categoryId);
                ps.setDouble(2, hCm);
                ps.setDouble(3, wKg);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        ruleId = rs.getInt("rule_id");
                        machineSizeId = rs.getInt("recommended_size_id");
                    }
                }
            }
            if (ruleId == null) {
                try (PreparedStatement ps = conn.prepareStatement("SELECT TOP 1 rule_id, recommended_size_id FROM size_recommendation_rules ORDER BY rule_id ASC");
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        ruleId = rs.getInt("rule_id");
                        machineSizeId = rs.getInt("recommended_size_id");
                    }
                }
            }

            int step = "SLIGHTLY_TIGHT".equalsIgnoreCase(fitFeedback) ? 1
                    : ("SLIGHTLY_LOOSE".equalsIgnoreCase(fitFeedback) ? -1 : 0);

            int baseIdx = sizeIds.indexOf(machineSizeId);
            if (baseIdx < 0) baseIdx = sizeIds.indexOf(oldSizeId);
            if (baseIdx < 0) baseIdx = 0;

            int newIdx = baseIdx;
            if (step != 0 && (machineSizeId == oldSizeId || step != 0)) {
                newIdx = Math.max(0, Math.min(sizeIds.size() - 1, baseIdx + step));
            }
            int adjustedSizeId = sizeIds.get(newIdx);
            String oldSizeCode = sizeIds.contains(oldSizeId) ? sizeCodes.get(sizeIds.indexOf(oldSizeId)) : String.valueOf(oldSizeId);
            String machineCode = sizeIds.contains(machineSizeId) ? sizeCodes.get(sizeIds.indexOf(machineSizeId)) : oldSizeCode;
            String adjustedCode = sizeCodes.get(newIdx);

            int updated = 0;
            if (ruleId != null) {
                if (wMax > 0) {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE size_recommendation_rules SET recommended_size_id = ?, weight_max = ? WHERE rule_id = ?")) {
                        ps.setInt(1, adjustedSizeId);
                        ps.setDouble(2, wMax);
                        ps.setInt(3, ruleId);
                        updated = ps.executeUpdate();
                    }
                } else {
                    try (PreparedStatement ps = conn.prepareStatement(
                            "UPDATE size_recommendation_rules SET recommended_size_id = ? WHERE rule_id = ?")) {
                        ps.setInt(1, adjustedSizeId);
                        ps.setInt(2, ruleId);
                        updated = ps.executeUpdate();
                    }
                }
            }

            Map<String, Object> out = new LinkedHashMap<>();
            out.put("maUC", "UC207");
            out.put("rule_id", ruleId != null ? ruleId : 0);
            out.put("product_name", productName);
            out.put("input_height_cm", hCm);
            out.put("input_weight_kg", wKg);
            out.put("old_size", oldSizeCode);
            out.put("machine_suggested_size", machineCode);
            out.put("fit_result", fitFeedback);
            out.put("adjusted_size", adjustedCode);
            out.put("status", updated > 0 ? "COMPLETED" : "SKIPPED");
            out.put("ghiChu", "Đã hiệu chỉnh theo tỷ lệ cơ thể (" + (step > 0 ? "+1 size" : (step < 0 ? "-1 size" : "giữ nguyên"))
                    + "): " + oldSizeCode + " -> " + adjustedCode);
            List<Map<String, Object>> list = new ArrayList<>();
            list.add(out);
            return list;
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC207: " + e.getMessage(), e);
        }
    }

    private static List<Map<String, Object>> handleUc210AutoTier(HttpServletRequest req) {
        int customerId = numInt(req, "customerId", 1);
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE customers SET tier_id = ISNULL((SELECT TOP 1 tier_id FROM membership_tiers WHERE min_spend <= customers.total_spent ORDER BY min_spend DESC), tier_id), "
                            + "updated_at = GETDATE() WHERE customer_id = ?")) {
                ps.setInt(1, customerId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT c.customer_id, u.full_name, c.total_spent, ISNULL(la.points_balance, 0) AS points_balance, "
                            + "mt.tier_name, mt.discount_percent, N'Đã đồng bộ hạng VIP theo chi tiêu tích lũy' AS ghiChu "
                            + "FROM customers c LEFT JOIN users u ON c.user_id = u.user_id "
                            + "LEFT JOIN loyalty_accounts la ON c.customer_id = la.customer_id "
                            + "JOIN membership_tiers mt ON c.tier_id = mt.tier_id WHERE c.customer_id = ?")) {
                ps.setInt(1, customerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> m = new LinkedHashMap<>();
                        m.put("customer_id", rs.getInt("customer_id"));
                        m.put("full_name", rs.getString("full_name"));
                        m.put("total_spent", rs.getBigDecimal("total_spent"));
                        m.put("points_balance", rs.getInt("points_balance"));
                        m.put("tier_name", rs.getString("tier_name"));
                        m.put("discount_percent", rs.getBigDecimal("discount_percent"));
                        m.put("status", "COMPLETED");
                        m.put("ghiChu", rs.getString("ghiChu"));
                        List<Map<String, Object>> out = new ArrayList<>();
                        out.add(m);
                        return out;
                    }
                }
            }
            return wrapScalar("UC210", "NOT_FOUND", "Không tìm thấy khách hàng #" + customerId);
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC210: " + e.getMessage(), e);
        }
    }

    private static List<Map<String, Object>> handleUc212RedeemVoucher(HttpServletRequest req) {
        int customerId = numInt(req, "customerId", 1);
        int points = numInt(req, "points", 100);
        if (points <= 0) {
            return wrapScalar("UC212", "INVALID", "Số điểm đổi phải lớn hơn 0");
        }
        try (Connection conn = DBConnection.getConnection()) {
            int accId = 0;
            int bal = 0;
            try (PreparedStatement ps = conn.prepareStatement("SELECT account_id, points_balance FROM loyalty_accounts WHERE customer_id = ?")) {
                ps.setInt(1, customerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        accId = rs.getInt("account_id");
                        bal = rs.getInt("points_balance");
                    }
                }
            }
            if (accId == 0) {
                return wrapScalar("UC212", "NOT_FOUND", "Khách hàng chưa có tài khoản điểm thưởng");
            }
            if (bal < points) {
                return wrapScalar("UC212", "INSUFFICIENT_POINTS", "Số điểm hiện có (" + bal + ") không đủ để đổi " + points + " điểm");
            }
            long discountAmount = Math.max(10000L, points * 500L);
            String voucherCode = "RDM-" + customerId + "-" + (System.currentTimeMillis() % 100000L);

            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE loyalty_accounts SET points_balance = points_balance - ?, updated_at = GETDATE() WHERE account_id = ?")) {
                ps.setInt(1, points);
                ps.setInt(2, accId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO loyalty_transactions (account_id, points, txn_type, description) VALUES (?, ?, 'REDEEM', ?)")) {
                ps.setInt(1, accId);
                ps.setInt(2, -points);
                ps.setNString(3, "Đổi " + points + " điểm lấy Voucher " + voucherCode);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO vouchers (voucher_code, voucher_name, discount_type, discount_value, min_order_value, max_discount_amount, start_date, end_date, usage_limit, used_count, is_active) "
                            + "VALUES (?, ?, 'FIXED', ?, 0, ?, GETDATE(), DATEADD(DAY, 30, GETDATE()), 1, 0, 1)",
                    Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, voucherCode);
                ps.setNString(2, "Voucher Đổi Điểm DUNA (" + points + " điểm)");
                ps.setLong(3, discountAmount);
                ps.setLong(4, discountAmount);
                ps.executeUpdate();
            }
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("customer_id", customerId);
            m.put("voucher_code", voucherCode);
            m.put("discount_value", discountAmount);
            m.put("points_redeemed", points);
            m.put("points_balance", bal - points);
            m.put("status", "COMPLETED");
            m.put("ghiChu", "Đổi điểm thành công! Mã Voucher: " + voucherCode);
            List<Map<String, Object>> out = new ArrayList<>();
            out.add(m);
            return out;
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC212: " + e.getMessage(), e);
        }
    }

    private static List<Map<String, Object>> handleUc214AdjustPoints(HttpServletRequest req) {
        int customerId = numInt(req, "customerId", 1);
        int points = numInt(req, "points", 50);
        String desc = str(req, "desc", "Điều chỉnh điểm bởi Quản lý");
        if (points == 0) {
            return wrapScalar("UC214", "INVALID", "Số điểm điều chỉnh phải khác 0");
        }
        try (Connection conn = DBConnection.getConnection()) {
            int accId = 0;
            int bal = 0;
            try (PreparedStatement ps = conn.prepareStatement("SELECT account_id, points_balance FROM loyalty_accounts WHERE customer_id = ?")) {
                ps.setInt(1, customerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        accId = rs.getInt("account_id");
                        bal = rs.getInt("points_balance");
                    }
                }
            }
            if (accId == 0) {
                return wrapScalar("UC214", "NOT_FOUND", "Khách chưa có tài khoản điểm thưởng");
            }
            if (bal + points < 0) {
                return wrapScalar("UC214", "INVALID", "Không thể trừ vượt quá số điểm hiện có (" + bal + ")");
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE loyalty_accounts SET points_balance = points_balance + ?, updated_at = GETDATE() WHERE account_id = ?")) {
                ps.setInt(1, points);
                ps.setInt(2, accId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO loyalty_transactions (account_id, points, txn_type, description) VALUES (?, ?, 'ADJUST', ?)")) {
                ps.setInt(1, accId);
                ps.setInt(2, points);
                ps.setNString(3, desc);
                ps.executeUpdate();
            }
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("customer_id", customerId);
            m.put("points", points);
            m.put("points_balance", bal + points);
            m.put("description", desc);
            m.put("status", "COMPLETED");
            m.put("ghiChu", "Đã điều chỉnh điểm thưởng thành công");
            List<Map<String, Object>> out = new ArrayList<>();
            out.add(m);
            return out;
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC214: " + e.getMessage(), e);
        }
    }

    private static List<Map<String, Object>> handleUc244AuditLog(HttpServletRequest req) {
        int userId = numInt(req, "userId", sessionUser(req));
        String actionCode = str(req, "actionCode", "UPDATE_PRICE");
        String entityName = str(req, "entityName", "products");
        String newVal = str(req, "newVal", "370000");
        if (actionCode.isEmpty() || entityName.isEmpty()) {
            return wrapScalar("UC244", "INVALID", "Vui lòng nhập hành động và đối tượng tác động");
        }
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO audit_logs (user_id, action, entity_name, entity_id, old_value, new_value) VALUES (?, ?, ?, '1', N'350000', ?)")) {
                ps.setInt(1, userId);
                ps.setString(2, actionCode);
                ps.setString(3, entityName);
                ps.setNString(4, newVal);
                ps.executeUpdate();
            }
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("user_id", userId);
            m.put("action", actionCode);
            m.put("entity_name", entityName);
            m.put("new_value", newVal);
            m.put("status", "COMPLETED");
            m.put("ghiChu", "Đã ghi nhật ký thao tác nhân viên");
            List<Map<String, Object>> out = new ArrayList<>();
            out.add(m);
            return out;
        } catch (Exception e) {
            throw new RuntimeException("Lỗi UC244: " + e.getMessage(), e);
        }
    }
}
