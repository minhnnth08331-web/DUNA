package com.duna.storefront.dao;

import com.duna.common.util.BaseDAO;
import com.duna.tv2_nguyen_duc_anh.dao.OrderDAO;
import com.duna.tv3_le_minh_bach.controller.QRConfirmServlet;
import com.duna.tv3_le_minh_bach.dao.PromotionVoucherDAO;

import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO Storefront Ban Hang Online DUNA Men's Wear.
 * Ket noi truc tiep 100% voi DUNA_MensWear (products, product_variants, inventories, orders, vouchers, customers).
 */
public class ShopDAO extends BaseDAO {

    private final OrderDAO orderDAO = new OrderDAO();
    private final PromotionVoucherDAO promoDAO = new PromotionVoucherDAO();

    public List<Map<String, Object>> listStoreCategories() {
        String sql = "SELECT c.category_id, c.category_name, "
                + "(SELECT COUNT(*) FROM products p JOIN categories c2 ON p.category_id = c2.category_id "
                + " WHERE p.is_active = 1 AND (c2.category_id = c.category_id OR c2.parent_id = c.category_id)) AS product_count "
                + "FROM categories c "
                + "WHERE c.parent_id IS NULL AND c.is_active = 1 "
                + "ORDER BY c.display_order ASC, c.category_id ASC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listStoreColors() {
        String sql = "SELECT DISTINCT c.color_id, c.color_name, ISNULL(NULLIF(c.hex_code, ''), '#141B26') AS hex_code "
                + "FROM colors c JOIN product_variants pv ON pv.color_id = c.color_id "
                + "WHERE pv.is_active = 1 ORDER BY c.color_id ASC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listStoreSizes() {
        String sql = "SELECT MIN(size_id) AS size_id, size_code "
                + "FROM sizes GROUP BY size_code ORDER BY MIN(display_order) ASC, size_code ASC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listAvailableVouchers() {
        String sql = "SELECT TOP 8 voucher_id, voucher_code, voucher_name, discount_type, "
                + "CAST(discount_value AS BIGINT) AS discount_value, "
                + "CAST(ISNULL(max_discount_amount, 0) AS BIGINT) AS max_discount_amount, "
                + "CAST(ISNULL(min_order_value, 0) AS BIGINT) AS min_order_value, "
                + "CONVERT(VARCHAR(10), end_date, 103) AS end_date_str "
                + "FROM vouchers "
                + "WHERE is_active = 1 AND GETDATE() BETWEEN start_date AND end_date "
                + "AND (usage_limit IS NULL OR used_count < usage_limit) "
                + "ORDER BY min_order_value ASC, voucher_id DESC";
        return queryRows(sql);
    }

    public int countStoreProducts(String keyword, int categoryId, String formFit, String sizeCode,
                                  int colorId, double minPrice, double maxPrice) {
        List<Object> params = new ArrayList<>();
        String where = buildProductWhere(keyword, categoryId, formFit, sizeCode, colorId, minPrice, maxPrice, params);
        String sql = "SELECT COUNT(*) FROM products p JOIN categories c ON p.category_id = c.category_id WHERE " + where;
        return queryInt(sql, params.toArray());
    }

