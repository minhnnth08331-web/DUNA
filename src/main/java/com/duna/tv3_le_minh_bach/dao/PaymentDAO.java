package com.duna.tv3_le_minh_bach.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M07 - Thanh toan, Cong thanh toan & Doi soat COD (UC132 - UC141).
 * Tac gia: Le Minh Bach - TH08442
 */
public class PaymentDAO extends BaseDAO {

    // UC132: Xem danh sach phuong thuc thanh toan
    public List<Map<String, Object>> uc132_listPaymentMethods(String keyword) {
        String sql = "SELECT method_id, method_code, method_name, is_online, display_order, is_active "
                + "FROM payment_methods WHERE method_name LIKE ? OR method_code LIKE ? ORDER BY display_order";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat);
    }

    // UC133: Them moi phuong thuc thanh toan
    public int uc133_addPaymentMethod(String code, String name, boolean online, int displayOrder) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM payment_methods WHERE method_code = ?) "
                + "INSERT INTO payment_methods (method_code, method_name, is_online, display_order) VALUES (?, ?, ?, ?)";
        return executeUpdate(sql, code, code, name, online ? 1 : 0, displayOrder);
    }

    // Helper: Bat tat phuong thuc thanh toan tren trang dat hang
    public int helper_togglePaymentMethod(int methodId) {
        return executeUpdate("UPDATE payment_methods SET is_active = CASE WHEN is_active = 1 THEN 0 ELSE 1 END WHERE method_id = ?",
                methodId);
    }

    // UC134: Tao ban ghi thanh toan khi khach chon thanh toan COD
    public long uc134_createCodPayment(long orderId, double amount) {
        return executeInsertGetId(
                "INSERT INTO payments (order_id, method_id, amount, status) "
                        + "SELECT ?, method_id, ?, 'PENDING' FROM payment_methods WHERE method_code = 'COD'",
                orderId, amount);
    }

    // UC135 & UC137: Tao yeu cau thanh toan online (VNPay / MoMo) va luu giao dich cho xu ly
    public long uc135_137_createOnlinePayment(long orderId, String methodCode, double amount, String txnRef) {
        long paymentId = executeInsertGetId(
                "INSERT INTO payments (order_id, method_id, amount, status, transaction_ref) "
                        + "SELECT ?, method_id, ?, 'PENDING', ? FROM payment_methods WHERE method_code = ?",
                orderId, amount, txnRef, methodCode);
        if (paymentId > 0) {
            executeUpdate("INSERT INTO payment_transactions (payment_id, gateway, amount, response_code) VALUES (?, ?, ?, NULL)",
                    paymentId, methodCode, amount);
        }
        return paymentId;
    }

    // UC137: Tao yeu cau thanh toan qua vi MoMo
    public long uc137_createMomoPayment(long orderId, double amount, String txnRef) {
        return uc135_137_createOnlinePayment(orderId, "MOMO", amount, txnRef);
    }

    // UC136: Xu ly ket qua thanh toan VNPay thanh cong (IPN callback)
    public int uc136_handlePaymentIpnSuccess(String txnRef, String gateway, String gatewayTxnNo, double amount) {
        Map<String, Object> pay = queryFirstRow(
                "SELECT payment_id, order_id FROM payments WHERE transaction_ref = ? AND status = 'PENDING'", txnRef);
        if (pay == null) {
            return 0;
        }
        long paymentId = ((Number) pay.get("payment_id")).longValue();
        long orderId = ((Number) pay.get("order_id")).longValue();
        executeUpdate("UPDATE payments SET status = 'SUCCESS', paid_at = GETDATE() WHERE payment_id = ?", paymentId);
        executeUpdate("UPDATE orders SET payment_status = 'PAID', status = 'CONFIRMED', updated_at = GETDATE() WHERE order_id = ?", orderId);
        return executeUpdate(
                "INSERT INTO payment_transactions (payment_id, gateway, gateway_txn_no, response_code, amount, raw_response) "
                        + "VALUES (?, ?, ?, '00', ?, N'{\"responseCode\":\"00\"}')",
                paymentId, gateway, gatewayTxnNo, amount);
    }

    // Helper: Xu ly thanh toan that bai hoac het han thanh toan online
    public int helper_markPaymentFailed(long paymentId, String gateway, String responseCode, double amount) {
        executeUpdate("UPDATE payments SET status = 'FAILED' WHERE payment_id = ?", paymentId);
        return executeUpdate("INSERT INTO payment_transactions (payment_id, gateway, response_code, amount) VALUES (?, ?, ?, ?)",
                paymentId, gateway, responseCode, amount);
    }

    // UC138: Xem lich su cac giao dich thanh toan cua mot don hang (du thong tin cong TT, ma GD, thoi gian)
    public List<Map<String, Object>> uc138_listPaymentTransactions(long orderId, String methodKeyword) {
        String sql = "SELECT TOP 100 p.payment_id, o.order_code, m.method_name, m.method_code, "
                + "ISNULL(NULLIF(p.transaction_ref, ''), '-') AS transaction_ref, "
                + "p.amount, p.status, "
                + "ISNULL(t.gateway, m.method_code) AS gateway, "
                + "ISNULL(t.gateway_txn_no, ISNULL(NULLIF(p.transaction_ref, ''), 'POS-' + CAST(p.payment_id AS VARCHAR(20)))) AS gateway_txn_no, "
                + "ISNULL(t.response_code, CASE WHEN p.status = 'SUCCESS' THEN '00' WHEN p.status = 'PENDING' THEN 'WAIT' ELSE 'ERR' END) AS response_code, "
                + "CONVERT(VARCHAR(16), ISNULL(t.created_at, p.paid_at), 120) AS created_at, "
                + "CONVERT(VARCHAR(16), p.paid_at, 120) AS paid_at "
                + "FROM payments p "
                + "JOIN orders o ON p.order_id = o.order_id "
                + "JOIN payment_methods m ON p.method_id = m.method_id "
                + "LEFT JOIN payment_transactions t ON p.payment_id = t.payment_id "
                + "WHERE (? <= 0 OR p.order_id = ?) "
                + "AND (m.method_name LIKE ? OR m.method_code LIKE ? OR o.order_code LIKE ? OR ISNULL(p.transaction_ref, '') LIKE ?) "
                + "ORDER BY p.payment_id DESC";
        String pat = likePattern(methodKeyword);
        return queryRows(sql, orderId, orderId, pat, pat, pat, pat);
    }

    public List<Map<String, Object>> uc133_135_filterTransactions(String keyword, String methodCode, String payStatus) {
        String pat = likePattern(keyword);
        String mc = methodCode == null ? "" : methodCode.trim().toUpperCase();
        String st = payStatus == null ? "" : payStatus.trim().toUpperCase();
        String sql = "SELECT TOP 100 p.payment_id, p.order_id, o.order_code, m.method_name, m.method_code, "
                + "ISNULL(NULLIF(p.transaction_ref, ''), '-') AS transaction_ref, p.amount, p.status, "
                + "CONVERT(VARCHAR(16), ISNULL(p.paid_at, o.ordered_at), 120) AS paid_at "
                + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods m ON p.method_id = m.method_id "
                + "WHERE (? = '' OR m.method_code = ?) AND (? = '' OR p.status = ?) "
                + "AND (m.method_name LIKE ? OR m.method_code LIKE ? OR o.order_code LIKE ? OR ISNULL(p.transaction_ref, '') LIKE ?) "
                + "ORDER BY p.payment_id DESC";
        return queryRows(sql, mc, mc, st, st, pat, pat, pat, pat);
    }

    public int uc130_confirmPaymentSuccess(long paymentId) {
        int u = executeUpdate("UPDATE payments SET status = 'SUCCESS', paid_at = GETDATE() WHERE payment_id = ?", paymentId);
        if (u > 0) {
            executeUpdate("UPDATE orders SET payment_status = 'PAID', updated_at = GETDATE() WHERE order_id = (SELECT order_id FROM payments WHERE payment_id = ?)", paymentId);
        }
        return u;
    }

    public int uc132_updateTxRef(long paymentId, String txRef) {
        if (txRef == null || txRef.trim().isEmpty()) return 0;
        return executeUpdate("UPDATE payments SET transaction_ref = ? WHERE payment_id = ?", txRef.trim(), paymentId);
    }

    public int uc136_140_updatePaymentStatus(long paymentId, String status) {
        String st = status == null ? "" : status.trim().toUpperCase();
        if (!"SUCCESS".equals(st) && !"PENDING".equals(st) && !"FAILED".equals(st) && !"REFUNDED".equals(st)) return 0;
        return executeUpdate("UPDATE payments SET status = ? WHERE payment_id = ?", st, paymentId);
    }

    public List<Map<String, Object>> uc141_listRefunds() {
        return queryRows("SELECT TOP 100 r.refund_id, r.order_id, o.order_code, r.return_id, r.amount, r.refund_method, r.status, "
                + "CONVERT(VARCHAR(16), r.processed_at, 120) AS processed_at "
                + "FROM refunds r LEFT JOIN orders o ON r.order_id = o.order_id ORDER BY r.refund_id DESC");
    }

    public List<Map<String, Object>> listPayableOrders() {
        return queryRows(
                "SELECT TOP 50 o.order_id, o.order_code, o.receiver_name, CAST(o.total_amount AS BIGINT) AS total_amount, "
                        + "o.status, o.payment_status, CONVERT(VARCHAR(16), o.ordered_at, 120) AS ordered_at "
                        + "FROM orders o WHERE o.status <> 'CANCELLED' "
                        + "ORDER BY CASE WHEN o.payment_status = 'UNPAID' THEN 0 ELSE 1 END, o.order_id DESC");
    }

    public List<Map<String, Object>> getDailyReconciliationSummary() {
        return queryRows(
                "SELECT m.method_code, m.method_name, COUNT(p.payment_id) AS trans_count, "
                        + "ISNULL(SUM(p.amount), 0) AS total_collected, "
                        + "ISNULL(SUM(CASE WHEN CAST(ISNULL(p.paid_at, o.ordered_at) AS DATE) = CAST(GETDATE() AS DATE) THEN p.amount ELSE 0 END), 0) AS revenue_today "
                        + "FROM payment_methods m "
                        + "LEFT JOIN payments p ON m.method_id = p.method_id AND p.status = 'SUCCESS' "
                        + "LEFT JOIN orders o ON p.order_id = o.order_id "
                        + "GROUP BY m.method_code, m.method_name, m.display_order "
                        + "ORDER BY m.display_order");
    }

    public Map<String, Object> processPosPayment(long orderId, String methodCode, double amountReceived, String txRef, int staffUserId) {
        Map<String, Object> result = new java.util.LinkedHashMap<>();
        if (orderId <= 0 || amountReceived <= 0) {
            result.put("ok", false);
            result.put("message", "Số tiền thanh toán phải lớn hơn 0!");
            return result;
        }
        String mc = (methodCode == null || methodCode.trim().isEmpty()) ? "CASH" : methodCode.trim().toUpperCase();
        if ("CREDIT_CARD".equals(mc) && (txRef == null || txRef.trim().isEmpty())) {
            result.put("ok", false);
            result.put("message", "Thanh toán thẻ POS bắt buộc phải nhập Mã chuẩn chi!");
            return result;
        }
        Map<String, Object> ord = queryFirstRow(
                "SELECT order_id, order_code, status, payment_status, CAST(total_amount AS DECIMAL(18,0)) AS total_amount FROM orders WHERE order_id = ?",
                orderId);
        if (ord == null) {
            result.put("ok", false);
            result.put("message", "Không tìm thấy đơn hàng #" + orderId);
            return result;
        }
        if ("CANCELLED".equalsIgnoreCase(String.valueOf(ord.get("status")))) {
            result.put("ok", false);
            result.put("message", "Không thể thanh toán đơn hàng đã bị hủy!");
            return result;
        }
        if ("PAID".equalsIgnoreCase(String.valueOf(ord.get("payment_status")))
                || queryInt("SELECT COUNT(*) FROM payments WHERE order_id = ? AND status = 'SUCCESS'", orderId) > 0) {
            result.put("ok", false);
            result.put("message", "Đơn hàng " + ord.get("order_code") + " đã thanh toán trước đó (không cho phép thu trùng)!");
            return result;
        }
        double orderTotal = ((Number) ord.get("total_amount")).doubleValue();
        if (amountReceived < orderTotal) {
            result.put("ok", false);
            result.put("message", String.format("Số tiền thu (%,.0f đ) nhỏ hơn tổng đơn hàng (%,.0f đ)!", amountReceived, orderTotal));
            return result;
        }
        String finalRef = (txRef != null && !txRef.trim().isEmpty())
                ? txRef.trim()
                : mc + "-POS-" + orderId + "-" + (System.currentTimeMillis() % 10000);
        long payId = executeInsertGetId(
                "INSERT INTO payments (order_id, method_id, transaction_ref, amount, status, paid_at) "
                        + "SELECT ?, method_id, ?, ?, 'SUCCESS', GETDATE() FROM payment_methods WHERE method_code = ?",
                orderId, finalRef, orderTotal, mc);
        if (payId <= 0) {
            result.put("ok", false);
            result.put("message", "Không tìm thấy phương thức thanh toán " + mc);
            return result;
        }
        executeUpdate("INSERT INTO payment_transactions (payment_id, gateway, gateway_txn_no, response_code, amount) VALUES (?, ?, ?, '00', ?)",
                payId, mc, finalRef, orderTotal);
        String oldStatus = String.valueOf(ord.get("status"));
        executeUpdate("UPDATE orders SET payment_status = 'PAID', status = CASE WHEN status = 'PENDING' THEN 'COMPLETED' ELSE status END, updated_at = GETDATE() WHERE order_id = ?",
                orderId);
        executeUpdate("INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, ?, 'COMPLETED', ?, ?)",
                orderId, oldStatus, staffUserId > 0 ? staffUserId : 1, "Thu tiền " + mc + " (" + finalRef + ")");

        result.put("ok", true);
        result.put("payment_id", payId);
        result.put("order_code", ord.get("order_code"));
        result.put("method_code", mc);
        result.put("transaction_ref", finalRef);
        result.put("total_amount", orderTotal);
        result.put("cash_received", amountReceived);
        result.put("change_due", Math.max(0, amountReceived - orderTotal));
        result.put("message", "Thanh toán thành công đơn " + ord.get("order_code"));
        return result;
    }

    // UC139: Tao phien doi soat COD voi don vi van chuyen theo ky
    public int uc139_createCodReconciliation(int carrierId, String periodFrom, String periodTo, int createdBy) {
        String sql = "INSERT INTO cod_reconciliations (carrier_id, period_from, period_to, total_cod, total_fee, net_amount, created_by) "
                + "SELECT carrier_id, ?, ?, ISNULL(SUM(cod_amount), 0), ISNULL(SUM(shipping_fee), 0), "
                + "ISNULL(SUM(cod_amount), 0) - ISNULL(SUM(shipping_fee), 0), ? "
                + "FROM shipments WHERE carrier_id = ? AND status = 'DELIVERED' AND delivered_at BETWEEN ? AND ? GROUP BY carrier_id";
        return executeUpdate(sql, periodFrom, periodTo, createdBy, carrierId, periodFrom, periodTo);
    }

    // UC140: Xac nhan hoan tat doi soat COD va ghi nhan tien ve
    public int uc140_completeCodReconciliation(int reconciliationId) {
        return executeUpdate("UPDATE cod_reconciliations SET status = 'RECONCILED', reconciled_at = GETDATE() "
                + "WHERE reconciliation_id = ? AND status = 'PENDING'", reconciliationId);
    }

    // UC141: Hoan tien qua cong thanh toan cho don da thanh toan online
    public int uc141_refundOnlinePayment(long paymentId, String gateway, String refundTxnNo, double amount) {
        int updated = executeUpdate("UPDATE payments SET status = 'REFUNDED' WHERE payment_id = ? AND status = 'SUCCESS'", paymentId);
        if (updated > 0) {
            executeUpdate("INSERT INTO payment_transactions (payment_id, gateway, gateway_txn_no, response_code, amount) "
                    + "VALUES (?, ?, ?, '00', ?)", paymentId, gateway, refundTxnNo, amount);
        }
        return updated;
    }
}
