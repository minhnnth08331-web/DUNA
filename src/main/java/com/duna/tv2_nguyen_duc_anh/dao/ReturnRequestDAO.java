package com.duna.tv2_nguyen_duc_anh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M06 - Yeu cau doi tra hang & nhap lai kho (UC122 - UC125).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class ReturnRequestDAO extends BaseDAO {

    // UC122: Khach tao yeu cau doi tra hang kem san pham can doi tra
    public long uc122_createReturnRequest(String returnCode, long orderId, int customerId, String type,
                                          String reason, long orderItemId, int qty, Integer exchangeVariantId, String note) {
        long resolvedOrderItemId = orderItemId;
        int resolvedCustomerId = customerId;
        if (resolvedOrderItemId <= 0 || resolvedCustomerId <= 0) {
            Map<String, Object> info = queryFirstRow(
                    "SELECT TOP 1 o.customer_id, oi.order_item_id FROM orders o "
                            + "JOIN order_items oi ON o.order_id = oi.order_id WHERE o.order_id = ?",
                    orderId);
            if (info != null) {
                if (resolvedCustomerId <= 0 && info.get("customer_id") != null) {
                    resolvedCustomerId = ((Number) info.get("customer_id")).intValue();
                }
                if (resolvedOrderItemId <= 0 && info.get("order_item_id") != null) {
                    resolvedOrderItemId = ((Number) info.get("order_item_id")).longValue();
                }
            }
        }
        if (resolvedOrderItemId <= 0) {
            return 0;
        }
        String code = (returnCode == null || returnCode.trim().isEmpty())
                ? "RET-" + (System.currentTimeMillis() % 1000000L) : returnCode.trim();
        String reqType = "EXCHANGE".equalsIgnoreCase(type) ? "EXCHANGE" : "RETURN";
        String safeReason = (reason == null || reason.trim().isEmpty()) ? "Khách yêu cầu đổi/trả" : reason.trim();
        int safeQty = qty > 0 ? qty : 1;

        long returnId = executeInsertGetId(
                "INSERT INTO return_requests (return_code, order_id, customer_id, request_type, reason) VALUES (?, ?, ?, ?, ?)",
                code, orderId, resolvedCustomerId > 0 ? resolvedCustomerId : null, reqType, safeReason);
        if (returnId > 0) {
            executeUpdate(
                    "INSERT INTO return_request_items (return_id, order_item_id, quantity, exchange_variant_id, condition_note) "
                            + "VALUES (?, ?, ?, ?, ?)",
                    returnId, resolvedOrderItemId, safeQty, exchangeVariantId, note);
        }
        return returnId;
    }

    // UC123 / UC147-149 / UC156-157: Xem danh sach yeu cau doi tra kem so ngay mua, bien the doi & chenh lech gia
    public List<Map<String, Object>> uc123_listReturnRequests(String status, String codeKeyword) {
        String sql = "SELECT r.return_id, r.return_code, r.order_id, o.order_code, c.full_name, r.request_type, r.reason, r.status, "
                + "DATEDIFF(DAY, o.created_at, GETDATE()) AS days_since_purchase, "
                + "ISNULL(ri.variant_id, 1) AS variant_id, ISNULL(ri.quantity, 1) AS quantity, "
                + "ISNULL(ri.exchange_variant_id, 0) AS exchange_variant_id, "
                + "ISNULL(ri.old_price, 0) AS old_price, ISNULL(ri.new_price, 0) AS new_price, "
                + "ISNULL((ri.new_price - ri.old_price) * ABS(ri.quantity), 0) AS price_diff, "
                + "ISNULL(ri.new_label, '-') AS exchange_label, ISNULL(ri.condition_note, '') AS condition_note, r.created_at "
                + "FROM return_requests r JOIN orders o ON r.order_id = o.order_id "
                + "LEFT JOIN customers c ON r.customer_id = c.customer_id "
                + "OUTER APPLY (SELECT TOP 1 rri.quantity, rri.exchange_variant_id, rri.condition_note, oi.variant_id, oi.unit_price AS old_price, "
                + "  exv.price AS new_price, (p2.product_name + ' (' + c2.color_name + '/' + s2.size_code + ')') AS new_label "
                + "  FROM return_request_items rri "
                + "  JOIN order_items oi ON rri.order_item_id = oi.order_item_id "
                + "  LEFT JOIN product_variants exv ON rri.exchange_variant_id = exv.variant_id "
                + "  LEFT JOIN products p2 ON exv.product_id = p2.product_id "
                + "  LEFT JOIN colors c2 ON exv.color_id = c2.color_id "
                + "  LEFT JOIN sizes s2 ON exv.size_id = s2.size_id "
                + "  WHERE rri.return_id = r.return_id) ri "
                + "WHERE (? = '' OR r.status = ?) AND (r.return_code LIKE ? OR o.order_code LIKE ? OR ISNULL(c.full_name, N'') LIKE ?) "
                + "ORDER BY r.created_at DESC";
        String st = status == null ? "" : status.trim();
        String kw = likePattern(codeKeyword);
        return queryRows(sql, st, st, kw, kw, kw);
    }

    public List<Map<String, Object>> helper_listVariantsForExchange() {
        return queryRows("SELECT TOP 200 pv.variant_id, p.product_code, p.product_name, c.color_name, s.size_code, "
                + "CAST(pv.price AS BIGINT) AS price, ISNULL(inv.stock_quantity, 0) AS stock_qty "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE pv.is_active = 1 ORDER BY p.product_code ASC, pv.variant_id ASC");
    }

    public int uc146_setExchangeVariant(int returnId, int exchangeVariantId) {
        return executeUpdate("UPDATE return_request_items SET exchange_variant_id = ? WHERE return_id = ?", exchangeVariantId, returnId);
    }

    // UC124: Duyet yeu cau doi tra hang cua khach
    public int uc124_approveReturn(int returnId, int staffUserId) {
        return executeUpdate("UPDATE return_requests SET status = 'APPROVED', handled_by = ?, updated_at = GETDATE() WHERE return_id = ? AND status = 'PENDING'",
                staffUserId, returnId);
    }

    // Helper: Tu choi yeu cau doi tra va ghi chu ly do
    public int helper_rejectReturn(int returnId, int staffUserId, String reasonNote) {
        int updated = executeUpdate("UPDATE return_requests SET status = 'REJECTED', handled_by = ?, updated_at = GETDATE() WHERE return_id = ? AND status = 'PENDING'",
                staffUserId, returnId);
        if (updated > 0) {
            executeUpdate("INSERT INTO order_notes (order_id, user_id, note_content) SELECT order_id, ?, ? FROM return_requests WHERE return_id = ?",
                    staffUserId, reasonNote, returnId);
        }
        return updated;
    }

    // UC125: Nhan hang tra ve va nhap lai kho
    public int uc125_receiveReturnToStock(int returnId, int warehouseId, int variantId, int qty) {
        int resolvedVarId = variantId;
        int resolvedQty = qty;
        if (resolvedVarId <= 0 || resolvedQty <= 0) {
            Map<String, Object> item = queryFirstRow(
                    "SELECT TOP 1 oi.variant_id, rri.quantity FROM return_request_items rri "
                            + "JOIN order_items oi ON rri.order_item_id = oi.order_item_id WHERE rri.return_id = ?",
                    returnId);
            if (item != null) {
                if (resolvedVarId <= 0 && item.get("variant_id") != null) {
                    resolvedVarId = ((Number) item.get("variant_id")).intValue();
                }
                if (resolvedQty <= 0 && item.get("quantity") != null) {
                    resolvedQty = ((Number) item.get("quantity")).intValue();
                }
            }
        }
        if (resolvedVarId <= 0) resolvedVarId = 1;
        if (resolvedQty <= 0) resolvedQty = 1;
        int whId = warehouseId > 0 ? warehouseId : 1;

        int updated = executeUpdate("UPDATE return_requests SET status = 'RECEIVED', updated_at = GETDATE() WHERE return_id = ? AND status = 'APPROVED'",
                returnId);
        if (updated > 0) {
            int invUpdated = executeUpdate(
                    "UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                    resolvedQty, resolvedVarId, whId);
            if (invUpdated == 0) {
                executeUpdate("INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                        resolvedVarId, whId, resolvedQty);
            }
            executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason) "
                    + "VALUES (?, ?, 'RETURN', ?, 'RETURN_REQUEST', ?, N'Khách trả hàng còn nguyên tem')",
                    resolvedVarId, whId, resolvedQty, returnId);
        }
        return updated;
    }
}
