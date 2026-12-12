package com.duna.tv2_nguyen_duc_anh.dao;

import com.duna.common.util.BaseDAO;
import com.duna.common.util.JsonUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv3_le_minh_bach.dao.PromotionVoucherDAO;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * DAO phan he M06 - Quan ly Don hang & Hoa don ban hang (UC104 - UC121).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class OrderDAO extends BaseDAO {

    public static final int MAX_POS_PENDING_ORDERS = 20;

    // UC104: Xem danh sach don hang phan trang danh cho quan tri
    public List<Map<String, Object>> uc104_listOrdersPaged(String keyword, int offset, int limit) {
        String sql = "SELECT o.order_id, o.order_code, o.receiver_name, o.receiver_phone, o.channel, "
                + "o.status, o.payment_status, o.total_amount, o.ordered_at "
                + "FROM orders o WHERE o.order_code LIKE ? OR o.receiver_name LIKE ? "
                + "ORDER BY o.order_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat, Math.max(0, offset), Math.max(1, limit));
    }

    // UC105: Tim kiem don hang theo ma don, so dien thoai hoac ten nguoi nhan
    public List<Map<String, Object>> uc105_searchOrders(String keyword) {
        String sql = "SELECT order_id, order_code, receiver_name, receiver_phone, channel, status, payment_status, total_amount, ordered_at "
                + "FROM orders WHERE order_code LIKE ? OR receiver_phone LIKE ? OR receiver_name LIKE ? ORDER BY order_id DESC";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat, pat);
    }

    // UC106: Loc don hang theo trang thai, kenh ban va khoang ngay dat
    public List<Map<String, Object>> uc106_filterOrders(String status, String channel, String fromDate, String toDate, String codeKeyword) {
        String sql = "SELECT order_id, order_code, channel, status, payment_status, total_amount, ordered_at "
                + "FROM orders WHERE (? = '' OR status = ?) AND (? = '' OR channel = ?) "
                + "AND ordered_at BETWEEN ? AND ? AND order_code LIKE ? ORDER BY order_id DESC";
        String st = status == null ? "" : status.trim();
        String ch = channel == null ? "" : channel.trim();
        String fd = RequestUtil.sanitizeDate(fromDate, "2000-01-01");
        String td = RequestUtil.sanitizeDate(toDate, "2099-12-31") + " 23:59:59";
        return queryRows(sql, st, st, ch, ch, fd, td, likePattern(codeKeyword));
    }

    // UC107: Xem chi tiet don hang kem danh sach san pham da mua
    public Map<String, Object> uc107_getOrderHeader(long orderId) {
        String sql = "SELECT order_id, order_code, receiver_name, receiver_phone, shipping_address, channel, "
                + "status, payment_status, subtotal, discount_amount, shipping_fee, total_amount, ordered_at "
                + "FROM orders WHERE order_id = ?";
        return queryFirstRow(sql, orderId);
    }

    // UC107 (chi tiet san pham)
    public List<Map<String, Object>> uc107_getOrderItems(long orderId) {
        String sql = "SELECT order_item_id, variant_id, product_name, sku, quantity, unit_price, line_total "
                + "FROM order_items WHERE order_id = ?";
        return queryRows(sql, orderId);
    }

    // UC108: Xem lich su mua hang cua mot khach hang
    public List<Map<String, Object>> uc108_listCustomerOrders(int customerId, String keyword) {
        String sql = "SELECT order_id, order_code, status, payment_status, total_amount, ordered_at "
                + "FROM orders WHERE customer_id = ? AND order_code LIKE ? ORDER BY ordered_at DESC";
        return queryRows(sql, customerId, likePattern(keyword));
    }

    // UC109: Tao ma don hang tu dong theo ngay (DNyyMMdd-xxxx), chong trung khi co don nhap bi xoa
    public String uc109_generateNextOrderCode() {
        String ymd = queryOne("SELECT CONVERT(VARCHAR(6), GETDATE(), 12)", rs -> rs.getString(1));
        if (ymd == null || ymd.trim().isEmpty()) {
            ymd = java.time.LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("yyMMdd"));
        }
        String dnPat = "DN" + ymd + "-%";
        String posPat = "POS" + ymd + "-%";
        int maxSeq = queryInt(
                "SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(order_code, CHARINDEX('-', order_code) + 1, 10) AS INT)), 0) "
                        + "FROM orders WHERE (order_code LIKE ? OR order_code LIKE ?) AND CHARINDEX('-', order_code) > 0",
                dnPat, posPat);
        int seq = Math.max(0, maxSeq) + 1;
        for (int attempt = 0; attempt < 100; attempt++) {
            String suffix = String.format("%04d", seq);
            String dnCode = "DN" + ymd + "-" + suffix;
            String posCode = "POS" + ymd + "-" + suffix;
            if (queryInt("SELECT COUNT(*) FROM orders WHERE order_code = ? OR order_code = ?", dnCode, posCode) == 0) {
                return dnCode;
            }
            seq++;
        }
        return "DN" + ymd + "-" + (System.currentTimeMillis() % 10000L);
    }

    // UC110: Dat hang online tu gio hang: tao don, chi tiet don va giu cho ton kho
    public long uc110_placeOrderFromCart(String orderCode, int customerId, int userId, String receiverName,
                                         String receiverPhone, String address, double subtotal, double shipFee, int cartId) {
        long orderId = executeInsertGetId(
                "INSERT INTO orders (order_code, customer_id, user_id, channel, receiver_name, receiver_phone, "
                        + "shipping_address, subtotal, shipping_fee, total_amount) "
                        + "VALUES (?, ?, ?, 'WEB', ?, ?, ?, ?, ?, ?)",
                orderCode, customerId, userId, receiverName, receiverPhone, address, subtotal, shipFee, subtotal + shipFee);
        if (orderId > 0) {
            executeUpdate(
                    "INSERT INTO order_items (order_id, variant_id, product_name, sku, quantity, unit_price, line_total) "
                            + "SELECT ?, ci.variant_id, p.product_name, pv.sku, ci.quantity, ci.unit_price, ci.quantity * ci.unit_price "
                            + "FROM cart_items ci JOIN product_variants pv ON ci.variant_id = pv.variant_id "
                            + "JOIN products p ON pv.product_id = p.product_id WHERE ci.cart_id = ?",
                    orderId, cartId);
            executeUpdate(
                    "UPDATE inv SET reserved_quantity = inv.reserved_quantity + ci.quantity "
                            + "FROM inventories inv JOIN cart_items ci ON inv.variant_id = ci.variant_id WHERE ci.cart_id = ?",
                    cartId);
            executeUpdate("UPDATE carts SET status = 'CONVERTED', updated_at = GETDATE() WHERE cart_id = ?", cartId);
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, note) VALUES (?, NULL, 'PENDING', N'Khách đặt hàng trên website')",
                    orderId);
        }
        return orderId;
    }

    // UC111: Nhan vien tao don hang ho khach qua dien thoai
    public long uc111_createPhoneOrder(String orderCode, int customerId, int staffUserId, String receiverName,
                                       String receiverPhone, String address, double subtotal, double shipFee, String note) {
        return executeInsertGetId(
                "INSERT INTO orders (order_code, customer_id, handled_by, channel, receiver_name, receiver_phone, "
                        + "shipping_address, subtotal, shipping_fee, total_amount, note) "
                        + "VALUES (?, ?, ?, 'PHONE', ?, ?, ?, ?, ?, ?, ?)",
                orderCode, customerId, staffUserId, receiverName, receiverPhone, address, subtotal, shipFee, subtotal + shipFee, note);
    }

    public long createOrderFromVariant(int customerId, int staffUserId, int variantId, int qty,
                                       String receiverName, String receiverPhone, String address,
                                       String voucherCode, String note) {
        Map<String, Object> v = queryFirstRow(
                "SELECT pv.variant_id, pv.sku, pv.price, p.product_name FROM product_variants pv "
                        + "JOIN products p ON pv.product_id = p.product_id WHERE pv.variant_id = ?", variantId);
        if (v == null || qty <= 0) return 0;
        Map<String, Object> inv = queryFirstRow(
                "SELECT ISNULL(SUM(stock_quantity - reserved_quantity), 0) AS avail FROM inventories WHERE variant_id = ?", variantId);
        int avail = (inv != null && inv.get("avail") != null) ? ((Number) inv.get("avail")).intValue() : 0;
        if (avail < qty) {
            return -2L;
        }
        double unitPrice = ((Number) v.get("price")).doubleValue();
        double subtotal = unitPrice * qty;
        double discount = 0;
        Integer voucherId = null;
        if (voucherCode != null && !voucherCode.trim().isEmpty()) {
            Map<String, Object> vou = queryFirstRow(
                    "SELECT TOP 1 voucher_id, discount_type, discount_value, ISNULL(max_discount_amount, 0) AS max_disc "
                            + "FROM vouchers WHERE UPPER(voucher_code) = UPPER(?) AND is_active = 1 "
                            + "AND (end_date IS NULL OR end_date >= GETDATE()) "
                            + "AND (usage_limit IS NULL OR ISNULL(used_count, 0) < usage_limit) "
                            + "AND ISNULL(min_order_value, 0) <= ?",
                    voucherCode.trim(), subtotal);
            if (vou != null) {
                voucherId = ((Number) vou.get("voucher_id")).intValue();
                double dval = ((Number) vou.get("discount_value")).doubleValue();
                double maxD = ((Number) vou.get("max_disc")).doubleValue();
                if ("PERCENT".equalsIgnoreCase(String.valueOf(vou.get("discount_type")))) {
                    discount = Math.round(subtotal * dval / 100.0);
                    if (maxD > 0 && discount > maxD) discount = maxD;
                } else {
                    discount = Math.min(subtotal, dval);
                }
            }
        }
        double afterDisc = Math.max(0, subtotal - discount);
        double tax = 0;
        double total = afterDisc;
        String orderCode = uc109_generateNextOrderCode();
        long orderId = executeInsertGetId(
                "INSERT INTO orders (order_code, customer_id, user_id, handled_by, channel, receiver_name, receiver_phone, "
                        + "shipping_address, subtotal, discount_amount, tax_amount, total_amount, voucher_id, note, status, payment_status) "
                        + "VALUES (?, ?, ISNULL((SELECT user_id FROM customers WHERE customer_id = ?), ?), ?, 'WEB', ?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING', 'UNPAID')",
                orderCode, customerId > 0 ? customerId : null, customerId, staffUserId, staffUserId,
                receiverName, receiverPhone, address, subtotal, discount, tax, total, voucherId, note);
        if (orderId > 0) {
            executeUpdate("INSERT INTO order_items (order_id, variant_id, product_name, sku, quantity, unit_price, line_total) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    orderId, variantId, v.get("product_name"), v.get("sku"), qty, unitPrice, subtotal);
            executeUpdate("UPDATE inventories SET stock_quantity = CASE WHEN stock_quantity >= ? THEN stock_quantity - ? ELSE 0 END WHERE variant_id = ?",
                    qty, qty, variantId);
            if (voucherId != null) {
                executeUpdate("INSERT INTO voucher_usages (voucher_id, user_id, order_id, discount_amount) "
                        + "VALUES (?, ISNULL((SELECT user_id FROM customers WHERE customer_id = ?), ?), ?, ?)",
                        voucherId, customerId, staffUserId, orderId, discount);
                executeUpdate("UPDATE vouchers SET used_count = used_count + 1 WHERE voucher_id = ?", voucherId);
            }
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, NULL, 'PENDING', ?, N'Khởi tạo đơn hàng mới')",
                    orderId, staffUserId);
        }
        return orderId;
    }

    public List<Map<String, Object>> listRecentOrderStatusLogs() {
        return queryRows("SELECT TOP 50 h.history_id, o.order_code, h.old_status, h.new_status, "
                + "ISNULL(u.full_name, N'Hệ thống') AS changed_by_name, h.note, h.changed_at "
                + "FROM order_status_histories h JOIN orders o ON h.order_id = o.order_id "
                + "LEFT JOIN users u ON h.changed_by = u.user_id ORDER BY h.history_id DESC");
    }

    // UC112-UC113: Cap nhat trang thai don hang va ghi nhan lich su
    public int uc112_113_transitionOrderStatus(long orderId, String expectedOld, String newStatus, int staffUserId, String note) {
        int updated = executeUpdate("UPDATE orders SET status = ?, handled_by = ?, updated_at = GETDATE() WHERE order_id = ? AND status = ?",
                newStatus, staffUserId, orderId, expectedOld);
        if (updated > 0) {
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, ?, ?, ?, ?)",
                    orderId, expectedOld, newStatus, staffUserId, note);
        }
        return updated;
    }

    // Helper: Chuyen don hang sang trang thai dong goi
    public int helper_packOrder(long orderId, int staffUserId) {
        return uc112_113_transitionOrderStatus(orderId, "CONFIRMED", "PACKING", staffUserId, "Đóng gói đơn hàng");
    }

    // UC113: Chuyen don hang sang trang thai dang giao
    public int uc113_shipOrder(long orderId, int staffUserId) {
        return uc112_113_transitionOrderStatus(orderId, "CONFIRMED", "SHIPPING", staffUserId, "Bàn giao đơn vị vận chuyển");
    }

    // UC114: Xac nhan giao hang thanh cong va cap nhat thanh toan COD
    public int uc114_markDelivered(long orderId, int staffUserId) {
        int updated = executeUpdate("UPDATE orders SET status = 'DELIVERED', payment_status = 'PAID', updated_at = GETDATE() WHERE order_id = ? AND status = 'SHIPPING'",
                orderId);
        if (updated > 0) {
            executeUpdate("UPDATE payments SET status = 'SUCCESS', paid_at = GETDATE() WHERE order_id = ? AND status = 'PENDING'", orderId);
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, 'SHIPPING', 'DELIVERED', ?, N'Giao hàng thành công')",
                    orderId, staffUserId);
        }
        return updated;
    }

    // UC115: Hoan tat don hang, tru ton thuc te va cong chi tieu + nang hang + tich diem cho khach
    public int uc115_completeOrder(long orderId) {
        synchronized (POS_STOCK_LOCK) {
            int updated = executeUpdate("UPDATE orders SET status = 'COMPLETED', updated_at = GETDATE() WHERE order_id = ? AND status = 'DELIVERED'", orderId);
            if (updated > 0) {
                Map<String, Object> ord = queryFirstRow("SELECT customer_id, total_amount, order_code FROM orders WHERE order_id = ?", orderId);
                if (ord != null && ord.get("customer_id") != null) {
                    syncCustomerSpendTierAndLoyalty(orderId, ((Number) ord.get("customer_id")).intValue(),
                            ((Number) ord.get("total_amount")).doubleValue(), String.valueOf(ord.get("order_code")));
                }
                List<Map<String, Object>> items = queryRows(
                        "SELECT oi.variant_id, pv.product_id, oi.quantity, "
                                + "ISNULL((SELECT -SUM(l.quantity_changed) FROM inventory_logs l WHERE l.reference_type = 'ORDER' AND l.reference_id = oi.order_id AND l.variant_id = oi.variant_id), 0) AS deducted "
                                + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id WHERE oi.order_id = ?",
                        orderId);
                for (Map<String, Object> it : items) {
                    int vid = ((Number) it.get("variant_id")).intValue();
                    int pid = ((Number) it.get("product_id")).intValue();
                    int qty = ((Number) it.get("quantity")).intValue();
                    int deducted = Math.max(0, ((Number) it.get("deducted")).intValue());
                    if (qty > deducted) {
                        deductVariantStockAcrossWarehouses(vid, qty - deducted, "SALE", orderId);
                    }
                    executeUpdate("UPDATE products SET sold_count = sold_count + ? WHERE product_id = ?", qty, pid);
                }
                Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
                if (whId != null) {
                    executeUpdate(
                            "UPDATE inv SET "
                                    + "reserved_quantity = CASE WHEN inv.reserved_quantity >= agg.qty THEN inv.reserved_quantity - agg.qty ELSE 0 END, "
                                    + "updated_at = GETDATE() "
                                    + "FROM inventories inv "
                                    + "JOIN (SELECT variant_id, SUM(quantity) AS qty FROM order_items WHERE order_id = ? GROUP BY variant_id) agg "
                                    + "ON inv.variant_id = agg.variant_id WHERE inv.warehouse_id = ?",
                            orderId, whId);
                }
            }
            return updated;
        }
    }

    private void syncCustomerSpendTierAndLoyalty(long orderId, int customerId, double orderAmount, String orderCode) {
        executeUpdate("UPDATE customers SET total_spent = total_spent + ?, total_orders = total_orders + 1, updated_at = GETDATE() WHERE customer_id = ?",
                orderAmount, customerId);
        executeUpdate("UPDATE customers SET tier_id = (SELECT TOP 1 t.tier_id FROM membership_tiers t "
                + "WHERE t.min_spend <= customers.total_spent AND ISNULL(t.min_orders, 0) <= customers.total_orders "
                + "ORDER BY t.min_spend DESC) WHERE customer_id = ?",
                customerId);
        int earned = (int) Math.floor(orderAmount / 10000.0);
        if (earned > 0) {
            executeUpdate("IF NOT EXISTS (SELECT 1 FROM loyalty_accounts WHERE customer_id = ?) INSERT INTO loyalty_accounts (customer_id, points_balance, lifetime_points) VALUES (?, 0, 0)",
                    customerId, customerId);
            executeUpdate("UPDATE loyalty_accounts SET points_balance = points_balance + ?, lifetime_points = lifetime_points + ?, updated_at = GETDATE() WHERE customer_id = ?",
                    earned, earned, customerId);
            executeUpdate("INSERT INTO loyalty_transactions (account_id, order_id, points, txn_type, description) "
                    + "SELECT account_id, ?, ?, 'EARN', ? FROM loyalty_accounts WHERE customer_id = ?",
                    orderId, earned, "Tích điểm đơn hàng " + (orderCode == null ? "#" + orderId : orderCode), customerId);
        }
    }

    // UC116: Huy don hang, ghi ly do va hoan tra ton kho (bao gom ton da tru truc tiep o POS)
    public int uc116_cancelOrder(long orderId, String reasonCode, String reasonDetail, int userId) {
        String safeDetail = (reasonDetail == null || reasonDetail.trim().isEmpty()) ? "Hủy đơn hàng" : reasonDetail.trim();
        int updated = executeUpdate(
                "UPDATE orders SET status = 'CANCELLED', payment_status = 'UNPAID', "
                        + "note = CASE WHEN note IS NULL OR LTRIM(RTRIM(note)) = '' THEN ? ELSE LEFT(note + N' | ' + ?, 500) END, "
                        + "updated_at = GETDATE() WHERE order_id = ? AND status IN ('PENDING', 'CONFIRMED')",
                safeDetail, safeDetail, orderId);
        if (updated > 0) {
            executeUpdate("INSERT INTO order_cancellations (order_id, reason_code, reason_detail, cancelled_by) VALUES (?, ?, ?, ?)",
                    orderId, reasonCode, safeDetail, userId);
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, 'PENDING', 'CANCELLED', ?, ?)",
                    orderId, userId, safeDetail);
            executeUpdate("UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= oi.quantity THEN inv.reserved_quantity - oi.quantity ELSE 0 END "
                    + "FROM inventories inv JOIN order_items oi ON inv.variant_id = oi.variant_id WHERE oi.order_id = ?",
                    orderId);
            restoreDeductedPosStockForOrder(orderId);
        }
        return updated;
    }

    private void restoreDeductedPosStockForOrder(long orderId) {
        List<Map<String, Object>> netMoves = queryRows(
                "SELECT variant_id, ISNULL(SUM(quantity_changed), 0) AS net_change "
                        + "FROM inventory_logs WHERE reference_type = 'ORDER' AND reference_id = ? "
                        + "GROUP BY variant_id HAVING ISNULL(SUM(quantity_changed), 0) < 0",
                orderId);
        Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
        if (whId == null) return;
        for (Map<String, Object> m : netMoves) {
            int variantId = ((Number) m.get("variant_id")).intValue();
            int restoreQty = -((Number) m.get("net_change")).intValue();
            if (restoreQty > 0) {
                executeUpdate("IF EXISTS (SELECT 1 FROM inventories WHERE variant_id = ? AND warehouse_id = ?) "
                                + "UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ? "
                                + "ELSE INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                        variantId, whId, restoreQty, variantId, whId, variantId, whId, restoreQty);
                executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'RESTOCK', ?, 'ORDER', ?)",
                        variantId, whId, restoreQty, orderId);
            }
        }
    }

    // UC117: Them ghi chu noi bo cho don hang
    public int uc117_addOrderNote(long orderId, int userId, String content, boolean internal) {
        return executeUpdate("INSERT INTO order_notes (order_id, user_id, note_content, is_internal) VALUES (?, ?, ?, ?)",
                orderId, userId, content, internal ? 1 : 0);
    }

    public int updateOrderNote(long orderId, String note) {
        String safe = note == null ? "" : (note.length() > 500 ? note.substring(0, 500) : note);
        return executeUpdate("UPDATE orders SET note = ?, updated_at = GETDATE() WHERE order_id = ?", safe, orderId);
    }

    // Helper: Xem danh sach ghi chu cua don hang kem nguoi ghi
    public List<Map<String, Object>> helper_listOrderNotes(long orderId, String keyword) {
        String sql = "SELECT n.order_note_id, u.full_name, n.note_content, n.is_internal, n.created_at "
                + "FROM order_notes n LEFT JOIN users u ON n.user_id = u.user_id "
                + "WHERE n.order_id = ? AND n.note_content LIKE ? ORDER BY n.created_at DESC";
        return queryRows(sql, orderId, likePattern(keyword));
    }

    // Helper: Cap nhat dia chi giao hang cua don chua dong goi
    public int helper_updateShippingAddress(long orderId, String receiverName, String phone, String address) {
        return executeUpdate("UPDATE orders SET receiver_name = ?, receiver_phone = ?, shipping_address = ?, updated_at = GETDATE() "
                + "WHERE order_id = ? AND status IN ('PENDING', 'CONFIRMED')", receiverName, phone, address, orderId);
    }

    // UC118: Xem lich su thay doi trang thai cua don hang
    public List<Map<String, Object>> uc118_listStatusHistory(long orderId, String statusFilter) {
        String sql = "SELECT h.history_id, h.old_status, h.new_status, u.full_name AS changed_by_name, h.note, h.changed_at "
                + "FROM order_status_histories h LEFT JOIN users u ON h.changed_by = u.user_id "
                + "WHERE h.order_id = ? AND h.new_status LIKE ? ORDER BY h.changed_at ASC";
        return queryRows(sql, orderId, likePattern(statusFilter));
    }

    // UC119: Xuat hoa don ban hang cho don da hoan tat
    public int uc119_issueInvoice(String invoiceNumber, long orderId, String buyerName, String companyName,
                                  String taxCode, String billingAddress) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM invoices WHERE order_id = ? AND status = 'ISSUED') "
                + "INSERT INTO invoices (invoice_number, order_id, buyer_name, company_name, tax_code, billing_address, total_amount, tax_amount) "
                + "SELECT ?, order_id, ?, ?, ?, ?, total_amount, tax_amount FROM orders WHERE order_id = ? AND status = 'COMPLETED'";
        return executeUpdate(sql, orderId, invoiceNumber, buyerName, companyName, taxCode, billingAddress, orderId);
    }

    // UC120: Tra cuu hoa don theo ma don hang hoac ma so thue
    public List<Map<String, Object>> uc120_findInvoices(String query) {
        String sql = "SELECT i.invoice_id, i.invoice_number, o.order_code, i.buyer_name, i.company_name, "
                + "i.tax_code, i.total_amount, i.status, i.issued_at "
                + "FROM invoices i JOIN orders o ON i.order_id = o.order_id "
                + "WHERE (o.order_code LIKE ? OR i.tax_code LIKE ? OR i.invoice_number LIKE ?) ORDER BY i.issued_at DESC";
        String pat = likePattern(query);
        return queryRows(sql, pat, pat, pat);
    }

    // UC121: Huy hoa don da xuat do sai thong tin
    public int uc121_cancelInvoice(int invoiceId) {
        return executeUpdate("UPDATE invoices SET status = 'CANCELLED' WHERE invoice_id = ? AND status = 'ISSUED'", invoiceId);
    }

    // --- Adapter cho ban-hang.jsp, quan-ly-hoa-don.jsp, bao-cao-thong-ke.jsp (DUNA_MensWear 100 bang) ---
    public List<Map<String, Object>> listPosCustomers() {
        String sql = "SELECT c.customer_id AS id, c.full_name AS ten, ISNULL(c.phone, '') AS sdt, "
                + "ISNULL(t.tier_name, N'Thành Viên') AS hang, "
                + "CAST(ISNULL(t.discount_percent, 0) AS INT) AS discountPct, "
                + "DATEDIFF(DAY, GETDATE(), DATEADD(MONTH, 3, "
                + "  ISNULL((SELECT MAX(o.ordered_at) FROM orders o WHERE o.customer_id = c.customer_id AND o.status IN ('COMPLETED', 'DELIVERED')), c.created_at))) AS daysLeft "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "WHERE c.is_active = 1 ORDER BY c.customer_id ASC";
        return queryRows(sql);
    }

    public List<Map<String, Object>> listPosProducts() {
        String pSql = "SELECT p.product_id AS id, p.product_code AS maSP, p.product_name AS tenSP, "
                + "ISNULL(b.brand_name, N'DUNA') AS thuongHieu, CAST(p.base_price AS BIGINT) AS giaBan, "
                + "CASE WHEN p.base_price >= 1000000 THEN N'Cao cấp' WHEN p.base_price >= 400000 THEN N'Trung cấp' ELSE N'Tiêu chuẩn' END AS phanCap "
                + "FROM products p LEFT JOIN brands b ON p.brand_id = b.brand_id WHERE p.is_active = 1 ORDER BY p.product_id DESC";
        List<Map<String, Object>> products = queryRows(pSql);

        String vSql = "SELECT pv.product_id, pv.variant_id AS id, pv.variant_id AS idBienThe, "
                + "c.color_name AS mauSac, s.size_code AS trongLuong, pv.sku AS maBienThe, "
                + "ISNULL(pv.barcode, pv.sku) AS barcode, CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS giaBan, "
                + "ISNULL(SUM(inv.stock_quantity), 0) AS soLuong "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE pv.is_active = 1 "
                + "GROUP BY pv.product_id, pv.variant_id, c.color_name, s.size_code, pv.sku, pv.barcode, pv.price, p.base_price";
        List<Map<String, Object>> allVars = queryRows(vSql);

        Map<Integer, List<Map<String, Object>>> byProd = new LinkedHashMap<>();
        for (Map<String, Object> v : allVars) {
            int pid = ((Number) v.get("product_id")).intValue();
            v.put("mau", v.get("mauSac"));
            v.put("tl", v.get("trongLuong"));
            v.put("size", v.get("trongLuong"));
            v.put("gia", v.get("giaBan"));
            v.put("sl", v.get("soLuong"));
            v.put("idBT", v.get("idBienThe"));
            byProd.computeIfAbsent(pid, k -> new ArrayList<>()).add(v);
        }
        List<Map<String, Object>> inStockProducts = new ArrayList<>();
        for (Map<String, Object> p : products) {
            int pid = ((Number) p.get("id")).intValue();
            List<Map<String, Object>> vars = byProd.getOrDefault(pid, new ArrayList<>());
            Set<String> colors = new LinkedHashSet<>();
            Set<String> sizes = new LinkedHashSet<>();
            int stockSum = 0;
            for (Map<String, Object> v : vars) {
                colors.add(String.valueOf(v.get("mauSac")));
                sizes.add(String.valueOf(v.get("trongLuong")));
                stockSum += ((Number) v.get("soLuong")).intValue();
            }
            if (stockSum <= 0) {
                continue;
            }
            p.put("soLuong", stockSum);
            p.put("mauSacList", new ArrayList<>(colors));
            p.put("trongLuongList", new ArrayList<>(sizes));
            p.put("variantsJson", JsonUtil.toJson(vars));
            inStockProducts.add(p);
        }
        return inStockProducts;
    }

    public Map<String, Object> scanByBarcodeOrSku(String code) {
        String q = code == null ? "" : code.trim();
        if (q.isEmpty()) {
            return null;
        }
        String sql = "SELECT TOP 1 p.product_id AS id, pv.variant_id AS idBT, p.product_code AS maSP, "
                + "p.product_name AS tenSP, CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS giaBan, "
                + "ISNULL(SUM(inv.stock_quantity), 0) AS soLuong, c.color_name AS mauSac, s.size_code AS trongLuong "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE pv.is_active = 1 AND p.is_active = 1 AND (pv.barcode = ? OR pv.sku = ? OR p.product_code = ?) "
                + "GROUP BY p.product_id, pv.variant_id, p.product_code, p.product_name, pv.price, p.base_price, c.color_name, s.size_code, pv.barcode, pv.sku "
                + "ORDER BY CASE WHEN pv.barcode = ? THEN 0 WHEN pv.sku = ? THEN 1 ELSE 2 END, pv.variant_id ASC";
        Map<String, Object> row = queryFirstRow(sql, q, q, q, q, q);
        if (row != null) {
            row.put("found", Boolean.TRUE);
            row.put("idSanPham", row.get("id"));
            row.put("idBienThe", row.get("idBT"));
            row.put("size", row.get("trongLuong"));
        }
        return row;
    }

    public double getVatRate() {
        return 0.0;
    }

    public int updateVatRate(double newVat) {
        return 1;
    }

    public Map<String, Object> getHoldOrderInfo(long orderId) {
        Map<String, Object> h = queryFirstRow(
                "SELECT o.order_id AS id, o.order_code AS maDH, ISNULL(o.customer_id, 0) AS idKH, "
                        + "o.receiver_name AS tenKH, ISNULL(o.receiver_phone, '') AS sdtKH, ISNULL(o.note, '') AS ghiChu "
                        + "FROM orders o WHERE o.order_id = ? AND o.payment_status = 'UNPAID'", orderId);
        if (h == null) {
            return null;
        }
        List<Map<String, Object>> items = queryRows(
                "SELECT pv.product_id AS idSP, oi.product_name AS tenSP, CAST(oi.unit_price AS BIGINT) AS donGia, "
                        + "oi.quantity AS soLuong, ISNULL(inv.stock_quantity, 10) AS tonKho "
                        + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id WHERE oi.order_id = ?", orderId);
        h.put("items", items);
        return h;
    }

    public long saveClassicPosOrder(long holdId, Integer customerId, int staffUserId, boolean isPaid,
                                    String payMethod, String voucherCode, double discountAmount,
                                    double taxAmount, String note, String[] spIds, String[] qtys,
                                    String[] prices, String[] colors, String[] sizes) {
        return saveClassicPosOrder(holdId, customerId, staffUserId, isPaid, payMethod,
                voucherCode, discountAmount, 0, taxAmount, 0, note, spIds, qtys, prices, colors, sizes);
    }

    public long saveClassicPosOrder(long holdId, Integer customerId, int staffUserId, boolean isPaid,
                                    String payMethod, String voucherCode, double vipDiscountAmount,
                                    double voucherDiscountInput, double taxAmount, String note,
                                    String[] spIds, String[] qtys, String[] prices, String[] colors, String[] sizes) {
        return saveClassicPosOrder(holdId, customerId, staffUserId, isPaid, payMethod,
                voucherCode, vipDiscountAmount, voucherDiscountInput, taxAmount, 0, note, spIds, qtys, prices, colors, sizes);
    }

    public long saveClassicPosOrder(long holdId, Integer customerId, int staffUserId, boolean isPaid,
                                    String payMethod, String voucherCode, double vipDiscountAmount,
                                    double voucherDiscountInput, double taxAmount, double customerPaid, String note,
                                    String[] spIds, String[] qtys, String[] prices, String[] colors, String[] sizes) {
        if (spIds == null || spIds.length == 0 || qtys == null || prices == null) {
            return -1L;
        }
        int itemCount = Math.min(spIds.length, Math.min(qtys.length, prices.length));
        double subtotal = 0;
        List<int[]> itemVars = new ArrayList<>();
        List<String[]> itemMeta = new ArrayList<>();
        List<Integer> itemQtys = new ArrayList<>();
        List<Double> itemPrices = new ArrayList<>();

        for (int i = 0; i < itemCount; i++) {
            if (spIds[i] == null || qtys[i] == null || prices[i] == null) {
                continue;
            }
            int spId;
            int qty;
            double price;
            try {
                spId = Integer.parseInt(spIds[i].trim());
                qty = Integer.parseInt(qtys[i].trim());
                price = Double.parseDouble(prices[i].trim().replace(",", ""));
            } catch (NumberFormatException ex) {
                continue;
            }
            if (spId <= 0 || qty <= 0 || price < 0) {
                continue;
            }
            String col = (colors != null && i < colors.length && colors[i] != null) ? colors[i].trim() : "";
            String sz = (sizes != null && i < sizes.length && sizes[i] != null) ? sizes[i].trim() : "";

            Map<String, Object> vRow = queryFirstRow(
                    "SELECT TOP 1 pv.variant_id, pv.sku, p.product_name "
                            + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                            + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                            + "WHERE pv.product_id = ? AND (? = '' OR c.color_name = ?) AND (? = '' OR s.size_code = ?) "
                            + "ORDER BY pv.variant_id ASC",
                    spId, col, col, sz, sz);
            if (vRow == null) {
                vRow = queryFirstRow(
                        "SELECT TOP 1 pv.variant_id, pv.sku, p.product_name FROM product_variants pv JOIN products p ON pv.product_id = p.product_id WHERE pv.product_id = ?",
                        spId);
            }
            if (vRow == null) {
                continue;
            }
            int variantId = ((Number) vRow.get("variant_id")).intValue();
            String label = String.valueOf(vRow.get("product_name"))
                    + (!col.isEmpty() || !sz.isEmpty() ? " (" + col + (!col.isEmpty() && !sz.isEmpty() ? " - " : "") + sz + ")" : "");
            subtotal += price * qty;
            itemVars.add(new int[]{spId, variantId});
            itemMeta.add(new String[]{label, String.valueOf(vRow.get("sku"))});
            itemQtys.add(qty);
            itemPrices.add(price);
        }
        if (itemVars.isEmpty()) {
            return -1L;
        }

        String custName = "Khách vãng lai";
        String custPhone = "";
        Integer customerUserId = null;
        if (customerId != null && customerId > 0) {
            Map<String, Object> cRow = queryFirstRow("SELECT user_id, full_name, ISNULL(phone, '') AS phone FROM customers WHERE customer_id = ?", customerId);
            if (cRow != null) {
                custName = String.valueOf(cRow.get("full_name"));
                String rawP = String.valueOf(cRow.get("phone")).trim();
                custPhone = "0000000000".equals(rawP) ? "" : rawP;
                if (cRow.get("user_id") instanceof Number) {
                    customerUserId = ((Number) cRow.get("user_id")).intValue();
                }
            }
        } else {
            customerId = null;
        }

        // Xac thuc lai voucher dong bo truc tiep voi bang vouchers (Quan ly Voucher)
        Integer validVoucherId = null;
        String validVoucherCode = null;
        double appliedVoucherDisc = 0;
        if (isPaid && voucherCode != null && !voucherCode.trim().isEmpty()) {
            PromotionVoucherDAO voucherDAO = new PromotionVoucherDAO();
            Map<String, Object> vCheck = voucherDAO.validateVoucherDetailed(voucherCode.trim(), subtotal, customerUserId);
            if (Boolean.TRUE.equals(vCheck.get("valid")) && vCheck.get("voucherId") instanceof Number) {
                validVoucherId = ((Number) vCheck.get("voucherId")).intValue();
                validVoucherCode = String.valueOf(vCheck.get("code"));
                double serverDisc = ((Number) vCheck.get("amount")).doubleValue();
                appliedVoucherDisc = Math.min(serverDisc, Math.max(0, subtotal - vipDiscountAmount));
            }
        } else if (!isPaid && voucherDiscountInput > 0) {
            appliedVoucherDisc = voucherDiscountInput;
        }

        double totalDiscount = Math.min(subtotal, Math.max(0, vipDiscountAmount) + Math.max(0, appliedVoucherDisc));
        double vatPct = getVatRate();
        double taxableBase = Math.max(0, subtotal - totalDiscount);
        double finalTax = Math.round(taxableBase * vatPct / 100.0);
        double totalAmount = Math.max(0, taxableBase + finalTax);

        StringBuilder fullNote = new StringBuilder(note == null || note.trim().isEmpty() ? "Bán hàng tại quầy" : note.trim());
        if (vipDiscountAmount > 0 && !fullNote.toString().toLowerCase().contains("giảm giá:")) {
            fullNote.append(" | Giảm giá: -").append(String.format(java.util.Locale.GERMAN, "%,d", Math.round(vipDiscountAmount))).append(" VNĐ");
        }
        if (validVoucherCode != null && appliedVoucherDisc > 0 && !fullNote.toString().toLowerCase().contains("voucher")) {
            fullNote.append(" | Voucher (").append(validVoucherCode).append("): -")
                    .append(String.format(java.util.Locale.GERMAN, "%,d", Math.round(appliedVoucherDisc))).append(" VNĐ");
        }
        if (finalTax > 0 && !fullNote.toString().contains("VAT")) {
            fullNote.append(" | VAT (").append((int) Math.round(vatPct)).append("%): +")
                    .append(String.format(java.util.Locale.GERMAN, "%,d", Math.round(finalTax))).append(" VNĐ");
        }
        if (isPaid) {
            long grandLong = Math.round(totalAmount);
            boolean isTransfer = payMethod != null && payMethod.toLowerCase().contains("chuyển");
            long paidAmount = isTransfer ? grandLong : Math.max(grandLong, Math.round(customerPaid));
            long changeAmount = Math.max(0L, paidAmount - grandLong);
            if (!fullNote.toString().toLowerCase().contains("khách đưa:")) {
                fullNote.append(" | Khách đưa: ").append(String.format(java.util.Locale.GERMAN, "%,d", paidAmount)).append(" VNĐ");
            }
            if (!fullNote.toString().toLowerCase().contains("tiền thừa:")) {
                fullNote.append(" | Tiền thừa: ").append(String.format(java.util.Locale.GERMAN, "%,d", changeAmount)).append(" VNĐ");
            }
        }
        String finalNote = fullNote.toString();
        if (finalNote.length() > 500) {
            finalNote = finalNote.substring(0, 500);
        }

        if (isPaid && validVoucherId != null) {
            synchronized (POS_STOCK_LOCK) {
                int vUpd = executeUpdate(
                        "UPDATE vouchers SET used_count = used_count + 1 WHERE voucher_id = ? AND is_active = 1 "
                                + "AND GETDATE() BETWEEN start_date AND end_date AND (usage_limit IS NULL OR used_count < usage_limit)",
                        validVoucherId);
                if (vUpd <= 0) {
                    return -3L;
                }
            }
        }

        if (holdId > 0) {
            executeUpdate("DELETE FROM order_items WHERE order_id = ?", holdId);
            executeUpdate(
                    "UPDATE orders SET customer_id = ?, receiver_name = ?, receiver_phone = NULLIF(?, ''), "
                            + "status = ?, payment_status = ?, subtotal = ?, discount_amount = ?, "
                            + "tax_amount = ?, total_amount = ?, voucher_id = ?, note = ?, updated_at = GETDATE() WHERE order_id = ?",
                    customerId, custName, custPhone, isPaid ? "COMPLETED" : "PENDING", isPaid ? "PAID" : "UNPAID",
                    subtotal, totalDiscount, finalTax, totalAmount, validVoucherId, finalNote, holdId);
        } else {
            synchronized (POS_STOCK_LOCK) {
                if (!isPaid && countActivePosPendingOrders() >= MAX_POS_PENDING_ORDERS) {
                    return -2L;
                }
                String orderCode = "POS" + uc109_generateNextOrderCode().substring(2);
                holdId = executeInsertGetId(
                        "INSERT INTO orders (order_code, customer_id, store_id, channel, status, payment_status, handled_by, "
                                + "receiver_name, receiver_phone, shipping_address, subtotal, discount_amount, tax_amount, total_amount, voucher_id, note) "
                                + "VALUES (?, ?, (SELECT TOP 1 store_id FROM stores ORDER BY store_id), 'POS', ?, ?, ?, ?, NULLIF(?, ''), N'Tại cửa hàng DUNA', ?, ?, ?, ?, ?, ?)",
                        orderCode, customerId, isPaid ? "COMPLETED" : "PENDING", isPaid ? "PAID" : "UNPAID",
                        staffUserId, custName, custPhone, subtotal, totalDiscount, finalTax, totalAmount, validVoucherId, finalNote);
            }
        }

        Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
        // Tinh luong da tru kho truoc do (neu la don cho POS) de tranh tru trung hoac hoan chenh lech
        Map<Integer, Integer> alreadyDeductedMap = new LinkedHashMap<>();

        if (holdId > 0) {
            List<Map<String, Object>> netMoves = queryRows(
                    "SELECT variant_id, ISNULL(SUM(quantity_changed), 0) AS net_change "
                            + "FROM inventory_logs WHERE reference_type = 'ORDER' AND reference_id = ? GROUP BY variant_id",
                    holdId);
            for (Map<String, Object> m : netMoves) {
                int vid = ((Number) m.get("variant_id")).intValue();
                int net = ((Number) m.get("net_change")).intValue();
                if (net < 0) {
                    alreadyDeductedMap.put(vid, -net);
                }
            }
        }
        Set<Integer> nextVariantSet = new LinkedHashSet<>();
        for (int i = 0; i < itemVars.size(); i++) {
            int variantId = itemVars.get(i)[1];
            int qty = itemQtys.get(i);
            double price = itemPrices.get(i);
            nextVariantSet.add(variantId);
            if (isPaid && whId != null) {
                int already = alreadyDeductedMap.getOrDefault(variantId, 0);
                int diff = qty - already;
                if (diff > 0) {
                    deductVariantStockAcrossWarehouses(variantId, diff, "SALE", holdId);
                } else if (diff < 0) {
                    executeUpdate("UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                            -diff, variantId, whId);
                    executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'RESTOCK', ?, 'ORDER', ?)",
                            variantId, whId, -diff, holdId);
                }
                executeUpdate("UPDATE products SET sold_count = sold_count + ? WHERE product_id = ?", qty, itemVars.get(i)[0]);
            }
            executeUpdate("INSERT INTO order_items (order_id, variant_id, product_name, sku, quantity, unit_price, line_total) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    holdId, variantId, itemMeta.get(i)[0], itemMeta.get(i)[1], qty, price, qty * price);
        }
        // Hoan tra neu co san pham da tru kho trong don cho nhung khong con trong gio cuoi
        if (whId != null) {
            for (Map.Entry<Integer, Integer> prevEntry : alreadyDeductedMap.entrySet()) {
                if (!nextVariantSet.contains(prevEntry.getKey()) && prevEntry.getValue() > 0) {
                    int vid = prevEntry.getKey();
                    int restore = prevEntry.getValue();
                    executeUpdate("UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                            restore, vid, whId);
                    executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'RESTOCK', ?, 'ORDER', ?)",
                            vid, whId, restore, holdId);
                }
            }
        }
        if (isPaid) {
            if (validVoucherId != null) {
                executeUpdate("INSERT INTO voucher_usages (voucher_id, user_id, order_id, discount_amount) VALUES (?, ?, ?, ?)",
                        validVoucherId, customerUserId != null ? customerUserId : staffUserId, holdId, appliedVoucherDisc);
            }
            if (customerId != null) {
                Map<String, Object> oCodeRow = queryFirstRow("SELECT order_code FROM orders WHERE order_id = ?", holdId);
                String finalCode = oCodeRow != null ? String.valueOf(oCodeRow.get("order_code")) : ("#" + holdId);
                syncCustomerSpendTierAndLoyalty(holdId, customerId, totalAmount, finalCode);
            }
            String methodCode = (payMethod != null && payMethod.toLowerCase().contains("chuyển")) ? "VNPAY" : "COD";
            executeUpdate("INSERT INTO payments (order_id, method_id, amount, status, paid_at) "
                    + "SELECT ?, method_id, ?, 'SUCCESS', GETDATE() FROM payment_methods WHERE method_code = ?",
                    holdId, totalAmount, methodCode);
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, NULL, 'COMPLETED', ?, N'Khởi tạo & hoàn tất hóa đơn tại quầy POS')",
                    holdId, staffUserId);
        } else {
            executeUpdate("IF NOT EXISTS (SELECT 1 FROM order_status_histories WHERE order_id = ?) "
                    + "INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, NULL, 'PENDING', ?, N'Khởi tạo đơn hàng chờ tại quầy POS')",
                    holdId, holdId, staffUserId);
        }
        return holdId;
    }

    public List<Map<String, Object>> listClassicOrders(String search, String trangThai, String payMethod,
                                                       String fromDate, String toDate, int offset, int limit) {
        String kw = likePattern(search);
        String st = trangThai == null ? "" : trangThai.trim();
        String pm = payMethod == null ? "" : payMethod.trim();
        String fd = RequestUtil.sanitizeDate(fromDate, "2000-01-01");
        String td = RequestUtil.sanitizeDate(toDate, "2099-12-31") + " 23:59:59";
        String sql = "SELECT o.order_id AS id, o.order_code AS maDH, "
                + "CONVERT(VARCHAR(16), o.ordered_at, 120) AS ngayTao, "
                + "ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                + "ISNULL(u.full_name, N'Admin') AS tenNV, "
                + "CASE WHEN EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1) THEN N'Chuyển khoản' ELSE N'Tiền mặt' END AS thanhToan, "
                + "CASE WHEN o.status = 'CANCELLED' THEN N'Đã hủy' WHEN o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED') THEN N'Đã thanh toán' ELSE N'Chưa thanh toán' END AS trangThai, "
                + "CAST(o.total_amount AS BIGINT) AS tongTien, ISNULL(o.note, '') AS ghiChu "
                + "FROM orders o LEFT JOIN users u ON o.handled_by = u.user_id "
                + "WHERE (o.order_code LIKE ? OR ISNULL(o.receiver_name, '') LIKE ? OR ISNULL(o.receiver_phone, '') LIKE ?) "
                + VISIBLE_ORDER_FILTER
                + "AND o.ordered_at BETWEEN ? AND ? "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Đã thanh toán' AND (o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED')) AND o.status <> 'CANCELLED') "
                + "  OR (? = N'Chưa thanh toán' AND o.payment_status = 'UNPAID' AND o.status <> 'CANCELLED') "
                + "  OR (? = N'Đã hủy' AND o.status = 'CANCELLED')) "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Chuyển khoản' AND EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1)) "
                + "  OR (? = N'Tiền mặt' AND NOT EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1))) "
                + "ORDER BY o.order_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        List<Map<String, Object>> orders = queryRows(sql, kw, kw, kw, fd, td, st, st, st, st, st, pm, pm, pm, pm, Math.max(0, offset), Math.max(1, limit));
        for (Map<String, Object> dh : orders) {
            long oid = ((Number) dh.get("id")).longValue();
            List<Map<String, Object>> items = queryRows(
                    "SELECT oi.order_item_id AS idChiTiet, pv.product_id AS idSP, oi.product_name AS tenSP, "
                            + "oi.quantity AS soLuong, CAST(oi.unit_price AS BIGINT) AS donGia, CAST(oi.line_total AS BIGINT) AS thanhTien "
                            + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id WHERE oi.order_id = ?", oid);
            dh.put("chiTiet", items);
        }
        return orders;
    }

    public int countClassicOrders(String search, String trangThai, String payMethod, String fromDate, String toDate) {
        String kw = likePattern(search);
        String st = trangThai == null ? "" : trangThai.trim();
        String pm = payMethod == null ? "" : payMethod.trim();
        String fd = RequestUtil.sanitizeDate(fromDate, "2000-01-01");
        String td = RequestUtil.sanitizeDate(toDate, "2099-12-31") + " 23:59:59";
        String sql = "SELECT COUNT(*) FROM orders o "
                + "WHERE (o.order_code LIKE ? OR ISNULL(o.receiver_name, '') LIKE ? OR ISNULL(o.receiver_phone, '') LIKE ?) "
                + VISIBLE_ORDER_FILTER
                + "AND o.ordered_at BETWEEN ? AND ? "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Đã thanh toán' AND (o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED')) AND o.status <> 'CANCELLED') "
                + "  OR (? = N'Chưa thanh toán' AND o.payment_status = 'UNPAID' AND o.status <> 'CANCELLED') "
                + "  OR (? = N'Đã hủy' AND o.status = 'CANCELLED')) "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Chuyển khoản' AND EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1)) "
                + "  OR (? = N'Tiền mặt' AND NOT EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1)))";
        return queryInt(sql, kw, kw, kw, fd, td, st, st, st, st, st, pm, pm, pm, pm);
    }

    public Map<String, Object> getClassicOrderDetailJson(long orderId) {
        Map<String, Object> row = queryFirstRow(
                "SELECT o.order_code AS maDH, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ngayTao, "
                        + "ISNULL(o.customer_id, 0) AS customerId, "
                        + "CASE WHEN o.customer_id IS NULL THEN 1 ELSE 0 END AS isWalkIn, "
                        + "ISNULL(t.tier_name, N'') AS hangKH, "
                        + "ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                        + "CASE WHEN o.receiver_phone IS NULL OR LTRIM(RTRIM(o.receiver_phone)) = '' OR o.receiver_phone = '0000000000' THEN N'' ELSE LTRIM(RTRIM(o.receiver_phone)) END AS sdtKH, "
                        + "ISNULL(o.shipping_address, N'Tại cửa hàng DUNA') AS diaChiKH, "
                        + "CASE WHEN EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1) THEN N'Chuyển khoản' ELSE N'Tiền mặt' END AS thanhToan, "
                        + "CASE WHEN o.status = 'CANCELLED' THEN N'Đã hủy' WHEN o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED') THEN N'Đã thanh toán' ELSE N'Chưa thanh toán' END AS trangThai, "
                        + "ISNULL(u.full_name, N'Thu ngân DUNA') AS tenNV, ISNULL(o.note, '') AS ghiChu, "
                        + "ISNULL(v.voucher_code, '') AS voucherCode, ISNULL(v.voucher_name, '') AS voucherName, "
                        + "ISNULL((SELECT TOP 1 CAST(vu.discount_amount AS BIGINT) FROM voucher_usages vu WHERE vu.order_id = o.order_id), 0) AS voucherDiscount, "
                        + "CAST(o.subtotal AS BIGINT) AS subtotal, "
                        + "CAST(o.discount_amount AS BIGINT) AS tongGiamGia, "
                        + "CAST(o.tax_amount AS BIGINT) AS tienVAT, "
                        + "CAST(o.total_amount AS BIGINT) AS tongTien "
                        + "FROM orders o LEFT JOIN users u ON o.handled_by = u.user_id "
                        + "LEFT JOIN customers cust ON o.customer_id = cust.customer_id "
                        + "LEFT JOIN membership_tiers t ON cust.tier_id = t.tier_id "
                        + "LEFT JOIN vouchers v ON o.voucher_id = v.voucher_id WHERE o.order_id = ?", orderId);
        if (row != null) {
            long tongTien = row.get("tongTien") instanceof Number ? ((Number) row.get("tongTien")).longValue() : 0L;
            String ghiChuStr = row.get("ghiChu") == null ? "" : String.valueOf(row.get("ghiChu"));
            long khachDua = tongTien;
            long tienThua = 0L;
            for (String part : ghiChuStr.split("\\|")) {
                String pTrim = part.trim();
                int colon = pTrim.indexOf(':');
                if (colon < 0) continue;
                String lower = pTrim.toLowerCase();
                String digits = pTrim.substring(colon + 1).replaceAll("[^0-9]", "");
                if (digits.isEmpty()) continue;
                try {
                    if (lower.contains("khách đưa")) {
                        khachDua = Long.parseLong(digits);
                    } else if (lower.contains("tiền thừa")) {
                        tienThua = Long.parseLong(digits);
                    }
                } catch (NumberFormatException ignored) {
                }
            }
            row.put("khachDua", khachDua);
            row.put("tienThua", tienThua);
            List<Map<String, Object>> itemRows = queryRows(
                    "SELECT ISNULL(pv.sku, oi.sku) AS sku, "
                            + "ISNULL(c.color_name, N'Tiêu chuẩn') AS mauSac, ISNULL(s.size_code, 'L') AS size, "
                            + "CASE WHEN oi.product_name LIKE '%(%' THEN oi.product_name "
                            + "ELSE oi.product_name + N' (' + ISNULL(c.color_name, N'Tiêu chuẩn') + N' / ' + ISNULL(s.size_code, 'L') + N')' END AS tenSP, "
                            + "oi.quantity AS soLuong, CAST(oi.unit_price AS BIGINT) AS donGia, CAST(oi.line_total AS BIGINT) AS thanhTien "
                            + "FROM order_items oi "
                            + "LEFT JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                            + "LEFT JOIN colors c ON pv.color_id = c.color_id "
                            + "LEFT JOIN sizes s ON pv.size_id = s.size_id "
                            + "WHERE oi.order_id = ?", orderId);
            row.put("chiTiet", itemRows);
            row.put("items", itemRows);
        }
        return row;
    }

    public int exchangeOrderItem(long orderId, long orderItemId, int newVariantId, int qty) {
        Map<String, Object> oldItem = queryFirstRow(
                "SELECT variant_id, quantity FROM order_items WHERE order_item_id = ? AND order_id = ?",
                orderItemId, orderId);
        if (oldItem == null || newVariantId <= 0) return 0;
        int oldVariantId = ((Number) oldItem.get("variant_id")).intValue();
        if (oldVariantId == newVariantId) return 0;
        int itemQty = Math.max(1, ((Number) oldItem.get("quantity")).intValue());
        int q = qty > 0 ? Math.min(qty, itemQty) : itemQty;

        Map<String, Object> nv = queryFirstRow(
                "SELECT p.product_name + ' (' + c.color_name + ' - ' + s.size_code + ')' AS lbl, pv.sku, ISNULL(pv.price, p.base_price) AS price "
                        + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                        + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                        + "WHERE pv.variant_id = ? AND pv.is_active = 1",
                newVariantId);
        if (nv == null) return 0;

        Integer whId = queryOne(
                "SELECT TOP 1 warehouse_id FROM inventories WHERE variant_id = ? AND stock_quantity >= ? ORDER BY stock_quantity DESC, warehouse_id ASC",
                rs -> rs.getInt(1), newVariantId, q);
        if (whId == null) {
            return -1;
        }
        int deducted = executeUpdate(
                "UPDATE inventories SET stock_quantity = stock_quantity - ?, updated_at = GETDATE() "
                        + "WHERE variant_id = ? AND warehouse_id = ? AND stock_quantity >= ?",
                q, newVariantId, whId, q);
        if (deducted <= 0) {
            return -1;
        }
        int restored = executeUpdate(
                "UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() "
                        + "WHERE variant_id = ? AND warehouse_id = ?",
                q, oldVariantId, whId);
        if (restored == 0) {
            executeUpdate("INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                    oldVariantId, whId, q);
        }
        executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason) "
                + "VALUES (?, ?, 'RETURN', ?, 'ORDER', ?, N'Hoàn kho khi đổi size/màu')", oldVariantId, whId, q, orderId);
        executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason) "
                + "VALUES (?, ?, 'SALE', ?, 'ORDER', ?, N'Xuất kho biến thể mới khi đổi size/màu')", newVariantId, whId, -q, orderId);

        double newPrice = ((Number) nv.get("price")).doubleValue();
        executeUpdate("UPDATE order_items SET variant_id = ?, product_name = ?, sku = ?, unit_price = ?, line_total = quantity * ? WHERE order_item_id = ?",
                newVariantId, nv.get("lbl"), nv.get("sku"), newPrice, newPrice, orderItemId);

        // Tinh lai tong tien don hang sau khi doi bien the (co the chenh lech gia)
        double newSubtotal = queryDouble("SELECT ISNULL(SUM(line_total), 0) FROM order_items WHERE order_id = ?", orderId);
        Map<String, Object> ordRow = queryFirstRow("SELECT ISNULL(discount_amount, 0) AS disc, ISNULL(shipping_fee, 0) AS ship FROM orders WHERE order_id = ?", orderId);
        double disc = ordRow != null && ordRow.get("disc") instanceof Number ? ((Number) ordRow.get("disc")).doubleValue() : 0;
        double ship = ordRow != null && ordRow.get("ship") instanceof Number ? ((Number) ordRow.get("ship")).doubleValue() : 0;
        double vatPct = getVatRate();
        double taxable = Math.max(0, newSubtotal - disc);
        double newTax = Math.round(taxable * vatPct / 100.0);
        double newTotal = Math.max(0, taxable + newTax + ship);
        executeUpdate("UPDATE orders SET subtotal = ?, tax_amount = ?, total_amount = ?, updated_at = GETDATE() WHERE order_id = ?",
                newSubtotal, newTax, newTotal, orderId);

        return executeUpdate(
                "INSERT INTO order_notes (order_id, user_id, note_content, is_internal) VALUES (?, NULL, ?, 1)",
                orderId, "EX-" + System.currentTimeMillis() + " — Đổi size/màu tại cửa hàng");
    }

    public Map<String, Object> getClassicOrderKpiCounts() {
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("stat_completedOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE (o.payment_status = 'PAID' OR o.status IN ('COMPLETED','DELIVERED')) AND o.status <> 'CANCELLED'" + VISIBLE_ORDER_FILTER));
        out.put("stat_cancelledOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE o.status = 'CANCELLED'" + VISIBLE_ORDER_FILTER));
        out.put("stat_totalOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE 1=1" + VISIBLE_ORDER_FILTER));
        return out;
    }

    public Map<String, Object> buildClassicReportData(int year, int top5Month, int top5Year, int soldMonth, int soldYear) {
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("stat_completedOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE (o.payment_status = 'PAID' OR o.status IN ('COMPLETED','DELIVERED')) AND o.status <> 'CANCELLED'" + VISIBLE_ORDER_FILTER));
        out.put("stat_cancelledOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE o.status = 'CANCELLED'" + VISIBLE_ORDER_FILTER));
        out.put("stat_totalOrders", queryInt("SELECT COUNT(*) FROM orders o WHERE 1=1" + VISIBLE_ORDER_FILTER));

        long revToday = (long) queryDouble("SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE CAST(ordered_at AS DATE) = CAST(GETDATE() AS DATE) AND status <> 'CANCELLED'");
        long costToday = (long) queryDouble("SELECT ISNULL(SUM(oi.quantity * p.cost_price), 0) FROM order_items oi JOIN orders o ON oi.order_id = o.order_id JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id WHERE CAST(o.ordered_at AS DATE) = CAST(GETDATE() AS DATE) AND o.status <> 'CANCELLED'");
        out.put("stat_totalRevenueToday", revToday);
        out.put("stat_grossProfitToday", Math.max(0L, revToday - costToday));

        long revYear = (long) queryDouble("SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE YEAR(ordered_at) = ? AND status <> 'CANCELLED'", year);
        long costYear = (long) queryDouble("SELECT ISNULL(SUM(oi.quantity * p.cost_price), 0) FROM order_items oi JOIN orders o ON oi.order_id = o.order_id JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id WHERE YEAR(o.ordered_at) = ? AND o.status <> 'CANCELLED'", year);
        long profitYear = Math.max(0L, revYear - costYear);
        double margin = revYear > 0 ? Math.round((profitYear * 1000.0) / revYear) / 10.0 : 0.0;

        out.put("stat_totalRevenueYear", revYear);
        out.put("stat_grossProfitYear", profitYear);
        out.put("stat_profitMarginYear", margin);
        out.put("stat_totalRevenueAllTime", (long) queryDouble("SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE status <> 'CANCELLED'"));
        out.put("stat_totalSoldYear", queryInt("SELECT ISNULL(SUM(oi.quantity), 0) FROM order_items oi JOIN orders o ON oi.order_id = o.order_id WHERE YEAR(o.ordered_at) = ? AND o.status <> 'CANCELLED'", year));
        out.put("stat_totalSold", queryInt("SELECT ISNULL(SUM(sold_count), 0) FROM products"));
        out.put("stat_totalInventory", queryInt("SELECT ISNULL(SUM(stock_quantity), 0) FROM inventories"));

        long[] mRev = new long[12];
        long[] mCost = new long[12];
        long[] mProfit = new long[12];
        int[] mSold = new int[12];
        List<Map<String, Object>> mRows = queryRows(
                "SELECT MONTH(o.ordered_at) AS m, ISNULL(SUM(o.total_amount), 0) AS rev "
                        + "FROM orders o WHERE YEAR(o.ordered_at) = ? AND o.status <> 'CANCELLED' GROUP BY MONTH(o.ordered_at)", year);
        for (Map<String, Object> mr : mRows) {
            int m = ((Number) mr.get("m")).intValue();
            if (m >= 1 && m <= 12) {
                mRev[m - 1] = ((Number) mr.get("rev")).longValue();
            }
        }
        List<Map<String, Object>> cRows = queryRows(
                "SELECT MONTH(o.ordered_at) AS m, ISNULL(SUM(oi.quantity * p.cost_price), 0) AS cogs "
                        + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                        + "JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "JOIN products p ON pv.product_id = p.product_id "
                        + "WHERE YEAR(o.ordered_at) = ? AND o.status <> 'CANCELLED' GROUP BY MONTH(o.ordered_at)", year);
        for (Map<String, Object> cr : cRows) {
            int m = ((Number) cr.get("m")).intValue();
            if (m >= 1 && m <= 12) {
                mCost[m - 1] = ((Number) cr.get("cogs")).longValue();
            }
        }
        for (int i = 0; i < 12; i++) {
            mProfit[i] = Math.max(0L, mRev[i] - mCost[i]);
        }
        List<Map<String, Object>> sRows = queryRows(
                "SELECT MONTH(o.ordered_at) AS m, ISNULL(SUM(oi.quantity), 0) AS qty "
                        + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id WHERE YEAR(o.ordered_at) = ? AND o.status <> 'CANCELLED' GROUP BY MONTH(o.ordered_at)", year);
        for (Map<String, Object> sr : sRows) {
            int m = ((Number) sr.get("m")).intValue();
            if (m >= 1 && m <= 12) mSold[m - 1] = ((Number) sr.get("qty")).intValue();
        }
        List<Long> revList = new ArrayList<>();
        List<Long> profList = new ArrayList<>();
        List<Integer> soldList = new ArrayList<>();
        for (int i = 0; i < 12; i++) {
            revList.add(mRev[i]);
            profList.add(mProfit[i]);
            soldList.add(mSold[i]);
        }
        out.put("stat_monthlyRevenue", JsonUtil.toJson(revList));
        out.put("stat_monthlyProfit", JsonUtil.toJson(profList));
        out.put("stat_monthlySold", JsonUtil.toJson(soldList));

        out.put("topProducts", queryRows(
                "SELECT TOP 10 ROW_NUMBER() OVER (ORDER BY SUM(oi.quantity) DESC, SUM(oi.line_total) DESC) AS stt, "
                        + "p.product_code AS maSP, p.product_name AS tenSP, "
                        + "? AS thang, ? AS nam, "
                        + "SUM(oi.quantity) AS daBan, CAST(SUM(oi.line_total) AS BIGINT) AS doanhThu "
                        + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                        + "JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "JOIN products p ON pv.product_id = p.product_id "
                        + "WHERE o.status <> 'CANCELLED' AND MONTH(o.ordered_at) = ? AND YEAR(o.ordered_at) = ? "
                        + "GROUP BY p.product_id, p.product_code, p.product_name "
                        + "ORDER BY SUM(oi.quantity) DESC, SUM(oi.line_total) DESC",
                top5Month, top5Year, top5Month, top5Year));
        out.put("categoryStock", queryRows(
                "SELECT c.category_name AS danhMuc, COUNT(DISTINCT p.product_id) AS soLuong, "
                        + "ISNULL(SUM(inv.stock_quantity), 0) AS soLuongTon "
                        + "FROM categories c LEFT JOIN products p ON c.category_id = p.category_id "
                        + "LEFT JOIN product_variants pv ON p.product_id = pv.product_id "
                        + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                        + "GROUP BY c.category_name ORDER BY soLuongTon DESC"));
        out.put("soldProducts", queryRows(
                "SELECT TOP 50 ROW_NUMBER() OVER (ORDER BY SUM(oi.quantity) DESC, MAX(o.ordered_at) DESC) AS stt, "
                        + "p.product_code AS maSP, p.product_name AS tenSP, "
                        + "c.category_name AS danhMuc, c.category_name AS phanLoai, "
                        + "SUM(oi.quantity) AS soLuong, CAST(SUM(oi.line_total) AS BIGINT) AS thanhTien, "
                        + "? AS thang, ? AS nam, CONVERT(VARCHAR(16), MAX(o.ordered_at), 120) AS thoiGian "
                        + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                        + "JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "JOIN products p ON pv.product_id = p.product_id "
                        + "JOIN categories c ON p.category_id = c.category_id "
                        + "WHERE o.status <> 'CANCELLED' AND MONTH(o.ordered_at) = ? AND YEAR(o.ordered_at) = ? "
                        + "GROUP BY p.product_code, p.product_name, c.category_name "
                        + "ORDER BY SUM(oi.quantity) DESC, MAX(o.ordered_at) DESC",
                soldMonth, soldYear, soldMonth, soldYear));
        return out;
    }

    // ==================== POS 3 BUOC & SO HOA DON CHI TIET (THEO GOP Y GIANG VIEN) ====================

    private static final Object POS_STOCK_LOCK = new Object();
    private static final String VISIBLE_ORDER_FILTER =
            " AND NOT (o.channel = 'POS' AND o.payment_status = 'UNPAID' AND (o.status = 'PENDING' OR (o.status = 'CANCELLED' AND ISNULL(o.total_amount, 0) <= 0))) ";

    private String deductVariantStockAcrossWarehouses(int variantId, int qtyToDeduct, String changeType, long orderId) {
        if (qtyToDeduct <= 0) return "";
        List<Map<String, Object>> whRows = queryRows(
                "SELECT inventory_id, warehouse_id, stock_quantity FROM inventories WHERE variant_id = ? AND stock_quantity > 0 ORDER BY stock_quantity DESC",
                variantId);
        int remaining = qtyToDeduct;
        for (Map<String, Object> wr : whRows) {
            if (remaining <= 0) break;
            int invId = ((Number) wr.get("inventory_id")).intValue();
            int whId = ((Number) wr.get("warehouse_id")).intValue();
            int avail = ((Number) wr.get("stock_quantity")).intValue();
            int take = Math.min(remaining, avail);
            if (take > 0) {
                executeUpdate("UPDATE inventories SET stock_quantity = stock_quantity - ?, updated_at = GETDATE() WHERE inventory_id = ? AND stock_quantity >= ?",
                        take, invId, take);
                executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, ?, ?, 'ORDER', ?)",
                        variantId, whId, changeType, -take, orderId);
                remaining -= take;
            }
        }
        return "";
    }

    public List<Map<String, Object>> listClassicOrderSummaries(String search, String trangThai, String payMethod,
                                                              String fromDate, String toDate, int offset, int limit) {
        return listClassicOrderSummaries(search, trangThai, payMethod, "", fromDate, toDate, offset, limit);
    }

    public List<Map<String, Object>> listClassicOrderSummaries(String search, String trangThai, String payMethod, String custType,
                                                              String fromDate, String toDate, int offset, int limit) {
        String kw = likePattern(search);
        String st = trangThai == null ? "" : trangThai.trim();
        String pm = payMethod == null ? "" : payMethod.trim();
        String ct = custType == null ? "" : custType.trim().toLowerCase();
        String fd = RequestUtil.sanitizeDate(fromDate, "2000-01-01");
        String td = RequestUtil.sanitizeDate(toDate, "2099-12-31") + " 23:59:59";
        String sql = "SELECT o.order_id AS id, o.order_code AS maDH, "
                + "CONVERT(VARCHAR(16), o.ordered_at, 120) AS ngayTao, "
                + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.paid_at DESC), "
                + "       CASE WHEN o.payment_status = 'PAID' OR o.status IN ('COMPLETED','DELIVERED') THEN CONVERT(VARCHAR(16), o.ordered_at, 120) ELSE '' END) AS ngayThanhToan, "
                + "ISNULL(o.customer_id, 0) AS customerId, "
                + "CASE WHEN o.customer_id IS NULL THEN 1 ELSE 0 END AS isWalkIn, "
                + "ISNULL(t.tier_name, N'Thành Viên') AS hangKH, "
                + "ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                + "CASE WHEN o.receiver_phone IS NULL OR LTRIM(RTRIM(o.receiver_phone)) = '' OR o.receiver_phone = '0000000000' THEN N'' ELSE LTRIM(RTRIM(o.receiver_phone)) END AS sdtKH, "
                + "ISNULL(u.full_name, N'Admin') AS tenNV, "
                + "ISNULL(e.employee_code, 'NV00' + CAST(ISNULL(u.user_id, 1) AS VARCHAR(10))) AS maNV, "
                + "CASE WHEN EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1) THEN N'Chuyển khoản' ELSE N'Tiền mặt' END AS thanhToan, "
                + "CASE WHEN o.status = 'CANCELLED' THEN N'Đã hủy' "
                + "     WHEN o.status = 'SHIPPING' THEN N'Đang giao' "
                + "     WHEN o.status = 'DELIVERED' THEN N'Đã giao' "
                + "     WHEN o.status = 'CONFIRMED' OR o.status = 'PACKING' THEN N'Đã xác nhận' "
                + "     WHEN o.status = 'PENDING' AND o.channel = 'WEB' THEN N'Chờ xác nhận' "
                + "     WHEN o.payment_status = 'PAID' OR o.status = 'COMPLETED' THEN N'Đã thanh toán' "
                + "     ELSE N'Chưa thanh toán' END AS trangThai, "
                + "o.status AS rawStatus, "
                + "CAST(o.total_amount AS BIGINT) AS tongTien "
                + "FROM orders o LEFT JOIN users u ON o.handled_by = u.user_id "
                + "LEFT JOIN employees e ON u.user_id = e.user_id "
                + "LEFT JOIN customers cust ON o.customer_id = cust.customer_id "
                + "LEFT JOIN membership_tiers t ON cust.tier_id = t.tier_id "
                + "WHERE (o.order_code LIKE ? OR ISNULL(o.receiver_name, '') LIKE ? OR ISNULL(o.receiver_phone, '') LIKE ?) "
                + VISIBLE_ORDER_FILTER
                + "AND o.ordered_at BETWEEN ? AND ? "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Đã thanh toán' AND (o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED')) AND o.status <> 'CANCELLED') "
                + "  OR ((? = N'Chưa thanh toán' OR ? = N'Đang chờ') AND o.payment_status = 'UNPAID' AND o.status <> 'CANCELLED') "
                + "  OR (? = N'Đã hủy' AND o.status = 'CANCELLED') "
                + "  OR o.status = ?) "
                + "AND (? = '' OR ? = 'ALL' "
                + "  OR (? = N'Chuyển khoản' AND EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1)) "
                + "  OR (? = N'Tiền mặt' AND NOT EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1))) "
                + "AND (? = '' OR ? = 'all' "
                + "  OR (? = 'walkin' AND o.customer_id IS NULL) "
                + "  OR (? = 'member' AND o.customer_id IS NOT NULL)) "
                + "ORDER BY o.order_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        return queryRows(sql, kw, kw, kw, fd, td, st, st, st, st, st, st, st, pm, pm, pm, pm, ct, ct, ct, ct, Math.max(0, offset), Math.max(1, limit));
    }

    public Map<String, Object> getClassicOrderFullDetail(long orderId) {
        Map<String, Object> row = queryFirstRow(
                "SELECT o.order_id AS id, o.order_code AS maDH, o.status AS status, o.payment_status AS paymentStatus, o.channel AS channel, "
                        + "CONVERT(VARCHAR(16), o.ordered_at, 120) AS ngayTao, "
                        + "ISNULL((SELECT TOP 1 CONVERT(VARCHAR(16), p.paid_at, 120) FROM payments p WHERE p.order_id = o.order_id AND p.status = 'SUCCESS' ORDER BY p.paid_at DESC), '') AS ngayThanhToan, "
                        + "ISNULL(o.customer_id, 0) AS customerId, "
                        + "CASE WHEN o.customer_id IS NULL THEN 1 ELSE 0 END AS isWalkIn, "
                        + "ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                        + "CASE WHEN o.receiver_phone IS NULL OR LTRIM(RTRIM(o.receiver_phone)) = '' OR o.receiver_phone = '0000000000' THEN N'' ELSE LTRIM(RTRIM(o.receiver_phone)) END AS sdtKH, "
                        + "ISNULL(c.email, '') AS emailKH, ISNULL(t.tier_name, N'Thành Viên') AS hangKH, "
                        + "ISNULL(o.shipping_address, N'Tại cửa hàng DUNA') AS diaChiKH, "
                        + "CASE WHEN EXISTS (SELECT 1 FROM payments p JOIN payment_methods m ON p.method_id = m.method_id WHERE p.order_id = o.order_id AND m.is_online = 1) THEN N'Chuyển khoản' ELSE N'Tiền mặt' END AS thanhToan, "
                        + "CASE WHEN o.status = 'CANCELLED' THEN N'Đã hủy' WHEN o.payment_status = 'PAID' OR o.status IN ('COMPLETED', 'DELIVERED') THEN N'Đã thanh toán' ELSE N'Đang chờ' END AS trangThai, "
                        + "ISNULL(u.full_name, N'Thu ngân DUNA') AS tenNV, "
                        + "ISNULL(e.employee_code, 'NV00' + CAST(ISNULL(u.user_id, 1) AS VARCHAR(10))) AS maNV, "
                        + "ISNULL(o.note, '') AS ghiChu, "
                        + "ISNULL(v.voucher_code, '') AS voucherCode, ISNULL(v.voucher_name, '') AS voucherName, "
                        + "ISNULL((SELECT TOP 1 CAST(vu.discount_amount AS BIGINT) FROM voucher_usages vu WHERE vu.order_id = o.order_id), 0) AS voucherDiscount, "
                        + "CAST(o.subtotal AS BIGINT) AS subtotal, "
                        + "CAST(o.discount_amount AS BIGINT) AS tongGiamGia, "
                        + "CAST(o.tax_amount AS BIGINT) AS tienVAT, "
                        + "CAST(o.total_amount AS BIGINT) AS tongTien "
                        + "FROM orders o "
                        + "LEFT JOIN users u ON o.handled_by = u.user_id "
                        + "LEFT JOIN employees e ON u.user_id = e.user_id "
                        + "LEFT JOIN customers cust ON o.customer_id = cust.customer_id "
                        + "LEFT JOIN users c ON cust.user_id = c.user_id "
                        + "LEFT JOIN membership_tiers t ON cust.tier_id = t.tier_id "
                        + "LEFT JOIN vouchers v ON o.voucher_id = v.voucher_id "
                        + "WHERE o.order_id = ?", orderId);
        if (row == null) return null;
        List<Map<String, Object>> items = queryRows(
                "SELECT oi.order_item_id AS idChiTiet, ISNULL(pv.product_id, 0) AS idSP, oi.variant_id AS variantId, "
                        + "ISNULL(pv.sku, oi.sku) AS sku, oi.product_name AS tenSP, "
                        + "ISNULL(col.color_name, N'Tiêu chuẩn') AS mauSac, ISNULL(sz.size_code, 'L') AS size, "
                        + "oi.quantity AS soLuong, CAST(oi.unit_price AS BIGINT) AS donGia, CAST(oi.line_total AS BIGINT) AS thanhTien "
                        + "FROM order_items oi "
                        + "LEFT JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "LEFT JOIN colors col ON pv.color_id = col.color_id "
                        + "LEFT JOIN sizes sz ON pv.size_id = sz.size_id "
                        + "WHERE oi.order_id = ? ORDER BY oi.order_item_id ASC", orderId);
        row.put("items", items);
        List<Map<String, Object>> payments = queryRows(
                "SELECT TOP 10 ISNULL(pm.method_name, N'Tiền mặt') AS methodName, p.status AS payStatus, "
                        + "CAST(p.amount AS BIGINT) AS amount, "
                        + "CONVERT(VARCHAR(16), ISNULL(p.paid_at, p.created_at), 120) AS paidAt "
                        + "FROM payments p LEFT JOIN payment_methods pm ON p.method_id = pm.method_id "
                        + "WHERE p.order_id = ? ORDER BY p.payment_id DESC", orderId);
        row.put("payments", payments);
        List<Map<String, Object>> histories = queryRows(
                "SELECT TOP 30 osh.old_status AS oldStatus, osh.new_status AS newStatus, "
                        + "CONVERT(VARCHAR(16), osh.changed_at, 120) AS changedAt, "
                        + "ISNULL(u.full_name, N'Hệ thống') AS actorName, ISNULL(osh.note, '') AS note "
                        + "FROM order_status_histories osh LEFT JOIN users u ON osh.changed_by = u.user_id "
                        + "WHERE osh.order_id = ? ORDER BY osh.history_id DESC", orderId);
        row.put("histories", histories);
        return row;
    }

    public int countActivePosPendingOrders() {
        Integer cnt = queryOne(
                "SELECT COUNT(*) FROM orders WHERE channel = 'POS' AND status = 'PENDING' AND payment_status = 'UNPAID'",
                rs -> rs.getInt(1));
        return cnt != null ? cnt : 0;
    }

    public List<Map<String, Object>> listActivePosPendingOrders() {
        return queryRows(
                "SELECT TOP 20 o.order_id AS id, o.order_code AS maDH, "
                        + "ISNULL(o.customer_id, 0) AS customerId, "
                        + "ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                        + "ISNULL(NULLIF(o.receiver_phone, '0000000000'), '') AS sdtKH, "
                        + "CAST(o.total_amount AS BIGINT) AS tongTien, "
                        + "(SELECT ISNULL(SUM(oi.quantity), 0) FROM order_items oi WHERE oi.order_id = o.order_id) AS itemCount, "
                        + "CONVERT(VARCHAR(16), o.ordered_at, 120) AS ngayTao "
                        + "FROM orders o WHERE o.channel = 'POS' AND o.status = 'PENDING' AND o.payment_status = 'UNPAID' "
                        + "ORDER BY o.order_id DESC");
    }

    public Map<String, Object> createEmptyPosOrder(int staffUserId) {
        synchronized (POS_STOCK_LOCK) {
            int currentPending = countActivePosPendingOrders();
            if (currentPending >= MAX_POS_PENDING_ORDERS) {
                Map<String, Object> blocked = new LinkedHashMap<>();
                blocked.put("success", Boolean.FALSE);
                blocked.put("limitReached", Boolean.TRUE);
                blocked.put("pendingCount", currentPending);
                blocked.put("maxPending", MAX_POS_PENDING_ORDERS);
                blocked.put("message", "Đã đạt giới hạn tối đa " + MAX_POS_PENDING_ORDERS
                        + " hóa đơn chờ tại quầy. Vui lòng thanh toán hoặc hủy bớt hóa đơn chờ trước khi tạo mới.");
                return blocked;
            }
            String orderCode = "POS" + uc109_generateNextOrderCode().substring(2);
            long oid = executeInsertGetId(
                    "INSERT INTO orders (order_code, customer_id, store_id, channel, status, payment_status, handled_by, "
                            + "receiver_name, receiver_phone, shipping_address, subtotal, discount_amount, tax_amount, total_amount, note) "
                            + "VALUES (?, NULL, (SELECT TOP 1 store_id FROM stores ORDER BY store_id), 'POS', 'PENDING', 'UNPAID', ?, "
                            + "N'Khách vãng lai', NULL, N'Tại cửa hàng DUNA', 0, 0, 0, 0, N'Hóa đơn chờ tại quầy')",
                    orderCode, staffUserId);
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("success", oid > 0);
            out.put("orderId", oid);
            out.put("orderCode", orderCode);
            out.put("pendingCount", currentPending + (oid > 0 ? 1 : 0));
            out.put("maxPending", MAX_POS_PENDING_ORDERS);
            return out;
        }
    }

    public Map<String, Object> getPosOrderState(long orderId) {
        Map<String, Object> header = queryFirstRow(
                "SELECT o.order_id AS id, o.order_code AS maDH, o.status AS status, o.payment_status AS paymentStatus, "
                        + "ISNULL(o.customer_id, 0) AS customerId, ISNULL(o.receiver_name, N'Khách vãng lai') AS tenKH, "
                        + "ISNULL(NULLIF(o.receiver_phone, '0000000000'), '') AS sdtKH, "
                        + "ISNULL(t.tier_name, N'Thành Viên') AS hangKH, CAST(ISNULL(t.discount_percent, 0) AS INT) AS discountPct, "
                        + "CAST(o.subtotal AS BIGINT) AS subtotal, CAST(o.discount_amount AS BIGINT) AS discountAmount, "
                        + "CAST(o.tax_amount AS BIGINT) AS taxAmount, CAST(o.total_amount AS BIGINT) AS totalAmount, "
                        + "ISNULL(o.note, '') AS note "
                        + "FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id "
                        + "LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id WHERE o.order_id = ?",
                orderId);
        if (header == null) {
            Map<String, Object> err = new LinkedHashMap<>();
            err.put("success", Boolean.FALSE);
            err.put("message", "Không tìm thấy hóa đơn #" + orderId);
            return err;
        }
        List<Map<String, Object>> items = queryRows(
                "SELECT oi.order_item_id AS orderItemId, pv.product_id AS idSP, pv.variant_id AS idBT, p.product_code AS maSP, "
                        + "p.product_name AS tenSP, col.color_name AS mauSac, sz.size_code AS trongLuong, pv.sku AS sku, "
                        + "CAST(oi.unit_price AS BIGINT) AS donGia, oi.quantity AS soLuong, "
                        + "ISNULL((SELECT SUM(inv.stock_quantity) FROM inventories inv WHERE inv.variant_id = pv.variant_id), 0) AS tonKho "
                        + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                        + "JOIN products p ON pv.product_id = p.product_id "
                        + "JOIN colors col ON pv.color_id = col.color_id "
                        + "JOIN sizes sz ON pv.size_id = sz.size_id "
                        + "WHERE oi.order_id = ? ORDER BY oi.order_item_id ASC",
                orderId);
        header.put("success", Boolean.TRUE);
        header.put("items", items);
        return header;
    }

    public Map<String, Object> addOrUpdatePosItem(long orderId, int variantId, int qtyDelta, Integer setExactQty) {
        synchronized (POS_STOCK_LOCK) {
            Map<String, Object> order = queryFirstRow("SELECT order_id, status, payment_status, discount_amount FROM orders WHERE order_id = ?", orderId);
            if (order == null || !"PENDING".equalsIgnoreCase(String.valueOf(order.get("status")))) {
                Map<String, Object> err = new LinkedHashMap<>();
                err.put("success", Boolean.FALSE);
                err.put("message", "Hóa đơn không ở trạng thái Đang chờ để chỉnh sửa sản phẩm.");
                return err;
            }
            Map<String, Object> vInfo = queryFirstRow(
                    "SELECT pv.variant_id, pv.sku, p.product_name, col.color_name, sz.size_code, "
                            + "CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS unit_price, "
                            + "ISNULL((SELECT SUM(inv.stock_quantity) FROM inventories inv WHERE inv.variant_id = pv.variant_id), 0) AS avail_stock "
                            + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                            + "JOIN colors col ON pv.color_id = col.color_id JOIN sizes sz ON pv.size_id = sz.size_id "
                            + "WHERE pv.variant_id = ?",
                    variantId);
            if (vInfo == null) {
                Map<String, Object> err = new LinkedHashMap<>();
                err.put("success", Boolean.FALSE);
                err.put("message", "Không tìm thấy biến thể sản phẩm.");
                return err;
            }
            Map<String, Object> existingItem = queryFirstRow(
                    "SELECT order_item_id, quantity, CAST(unit_price AS BIGINT) AS unit_price FROM order_items WHERE order_id = ? AND variant_id = ?",
                    orderId, variantId);
            int curQty = existingItem != null ? ((Number) existingItem.get("quantity")).intValue() : 0;
            int targetQty = setExactQty != null ? Math.max(0, setExactQty) : Math.max(0, curQty + qtyDelta);
            int diff = targetQty - curQty;
            int availStock = ((Number) vInfo.get("avail_stock")).intValue();
            if (diff > availStock) {
                Map<String, Object> err = new LinkedHashMap<>();
                err.put("success", Boolean.FALSE);
                err.put("message", "Kho chỉ còn " + availStock + " sản phẩm, không thể vượt quá tồn kho!");
                err.put("availableStock", availStock);
                return err;
            }
            Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
            if (diff > 0) {
                deductVariantStockAcrossWarehouses(variantId, diff, "SALE", orderId);
            } else if (diff < 0 && whId != null) {
                int restore = -diff;
                executeUpdate("IF EXISTS (SELECT 1 FROM inventories WHERE variant_id = ? AND warehouse_id = ?) "
                                + "UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ? "
                                + "ELSE INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                        variantId, whId, restore, variantId, whId, variantId, whId, restore);
                executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'RESTOCK', ?, 'ORDER', ?)",
                        variantId, whId, restore, orderId);
            }
            long unitPrice = ((Number) vInfo.get("unit_price")).longValue();
            String label = String.valueOf(vInfo.get("product_name")) + " (" + vInfo.get("color_name") + " - " + vInfo.get("size_code") + ")";
            String sku = String.valueOf(vInfo.get("sku"));
            if (targetQty <= 0) {
                if (existingItem != null) {
                    executeUpdate("DELETE FROM order_items WHERE order_id = ? AND variant_id = ?", orderId, variantId);
                }
            } else if (existingItem != null) {
                executeUpdate("UPDATE order_items SET quantity = ?, line_total = ? * CAST(unit_price AS DECIMAL(18,2)) WHERE order_id = ? AND variant_id = ?",
                        targetQty, targetQty, orderId, variantId);
            } else {
                executeUpdate("INSERT INTO order_items (order_id, variant_id, product_name, sku, quantity, unit_price, line_total) VALUES (?, ?, ?, ?, ?, ?, ?)",
                        orderId, variantId, label, sku, targetQty, unitPrice, targetQty * unitPrice);
            }
            double subtotal = queryDouble("SELECT ISNULL(SUM(line_total), 0) FROM order_items WHERE order_id = ?", orderId);
            double vatPct = getVatRate();
            double tax = Math.round(subtotal * vatPct / 100.0);
            double total = subtotal + tax;
            executeUpdate("UPDATE orders SET subtotal = ?, tax_amount = ?, total_amount = ?, updated_at = GETDATE() WHERE order_id = ?",
                    subtotal, tax, total, orderId);
            int remainingAfter = queryInt("SELECT ISNULL(SUM(stock_quantity), 0) FROM inventories WHERE variant_id = ?", variantId);
            Map<String, Object> state = getPosOrderState(orderId);
            state.put("updatedVariantId", variantId);
            state.put("remainingVariantStock", remainingAfter);
            return state;
        }
    }

    public int finalizePendingOrderFromDetail(long orderId, int staffUserId, String payMethod) {
        synchronized (POS_STOCK_LOCK) {
            Map<String, Object> o = queryFirstRow("SELECT order_id, status, customer_id, total_amount, order_code FROM orders WHERE order_id = ?", orderId);
            if (o == null || !"PENDING".equalsIgnoreCase(String.valueOf(o.get("status")))) {
                return 0;
            }
            int itemCount = queryInt("SELECT COUNT(*) FROM order_items WHERE order_id = ?", orderId);
            if (itemCount <= 0) {
                return 0;
            }
            int updated = executeUpdate(
                    "UPDATE orders SET status = 'COMPLETED', payment_status = 'PAID', updated_at = GETDATE() WHERE order_id = ? AND status = 'PENDING'",
                    orderId);
            if (updated > 0) {
                // Neu don nay chua duoc tru kho (vd don online/cu), tru not cho du va giai phong giu cho
                List<Map<String, Object>> items = queryRows(
                        "SELECT oi.variant_id, pv.product_id, oi.quantity, "
                                + "ISNULL((SELECT -SUM(l.quantity_changed) FROM inventory_logs l WHERE l.reference_type = 'ORDER' AND l.reference_id = oi.order_id AND l.variant_id = oi.variant_id), 0) AS deducted "
                                + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id WHERE oi.order_id = ?",
                        orderId);
                for (Map<String, Object> it : items) {
                    int vid = ((Number) it.get("variant_id")).intValue();
                    int pid = ((Number) it.get("product_id")).intValue();
                    int qty = ((Number) it.get("quantity")).intValue();
                    int deducted = Math.max(0, ((Number) it.get("deducted")).intValue());
                    if (qty > deducted) {
                        deductVariantStockAcrossWarehouses(vid, qty - deducted, "SALE", orderId);
                    }
                    executeUpdate("UPDATE products SET sold_count = sold_count + ? WHERE product_id = ?", qty, pid);
                }
                Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
                if (whId != null) {
                    executeUpdate(
                            "UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= agg.qty THEN inv.reserved_quantity - agg.qty ELSE 0 END, "
                                    + "updated_at = GETDATE() "
                                    + "FROM inventories inv "
                                    + "JOIN (SELECT variant_id, SUM(quantity) AS qty FROM order_items WHERE order_id = ? GROUP BY variant_id) agg "
                                    + "ON inv.variant_id = agg.variant_id WHERE inv.warehouse_id = ?",
                            orderId, whId);
                }
                double totalAmount = ((Number) o.get("total_amount")).doubleValue();
                if (o.get("customer_id") != null) {
                    int cid = ((Number) o.get("customer_id")).intValue();
                    syncCustomerSpendTierAndLoyalty(orderId, cid, totalAmount, String.valueOf(o.get("order_code")));
                }
                String methodCode = (payMethod != null && payMethod.toLowerCase().contains("chuyển")) ? "VNPAY" : "COD";
                executeUpdate("UPDATE payments SET status = 'SUCCESS', paid_at = GETDATE() WHERE order_id = ? AND status = 'PENDING'", orderId);
                executeUpdate("IF NOT EXISTS (SELECT 1 FROM payments WHERE order_id = ? AND status = 'SUCCESS') "
                                + "INSERT INTO payments (order_id, method_id, amount, status, paid_at) "
                                + "SELECT ?, method_id, ?, 'SUCCESS', GETDATE() FROM payment_methods WHERE method_code = ?",
                        orderId, orderId, totalAmount, methodCode);
                executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, 'PENDING', 'COMPLETED', ?, N'Hoàn thành thanh toán hóa đơn')",
                        orderId, staffUserId);
            }
            return updated;
        }
    }

    public int deletePosPendingDraft(long orderId) {
        if (orderId <= 0) return 0;
        synchronized (POS_STOCK_LOCK) {
            Map<String, Object> o = queryFirstRow(
                    "SELECT order_id FROM orders WHERE order_id = ? AND channel = 'POS' AND status = 'PENDING' AND payment_status = 'UNPAID'",
                    orderId);
            if (o == null) return 0;
            restoreDeductedPosStockForOrder(orderId);
            executeUpdate("UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= oi.quantity THEN inv.reserved_quantity - oi.quantity ELSE 0 END "
                    + "FROM inventories inv JOIN order_items oi ON inv.variant_id = oi.variant_id WHERE oi.order_id = ?", orderId);
            executeUpdate("DELETE FROM order_cancellations WHERE order_id = ?", orderId);
            executeUpdate("DELETE FROM order_status_histories WHERE order_id = ?", orderId);
            executeUpdate("DELETE FROM order_notes WHERE order_id = ?", orderId);
            executeUpdate("DELETE FROM voucher_usages WHERE order_id = ?", orderId);
            executeUpdate("DELETE FROM payments WHERE order_id = ?", orderId);
            executeUpdate("DELETE FROM order_items WHERE order_id = ?", orderId);
            return executeUpdate("DELETE FROM orders WHERE order_id = ? AND channel = 'POS' AND status = 'PENDING' AND payment_status = 'UNPAID'", orderId);
        }
    }

    // UC097: Xoa toan bo gio hang POS cua hoa don cho dang mo va hoan tra ton kho
    public Map<String, Object> clearPosOrderItems(long orderId) {
        synchronized (POS_STOCK_LOCK) {
            Map<String, Object> order = queryFirstRow(
                    "SELECT order_id, status FROM orders WHERE order_id = ?", orderId);
            if (order == null || !"PENDING".equalsIgnoreCase(String.valueOf(order.get("status")))) {
                Map<String, Object> err = new LinkedHashMap<>();
                err.put("success", Boolean.FALSE);
                err.put("message", "Hóa đơn không ở trạng thái Đang chờ để xóa giỏ hàng.");
                return err;
            }
            List<Map<String, Object>> oldItems = queryRows(
                    "SELECT DISTINCT variant_id FROM order_items WHERE order_id = ?", orderId);
            restoreDeductedPosStockForOrder(orderId);
            executeUpdate("UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= oi.quantity THEN inv.reserved_quantity - oi.quantity ELSE 0 END "
                    + "FROM inventories inv JOIN order_items oi ON inv.variant_id = oi.variant_id WHERE oi.order_id = ?", orderId);
            executeUpdate("DELETE FROM order_items WHERE order_id = ?", orderId);
            executeUpdate("UPDATE orders SET subtotal = 0, discount_amount = 0, tax_amount = 0, total_amount = 0, voucher_id = NULL, updated_at = GETDATE() WHERE order_id = ?",
                    orderId);

            List<Map<String, Object>> updatedStocks = new ArrayList<>();
            for (Map<String, Object> it : oldItems) {
                int vid = ((Number) it.get("variant_id")).intValue();
                int rem = queryInt("SELECT ISNULL(SUM(stock_quantity), 0) FROM inventories WHERE variant_id = ?", vid);
                Map<String, Object> st = new LinkedHashMap<>();
                st.put("variantId", vid);
                st.put("stock", rem);
                updatedStocks.add(st);
            }
            Map<String, Object> state = getPosOrderState(orderId);
            state.put("restoredStocks", updatedStocks);
            state.put("message", "Đã xóa toàn bộ sản phẩm trong giỏ hàng và hoàn tồn kho.");
            return state;
        }
    }

    // UC101: Huy cac tab don hang cho qua han (> hoursAgo gio) va hoan tra ton kho
    public int cancelExpiredPosOrders(int hoursAgo, int staffUserId) {
        int hrs = Math.max(1, hoursAgo);
        List<Map<String, Object>> expired = queryRows(
                "SELECT order_id FROM orders WHERE channel = 'POS' AND status = 'PENDING' AND payment_status = 'UNPAID' "
                        + "AND ordered_at < DATEADD(HOUR, ?, GETDATE())",
                -hrs);
        int count = 0;
        for (Map<String, Object> r : expired) {
            long oid = ((Number) r.get("order_id")).longValue();
            if (deletePosPendingDraft(oid) > 0) {
                count++;
            }
        }
        return count;
    }

    // UC119: Chuyen don hang sang trang thai Dang giao (SHIPPING) kem ma van don (chi tu CONFIRMED)
    public int markOrderShipping(long orderId, String trackingNote, int staffUserId) {
        if (orderId <= 0) return 0;
        Map<String, Object> cur = queryFirstRow("SELECT status FROM orders WHERE order_id = ?", orderId);
        if (cur == null) return 0;
        String oldSt = String.valueOf(cur.get("status"));
        if (!"CONFIRMED".equalsIgnoreCase(oldSt) && !"PACKING".equalsIgnoreCase(oldSt)) {
            return 0;
        }
        String noteTxt = (trackingNote == null || trackingNote.trim().isEmpty())
                ? "Bàn giao đơn vị vận chuyển"
                : "Mã vận đơn / Ghi chú giao: " + trackingNote.trim();
        int updated = executeUpdate(
                "UPDATE orders SET status = 'SHIPPING', handled_by = ?, updated_at = GETDATE() WHERE order_id = ?",
                staffUserId, orderId);
        if (updated > 0) {
            executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, ?, 'SHIPPING', ?, ?)",
                    orderId, oldSt, staffUserId, noteTxt);
        }
        return updated;
    }

    // UC120: Xac nhan hoan tat giao hang (COMPLETED) tu trang thai SHIPPING / DELIVERED
    public int completeShippedOrder(long orderId, int staffUserId) {
        if (orderId <= 0) return 0;
        synchronized (POS_STOCK_LOCK) {
            Map<String, Object> cur = queryFirstRow("SELECT status, customer_id, total_amount, order_code FROM orders WHERE order_id = ?", orderId);
            if (cur == null) return 0;
            String oldSt = String.valueOf(cur.get("status"));
            if (!"SHIPPING".equalsIgnoreCase(oldSt) && !"DELIVERED".equalsIgnoreCase(oldSt)) {
                return 0;
            }
            int updated = executeUpdate(
                    "UPDATE orders SET status = 'COMPLETED', payment_status = 'PAID', updated_at = GETDATE() WHERE order_id = ?",
                    orderId);
            if (updated > 0) {
                List<Map<String, Object>> items = queryRows(
                        "SELECT oi.variant_id, pv.product_id, oi.quantity, "
                                + "ISNULL((SELECT -SUM(l.quantity_changed) FROM inventory_logs l WHERE l.reference_type = 'ORDER' AND l.reference_id = oi.order_id AND l.variant_id = oi.variant_id), 0) AS deducted "
                                + "FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id WHERE oi.order_id = ?",
                        orderId);
                for (Map<String, Object> it : items) {
                    int vid = ((Number) it.get("variant_id")).intValue();
                    int pid = ((Number) it.get("product_id")).intValue();
                    int qty = ((Number) it.get("quantity")).intValue();
                    int deducted = Math.max(0, ((Number) it.get("deducted")).intValue());
                    if (qty > deducted) {
                        deductVariantStockAcrossWarehouses(vid, qty - deducted, "SALE", orderId);
                    }
                    executeUpdate("UPDATE products SET sold_count = sold_count + ? WHERE product_id = ?", qty, pid);
                }
                Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id", rs -> rs.getInt(1));
                if (whId != null) {
                    executeUpdate(
                            "UPDATE inv SET reserved_quantity = CASE WHEN inv.reserved_quantity >= agg.qty THEN inv.reserved_quantity - agg.qty ELSE 0 END, "
                                    + "updated_at = GETDATE() "
                                    + "FROM inventories inv "
                                    + "JOIN (SELECT variant_id, SUM(quantity) AS qty FROM order_items WHERE order_id = ? GROUP BY variant_id) agg "
                                    + "ON inv.variant_id = agg.variant_id WHERE inv.warehouse_id = ?",
                            orderId, whId);
                }
                executeUpdate("UPDATE payments SET status = 'SUCCESS', paid_at = GETDATE() WHERE order_id = ? AND status = 'PENDING'", orderId);
                if (cur.get("customer_id") != null) {
                    int cid = ((Number) cur.get("customer_id")).intValue();
                    double totalAmount = cur.get("total_amount") instanceof Number ? ((Number) cur.get("total_amount")).doubleValue() : 0.0;
                    syncCustomerSpendTierAndLoyalty(orderId, cid, totalAmount, String.valueOf(cur.get("order_code")));
                }
                executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, ?, 'COMPLETED', ?, N'Xác nhận giao thành công & hoàn tất đơn')",
                        orderId, oldSt, staffUserId);
            }
            return updated;
        }
    }

    public List<Map<String, Object>> getOrdersForExport(String fromDate, String toDate) {
        String sql = "SELECT o.order_code, o.ordered_at, o.receiver_name, o.receiver_phone, o.channel, "
                + "o.status, o.payment_status, o.subtotal, o.discount_amount, o.shipping_fee, o.total_amount "
                + "FROM orders o WHERE o.ordered_at BETWEEN ? AND ? ORDER BY o.ordered_at DESC";
        return queryRows(sql, fromDate, toDate);
    }
}