    public List<Map<String, Object>> listStoreProducts(String keyword, int categoryId, String formFit, String sizeCode,
                                                       int colorId, double minPrice, double maxPrice,
                                                       String sort, int offset, int limit) {
        List<Object> params = new ArrayList<>();
        String where = buildProductWhere(keyword, categoryId, formFit, sizeCode, colorId, minPrice, maxPrice, params);
        String orderBy = "p.product_id DESC";
        if ("featured".equalsIgnoreCase(sort)) {
            orderBy = "p.is_featured DESC, p.product_id DESC";
        } else if ("best".equalsIgnoreCase(sort)) {
            orderBy = "p.sold_count DESC, p.product_id DESC";
        } else if ("price_asc".equalsIgnoreCase(sort)) {
            orderBy = "p.base_price ASC, p.product_id DESC";
        } else if ("price_desc".equalsIgnoreCase(sort)) {
            orderBy = "p.base_price DESC, p.product_id DESC";
        }

        String sql = "SELECT p.product_id, p.product_code, p.product_name, p.category_id, c.category_name, "
                + "ISNULL(b.brand_name, N'DUNA') AS brand_name, CAST(p.base_price AS BIGINT) AS base_price, "
                + "ISNULL(p.material_info, N'Cotton cao cấp DUNA') AS material_info, "
                + "ISNULL(p.form_fit, 'REGULAR_FIT') AS form_fit, "
                + "ISNULL(p.sold_count, 0) AS sold_count, p.is_featured, "
                + "ISNULL((SELECT SUM(CASE WHEN inv.stock_quantity > inv.reserved_quantity THEN inv.stock_quantity - inv.reserved_quantity ELSE 0 END) "
                + "  FROM product_variants pv2 LEFT JOIN inventories inv ON pv2.variant_id = inv.variant_id "
                + "  WHERE pv2.product_id = p.product_id AND pv2.is_active = 1), 0) AS total_stock "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN brands b ON p.brand_id = b.brand_id "
                + "WHERE " + where + " ORDER BY " + orderBy + " OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        params.add(Math.max(0, offset));
        params.add(Math.max(1, limit));

        List<Map<String, Object>> products = queryRows(sql, params.toArray());
        if (products.isEmpty()) {
            return products;
        }

        // Nap bien the mau/size hang loat cho cac san pham dang hien thi
        StringBuilder idCsv = new StringBuilder();
        Map<Integer, Map<String, Object>> prodById = new LinkedHashMap<>();
        for (int i = 0; i < products.size(); i++) {
            Map<String, Object> prod = products.get(i);
            int pid = ((Number) prod.get("product_id")).intValue();
            if (i > 0) idCsv.append(',');
            idCsv.append(pid);
            prod.put("variants", new ArrayList<Map<String, Object>>());
            prod.put("colors", new ArrayList<Map<String, Object>>());
            prodById.put(pid, prod);
        }

        String varSql = "SELECT pv.product_id, pv.variant_id, pv.color_id, c.color_name, "
                + "ISNULL(NULLIF(c.hex_code, ''), '#141B26') AS hex_code, "
                + "pv.size_id, s.size_code, CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS price, "
                + "ISNULL((SELECT SUM(CASE WHEN inv.stock_quantity > inv.reserved_quantity THEN inv.stock_quantity - inv.reserved_quantity ELSE 0 END) "
                + "  FROM inventories inv WHERE inv.variant_id = pv.variant_id), 0) AS available_qty "
                + "FROM product_variants pv "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE pv.is_active = 1 AND pv.product_id IN (" + idCsv + ") "
                + "ORDER BY pv.product_id, pv.color_id, s.display_order, s.size_id";
        List<Map<String, Object>> allVars = queryRows(varSql);

        Map<String, Boolean> seenColor = new LinkedHashMap<>();
        for (Map<String, Object> v : allVars) {
            int pid = ((Number) v.get("product_id")).intValue();
            Map<String, Object> prod = prodById.get(pid);
            if (prod == null) continue;
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> vList = (List<Map<String, Object>>) prod.get("variants");
            vList.add(v);

            int cid = ((Number) v.get("color_id")).intValue();
            String cKey = pid + "_" + cid;
            if (!seenColor.containsKey(cKey)) {
                seenColor.put(cKey, Boolean.TRUE);
                Map<String, Object> cInfo = new LinkedHashMap<>();
                cInfo.put("color_id", cid);
                cInfo.put("color_name", v.get("color_name"));
                cInfo.put("hex_code", v.get("hex_code"));
                cInfo.put("first_variant_id", v.get("variant_id"));
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> cList = (List<Map<String, Object>>) prod.get("colors");
                cList.add(cInfo);
            }
        }
        return products;
    }

