package com.duna.tv1_nguyen_ngoc_minh.dao;

import com.duna.common.util.BaseDAO;
import com.duna.common.util.RequestUtil;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M02 - Khach hang, Hang thanh vien, Nhom & So do (UC026 - UC038).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class CustomerDAO extends BaseDAO {

    // UC026: Xem danh sach khach hang kem hang thanh vien
    public List<Map<String, Object>> uc026_listCustomersPaged(String keyword, int offset, int limit) {
        String sql = "SELECT c.customer_id, c.customer_code, c.full_name, c.phone, c.email, "
                + "t.tier_name, c.total_spent, c.total_orders, c.is_active "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "WHERE c.full_name LIKE ? OR c.customer_code LIKE ? "
                + "ORDER BY c.customer_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat, Math.max(0, offset), Math.max(1, limit));
    }

    // UC027: Tim kiem khach hang theo ma, so dien thoai hoac ho ten
    public List<Map<String, Object>> uc027_searchCustomers(String keyword) {
        String sql = "SELECT c.customer_id, c.customer_code, c.full_name, c.phone, c.email, t.tier_name, c.total_spent, c.total_orders "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "WHERE c.customer_code LIKE ? OR c.phone LIKE ? OR c.full_name LIKE ? ORDER BY c.customer_id DESC";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat, pat);
    }

    // UC028: Xem ho so chi tiet khach hang va tong chi tieu tich luy
    public Map<String, Object> uc028_getCustomerDetail(int customerId) {
        String sql = "SELECT c.*, t.tier_name, t.discount_percent, g.group_name, ISNULL(la.points_balance, 0) AS points_balance "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "LEFT JOIN customer_groups g ON c.group_id = g.group_id "
                + "LEFT JOIN loyalty_accounts la ON c.customer_id = la.customer_id WHERE c.customer_id = ?";
        return queryFirstRow(sql, customerId);
    }

    // UC029: Them moi khach hang vang lai mua tai quay (dong bo 1:1 tai khoan users + vi diem)
    public int uc029_addWalkInCustomer(String code, String fullName, String phone, String gender) {
        return addClassicCustomerFull(code, fullName, phone, "", gender, "", "");
    }

    public int addClassicCustomerFull(String code, String fullName, String phone, String email,
                                      String gender, String birthDate, String address) {
        String normPhone = RequestUtil.normalizePhone(phone);
        if (!RequestUtil.isValidVnPhone(normPhone)) {
            return -2;
        }
        String cleanName = fullName == null ? "" : fullName.trim();
        if (cleanName.isEmpty()) {
            return -3;
        }
        if (queryInt("SELECT COUNT(*) FROM customers WHERE phone = ?", normPhone) > 0) {
            return 0;
        }
        String cleanEmail = email == null ? "" : email.trim();
        String finalEmail = !cleanEmail.isEmpty()
                ? cleanEmail
                : ((code == null ? "kh" : code.trim().toLowerCase()) + "@duna-member.vn");
        if (queryInt("SELECT COUNT(*) FROM users WHERE email = ?", finalEmail) > 0) {
            finalEmail = (code == null ? "kh" : code.trim().toLowerCase()) + "@duna-member.vn";
        }
        String defaultHash = "a54126ab084dee02e0d353876d89bb04347688ca817ccaa2fcf52713f0cc6a61";
        Integer existingUserId = queryOne("SELECT TOP 1 user_id FROM users WHERE email = ? OR (phone IS NOT NULL AND phone = ?)",
                rs -> rs.getInt(1), finalEmail, normPhone);
        long uid = existingUserId != null ? existingUserId.longValue() : executeInsertGetId(
                "INSERT INTO users (email, phone, password_hash, full_name, role_id, status, email_verified) "
                        + "SELECT ?, ?, ?, ?, role_id, 'ACTIVE', 1 FROM roles WHERE role_code = 'CUSTOMER'",
                finalEmail, normPhone, defaultHash, cleanName);
        String g = ("Nữ".equalsIgnoreCase(gender) || "FEMALE".equalsIgnoreCase(gender)) ? "FEMALE" : "MALE";
        String safeDob = RequestUtil.sanitizeDate(birthDate, "");
        String sql = "INSERT INTO customers (user_id, customer_code, full_name, phone, email, gender, birth_date, tier_id) "
                + "VALUES (?, ?, ?, ?, ?, ?, NULLIF(?, ''), (SELECT TOP 1 tier_id FROM membership_tiers ORDER BY min_spend ASC))";
        long newCustId = executeInsertGetId(sql, uid > 0 ? uid : null, code, cleanName, normPhone, finalEmail,
                g, safeDob);
        if (newCustId > 0) {
            executeUpdate("INSERT INTO loyalty_accounts (customer_id, points_balance, lifetime_points) VALUES (?, 0, 0)", newCustId);
            if (uid > 0 && address != null && !address.trim().isEmpty()) {
                Integer provId = queryOne("SELECT TOP 1 province_id FROM provinces ORDER BY province_id", rs -> rs.getInt(1));
                Integer wardId = provId != null ? queryOne("SELECT TOP 1 ward_id FROM wards WHERE province_id = ? ORDER BY ward_id", rs -> rs.getInt(1), provId) : null;
                if (provId != null && wardId != null) {
                    executeUpdate("INSERT INTO user_addresses (user_id, receiver_name, receiver_phone, province_id, ward_id, address_line, is_default) "
                                    + "VALUES (?, ?, ?, ?, ?, ?, 1)",
                            uid, cleanName, normPhone, provId, wardId, address.trim());
                }
            }
            return 1;
        }
        return 0;
    }

    public Map<String, Object> findByExactPhone(String phone) {
        String norm = RequestUtil.normalizePhone(phone);
        if (norm.isEmpty()) {
            return null;
        }
        String sql = "SELECT TOP 1 c.customer_id, c.user_id, c.customer_code, c.full_name, c.phone, c.email, "
                + "ISNULL(t.tier_name, N'Thành Viên') AS tier_name, CAST(ISNULL(t.discount_percent, 0) AS INT) AS discount_percent "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id WHERE c.phone = ?";
        return queryFirstRow(sql, norm);
    }

    // UC030: Cap nhat thong tin lien he va ngay sinh khach hang (dong bo sang users)
    public int uc030_updateCustomer(int customerId, String phone, String email, String birthDate) {
        String normPhone = RequestUtil.normalizePhone(phone);
        if (!RequestUtil.isValidVnPhone(normPhone)) {
            return -2;
        }
        if (queryInt("SELECT COUNT(*) FROM customers WHERE phone = ? AND customer_id <> ?", normPhone, customerId) > 0) {
            return -4;
        }
        String safeDob = RequestUtil.sanitizeDate(birthDate, "");
        String sql = "UPDATE customers SET phone = ?, email = ?, birth_date = NULLIF(?, ''), updated_at = GETDATE() WHERE customer_id = ?";
        int res = executeUpdate(sql, normPhone, email, safeDob, customerId);
        if (res > 0) {
            executeUpdate("UPDATE users SET phone = NULLIF(?, ''), email = CASE WHEN ? <> '' THEN ? ELSE email END, updated_at = GETDATE() "
                    + "WHERE user_id = (SELECT user_id FROM customers WHERE customer_id = ?)",
                    normPhone, email == null ? "" : email, email == null ? "" : email, customerId);
        }
        return res;
    }

    // Helper: Vo hieu hoa ho so khach hang vi pham chinh sach (dong bo sang users)
    public int helper_toggleCustomerActive(int customerId, boolean active) {
        int res = executeUpdate("UPDATE customers SET is_active = ?, updated_at = GETDATE() WHERE customer_id = ?",
                active ? 1 : 0, customerId);
        if (res > 0) {
            executeUpdate("UPDATE users SET status = ?, updated_at = GETDATE() WHERE user_id = (SELECT user_id FROM customers WHERE customer_id = ?)",
                    active ? "ACTIVE" : "LOCKED", customerId);
        }
        return res;
    }

    // Helper: Xoa ho so khach hang chua phat sinh don hang
    public int helper_deleteCustomerIfNoOrders(int customerId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM orders WHERE customer_id = ?) DELETE FROM customers WHERE customer_id = ?";
        return executeUpdate(sql, customerId, customerId);
    }

    // UC031: Xem danh sach hang thanh vien va quyen loi uu dai
    public List<Map<String, Object>> uc031_listMembershipTiers(String keyword) {
        String sql = "SELECT tier_id, tier_name, min_spend, discount_percent, point_multiplier, benefits "
                + "FROM membership_tiers WHERE tier_name LIKE ? ORDER BY min_spend ASC";
        return queryRows(sql, likePattern(keyword));
    }

    // UC032: Them moi hang thanh vien
    public int uc032_addMembershipTier(String tierName, double minSpend, double discountPercent, double pointMultiplier, String benefits) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM membership_tiers WHERE tier_name = ?) "
                + "INSERT INTO membership_tiers (tier_name, min_spend, discount_percent, point_multiplier, benefits) VALUES (?, ?, ?, ?, ?)";
        return executeUpdate(sql, tierName, tierName, minSpend, discountPercent, pointMultiplier, benefits);
    }

    // UC033: Cap nhat nguong chi tieu va muc giam gia cua hang thanh vien
    public int uc033_updateMembershipTier(int tierId, double minSpend, double discountPercent) {
        String sql = "UPDATE membership_tiers SET min_spend = ?, discount_percent = ? WHERE tier_id = ?";
        return executeUpdate(sql, minSpend, discountPercent, tierId);
    }

    // UC034: Tu dong nang hang thanh vien theo tong chi tieu tich luy VA so don hang toi thieu
    public int uc034_autoUpgradeAllCustomerTiers() {
        String sql = "UPDATE customers SET tier_id = ("
                + "SELECT TOP 1 t.tier_id FROM membership_tiers t "
                + "WHERE t.min_spend <= customers.total_spent AND ISNULL(t.min_orders, 0) <= customers.total_orders "
                + "ORDER BY t.min_spend DESC"
                + ") WHERE is_active = 1";
        return executeUpdate(sql);
    }

    public int resetExpiredCustomerTiers(int months) {
        int cycleMonths = Math.max(1, months);
        String sql = "UPDATE c SET c.tier_id = ISNULL((SELECT TOP 1 tier_id FROM membership_tiers ORDER BY min_spend ASC), 1), "
                + "c.updated_at = GETDATE() "
                + "FROM customers c "
                + "OUTER APPLY (SELECT MAX(o.ordered_at) AS last_order_at FROM orders o WHERE o.customer_id = c.customer_id AND o.status IN ('COMPLETED', 'DELIVERED')) ordMax "
                + "WHERE c.is_active = 1 AND ISNULL(c.tier_id, 1) > ISNULL((SELECT TOP 1 tier_id FROM membership_tiers ORDER BY min_spend ASC), 1) "
                + "AND DATEADD(MONTH, ?, ISNULL(ordMax.last_order_at, c.created_at)) < GETDATE()";
        return executeUpdate(sql, cycleMonths);
    }

    public int countUpcomingBirthdayCustomers(int withinDays) {
        int days = Math.max(1, withinDays);
        String sql = "SELECT COUNT(*) FROM customers c "
                + "WHERE c.is_active = 1 AND c.birth_date IS NOT NULL "
                + "AND ISNULL(c.birthday_voucher_year, 0) < YEAR(GETDATE()) "
                + "AND ("
                + "  (DATEFROMPARTS(YEAR(GETDATE()), MONTH(c.birth_date), CASE WHEN MONTH(c.birth_date)=2 AND DAY(c.birth_date)=29 AND (YEAR(GETDATE())%4<>0 OR (YEAR(GETDATE())%100=0 AND YEAR(GETDATE())%400<>0)) THEN 28 ELSE DAY(c.birth_date) END) "
                + "   BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, ?, CAST(GETDATE() AS DATE))) "
                + "  OR "
                + "  (DATEFROMPARTS(YEAR(GETDATE())+1, MONTH(c.birth_date), CASE WHEN MONTH(c.birth_date)=2 AND DAY(c.birth_date)=29 AND ((YEAR(GETDATE())+1)%4<>0 OR ((YEAR(GETDATE())+1)%100=0 AND (YEAR(GETDATE())+1)%400<>0)) THEN 28 ELSE DAY(c.birth_date) END) "
                + "   BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, ?, CAST(GETDATE() AS DATE)))"
                + ")";
        return queryInt(sql, days, days);
    }

    public int issueBirthdayVouchers(int withinDays) {
        int days = Math.max(1, withinDays);
        String sql = "SELECT c.customer_id, c.user_id, c.full_name "
                + "FROM customers c "
                + "WHERE c.is_active = 1 AND c.birth_date IS NOT NULL "
                + "AND ISNULL(c.birthday_voucher_year, 0) < YEAR(GETDATE()) "
                + "AND ("
                + "  (DATEFROMPARTS(YEAR(GETDATE()), MONTH(c.birth_date), CASE WHEN MONTH(c.birth_date)=2 AND DAY(c.birth_date)=29 AND (YEAR(GETDATE())%4<>0 OR (YEAR(GETDATE())%100=0 AND YEAR(GETDATE())%400<>0)) THEN 28 ELSE DAY(c.birth_date) END) "
                + "   BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, ?, CAST(GETDATE() AS DATE))) "
                + "  OR "
                + "  (DATEFROMPARTS(YEAR(GETDATE())+1, MONTH(c.birth_date), CASE WHEN MONTH(c.birth_date)=2 AND DAY(c.birth_date)=29 AND ((YEAR(GETDATE())+1)%4<>0 OR ((YEAR(GETDATE())+1)%100=0 AND (YEAR(GETDATE())+1)%400<>0)) THEN 28 ELSE DAY(c.birth_date) END) "
                + "   BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, ?, CAST(GETDATE() AS DATE)))"
                + ")";
        List<Map<String, Object>> targets = queryRows(sql, days, days);
        int issued = 0;
        int yr = java.time.LocalDate.now().getYear();
        String yrSuffix = String.valueOf(yr % 100);
        for (Map<String, Object> row : targets) {
            int cid = ((Number) row.get("customer_id")).intValue();
            Integer uid = row.get("user_id") instanceof Number ? ((Number) row.get("user_id")).intValue() : null;
            String fullName = row.get("full_name") != null ? String.valueOf(row.get("full_name")) : ("KH #" + cid);
            String vCode = "BDAY" + cid + "Y" + yrSuffix;
            int ins = executeUpdate(
                    "IF NOT EXISTS (SELECT 1 FROM vouchers WHERE voucher_code = ?) "
                            + "INSERT INTO vouchers (voucher_code, voucher_name, discount_type, discount_value, max_discount_amount, min_order_value, usage_limit, per_user_limit, start_date, end_date, is_active) "
                            + "VALUES (?, ?, 'PERCENT', 15, 300000, 500000, 1, 1, GETDATE(), DATEADD(DAY, 14, GETDATE()), 1)",
                    vCode, vCode, "Chúc mừng sinh nhật " + fullName + " (Giảm 15%)");
            if (ins > 0) {
                executeUpdate("UPDATE customers SET birthday_voucher_year = ?, updated_at = GETDATE() WHERE customer_id = ?", yr, cid);
                if (uid != null && uid > 0) {
                    executeUpdate(
                            "INSERT INTO notifications (user_id, title, content, is_read) VALUES (?, ?, ?, 0)",
                            uid,
                            "Quà tặng sinh nhật DUNA: Mã " + vCode,
                            "DUNA Men's Wear chúc mừng sinh nhật " + fullName + "! Tặng bạn voucher giảm 15% (tối đa 300.000đ, đơn từ 500.000đ): " + vCode + ", hiệu lực 14 ngày.");
                }
                issued++;
            }
        }
        return issued;
    }

    // UC035: Xem danh sach nhom khach hang cham soc
    public List<Map<String, Object>> uc035_listCustomerGroups(String keyword) {
        String sql = "SELECT g.group_id, g.group_name, g.description, COUNT(c.customer_id) AS total_customers "
                + "FROM customer_groups g LEFT JOIN customers c ON g.group_id = c.group_id "
                + "WHERE g.group_name LIKE ? GROUP BY g.group_id, g.group_name, g.description";
        return queryRows(sql, likePattern(keyword));
    }

    // UC036: Them moi nhom khach hang
    public int uc036_addCustomerGroup(String groupName, String description) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM customer_groups WHERE group_name = ?) "
                + "INSERT INTO customer_groups (group_name, description) VALUES (?, ?)";
        return executeUpdate(sql, groupName, groupName, description);
    }

    // Helper: Gan khach hang vao nhom cham soc
    public int helper_assignCustomerToGroup(int customerId, int groupId) {
        String sql = "UPDATE customers SET group_id = ?, updated_at = GETDATE() WHERE customer_id = ?";
        return executeUpdate(sql, groupId, customerId);
    }

    // UC037: Luu so do co the cua khach hang phuc vu tu van size
    public int uc037_saveMeasurement(int customerId, double heightCm, double weightKg,
                                     double chestCm, double waistCm, double hipCm, double shoulderCm) {
        String sql = "INSERT INTO customer_measurements (customer_id, height_cm, weight_kg, chest_cm, waist_cm, hip_cm, shoulder_cm) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, customerId, heightCm, weightKg, chestCm, waistCm, hipCm, shoulderCm);
    }

    // UC038: Xem so do gan nhat cua khach hang de goi y size
    public Map<String, Object> uc038_getLatestMeasurement(int customerId) {
        String sql = "SELECT TOP 1 height_cm, weight_kg, chest_cm, waist_cm, hip_cm, shoulder_cm, measured_at "
                + "FROM customer_measurements WHERE customer_id = ? ORDER BY measured_at DESC";
        return queryFirstRow(sql, customerId);
    }

    // --- Adapter cho giao dien quan-ly-khach-hang.jsp (DUNA_MensWear 100 bang) ---
    public List<Map<String, Object>> listClassicCustomers(String search, String rank, String status, int offset, int limit) {
        return listClassicCustomers(search, "", rank, status, "", offset, limit);
    }

    public List<Map<String, Object>> listClassicCustomers(String search, String searchType, String rank, String status,
                                                          String expiring, int offset, int limit) {
        String kw = likePattern(search);
        String stype = searchType == null ? "" : searchType.trim();
        String r = rank == null ? "" : rank.trim();
        String st = status == null ? "" : status.trim();
        int expDays = 0;
        if (expiring != null && !expiring.trim().isEmpty()) {
            try {
                expDays = Integer.parseInt(expiring.trim());
            } catch (NumberFormatException ignored) {
                expDays = 0;
            }
        }
        String baseCycleExpr = expDays > 0 ? "ISNULL(ordMax.last_order_at, c.created_at)" : "c.created_at";
        String searchCond = buildCustomerSearchCondition(stype);
        String sql = "SELECT c.customer_id AS id, ISNULL(c.user_id, 0) AS userId, c.customer_code AS maKH, c.full_name AS hoTen, "
                + "ISNULL(c.phone, '') AS sdt, ISNULL(c.email, '') AS email, "
                + "CASE WHEN c.gender = 'FEMALE' THEN N'Nữ' ELSE N'Nam' END AS gioiTinh, "
                + "ISNULL(CONVERT(VARCHAR(10), c.birth_date, 120), '') AS ngaySinh, "
                + "N'Tại cửa hàng DUNA' AS diaChi, "
                + "ISNULL(t.tier_name, N'Thành Viên') AS hang, "
                + "CAST(ISNULL(t.discount_percent, 0) AS INT) AS discountPct, "
                + "ISNULL(la.points_balance, 0) AS pointsBalance, "
                + "CAST(c.total_spent AS BIGINT) AS tongChiTieu, "
                + "ISNULL(c.total_orders, 0) AS orderCount, "
                + "0 AS tongSP, "
                + "CONVERT(VARCHAR(10), DATEADD(MONTH, 3, " + baseCycleExpr + "), 103) AS hanReset, "
                + "DATEDIFF(DAY, GETDATE(), DATEADD(MONTH, 3, " + baseCycleExpr + ")) AS daysLeft, "
                + "CONVERT(VARCHAR(10), c.created_at, 120) AS createdDateStr, "
                + "CASE WHEN c.is_active = 1 THEN 'active' ELSE 'locked' END AS trangThai "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "LEFT JOIN loyalty_accounts la ON la.customer_id = c.customer_id "
                + (expDays > 0
                ? "LEFT JOIN (SELECT o.customer_id, MAX(o.ordered_at) AS last_order_at FROM orders o WHERE o.status IN ('COMPLETED', 'DELIVERED') GROUP BY o.customer_id) ordMax ON ordMax.customer_id = c.customer_id "
                : "")
                + "WHERE " + searchCond + " "
                + "AND (? = '' OR ? = 'ALL' OR t.tier_name LIKE ?) "
                + "AND (? = '' OR ? = 'ALL' OR ((? = '1' OR ? = 'active') AND c.is_active = 1) OR ((? = '0' OR ? = 'locked') AND c.is_active = 0)) "
                + "AND (? <= 0 OR (ISNULL(t.discount_percent, 0) > 0 AND DATEDIFF(DAY, GETDATE(), DATEADD(MONTH, 3, " + baseCycleExpr + ")) BETWEEN 0 AND ?)) "
                + "ORDER BY c.customer_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String rPat = r.isEmpty() ? "" : "%" + r + "%";
        List<Map<String, Object>> rows;
        if ("maKH".equalsIgnoreCase(stype) || "hoTen".equalsIgnoreCase(stype) || "email".equalsIgnoreCase(stype) || "sdt".equalsIgnoreCase(stype)) {
            rows = queryRows(sql, kw, r, r, rPat, st, st, st, st, st, st, expDays, expDays, Math.max(0, offset), Math.max(1, limit));
        } else {
            rows = queryRows(sql, kw, kw, kw, kw, r, r, rPat, st, st, st, st, st, st, expDays, expDays, Math.max(0, offset), Math.max(1, limit));
        }
        if (!rows.isEmpty()) {
            java.util.Map<Integer, String> addrByUid = new java.util.HashMap<>();
            for (Map<String, Object> ar : queryRows("SELECT user_id, address_line FROM user_addresses ORDER BY is_default DESC, address_id ASC")) {
                if (ar.get("user_id") instanceof Number && ar.get("address_line") != null) {
                    addrByUid.putIfAbsent(((Number) ar.get("user_id")).intValue(), String.valueOf(ar.get("address_line")));
                }
            }
            java.util.Map<Integer, String> lastOrdByCid = new java.util.HashMap<>();
            for (Map<String, Object> lr : queryRows(
                    "SELECT customer_id, CONVERT(VARCHAR(10), MAX(ordered_at), 120) AS last_dt FROM orders WHERE customer_id IS NOT NULL AND status IN ('COMPLETED', 'DELIVERED') GROUP BY customer_id")) {
                if (lr.get("customer_id") instanceof Number && lr.get("last_dt") != null) {
                    lastOrdByCid.put(((Number) lr.get("customer_id")).intValue(), String.valueOf(lr.get("last_dt")));
                }
            }
            java.util.Map<Integer, Integer> spByCid = new java.util.HashMap<>();
            for (Map<String, Object> sr : queryRows(
                    "SELECT o.customer_id, ISNULL(SUM(oi.quantity), 0) AS tong_sp FROM orders o JOIN order_items oi ON oi.order_id = o.order_id WHERE o.customer_id IS NOT NULL AND o.status IN ('COMPLETED', 'DELIVERED') GROUP BY o.customer_id")) {
                if (sr.get("customer_id") instanceof Number && sr.get("tong_sp") instanceof Number) {
                    spByCid.put(((Number) sr.get("customer_id")).intValue(), ((Number) sr.get("tong_sp")).intValue());
                }
            }
            java.time.LocalDate today = java.time.LocalDate.now();
            java.time.format.DateTimeFormatter vnFmtDate = java.time.format.DateTimeFormatter.ofPattern("dd/MM/yyyy");
            java.text.NumberFormat vnFmt = java.text.NumberFormat.getInstance(new java.util.Locale("vi", "VN"));
            for (Map<String, Object> row : rows) {
                int cid = row.get("id") instanceof Number ? ((Number) row.get("id")).intValue() : 0;
                int uid = row.get("userId") instanceof Number ? ((Number) row.get("userId")).intValue() : 0;
                if (uid > 0 && addrByUid.containsKey(uid)) {
                    row.put("diaChi", addrByUid.get(uid));
                }
                if (spByCid.containsKey(cid)) {
                    row.put("tongSP", spByCid.get(cid));
                }
                String baseDt = lastOrdByCid.getOrDefault(cid, row.get("createdDateStr") != null ? String.valueOf(row.get("createdDateStr")) : "");
                if (baseDt.length() >= 10) {
                    try {
                        java.time.LocalDate resetDate = java.time.LocalDate.parse(baseDt.substring(0, 10)).plusMonths(3);
                        row.put("hanReset", resetDate.format(vnFmtDate));
                        row.put("daysLeft", java.time.temporal.ChronoUnit.DAYS.between(today, resetDate));
                    } catch (Exception ignored) {}
                }
                long spent = row.get("tongChiTieu") instanceof Number ? ((Number) row.get("tongChiTieu")).longValue() : 0L;
                row.put("tongChiTieuFormatted", vnFmt.format(spent) + " đ");
            }
        }
        return rows;
    }

    public int countClassicCustomers(String search, String rank, String status) {
        return countClassicCustomers(search, "", rank, status, "");
    }

    public int countClassicCustomers(String search, String searchType, String rank, String status, String expiring) {
        String kw = likePattern(search);
        String stype = searchType == null ? "" : searchType.trim();
        String r = rank == null ? "" : rank.trim();
        String st = status == null ? "" : status.trim();
        String rPat = r.isEmpty() ? "" : "%" + r + "%";
        int expDays = 0;
        if (expiring != null && !expiring.trim().isEmpty()) {
            try {
                expDays = Integer.parseInt(expiring.trim());
            } catch (NumberFormatException ignored) {
                expDays = 0;
            }
        }
        String baseCycleExpr = expDays > 0 ? "ISNULL(ordMax.last_order_at, c.created_at)" : "c.created_at";
        String searchCond = buildCustomerSearchCondition(stype);
        String sql = "SELECT COUNT(*) FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + (expDays > 0
                ? "LEFT JOIN (SELECT o.customer_id, MAX(o.ordered_at) AS last_order_at FROM orders o WHERE o.status IN ('COMPLETED', 'DELIVERED') GROUP BY o.customer_id) ordMax ON ordMax.customer_id = c.customer_id "
                : "")
                + "WHERE " + searchCond + " "
                + "AND (? = '' OR ? = 'ALL' OR t.tier_name LIKE ?) "
                + "AND (? = '' OR ? = 'ALL' OR ((? = '1' OR ? = 'active') AND c.is_active = 1) OR ((? = '0' OR ? = 'locked') AND c.is_active = 0)) "
                + "AND (? <= 0 OR (ISNULL(t.discount_percent, 0) > 0 AND DATEDIFF(DAY, GETDATE(), DATEADD(MONTH, 3, " + baseCycleExpr + ")) BETWEEN 0 AND ?))";
        if ("maKH".equalsIgnoreCase(stype) || "hoTen".equalsIgnoreCase(stype) || "email".equalsIgnoreCase(stype) || "sdt".equalsIgnoreCase(stype)) {
            return queryInt(sql, kw, r, r, rPat, st, st, st, st, st, st, expDays, expDays);
        }
        return queryInt(sql, kw, kw, kw, kw, r, r, rPat, st, st, st, st, st, st, expDays, expDays);
    }

    private String buildCustomerSearchCondition(String searchType) {
        if ("maKH".equalsIgnoreCase(searchType)) return "c.customer_code LIKE ?";
        if ("hoTen".equalsIgnoreCase(searchType)) return "c.full_name LIKE ?";
        if ("email".equalsIgnoreCase(searchType)) return "ISNULL(c.email, '') LIKE ?";
        if ("sdt".equalsIgnoreCase(searchType)) return "ISNULL(c.phone, '') LIKE ?";
        return "(c.customer_code LIKE ? OR c.full_name LIKE ? OR ISNULL(c.phone, '') LIKE ? OR ISNULL(c.email, '') LIKE ?)";
    }

    public int updateClassicCustomerFull(int id, String hoTen, String sdt, String email, String gioiTinh, String birthDate) {
        String normPhone = RequestUtil.normalizePhone(sdt);
        if (!RequestUtil.isValidVnPhone(normPhone)) {
            return -2;
        }
        if (queryInt("SELECT COUNT(*) FROM customers WHERE phone = ? AND customer_id <> ?", normPhone, id) > 0) {
            return -4;
        }
        String safeDob = RequestUtil.sanitizeDate(birthDate, "");
        String g = "Nữ".equalsIgnoreCase(gioiTinh) || "FEMALE".equalsIgnoreCase(gioiTinh) ? "FEMALE" : "MALE";
        int updated = executeUpdate("UPDATE customers SET full_name = ?, phone = ?, email = ?, gender = ?, birth_date = NULLIF(?, ''), updated_at = GETDATE() WHERE customer_id = ?",
                hoTen, normPhone, email, g, safeDob, id);
        if (updated > 0) {
            executeUpdate("UPDATE users SET full_name = ?, phone = NULLIF(?, ''), email = CASE WHEN ? <> '' THEN ? ELSE email END, updated_at = GETDATE() "
                    + "WHERE user_id = (SELECT user_id FROM customers WHERE customer_id = ?)",
                    hoTen, normPhone, email == null ? "" : email, email == null ? "" : email, id);
        }
        return updated;
    }

    // === [TV4 - M02/M10/M11 Mo rong Ho so khach hang: So do, So thich, Wishlist, Size, Loyalty, Review] ===
    public Integer resolveUserIdByCustomerId(int customerId) {
        return queryOne("SELECT TOP 1 user_id FROM customers WHERE customer_id = ?", rs -> rs.getInt(1), customerId);
    }

    public List<Map<String, Object>> listCustomerDropdown() {
        return queryRows("SELECT c.customer_id, ISNULL(c.user_id, 0) AS user_id, c.customer_code, c.full_name, c.phone "
                + "FROM customers c ORDER BY c.customer_id ASC");
    }

    public List<Map<String, Object>> listBodyShapes() {
        return queryRows("SELECT body_shape_id, shape_name FROM body_shapes ORDER BY body_shape_id ASC");
    }

    public List<Map<String, Object>> listSimpleProducts() {
        return queryRows("SELECT product_id, product_code, product_name, base_price FROM products ORDER BY product_id ASC");
    }

    public List<Map<String, Object>> listSimpleOutfits() {
        return queryRows("SELECT outfit_id, outfit_code, outfit_name FROM outfits ORDER BY outfit_id ASC");
    }

    public List<Map<String, Object>> listMeasurements(int customerId) {
        String sql = "SELECT cm.measurement_id, cm.customer_id, c.full_name, cm.height_cm, cm.weight_kg, "
                + "cm.chest_cm, cm.waist_cm, cm.hip_cm, cm.shoulder_cm, ISNULL(bs.shape_name, N'Chưa phân loại') AS shape_name, cm.measured_at "
                + "FROM customer_measurements cm JOIN customers c ON cm.customer_id = c.customer_id "
                + "LEFT JOIN body_shapes bs ON cm.body_shape_id = bs.body_shape_id "
                + "WHERE (? <= 0 OR cm.customer_id = ?) ORDER BY cm.measured_at DESC, cm.measurement_id DESC";
        return queryRows(sql, customerId, customerId);
    }

    public int saveBodyMeasurement(int customerId, double h, double w, double chest, double waist, double hip, double shoulder, Integer bodyShapeId) {
        int autoShape = (bodyShapeId != null && bodyShapeId > 0) ? bodyShapeId : (chest > waist + 15 ? 2 : 1);
        int affected = executeUpdate(
                "INSERT INTO customer_measurements (customer_id, height_cm, weight_kg, chest_cm, waist_cm, hip_cm, shoulder_cm, body_shape_id) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                customerId, h, w, chest, waist, hip, shoulder, autoShape);
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (affected > 0 && uid != null && uid > 0) {
            executeUpdate("INSERT INTO user_weight_histories (user_id, weight_kg, height_cm) VALUES (?, ?, ?)", uid, w, h);
        }
        return affected;
    }

    public int autoClassifyBodyShape(int customerId) {
        return executeUpdate(
                "UPDATE customer_measurements SET body_shape_id = CASE "
                        + "WHEN chest_cm > (waist_cm + 18) THEN 2 "
                        + "WHEN waist_cm >= chest_cm - 6 THEN 3 ELSE 1 END "
                        + "WHERE customer_id = ?",
                customerId);
    }

    public List<Map<String, Object>> listWeightHistories(int customerId) {
        String sql = "SELECT wh.history_id, c.full_name, wh.weight_kg, wh.height_cm, wh.recorded_at "
                + "FROM user_weight_histories wh JOIN customers c ON wh.user_id = c.user_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY wh.recorded_at DESC, wh.history_id DESC";
        return queryRows(sql, customerId, customerId);
    }

    public int addWeightHistory(int customerId, double weightKg, double heightCm) {
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (uid == null || uid <= 0) return 0;
        return executeUpdate("INSERT INTO user_weight_histories (user_id, weight_kg, height_cm) VALUES (?, ?, ?)", uid, weightKg, heightCm);
    }

    public Map<String, Object> getStylePreference(int customerId) {
        String sql = "SELECT TOP 1 sp.*, c.customer_id, c.full_name FROM user_style_preferences sp "
                + "JOIN customers c ON sp.user_id = c.user_id WHERE c.customer_id = ?";
        return queryFirstRow(sql, customerId);
    }

    public int saveStylePreference(int customerId, String preferredStyle, String preferredColors, String dislikedColors) {
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (uid == null || uid <= 0) return 0;
        String style = (preferredStyle == null || preferredStyle.trim().isEmpty()) ? "SMART_CASUAL" : preferredStyle.trim();
        String prefCol = (preferredColors == null || preferredColors.trim().isEmpty()) ? "[\"NAVY\",\"WHITE\"]" : preferredColors.trim();
        String disCol = (dislikedColors == null || dislikedColors.trim().isEmpty()) ? "[\"PINK\"]" : dislikedColors.trim();
        String sql = "IF EXISTS (SELECT 1 FROM user_style_preferences WHERE user_id = ?) "
                + "UPDATE user_style_preferences SET preferred_style = ?, preferred_colors_json = ?, disliked_colors_json = ?, updated_at = GETDATE() WHERE user_id = ? "
                + "ELSE INSERT INTO user_style_preferences (user_id, preferred_style, preferred_colors_json, disliked_colors_json) VALUES (?, ?, ?, ?)";
        return executeUpdate(sql, uid, style, prefCol, disCol, uid, uid, style, prefCol, disCol);
    }

    public List<Map<String, Object>> listProductWishlist(int customerId) {
        String sql = "SELECT w.wishlist_id, c.customer_id, c.full_name, p.product_id, p.product_code, p.product_name, p.base_price, w.created_at "
                + "FROM wishlists w JOIN products p ON w.product_id = p.product_id "
                + "JOIN customers c ON w.user_id = c.user_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY w.created_at DESC";
        return queryRows(sql, customerId, customerId);
    }

    public int addProductWishlist(int customerId, int productId) {
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (uid == null || uid <= 0 || productId <= 0) return 0;
        return executeUpdate(
                "IF NOT EXISTS (SELECT 1 FROM wishlists WHERE user_id = ? AND product_id = ?) INSERT INTO wishlists (user_id, product_id) VALUES (?, ?)",
                uid, productId, uid, productId);
    }

    public int removeProductWishlist(int wishlistId) {
        return executeUpdate("DELETE FROM wishlists WHERE wishlist_id = ?", wishlistId);
    }

    public List<Map<String, Object>> listOutfitWishlist(int customerId) {
        String sql = "SELECT ow.wishlist_id, c.customer_id, c.full_name, o.outfit_id, o.outfit_code, o.outfit_name, ow.created_at "
                + "FROM user_outfit_wishlists ow JOIN outfits o ON ow.outfit_id = o.outfit_id "
                + "JOIN customers c ON ow.user_id = c.user_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY ow.created_at DESC";
        return queryRows(sql, customerId, customerId);
    }

    public int addOutfitWishlist(int customerId, int outfitId) {
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (uid == null || uid <= 0 || outfitId <= 0) return 0;
        return executeUpdate(
                "IF NOT EXISTS (SELECT 1 FROM user_outfit_wishlists WHERE user_id = ? AND outfit_id = ?) INSERT INTO user_outfit_wishlists (user_id, outfit_id) VALUES (?, ?)",
                uid, outfitId, uid, outfitId);
    }

    public int removeOutfitWishlist(int wishlistId) {
        return executeUpdate("DELETE FROM user_outfit_wishlists WHERE wishlist_id = ?", wishlistId);
    }

    public List<Map<String, Object>> listFavoriteSizes(int customerId) {
        String sql = "SELECT fs.fav_size_id, c.customer_id, c.full_name, fs.category_type, fs.preferred_size_code, fs.preferred_fit_form, fs.updated_at "
                + "FROM user_favorite_sizes fs JOIN customers c ON fs.user_id = c.user_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY fs.category_type ASC";
        return queryRows(sql, customerId, customerId);
    }

    public int addFavoriteSize(int customerId, String categoryType, String sizeCode, String fitForm) {
        Integer uid = resolveUserIdByCustomerId(customerId);
        if (uid == null || uid <= 0 || sizeCode == null || sizeCode.trim().isEmpty()) return 0;
        String cat = (categoryType == null || categoryType.trim().isEmpty()) ? "SHIRT" : categoryType.trim().toUpperCase();
        String fit = (fitForm == null || fitForm.trim().isEmpty()) ? "REGULAR_FIT" : fitForm.trim().toUpperCase();
        return executeUpdate(
                "IF EXISTS (SELECT 1 FROM user_favorite_sizes WHERE user_id = ? AND category_type = ?) "
                        + "UPDATE user_favorite_sizes SET preferred_size_code = ?, preferred_fit_form = ?, updated_at = GETDATE() WHERE user_id = ? AND category_type = ? "
                        + "ELSE INSERT INTO user_favorite_sizes (user_id, category_type, preferred_size_code, preferred_fit_form) VALUES (?, ?, ?, ?)",
                uid, cat, sizeCode.trim().toUpperCase(), fit, uid, cat, uid, cat, sizeCode.trim().toUpperCase(), fit);
    }

    public int deleteFavoriteSize(int favSizeId) {
        return executeUpdate("DELETE FROM user_favorite_sizes WHERE fav_size_id = ?", favSizeId);
    }

    public List<Map<String, Object>> listSimpleSizes() {
        return queryRows("SELECT size_id, size_code FROM sizes ORDER BY display_order ASC, size_id ASC");
    }

    public int addSizeConsultationLog(int customerId, int fallbackUserId, int productId,
                                      double heightCm, double weightKg, int sizeId, String sizeCodeFallback) {
        if (heightCm < 100 || heightCm > 230 || weightKg < 30 || weightKg > 200) {
            return 0;
        }
        Integer uid = customerId > 0 ? resolveUserIdByCustomerId(customerId) : null;
        if (uid == null || uid <= 0) {
            uid = fallbackUserId > 0 ? fallbackUserId : queryInt("SELECT TOP 1 user_id FROM users ORDER BY user_id ASC");
        }
        if (uid == null || uid <= 0) return 0;

        int pid = productId > 0 ? productId : queryInt("SELECT TOP 1 product_id FROM products WHERE is_active = 1 ORDER BY product_id ASC");
        if (pid <= 0) pid = queryInt("SELECT TOP 1 product_id FROM products ORDER BY product_id ASC");
        if (pid <= 0) return 0;

        int sid = sizeId;
        if (sid <= 0 && sizeCodeFallback != null && !sizeCodeFallback.trim().isEmpty()) {
            String sc = sizeCodeFallback.trim().replace("Size ", "").trim();
            sid = queryInt("SELECT TOP 1 size_id FROM sizes WHERE UPPER(size_code) = UPPER(?)", sc);
        }
        if (sid <= 0) {
            sid = queryInt("SELECT TOP 1 size_id FROM sizes ORDER BY display_order ASC, size_id ASC");
        }
        if (sid <= 0) return 0;

        return executeUpdate(
                "INSERT INTO size_consultation_logs (user_id, product_id, input_height_cm, input_weight_kg, recommended_size_id) "
                        + "VALUES (?, ?, ?, ?, ?)",
                uid, pid, heightCm, weightKg, sid);
    }

    public List<Map<String, Object>> listSizeConsultationLogs(int customerId) {
        String sql = "SELECT scl.consultation_id, u.full_name, p.product_code, p.product_name, "
                + "scl.input_height_cm, scl.input_weight_kg, s.size_code, scl.consulted_at "
                + "FROM size_consultation_logs scl JOIN users u ON scl.user_id = u.user_id "
                + "LEFT JOIN customers c ON c.user_id = u.user_id "
                + "JOIN products p ON scl.product_id = p.product_id "
                + "JOIN sizes s ON scl.recommended_size_id = s.size_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY scl.consulted_at DESC, scl.consultation_id DESC";
        return queryRows(sql, customerId, customerId);
    }

    public List<Map<String, Object>> listLoyaltyAccounts(String keyword) {
        String kw = likePattern(keyword);
        String sql = "SELECT la.account_id, c.customer_id, c.customer_code, c.full_name, c.phone, "
                + "la.points_balance, la.lifetime_points, c.total_spent, mt.tier_name, mt.discount_percent "
                + "FROM customers c LEFT JOIN loyalty_accounts la ON c.customer_id = la.customer_id "
                + "LEFT JOIN membership_tiers mt ON c.tier_id = mt.tier_id "
                + "WHERE c.full_name LIKE ? OR ISNULL(c.phone, '') LIKE ? OR c.customer_code LIKE ? "
                + "ORDER BY ISNULL(la.points_balance, 0) DESC, c.total_spent DESC";
        return queryRows(sql, kw, kw, kw);
    }

    public int earnLoyaltyByOrderAmount(int customerId, long orderAmountVnd, String note) {
        int points = (int) Math.max(1L, orderAmountVnd / 10000L);
        executeUpdate("IF NOT EXISTS (SELECT 1 FROM loyalty_accounts WHERE customer_id = ?) INSERT INTO loyalty_accounts (customer_id, points_balance, lifetime_points) VALUES (?, 0, 0)",
                customerId, customerId);
        int updated = executeUpdate("UPDATE loyalty_accounts SET points_balance = points_balance + ?, lifetime_points = lifetime_points + ?, updated_at = GETDATE() WHERE customer_id = ?",
                points, points, customerId);
        if (updated > 0) {
            executeUpdate("INSERT INTO loyalty_transactions (account_id, points, txn_type, description, expires_at) "
                            + "SELECT account_id, ?, 'EARN', ?, DATEADD(MONTH, 12, GETDATE()) FROM loyalty_accounts WHERE customer_id = ?",
                    points, (note == null || note.trim().isEmpty()) ? ("Tích điểm đơn " + orderAmountVnd + "đ (10k=1đ)") : note.trim(), customerId);
            executeUpdate("UPDATE customers SET total_spent = total_spent + ?, "
                    + "tier_id = ISNULL((SELECT TOP 1 tier_id FROM membership_tiers WHERE min_spend <= (customers.total_spent + ?) AND ISNULL(min_orders, 0) <= customers.total_orders ORDER BY min_spend DESC), tier_id), "
                    + "updated_at = GETDATE() WHERE customer_id = ?", orderAmountVnd, orderAmountVnd, customerId);
        }
        return points;
    }

    public String redeemPointsToVoucher(int customerId, int points) {
        if (points <= 0) return "INVALID";
        Map<String, Object> acc = queryFirstRow("SELECT account_id, points_balance FROM loyalty_accounts WHERE customer_id = ?", customerId);
        if (acc == null) return "NO_ACCOUNT";
        int bal = ((Number) acc.get("points_balance")).intValue();
        int accId = ((Number) acc.get("account_id")).intValue();
        if (bal < points) return "INSUFFICIENT";
        long voucherVal = Math.max(10000L, points * 500L);
        String code = "DUNA-PTS-" + customerId + "-" + (System.currentTimeMillis() % 10000L);
        executeUpdate("UPDATE loyalty_accounts SET points_balance = points_balance - ?, updated_at = GETDATE() WHERE account_id = ?", points, accId);
        executeUpdate("INSERT INTO loyalty_transactions (account_id, points, txn_type, description) VALUES (?, ?, 'REDEEM', ?)",
                accId, -points, "Đổi " + points + " điểm lấy Voucher " + code);
        executeUpdate("INSERT INTO vouchers (voucher_code, voucher_name, discount_type, discount_value, min_order_value, max_discount_amount, start_date, end_date, usage_limit, used_count, is_active) "
                + "VALUES (?, ?, 'FIXED', ?, 0, ?, GETDATE(), DATEADD(DAY, 30, GETDATE()), 1, 0, 1)",
                code, "Voucher Đổi Điểm DUNA", voucherVal, voucherVal);
        return code;
    }

    public int adjustLoyaltyPoints(int customerId, int delta, String reason) {
        if (delta == 0) return 0;
        Map<String, Object> acc = queryFirstRow("SELECT account_id, points_balance FROM loyalty_accounts WHERE customer_id = ?", customerId);
        if (acc == null) return 0;
        int bal = ((Number) acc.get("points_balance")).intValue();
        int accId = ((Number) acc.get("account_id")).intValue();
        if (bal + delta < 0) return -1;
        int upd = executeUpdate("UPDATE loyalty_accounts SET points_balance = points_balance + ?, updated_at = GETDATE() WHERE account_id = ?", delta, accId);
        if (upd > 0) {
            executeUpdate("INSERT INTO loyalty_transactions (account_id, points, txn_type, description) VALUES (?, ?, 'ADJUST', ?)",
                    accId, delta, (reason == null || reason.trim().isEmpty()) ? "Điều chỉnh điểm thủ công" : reason.trim());
        }
        return upd;
    }

    public List<Map<String, Object>> listLoyaltyTransactions(int customerId) {
        String sql = "SELECT TOP 80 lt.loyalty_txn_id, c.full_name, lt.txn_type, lt.points, lt.description, lt.created_at "
                + "FROM loyalty_transactions lt JOIN loyalty_accounts la ON lt.account_id = la.account_id "
                + "JOIN customers c ON la.customer_id = c.customer_id "
                + "WHERE (? <= 0 OR c.customer_id = ?) ORDER BY lt.loyalty_txn_id DESC";
        return queryRows(sql, customerId, customerId);
    }

    public List<Map<String, Object>> listFitFeedbackSummary() {
        String sql = "SELECT fit_result, COUNT(*) AS feedback_count, "
                + "ROUND(COUNT(*) * 100.0 / NULLIF((SELECT COUNT(*) FROM user_size_feedbacks), 0), 1) AS percentage "
                + "FROM user_size_feedbacks GROUP BY fit_result ORDER BY feedback_count DESC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listMaterialReviewStats() {
        String sql = "SELECT ISNULL(NULLIF(LTRIM(RTRIM(p.material_info)), N''), N'Vải tổng hợp DUNA') AS material_name, COUNT(r.review_id) AS review_count, "
                + "ROUND(AVG(CAST(r.rating AS DECIMAL(4,2))), 2) AS avg_rating "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.status = 'APPROVED' GROUP BY ISNULL(NULLIF(LTRIM(RTRIM(p.material_info)), N''), N'Vải tổng hợp DUNA') ORDER BY avg_rating DESC, review_count DESC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listCustomerReviewsFiltered(String keyword, String fitFilter, String sortBy) {
        String fit = fitFilter == null ? "" : fitFilter.trim();
        String kw = likePattern(keyword);
        String order = "rating_asc".equalsIgnoreCase(sortBy) ? "r.rating ASC, r.review_id DESC"
                : ("newest".equalsIgnoreCase(sortBy) ? "r.created_at DESC" : "r.rating DESC, r.review_id DESC");
        String sql = "SELECT r.review_id, p.product_name, ISNULL(NULLIF(LTRIM(RTRIM(p.material_info)), N''), N'-') AS material_name, "
                + "u.full_name, r.rating, r.fit_feedback, r.title, r.content, r.status, r.created_at "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "JOIN users u ON r.user_id = u.user_id "
                + "WHERE (? = '' OR r.fit_feedback = ?) "
                + "AND (p.product_name LIKE ? OR ISNULL(r.content, N'') LIKE ? OR u.full_name LIKE ?) "
                + "ORDER BY " + order;
        return queryRows(sql, fit, fit, kw, kw, kw);
    }

    public int setReviewStatus(int reviewId, String status) {
        String st = "REJECTED".equalsIgnoreCase(status) ? "REJECTED" : "APPROVED";
        return executeUpdate("UPDATE product_reviews SET status = ? WHERE review_id = ?", st, reviewId);
    }

    public int addSizeFeedback(int customerId, int variantId, String fitResult, String comment) {
        String fit = "SLIGHTLY_TIGHT".equals(fitResult) || "SLIGHTLY_LOOSE".equals(fitResult) ? fitResult : "FIT_PERFECTLY";
        return executeUpdate(
                "INSERT INTO user_size_feedbacks (user_id, variant_id, fit_result, comment) "
                        + "SELECT ISNULL((SELECT TOP 1 user_id FROM customers WHERE customer_id = ?), 4), ?, ?, ?",
                customerId, variantId > 0 ? variantId : 1, fit, comment);
    }

    public List<Map<String, Object>> listVariantOptionsForFeedback() {
        return queryRows("SELECT TOP 100 pv.variant_id, p.product_code, p.product_name, c.color_name, s.size_code "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE pv.is_active = 1 ORDER BY p.product_code");
    }
}