    private String buildProductWhere(String keyword, int categoryId, String formFit, String sizeCode,
                                     int colorId, double minPrice, double maxPrice, List<Object> params) {
        StringBuilder sb = new StringBuilder("p.is_active = 1");
        if (keyword != null && !keyword.trim().isEmpty()) {
            String pat = likePattern(keyword);
            sb.append(" AND (p.product_name LIKE ? OR p.product_code LIKE ? OR ISNULL(p.material_info, N'') LIKE ?)");
            params.add(pat);
            params.add(pat);
            params.add(pat);
        }
        if (categoryId > 0) {
            sb.append(" AND (c.category_id = ? OR c.parent_id = ?)");
            params.add(categoryId);
            params.add(categoryId);
        }
        if (formFit != null && !formFit.trim().isEmpty()) {
            sb.append(" AND p.form_fit = ?");
            params.add(formFit.trim().toUpperCase());
        }
        if (sizeCode != null && !sizeCode.trim().isEmpty()) {
            sb.append(" AND EXISTS (SELECT 1 FROM product_variants pvs JOIN sizes sz ON pvs.size_id = sz.size_id "
                    + "WHERE pvs.product_id = p.product_id AND pvs.is_active = 1 AND sz.size_code = ?)");
            params.add(sizeCode.trim());
        }
        if (colorId > 0) {
            sb.append(" AND EXISTS (SELECT 1 FROM product_variants pvc WHERE pvc.product_id = p.product_id AND pvc.is_active = 1 AND pvc.color_id = ?)");
            params.add(colorId);
        }
        if (minPrice > 0) {
            sb.append(" AND p.base_price >= ?");
            params.add(minPrice);
        }
        if (maxPrice > 0) {
            sb.append(" AND p.base_price <= ?");
            params.add(maxPrice);
        }
        return sb.toString();
    }

    public Map<String, Object> getStoreProductDetail(int productId) {
        String sql = "SELECT p.product_id, p.product_code, p.product_name, p.category_id, c.category_name, "
                + "ISNULL(b.brand_name, N'DUNA Men''s Wear') AS brand_name, CAST(p.base_price AS BIGINT) AS base_price, "
                + "ISNULL(p.material_info, N'Cotton cao cấp thoáng khí') AS material_info, "
                + "ISNULL(p.form_fit, 'REGULAR_FIT') AS form_fit, "
                + "ISNULL(p.care_instructions, N'Giặt máy chế độ nhẹ dưới 30°C, không dùng thuốc tẩy') AS care_instructions, "
                + "ISNULL(p.description, N'Thiết kế thanh lịch chuẩn nam giới hiện đại DUNA Men''s Wear.') AS description, "
                + "ISNULL(p.sold_count, 0) AS sold_count "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN brands b ON p.brand_id = b.brand_id "
                + "WHERE p.product_id = ? AND p.is_active = 1";
        Map<String, Object> prod = queryFirstRow(sql, productId);
        if (prod == null) {
            return null;
        }
        String varSql = "SELECT pv.variant_id, pv.color_id, c.color_name, ISNULL(NULLIF(c.hex_code, ''), '#141B26') AS hex_code, "
                + "pv.size_id, s.size_code, pv.sku, CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS price, "
                + "ISNULL((SELECT SUM(CASE WHEN inv.stock_quantity > inv.reserved_quantity THEN inv.stock_quantity - inv.reserved_quantity ELSE 0 END) "
                + "  FROM inventories inv WHERE inv.variant_id = pv.variant_id), 0) AS available_qty "
                + "FROM product_variants pv "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE pv.product_id = ? AND pv.is_active = 1 "
                + "ORDER BY pv.color_id, s.display_order, s.size_id";
        List<Map<String, Object>> variants = queryRows(varSql, productId);
        prod.put("variants", variants);

        List<Map<String, Object>> colors = new ArrayList<>();
        Map<Integer, Boolean> seen = new LinkedHashMap<>();
        for (Map<String, Object> v : variants) {
            int cid = ((Number) v.get("color_id")).intValue();
            if (!seen.containsKey(cid)) {
                seen.put(cid, Boolean.TRUE);
                Map<String, Object> cInfo = new LinkedHashMap<>();
                cInfo.put("color_id", cid);
                cInfo.put("color_name", v.get("color_name"));
                cInfo.put("hex_code", v.get("hex_code"));
                colors.add(cInfo);
            }
        }
        prod.put("colors", colors);
        return prod;
    }

    public Map<String, Object> getVariantForCart(int variantId) {
        String sql = "SELECT pv.variant_id, pv.product_id, p.product_code, p.product_name, p.category_id, "
                + "c.color_name, ISNULL(NULLIF(c.hex_code, ''), '#141B26') AS hex_code, s.size_code, pv.sku, "
                + "CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS price, "
                + "ISNULL((SELECT SUM(CASE WHEN inv.stock_quantity > inv.reserved_quantity THEN inv.stock_quantity - inv.reserved_quantity ELSE 0 END) "
                + "  FROM inventories inv WHERE inv.variant_id = pv.variant_id), 0) AS available_qty "
                + "FROM product_variants pv "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE pv.variant_id = ? AND pv.is_active = 1 AND p.is_active = 1";
        return queryFirstRow(sql, variantId);
    }

    public List<Map<String, Object>> buildCartItemsView(Map<Integer, Integer> cartQtyMap) {
        if (cartQtyMap == null || cartQtyMap.isEmpty()) {
            return Collections.emptyList();
        }
        List<Map<String, Object>> items = new ArrayList<>();
        for (Map.Entry<Integer, Integer> entry : cartQtyMap.entrySet()) {
            int vid = entry.getKey();
            int qty = entry.getValue();
            if (qty <= 0) continue;
            Map<String, Object> v = getVariantForCart(vid);
            if (v == null) continue;
            long price = v.get("price") instanceof Number ? ((Number) v.get("price")).longValue() : 0L;
            int avail = v.get("available_qty") instanceof Number ? ((Number) v.get("available_qty")).intValue() : 0;
            int safeQty = Math.min(qty, Math.max(1, avail));
            Map<String, Object> item = new LinkedHashMap<>(v);
            item.put("quantity", safeQty);
            item.put("line_total", price * safeQty);
            items.add(item);
        }
        return items;
    }

    public Map<String, Object> getCustomerProfile(int userId) {
        String sql = "SELECT u.user_id, u.full_name, u.email, u.phone, "
                + "c.customer_id, c.customer_code, ISNULL(t.tier_name, N'Thành Viên') AS tier_name, "
                + "CAST(ISNULL(t.discount_percent, 0) AS INT) AS discount_percent, "
                + "ISNULL(la.points_balance, 0) AS points_balance, "
                + "(SELECT TOP 1 a.address_line FROM user_addresses a WHERE a.user_id = u.user_id ORDER BY a.is_default DESC, a.address_id DESC) AS default_address "
                + "FROM users u "
                + "LEFT JOIN customers c ON c.user_id = u.user_id "
                + "LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "LEFT JOIN loyalty_accounts la ON la.customer_id = c.customer_id "
                + "WHERE u.user_id = ?";
        return queryFirstRow(sql, userId);
    }

    public Map<String, Object> placeWebOrder(int userId, Integer customerId, String receiverName,
                                             String receiverPhone, String shippingAddress,
                                             String voucherCode, String payMethod, boolean qrPaidConfirmed,
                                             String note, Map<Integer, Integer> cartQtyMap) {
        return placeWebOrder(userId, customerId, receiverName, receiverPhone, shippingAddress,
                voucherCode, payMethod, qrPaidConfirmed, "", note, cartQtyMap);
    }

    public Map<String, Object> placeWebOrder(int userId, Integer customerId, String receiverName,
                                             String receiverPhone, String shippingAddress,
                                             String voucherCode, String payMethod, boolean qrPaidConfirmed,
                                             String qrToken, String note, Map<Integer, Integer> cartQtyMap) {
        Map<String, Object> result = new LinkedHashMap<>();
        if (cartQtyMap == null || cartQtyMap.isEmpty()) {
            result.put("ok", Boolean.FALSE);
            result.put("message", "Giỏ hàng của bạn đang trống.");
            return result;
        }
        List<Map<String, Object>> validItems = new ArrayList<>();
        long subtotal = 0L;
        for (Map.Entry<Integer, Integer> entry : cartQtyMap.entrySet()) {
            int vid = entry.getKey();
            int qty = entry.getValue();
            if (qty <= 0) continue;
            Map<String, Object> v = getVariantForCart(vid);
            if (v == null) {
                result.put("ok", Boolean.FALSE);
                result.put("message", "Có sản phẩm không còn kinh doanh trong giỏ.");
                return result;
            }
            int avail = v.get("available_qty") instanceof Number ? ((Number) v.get("available_qty")).intValue() : 0;
            if (qty > avail) {
                result.put("ok", Boolean.FALSE);
                result.put("message", "Sản phẩm " + v.get("product_name") + " (" + v.get("size_code") + ") chỉ còn " + avail + " chiếc.");
                return result;
            }
            long price = ((Number) v.get("price")).longValue();
            subtotal += price * qty;
            Map<String, Object> copy = new LinkedHashMap<>(v);
            copy.put("qty", qty);
            copy.put("line_total", price * qty);
            validItems.add(copy);
        }
        if (validItems.isEmpty() || subtotal <= 0) {
            result.put("ok", Boolean.FALSE);
            result.put("message", "Không có sản phẩm hợp lệ để đặt hàng.");
            return result;
        }

        // Giam gia VIP theo hang thanh vien
        long vipDiscount = 0L;
        if (userId > 0) {
            Map<String, Object> prof = getCustomerProfile(userId);
            if (prof != null) {
                if (customerId == null && prof.get("customer_id") instanceof Number) {
                    customerId = ((Number) prof.get("customer_id")).intValue();
                }
                int vipPct = prof.get("discount_percent") instanceof Number
                        ? ((Number) prof.get("discount_percent")).intValue() : 0;
                if (vipPct > 0) {
                    vipDiscount = Math.round(subtotal * (vipPct / 100.0));
                }
            }
        }

        // Kiem tra Voucher neu co
        Integer voucherId = null;
        long voucherDiscount = 0L;
        if (voucherCode != null && !voucherCode.trim().isEmpty()) {
            Map<String, Object> vRes = promoDAO.validateVoucherDetailed(
                    voucherCode.trim().toUpperCase(), subtotal, userId > 0 ? userId : null);
            if (Boolean.TRUE.equals(vRes.get("valid"))) {
                Object vidObj = vRes.get("voucherId");
                if (vidObj instanceof Number) {
                    voucherId = ((Number) vidObj).intValue();
                }
                Object discObj = vRes.get("discountAmount");
                if (!(discObj instanceof Number)) {
                    discObj = vRes.get("discountVoucher");
                }
                if (!(discObj instanceof Number)) {
                    discObj = vRes.get("amount");
                }
                voucherDiscount = discObj instanceof Number ? Math.max(0L, ((Number) discObj).longValue()) : 0L;
            } else {
                result.put("ok", Boolean.FALSE);
                result.put("message", String.valueOf(vRes.get("message")));
                return result;
            }
        }

        long totalDiscount = Math.min(subtotal, vipDiscount + voucherDiscount);
        long netSubtotal = subtotal - totalDiscount;
        long shippingFee = netSubtotal >= 499000L ? 0L : 30000L;
        long totalAmount = netSubtotal + shippingFee;

        String orderCode = orderDAO.uc109_generateNextOrderCode();
        boolean isQr = "QR".equalsIgnoreCase(payMethod) || "VIETQR".equalsIgnoreCase(payMethod);
        boolean isPaid = false;
        String paymentTxRef = null;
        if (isQr) {
            Map<String, Object> verifiedToken = QRConfirmServlet.verifyAndConsumeWebOrderToken(qrToken, totalAmount);
            if (verifiedToken == null) {
                result.put("ok", Boolean.FALSE);
                result.put("message", "Chưa ghi nhận giao dịch chuyển khoản VietQR khớp số tiền từ ngân hàng. Vui lòng quét mã QR và chờ hệ thống tự nhận thanh toán.");
                return result;
            }
            isPaid = true;
            String rawSepayRef = verifiedToken.get("sepayRef") != null ? String.valueOf(verifiedToken.get("sepayRef")).trim() : "";
            paymentTxRef = rawSepayRef.isEmpty() ? null : (rawSepayRef.length() > 60 ? rawSepayRef.substring(0, 60) : rawSepayRef);
        }
        String finalPayStatus = isPaid ? "PAID" : "UNPAID";
        String finalNote = (note == null ? "" : note.trim());
        if (isQr) {
            finalNote = finalNote.isEmpty() ? "[Đơn Web - VietQR]" : "[Đơn Web - VietQR] " + finalNote;
        } else {
            finalNote = finalNote.isEmpty() ? "[Đơn Web - COD]" : "[Đơn Web - COD] " + finalNote;
        }

        long orderId = executeInsertGetId(
                "INSERT INTO orders (order_code, customer_id, user_id, channel, status, payment_status, "
                        + "receiver_name, receiver_phone, shipping_address, subtotal, discount_amount, shipping_fee, total_amount, voucher_id, note) "
                        + "VALUES (?, ?, ?, 'WEB', 'PENDING', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                orderCode, customerId, userId > 0 ? userId : null, finalPayStatus,
                receiverName, receiverPhone, shippingAddress,
                subtotal, totalDiscount, shippingFee, totalAmount, voucherId, finalNote);

        if (orderId <= 0) {
            result.put("ok", Boolean.FALSE);
            result.put("message", "Không thể khởi tạo đơn hàng trong CSDL.");
            return result;
        }

        Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id ASC", rs -> rs.getInt(1));
        for (Map<String, Object> item : validItems) {
            int vid = ((Number) item.get("variant_id")).intValue();
            int qty = ((Number) item.get("qty")).intValue();
            long price = ((Number) item.get("price")).longValue();
            long lineTotal = ((Number) item.get("line_total")).longValue();
            executeUpdate(
                    "INSERT INTO order_items (order_id, variant_id, product_name, sku, quantity, unit_price, line_total) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?)",
                    orderId, vid, item.get("product_name"), item.get("sku"), qty, price, lineTotal);
            if (whId != null) {
                executeUpdate(
                        "UPDATE inventories SET reserved_quantity = reserved_quantity + ?, updated_at = GETDATE() "
                                + "WHERE variant_id = ? AND warehouse_id = ?",
                        qty, vid, whId);
            }
        }

        if (voucherId != null) {
            executeUpdate("UPDATE vouchers SET used_count = used_count + 1 WHERE voucher_id = ?", voucherId);
            executeUpdate("INSERT INTO voucher_usages (voucher_id, user_id, order_id, discount_amount) VALUES (?, ?, ?, ?)",
                    voucherId, userId > 0 ? userId : null, orderId, voucherDiscount);
        }

        String methodCode = isQr ? "VIETQR" : "COD";
        if (isPaid) {
            String finalTxRef = (paymentTxRef != null && !paymentTxRef.isEmpty()) ? paymentTxRef : ("QR-" + orderCode);
            executeUpdate("INSERT INTO payments (order_id, method_id, amount, status, transaction_ref, paid_at) "
                            + "SELECT ?, method_id, ?, 'SUCCESS', ?, GETDATE() FROM payment_methods WHERE method_code = ?",
                    orderId, totalAmount, finalTxRef, methodCode);
        } else {
            executeUpdate("INSERT INTO payments (order_id, method_id, amount, status, transaction_ref) "
                            + "SELECT ?, method_id, ?, 'PENDING', ? FROM payment_methods WHERE method_code = ?",
                    orderId, totalAmount, "ORD-" + orderCode, methodCode);
        }

        executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, NULL, 'PENDING', ?, N'Khách đặt hàng online trên website DUNA')",
                orderId, userId > 0 ? userId : null);

        result.put("ok", Boolean.TRUE);
        result.put("orderId", orderId);
        result.put("orderCode", orderCode);
        result.put("totalAmount", totalAmount);
        result.put("paid", Boolean.valueOf(isPaid));
        result.put("payMethod", methodCode);
        result.put("message", "Đặt hàng thành công!");
        return result;
    }

    public List<Map<String, Object>> listGuestOrders(List<Long> sessionIds, String lookupCode, String lookupPhone) {
        String code = lookupCode == null ? "" : lookupCode.trim().toUpperCase();
        String phone = lookupPhone == null ? "" : lookupPhone.replaceAll("\\s+", "").trim();
        List<Map<String, Object>> orders = new ArrayList<>();
        if (!code.isEmpty() && !phone.isEmpty()) {
            orders = queryRows(
                    "SELECT o.order_id, o.order_code, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ordered_at_str, "
                            + "o.channel, o.status, o.payment_status, o.receiver_name, o.receiver_phone, o.shipping_address, "
                            + "CAST(o.subtotal AS BIGINT) AS subtotal, CAST(o.discount_amount AS BIGINT) AS discount_amount, "
                            + "CAST(o.shipping_fee AS BIGINT) AS shipping_fee, CAST(o.total_amount AS BIGINT) AS total_amount, "
                            + "ISNULL(o.note, '') AS note, "
                            + "ISNULL((SELECT TOP 1 pm.method_name FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), N'Thanh toán khi nhận hàng (COD)') AS payment_method_name, "
                            + "ISNULL((SELECT TOP 1 p.transaction_ref FROM payments p WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), '') AS transaction_ref, "
                            + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.payment_id DESC), '') AS paid_at_str "
                            + "FROM orders o WHERE UPPER(o.order_code) = ? AND REPLACE(ISNULL(o.receiver_phone, ''), ' ', '') = ? "
                            + "ORDER BY o.order_id DESC",
                    code, phone);
        } else if (!phone.isEmpty()) {
            orders = queryRows(
                    "SELECT o.order_id, o.order_code, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ordered_at_str, "
                            + "o.channel, o.status, o.payment_status, o.receiver_name, o.receiver_phone, o.shipping_address, "
                            + "CAST(o.subtotal AS BIGINT) AS subtotal, CAST(o.discount_amount AS BIGINT) AS discount_amount, "
                            + "CAST(o.shipping_fee AS BIGINT) AS shipping_fee, CAST(o.total_amount AS BIGINT) AS total_amount, "
                            + "ISNULL(o.note, '') AS note, "
                            + "ISNULL((SELECT TOP 1 pm.method_name FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), N'Thanh toán khi nhận hàng (COD)') AS payment_method_name, "
                            + "ISNULL((SELECT TOP 1 p.transaction_ref FROM payments p WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), '') AS transaction_ref, "
                            + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.payment_id DESC), '') AS paid_at_str "
                            + "FROM orders o WHERE REPLACE(ISNULL(o.receiver_phone, ''), ' ', '') = ? "
                            + "ORDER BY o.order_id DESC",
                    phone);
        } else if (sessionIds != null && !sessionIds.isEmpty()) {
            StringBuilder csv = new StringBuilder();
            for (int i = 0; i < sessionIds.size(); i++) {
                if (i > 0) csv.append(',');
                csv.append(sessionIds.get(i).longValue());
            }
            orders = queryRows(
                    "SELECT o.order_id, o.order_code, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ordered_at_str, "
                            + "o.channel, o.status, o.payment_status, o.receiver_name, o.receiver_phone, o.shipping_address, "
                            + "CAST(o.subtotal AS BIGINT) AS subtotal, CAST(o.discount_amount AS BIGINT) AS discount_amount, "
                            + "CAST(o.shipping_fee AS BIGINT) AS shipping_fee, CAST(o.total_amount AS BIGINT) AS total_amount, "
                            + "ISNULL(o.note, '') AS note, "
                            + "ISNULL((SELECT TOP 1 pm.method_name FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), N'Thanh toán khi nhận hàng (COD)') AS payment_method_name, "
                            + "ISNULL((SELECT TOP 1 p.transaction_ref FROM payments p WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), '') AS transaction_ref, "
                            + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.payment_id DESC), '') AS paid_at_str "
                            + "FROM orders o WHERE o.order_id IN (" + csv + ") ORDER BY o.order_id DESC");
        }
        attachOrderItems(orders);
        return orders;
    }

    private void attachOrderItems(List<Map<String, Object>> orders) {
        for (Map<String, Object> ord : orders) {
            long oid = ((Number) ord.get("order_id")).longValue();
            List<Map<String, Object>> items = queryRows(
                    "SELECT oi.product_name, c.color_name, s.size_code, oi.quantity, "
                            + "CAST(oi.unit_price AS BIGINT) AS unit_price, CAST(oi.line_total AS BIGINT) AS line_total "
                            + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                            + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                            + "WHERE oi.order_id = ?", oid);
            ord.put("items", items);
        }
    }

    public int cancelGuestPendingOrderByLookup(long orderId, String lookupCode, String lookupPhone) {
        String phone = lookupPhone == null ? "" : lookupPhone.replaceAll("\\s+", "").trim();
        String code = lookupCode == null ? "" : lookupCode.trim().toUpperCase();
        if (phone.isEmpty()) {
            return 0;
        }
        Map<String, Object> row = code.isEmpty()
                ? queryFirstRow(
                        "SELECT order_id FROM orders WHERE order_id = ? AND status = 'PENDING' AND REPLACE(ISNULL(receiver_phone, ''), ' ', '') = ?",
                        orderId, phone)
                : queryFirstRow(
                        "SELECT order_id FROM orders WHERE order_id = ? AND status = 'PENDING' AND UPPER(order_code) = ? AND REPLACE(ISNULL(receiver_phone, ''), ' ', '') = ?",
                        orderId, code, phone);
        if (row == null) {
            return 0;
        }
        return cancelGuestPendingOrder(orderId);
    }

    public int cancelGuestPendingOrder(long orderId) {
        int updated = executeUpdate(
                "UPDATE orders SET status = 'CANCELLED', payment_status = 'UNPAID', "
                        + "note = CASE WHEN note IS NULL OR LTRIM(RTRIM(note)) = '' THEN N'Khách hủy đơn online' ELSE LEFT(note + N' | Khách hủy đơn online', 500) END, "
                        + "updated_at = GETDATE() WHERE order_id = ? AND status = 'PENDING'",
                orderId);
        if (updated > 0) {
            executeUpdate("INSERT INTO order_cancellations (order_id, reason_code, reason_detail, cancelled_by) VALUES (?, 'CUSTOMER_CANCEL', N'Khách vãng lai hủy đơn trực tuyến', NULL)", orderId);
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, 'PENDING', 'CANCELLED', NULL, N'Khách hủy đơn online')", orderId);
            executeUpdate("UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= oi.quantity THEN inv.reserved_quantity - oi.quantity ELSE 0 END "
                    + "FROM inventories inv JOIN order_items oi ON inv.variant_id = oi.variant_id WHERE oi.order_id = ?", orderId);
        }
        return updated;
    }

    public List<Map<String, Object>> listCustomerOrders(int userId, Integer customerId) {
        String sql = "SELECT o.order_id, o.order_code, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ordered_at_str, "
                + "o.channel, o.status, o.payment_status, o.receiver_name, o.receiver_phone, o.shipping_address, "
                + "CAST(o.subtotal AS BIGINT) AS subtotal, CAST(o.discount_amount AS BIGINT) AS discount_amount, "
                + "CAST(o.shipping_fee AS BIGINT) AS shipping_fee, CAST(o.total_amount AS BIGINT) AS total_amount, "
                + "ISNULL(o.note, '') AS note, "
                + "ISNULL((SELECT TOP 1 pm.method_name FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), N'Thanh toán khi nhận hàng (COD)') AS payment_method_name, "
                + "ISNULL((SELECT TOP 1 p.transaction_ref FROM payments p WHERE p.order_id = o.order_id ORDER BY p.payment_id DESC), '') AS transaction_ref, "
                + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.payment_id DESC), '') AS paid_at_str "
                + "FROM orders o "
                + "WHERE (o.user_id = ?" + (customerId != null && customerId > 0 ? " OR o.customer_id = ?" : "") + ") "
                + "ORDER BY o.order_id DESC";
        List<Map<String, Object>> orders = (customerId != null && customerId > 0)
                ? queryRows(sql, userId, customerId)
                : queryRows(sql, userId);

        attachOrderItems(orders);
        return orders;
    }

    public int cancelOwnPendingOrder(long orderId, int userId, Integer customerId) {
        Map<String, Object> own = queryFirstRow(
                "SELECT order_id FROM orders WHERE order_id = ? AND status = 'PENDING' AND (user_id = ?"
                        + (customerId != null && customerId > 0 ? " OR customer_id = ?" : "") + ")",
                (customerId != null && customerId > 0)
                        ? new Object[]{orderId, userId, customerId}
                        : new Object[]{orderId, userId});
        if (own == null) {
            return 0;
        }
        return orderDAO.uc116_cancelOrder(orderId, "CUSTOMER_CANCEL", "Khách hàng hủy đơn trực tuyến", userId);
    }
}
