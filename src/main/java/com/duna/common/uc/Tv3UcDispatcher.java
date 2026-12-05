package com.duna.common.uc;

import com.duna.common.util.DBConnection;

import jakarta.servlet.http.HttpServletRequest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dieu phoi day du UC127 - UC188 (Thanh vien 3: Le Minh Bach - TH08442).
 * Bo sung validate chat che, chong nhap am/bo trong/trung lap & tra ve bang doi chieu chi tiet.
 */
public final class Tv3UcDispatcher {

    private Tv3UcDispatcher() {
    }

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        UcRegistry.UcMeta meta = UcRegistry.findByCode(uc);
        if (meta == null) {
            return wrapScalar(uc, "NOT_FOUND", "Không tìm thấy Use Case " + uc);
        }
        String code = meta.getCode();
        try {
            if ("UC127".equals(code)) return handleUc127CashPay(req);
            if ("UC128".equals(code)) return handleUc128CalcChange(req);
            if ("UC130".equals(code)) return handleUc130ConfirmQr(req);
            if ("UC131".equals(code)) return handleUc131CardPay(req);
            if ("UC132".equals(code)) return handleUc132UpdateTxRef(req);
            if ("UC136".equals(code)) return handleUc136UpdatePaymentStatus(req);
            if ("UC137".equals(code)) return handleUc137DailyCashStats(req);
            if ("UC138".equals(code)) return handleUc138DailyQrStats(req);
            if ("UC140".equals(code)) return handleUc140CancelPendingPayment(req);
            if ("UC143".equals(code) || "UC144".equals(code)) return handleUc143_144CreateReturn(code, req);
            if ("UC145".equals(code)) return handleUc145AddReturnItem(req);
            if ("UC148".equals(code)) return handleUc148CalcExchangeDiff(req);
            if ("UC150".equals(code) || "UC151".equals(code)) return handleUc150_151ReviewReturn(code, req);
            if ("UC152".equals(code) || "UC153".equals(code)) return handleUc152_153SyncReturnInventory(code, req);
            if ("UC154".equals(code)) return handleUc154CreateRefund(req);
            if ("UC155".equals(code)) return handleUc155CompleteRefund(req);
            if ("UC160".equals(code) || "UC161".equals(code)) return handleUc160_161Occasion(code, req);
            if ("UC162".equals(code)) return handleUc162DeleteOccasion(req);
            if ("UC164".equals(code) || "UC167".equals(code) || "UC168".equals(code) || "UC170".equals(code)) {
                return handleOutfitWrite(code, req);
            }
            if ("UC165".equals(code) || "UC169".equals(code)) return handleOutfitItemWrite(code, req);
            if ("UC172".equals(code) || "UC173".equals(code)) return handleBodyShapeWrite(code, req);
            if ("UC176".equals(code) || "UC177".equals(code) || "UC178".equals(code)) return handleColorRuleWrite(code, req);
        } catch (Exception e) {
            return wrapScalar(code, "ERROR", "Lỗi thực thi " + code + ": " + e.getMessage());
        }
        return executeUcSql(meta, req);
    }

    private static List<Map<String, Object>> errRow(String uc, String statusCode, String msg) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("maUC", uc);
        m.put("ketQua", statusCode);
        m.put("status", "SKIPPED");
        m.put("ghiChu", msg);
        return Collections.singletonList(m);
    }

    private static List<Map<String, Object>> queryList(Connection conn, String sql, Object... args) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) {
                ps.setObject(i + 1, args[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                int cols = md.getColumnCount();
                while (rs.next()) {
                    Map<String, Object> r = new LinkedHashMap<>();
                    for (int c = 1; c <= cols; c++) {
                        r.put(md.getColumnLabel(c), rs.getObject(c));
                    }
                    rows.add(r);
                }
            }
        }
        return rows;
    }

    private static int execUpdate(Connection conn, String sql, Object... args) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < args.length; i++) {
                ps.setObject(i + 1, args[i]);
            }
            return ps.executeUpdate();
        }
    }

    // UC127: Thu tien mat tai quay - chong thanh toan trung, chan so am, doi chieu tong don, cap nhat orders
    private static List<Map<String, Object>> handleUc127CashPay(HttpServletRequest req) throws SQLException {
        long orderId = numLong(req, "orderId", 0);
        double amount = numDouble(req, "amount", -1);
        if (orderId <= 0) return errRow("UC127", "INVALID", "Vui lòng chọn đơn hàng hợp lệ!");
        if (amount <= 0) return errRow("UC127", "INVALID", "Số tiền thu không được âm hoặc bằng 0!");

        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> ords = queryList(conn,
                    "SELECT order_id, order_code, status, payment_status, CAST(total_amount AS DECIMAL(18,0)) AS total_amount FROM orders WHERE order_id = ?", orderId);
            if (ords.isEmpty()) return errRow("UC127", "INVALID", "Không tìm thấy đơn hàng #" + orderId);
            Map<String, Object> o = ords.get(0);
            String paySt = String.valueOf(o.get("payment_status"));
            String ordSt = String.valueOf(o.get("status"));
            double totalAmt = ((Number) o.get("total_amount")).doubleValue();

            if ("CANCELLED".equalsIgnoreCase(ordSt)) {
                return errRow("UC127", "INVALID", "Đơn hàng " + o.get("order_code") + " đã hủy, không thể thu tiền!");
            }
            List<Map<String, Object>> paidCnt = queryList(conn, "SELECT COUNT(*) AS cnt FROM payments WHERE order_id = ? AND status = 'SUCCESS'", orderId);
            int existingSuccess = ((Number) paidCnt.get(0).get("cnt")).intValue();
            if ("PAID".equalsIgnoreCase(paySt) || existingSuccess > 0) {
                return errRow("UC127", "DUPLICATE", "Đơn " + o.get("order_code") + " đã thanh toán (" + paySt + "), không cho phép thanh toán trùng!");
            }
            if (amount < totalAmt) {
                return errRow("UC127", "INVALID", String.format("Số tiền thu (%,.0f đ) nhỏ hơn tổng tiền đơn hàng (%,.0f đ)!", amount, totalAmt));
            }
            String txRef = "CASH-POS-" + orderId + "-" + (System.currentTimeMillis() % 10000);
            execUpdate(conn,
                    "INSERT INTO payments (order_id, method_id, transaction_ref, amount, status, paid_at) "
                            + "SELECT ?, method_id, ?, ?, 'SUCCESS', GETDATE() FROM payment_methods WHERE method_code = 'CASH'",
                    orderId, txRef, totalAmt);
            execUpdate(conn,
                    "UPDATE orders SET payment_status = 'PAID', status = CASE WHEN status = 'PENDING' THEN 'COMPLETED' ELSE status END, updated_at = GETDATE() WHERE order_id = ?",
                    orderId);
            execUpdate(conn,
                    "INSERT INTO order_status_histories (order_id, old_status, new_status, changed_by, note) VALUES (?, ?, 'COMPLETED', ?, ?)",
                    orderId, ordSt, sessionUser(req), "Thu tiền mặt tại quầy POS (" + txRef + ")");

            List<Map<String, Object>> details = queryList(conn,
                    "SELECT TOP 1 p.payment_id, o.order_code, pm.method_code, p.transaction_ref, p.amount, "
                            + "CAST(? AS DECIMAL(18,0)) AS cash_received, CAST(? AS DECIMAL(18,0)) AS change_due, p.status, p.paid_at "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id "
                            + "WHERE p.transaction_ref = ? ORDER BY p.payment_id DESC",
                    amount, Math.max(0, amount - totalAmt), txRef);
            return details.isEmpty() ? wrapAffected("UC127", 1, "Đã thu tiền mặt đơn " + o.get("order_code"), "") : details;
        }
    }

    // UC128: Tinh tien thoi tu dong - chan nhap am
    private static List<Map<String, Object>> handleUc128CalcChange(HttpServletRequest req) throws SQLException {
        long orderId = numLong(req, "orderId", 0);
        double cash = numDouble(req, "cashReceived", -1);
        if (cash <= 0) return errRow("UC128", "INVALID", "Số tiền khách đưa phải lớn hơn 0 (không được nhập âm)!");
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> rows = queryList(conn,
                    "SELECT order_code, CAST(total_amount AS DECIMAL(18,0)) AS total_amount, "
                            + "CAST(? AS DECIMAL(18,0)) AS cash_received, "
                            + "CAST(? - total_amount AS DECIMAL(18,0)) AS change_due, "
                            + "CASE WHEN ? >= total_amount THEN N'Đủ tiền thanh toán' ELSE N'Khách đưa chưa đủ tiền đơn hàng' END AS ghiChu "
                            + "FROM orders WHERE order_id = ?",
                    cash, cash, cash, orderId);
            return rows.isEmpty() ? errRow("UC128", "INVALID", "Không tìm thấy đơn hàng #" + orderId) : rows;
        }
    }

    // UC130: Xac nhan thanh toan VietQR - kem bill chi tiet
    private static List<Map<String, Object>> handleUc130ConfirmQr(HttpServletRequest req) throws SQLException {
        long paymentId = numLong(req, "paymentId", 0);
        if (paymentId <= 0) return errRow("UC130", "INVALID", "Vui lòng chọn giao dịch QR hợp lệ!");
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> existing = queryList(conn,
                    "SELECT p.payment_id, p.order_id, p.status, o.order_code FROM payments p JOIN orders o ON p.order_id = o.order_id WHERE p.payment_id = ?",
                    paymentId);
            if (existing.isEmpty()) return errRow("UC130", "INVALID", "Không tìm thấy giao dịch #" + paymentId);
            Map<String, Object> pRow = existing.get(0);
            if ("FAILED".equalsIgnoreCase(String.valueOf(pRow.get("status")))
                    || "REFUNDED".equalsIgnoreCase(String.valueOf(pRow.get("status")))) {
                return errRow("UC130", "INVALID", "Không thể xác nhận giao dịch đang ở trạng thái " + pRow.get("status"));
            }
            long oid = ((Number) pRow.get("order_id")).longValue();
            execUpdate(conn, "UPDATE payments SET status = 'SUCCESS', paid_at = ISNULL(paid_at, GETDATE()) WHERE payment_id = ?", paymentId);
            execUpdate(conn, "UPDATE orders SET payment_status = 'PAID', status = CASE WHEN status = 'PENDING' THEN 'CONFIRMED' ELSE status END, updated_at = GETDATE() WHERE order_id = ?", oid);
            execUpdate(conn, "IF NOT EXISTS (SELECT 1 FROM payment_transactions WHERE payment_id = ?) "
                    + "INSERT INTO payment_transactions (payment_id, gateway, gateway_txn_no, response_code, amount) "
                    + "SELECT payment_id, 'VIETQR', ISNULL(NULLIF(transaction_ref,''), 'QR-' + CAST(payment_id AS VARCHAR(20))), '00', amount FROM payments WHERE payment_id = ?",
                    paymentId, paymentId);
            return queryList(conn,
                    "SELECT p.payment_id, o.order_code, pm.method_name, p.transaction_ref, p.amount, p.status, o.payment_status, p.paid_at "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id "
                            + "WHERE p.payment_id = ?",
                    paymentId);
        }
    }

    // UC131: Quet the POS - chan nhap trung don da PAID, chan bo trong ma chuan chi, chan so am
    private static List<Map<String, Object>> handleUc131CardPay(HttpServletRequest req) throws SQLException {
        long orderId = numLong(req, "orderId", 0);
        double amount = numDouble(req, "amount", -1);
        String txRef = str(req, "txRef", "");
        if (orderId <= 0) return errRow("UC131", "INVALID", "Vui lòng chọn đơn hàng hợp lệ!");
        if (amount <= 0) return errRow("UC131", "INVALID", "Số tiền quẹt thẻ phải lớn hơn 0 (không được nhập âm)!");
        if (txRef.isEmpty()) return errRow("UC131", "INVALID", "Mã chuẩn chi thẻ (txRef) không được bỏ trống!");

        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> ords = queryList(conn,
                    "SELECT order_id, order_code, status, payment_status, CAST(total_amount AS DECIMAL(18,0)) AS total_amount FROM orders WHERE order_id = ?", orderId);
            if (ords.isEmpty()) return errRow("UC131", "INVALID", "Không tìm thấy đơn hàng #" + orderId);
            Map<String, Object> o = ords.get(0);
            if ("PAID".equalsIgnoreCase(String.valueOf(o.get("payment_status")))
                    || ((Number) queryList(conn, "SELECT COUNT(*) AS cnt FROM payments WHERE order_id = ? AND status = 'SUCCESS'", orderId).get(0).get("cnt")).intValue() > 0) {
                return errRow("UC131", "DUPLICATE", "Đơn " + o.get("order_code") + " đã thanh toán rồi, không thể quẹt thẻ đè dữ liệu!");
            }
            if (((Number) queryList(conn, "SELECT COUNT(*) AS cnt FROM payments WHERE transaction_ref = ?", txRef).get(0).get("cnt")).intValue() > 0) {
                return errRow("UC131", "DUPLICATE", "Mã chuẩn chi '" + txRef + "' đã tồn tại trên giao dịch khác!");
            }
            double totalAmt = ((Number) o.get("total_amount")).doubleValue();
            if (amount < totalAmt) {
                return errRow("UC131", "INVALID", String.format("Số tiền quẹt thẻ (%,.0f đ) nhỏ hơn tổng đơn (%,.0f đ)!", amount, totalAmt));
            }
            execUpdate(conn,
                    "INSERT INTO payments (order_id, method_id, transaction_ref, amount, status, paid_at) "
                            + "SELECT ?, method_id, ?, ?, 'SUCCESS', GETDATE() FROM payment_methods WHERE method_code = 'CREDIT_CARD'",
                    orderId, txRef, totalAmt);
            execUpdate(conn,
                    "UPDATE orders SET payment_status = 'PAID', status = CASE WHEN status = 'PENDING' THEN 'COMPLETED' ELSE status END, updated_at = GETDATE() WHERE order_id = ?",
                    orderId);
            return queryList(conn,
                    "SELECT TOP 1 p.payment_id, o.order_code, pm.method_name, p.transaction_ref, p.amount, p.status, o.payment_status, p.paid_at "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id "
                            + "WHERE p.transaction_ref = ? ORDER BY p.payment_id DESC",
                    txRef);
        }
    }

    // UC132: Ghi nhan ma tham chieu - chan rong, chan ghi de tien mat
    private static List<Map<String, Object>> handleUc132UpdateTxRef(HttpServletRequest req) throws SQLException {
        long paymentId = numLong(req, "paymentId", 0);
        String txRef = str(req, "txRef", "");
        if (paymentId <= 0) return errRow("UC132", "INVALID", "Vui lòng chọn giao dịch!");
        if (txRef.isEmpty()) return errRow("UC132", "INVALID", "Mã tham chiếu ngân hàng không được để trống!");

        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> rows = queryList(conn,
                    "SELECT p.payment_id, pm.method_code, pm.is_online, p.status, p.transaction_ref FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.payment_id = ?",
                    paymentId);
            if (rows.isEmpty()) return errRow("UC132", "INVALID", "Không tìm thấy giao dịch #" + paymentId);
            Map<String, Object> cur = rows.get(0);
            String mc = String.valueOf(cur.get("method_code"));
            if ("CASH".equalsIgnoreCase(mc) || "COD".equalsIgnoreCase(mc)) {
                return errRow("UC132", "INVALID", "Giao dịch tiền mặt/COD (#" + paymentId + ") không cho phép ghi đè bằng mã tham chiếu ngân hàng!");
            }
            execUpdate(conn, "UPDATE payments SET transaction_ref = ? WHERE payment_id = ?", txRef, paymentId);
            return queryList(conn,
                    "SELECT p.payment_id, o.order_code, pm.method_name, p.transaction_ref, p.amount, p.status, p.paid_at "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.payment_id = ?",
                    paymentId);
        }
    }

    // UC136: Cap nhat trang thai thanh toan khi tra soat + tra bang doi chieu
    private static List<Map<String, Object>> handleUc136UpdatePaymentStatus(HttpServletRequest req) throws SQLException {
        long paymentId = numLong(req, "paymentId", 0);
        String newSt = str(req, "payStatus", "FAILED").toUpperCase();
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> rows = queryList(conn, "SELECT payment_id, order_id FROM payments WHERE payment_id = ?", paymentId);
            if (rows.isEmpty()) return errRow("UC136", "INVALID", "Không tìm thấy giao dịch #" + paymentId);
            long orderId = ((Number) rows.get(0).get("order_id")).longValue();
            execUpdate(conn, "UPDATE payments SET status = ? WHERE payment_id = ?", newSt, paymentId);
            String ordPaySt = "SUCCESS".equals(newSt) ? "PAID" : ("REFUNDED".equals(newSt) ? "REFUNDED" : "UNPAID");
            execUpdate(conn, "UPDATE orders SET payment_status = ?, updated_at = GETDATE() WHERE order_id = ?", ordPaySt, orderId);
            return queryList(conn,
                    "SELECT p.payment_id, o.order_code, pm.method_name, p.amount, p.status, o.payment_status, p.paid_at "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.payment_id = ?",
                    paymentId);
        }
    }

    // UC137: Thong ke tien mat trong ngay kem chi tiet thoi gian
    private static List<Map<String, Object>> handleUc137DailyCashStats(HttpServletRequest req) throws SQLException {
        String st = str(req, "payStatus", "SUCCESS").toUpperCase();
        String dateScope = str(req, "dateScope", "TODAY").toUpperCase();
        String dateFilter = "ALL".equals(dateScope) ? "" : " AND CAST(ISNULL(p.paid_at, o.ordered_at) AS DATE) = CAST(GETDATE() AS DATE) ";
        try (Connection conn = DBConnection.getConnection()) {
            return queryList(conn,
                    "SELECT CONVERT(VARCHAR(10), GETDATE(), 103) AS stat_date_label, "
                            + "COUNT(*) AS total_cash_trans, ISNULL(SUM(p.amount), 0) AS total_cash_revenue, "
                            + "ISNULL(CONVERT(VARCHAR(16), MIN(p.paid_at), 120), '-') AS start_time, "
                            + "ISNULL(CONVERT(VARCHAR(16), MAX(p.paid_at), 120), '-') AS end_time "
                            + "FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id "
                            + "JOIN orders o ON p.order_id = o.order_id "
                            + "WHERE pm.method_code IN ('CASH', 'COD') AND p.status = ?" + dateFilter,
                    st);
        }
    }

    // UC138: Thong ke chuyen khoan VietQR trong ngay kem chi tiet thoi gian
    private static List<Map<String, Object>> handleUc138DailyQrStats(HttpServletRequest req) throws SQLException {
        String st = str(req, "payStatus", "SUCCESS").toUpperCase();
        String dateScope = str(req, "dateScope", "TODAY").toUpperCase();
        String dateFilter = "ALL".equals(dateScope) ? "" : " AND CAST(ISNULL(p.paid_at, o.ordered_at) AS DATE) = CAST(GETDATE() AS DATE) ";
        try (Connection conn = DBConnection.getConnection()) {
            return queryList(conn,
                    "SELECT CONVERT(VARCHAR(10), GETDATE(), 103) AS stat_date_label, "
                            + "COUNT(*) AS total_qr_trans, ISNULL(SUM(p.amount), 0) AS total_qr_revenue, "
                            + "ISNULL(CONVERT(VARCHAR(16), MIN(p.paid_at), 120), '-') AS start_time, "
                            + "ISNULL(CONVERT(VARCHAR(16), MAX(p.paid_at), 120), '-') AS end_time "
                            + "FROM payments p JOIN payment_methods pm ON p.method_id = pm.method_id "
                            + "JOIN orders o ON p.order_id = o.order_id "
                            + "WHERE pm.method_code IN ('VNPAY', 'VIETQR', 'MOMO') AND p.status = ?" + dateFilter,
                    st);
        }
    }

    // UC140: Huy giao dich thanh toan khi giao dich that bai / dang cho
    private static List<Map<String, Object>> handleUc140CancelPendingPayment(HttpServletRequest req) throws SQLException {
        long paymentId = numLong(req, "paymentId", 0);
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> curList = queryList(conn,
                    "SELECT p.payment_id, p.order_id, p.status, o.order_code FROM payments p JOIN orders o ON p.order_id = o.order_id WHERE p.payment_id = ?",
                    paymentId);
            if (curList.isEmpty()) return errRow("UC140", "INVALID", "Không tìm thấy giao dịch #" + paymentId);
            String curSt = String.valueOf(curList.get(0).get("status"));
            if (!"PENDING".equalsIgnoreCase(curSt)) {
                return errRow("UC140", "INVALID", "Chỉ có thể hủy giao dịch đang ở trạng thái PENDING (giao dịch #" + paymentId + " đang là " + curSt + ")!");
            }
            execUpdate(conn, "UPDATE payments SET status = 'FAILED' WHERE payment_id = ? AND status = 'PENDING'", paymentId);
            return queryList(conn,
                    "SELECT p.payment_id, o.order_code, pm.method_name, p.transaction_ref, p.amount, p.status, o.payment_status "
                            + "FROM payments p JOIN orders o ON p.order_id = o.order_id JOIN payment_methods pm ON p.method_id = pm.method_id WHERE p.payment_id = ?",
                    paymentId);
        }
    }

    // UC143 & UC144: Tiep nhan phieu doi / tra hang - ma tu sinh, chan bo trong ly do, tra bang chi tiet
    private static List<Map<String, Object>> handleUc143_144CreateReturn(String code, HttpServletRequest req) throws SQLException {
        long orderId = numLong(req, "orderId", 0);
        int customerId = numInt(req, "customerId", 0);
        String reason = str(req, "reason", "");
        if (orderId <= 0 || customerId <= 0) return errRow(code, "INVALID", "Vui lòng chọn Đơn hàng và Khách hàng hợp lệ!");
        if (reason.isEmpty()) return errRow(code, "INVALID", "Lý do đổi/trả hàng không được để trống!");

        String reqType = "UC143".equals(code) ? "EXCHANGE" : "RETURN";
        String initSt = "UC143".equals(code) ? "APPROVED" : "PENDING";
        String autoRetCode = "RET-" + (System.currentTimeMillis() % 100000000L);
        try (Connection conn = DBConnection.getConnection()) {
            execUpdate(conn,
                    "INSERT INTO return_requests (return_code, order_id, customer_id, request_type, reason, status, handled_by) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    autoRetCode, orderId, customerId, reqType, reason, initSt, sessionUser(req));
            return queryList(conn,
                    "SELECT rr.return_id, rr.return_code, o.order_code, c.full_name, rr.request_type, rr.reason, rr.status, rr.created_at "
                            + "FROM return_requests rr JOIN orders o ON rr.order_id = o.order_id JOIN customers c ON rr.customer_id = c.customer_id "
                            + "WHERE rr.return_code = ?",
                    autoRetCode);
        }
    }

    // UC145: Them chi tiet san pham doi tra - chan so am / 0
    private static List<Map<String, Object>> handleUc145AddReturnItem(HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        int variantId = numInt(req, "variantId", 0);
        int qty = numInt(req, "quantity", 0);
        if (returnId <= 0 || variantId <= 0) return errRow("UC145", "INVALID", "Vui lòng chọn Phiếu đổi trả và Biến thể!");
        if (qty <= 0) return errRow("UC145", "INVALID", "Số lượng đổi trả phải lớn hơn 0 (không được nhập âm)!");

        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> ret = queryList(conn, "SELECT return_id, order_id FROM return_requests WHERE return_id = ?", returnId);
            if (ret.isEmpty()) return errRow("UC145", "INVALID", "Không tìm thấy phiếu đổi trả #" + returnId);
            long oid = ((Number) ret.get(0).get("order_id")).longValue();
            List<Map<String, Object>> oi = queryList(conn, "SELECT TOP 1 order_item_id FROM order_items WHERE order_id = ? ORDER BY order_item_id ASC", oid);
            if (oi.isEmpty()) oi = queryList(conn, "SELECT TOP 1 order_item_id FROM order_items ORDER BY order_item_id ASC");
            if (oi.isEmpty()) return errRow("UC145", "INVALID", "Đơn hàng chưa có chi tiết sản phẩm!");
            long oiId = ((Number) oi.get(0).get("order_item_id")).longValue();

            execUpdate(conn,
                    "INSERT INTO return_request_items (return_id, order_item_id, quantity, exchange_variant_id, condition_note) VALUES (?, ?, ?, ?, N'Còn nguyên tem mác')",
                    returnId, oiId, qty, variantId);
            return queryList(conn,
                    "SELECT TOP 1 rri.return_item_id, rr.return_code, pv.sku AS new_sku, rri.quantity, rri.condition_note "
                            + "FROM return_request_items rri JOIN return_requests rr ON rri.return_id = rr.return_id "
                            + "JOIN product_variants pv ON rri.exchange_variant_id = pv.variant_id "
                            + "WHERE rri.return_id = ? ORDER BY rri.return_item_id DESC",
                    returnId);
        }
    }

    // UC148: Tinh tien bu tru - chan so luong am trong du lieu
    private static List<Map<String, Object>> handleUc148CalcExchangeDiff(HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> rows = queryList(conn,
                    "SELECT rri.return_item_id, ABS(rri.quantity) AS quantity, oi.unit_price AS old_price, pv.price AS new_price, "
                            + "(pv.price - oi.unit_price) * ABS(rri.quantity) AS price_diff "
                            + "FROM return_request_items rri JOIN order_items oi ON rri.order_item_id = oi.order_item_id "
                            + "JOIN product_variants pv ON rri.exchange_variant_id = pv.variant_id WHERE rri.return_id = ?",
                    returnId);
            return rows.isEmpty() ? errRow("UC148", "INVALID", "Phiếu đổi #" + returnId + " chưa có sản phẩm chi tiết!") : rows;
        }
    }

    // UC150 & UC151: Duyet / Tu choi phieu doi tra + tra bang chi tiet doi chieu
    private static List<Map<String, Object>> handleUc150_151ReviewReturn(String code, HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        String reason = str(req, "reason", "");
        if ("UC151".equals(code) && reason.isEmpty()) {
            return errRow("UC151", "INVALID", "Lý do từ chối không được để trống!");
        }
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC150".equals(code)) {
                execUpdate(conn, "UPDATE return_requests SET status = 'APPROVED', updated_at = GETDATE() WHERE return_id = ?", returnId);
            } else {
                execUpdate(conn, "UPDATE return_requests SET status = 'REJECTED', reason = ?, updated_at = GETDATE() WHERE return_id = ?", reason, returnId);
            }
            List<Map<String, Object>> rows = queryList(conn,
                    "SELECT rr.return_id, rr.return_code, o.order_code, c.full_name, rr.request_type, rr.status, rr.reason, rr.updated_at "
                            + "FROM return_requests rr JOIN orders o ON rr.order_id = o.order_id JOIN customers c ON rr.customer_id = c.customer_id "
                            + "WHERE rr.return_id = ?",
                    returnId);
            return rows.isEmpty() ? errRow(code, "INVALID", "Không tìm thấy phiếu đổi trả #" + returnId) : rows;
        }
    }

    // UC152 & UC153: Nhap/xuat kho doi tra - chong bam chay trung nhieu lan cho cung 1 phieu
    private static List<Map<String, Object>> handleUc152_153SyncReturnInventory(String code, HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        String refType = "UC152".equals(code) ? "RETURN_IN" : "RETURN_OUT";
        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> dup = queryList(conn,
                    "SELECT COUNT(*) AS cnt FROM inventory_logs WHERE reference_type = ? AND reference_id = ?",
                    refType, returnId);
            if (((Number) dup.get(0).get("cnt")).intValue() > 0) {
                return errRow(code, "DUPLICATE", "Phiếu đổi trả #" + returnId + " đã thực hiện cập nhật kho (" + refType + ") trước đó, không cho phép chạy trùng!");
            }
            if ("UC152".equals(code)) {
                execUpdate(conn,
                        "UPDATE inv SET inv.stock_quantity = inv.stock_quantity + ABS(rri.quantity), inv.updated_at = GETDATE() "
                                + "FROM inventories inv JOIN order_items oi ON inv.variant_id = oi.variant_id "
                                + "JOIN return_request_items rri ON oi.order_item_id = rri.order_item_id WHERE rri.return_id = ?",
                        returnId);
                execUpdate(conn,
                        "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason) "
                                + "SELECT oi.variant_id, (SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id), 'RETURN', ABS(rri.quantity), 'RETURN_IN', ?, N'Nhập kho sản phẩm khách trả' "
                                + "FROM return_request_items rri JOIN order_items oi ON rri.order_item_id = oi.order_item_id WHERE rri.return_id = ?",
                        returnId, returnId);
                return queryList(conn,
                        "SELECT oi.variant_id, pv.sku, p.product_name, inv.stock_quantity, inv.updated_at "
                                + "FROM return_request_items rri JOIN order_items oi ON rri.order_item_id = oi.order_item_id "
                                + "JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id "
                                + "JOIN inventories inv ON pv.variant_id = inv.variant_id WHERE rri.return_id = ?",
                        returnId);
            } else {
                execUpdate(conn,
                        "UPDATE inv SET inv.stock_quantity = CASE WHEN inv.stock_quantity >= ABS(rri.quantity) THEN inv.stock_quantity - ABS(rri.quantity) ELSE inv.stock_quantity END, inv.updated_at = GETDATE() "
                                + "FROM inventories inv JOIN return_request_items rri ON inv.variant_id = rri.exchange_variant_id WHERE rri.return_id = ?",
                        returnId);
                execUpdate(conn,
                        "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason) "
                                + "SELECT rri.exchange_variant_id, (SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id), 'SALE', -ABS(rri.quantity), 'RETURN_OUT', ?, N'Xuất kho sản phẩm mới đổi cho khách' "
                                + "FROM return_request_items rri WHERE rri.return_id = ? AND rri.exchange_variant_id IS NOT NULL",
                        returnId, returnId);
                return queryList(conn,
                        "SELECT pv.variant_id, pv.sku, p.product_name, inv.stock_quantity, inv.updated_at "
                                + "FROM return_request_items rri JOIN product_variants pv ON rri.exchange_variant_id = pv.variant_id "
                                + "JOIN products p ON pv.product_id = p.product_id JOIN inventories inv ON pv.variant_id = inv.variant_id WHERE rri.return_id = ?",
                        returnId);
            }
        }
    }

    // UC154: Tao giao dich hoan tien - chan nhap am, chan bo trang, chong hoan tien trung
    private static List<Map<String, Object>> handleUc154CreateRefund(HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        double amount = numDouble(req, "amount", -1);
        String method = str(req, "method", "BANK_TRANSFER");
        if (returnId <= 0) return errRow("UC154", "INVALID", "Vui lòng chọn Phiếu hoàn tiền!");
        if (amount <= 0) return errRow("UC154", "INVALID", "Số tiền hoàn phải lớn hơn 0 (không được nhập âm hoặc để trống)!");

        try (Connection conn = DBConnection.getConnection()) {
            List<Map<String, Object>> dup = queryList(conn, "SELECT COUNT(*) AS cnt FROM refunds WHERE return_id = ? AND status = 'COMPLETED'", returnId);
            if (((Number) dup.get(0).get("cnt")).intValue() > 0) {
                return errRow("UC154", "DUPLICATE", "Phiếu #" + returnId + " đã có giao dịch hoàn tiền COMPLETED trước đó!");
            }
            execUpdate(conn,
                    "INSERT INTO refunds (order_id, return_id, payment_id, amount, refund_method, status, processed_at) "
                            + "VALUES ((SELECT TOP 1 order_id FROM return_requests WHERE return_id = ?), ?, (SELECT TOP 1 payment_id FROM payments ORDER BY payment_id), ?, ?, 'COMPLETED', GETDATE())",
                    returnId, returnId, amount, method);
            return queryList(conn,
                    "SELECT TOP 1 r.refund_id, rr.return_code, o.order_code, r.amount, r.refund_method, r.status, r.processed_at "
                            + "FROM refunds r JOIN return_requests rr ON r.return_id = rr.return_id JOIN orders o ON r.order_id = o.order_id "
                            + "WHERE r.return_id = ? ORDER BY r.refund_id DESC",
                    returnId);
        }
    }

    // UC155: Hoan tat phieu hoan tien + tra bang doi chieu
    private static List<Map<String, Object>> handleUc155CompleteRefund(HttpServletRequest req) throws SQLException {
        int returnId = numInt(req, "returnId", 0);
        try (Connection conn = DBConnection.getConnection()) {
            execUpdate(conn, "UPDATE return_requests SET status = 'COMPLETED', updated_at = GETDATE() WHERE return_id = ?", returnId);
            execUpdate(conn, "UPDATE refunds SET status = 'COMPLETED', processed_at = ISNULL(processed_at, GETDATE()) WHERE return_id = ?", returnId);
            return queryList(conn,
                    "SELECT rr.return_id, rr.return_code, o.order_code, rr.status, ISNULL(r.amount, 0) AS amount, ISNULL(r.refund_method, '-') AS refund_method, rr.updated_at "
                            + "FROM return_requests rr JOIN orders o ON rr.order_id = o.order_id LEFT JOIN refunds r ON rr.return_id = r.return_id "
                            + "WHERE rr.return_id = ?",
                    returnId);
        }
    }

    // UC160 & UC161: Hoan canh dien do - auto sinh ma, formal_level 1..5, tra bang chi tiet
    private static List<Map<String, Object>> handleUc160_161Occasion(String code, HttpServletRequest req) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC160".equals(code)) {
                String occName = str(req, "occName", "");
                int formal = numInt(req, "formalLevel", 2);
                String season = str(req, "season", "SPRING_SUMMER");
                if (occName.isEmpty()) return errRow(code, "INVALID", "Tên hoàn cảnh không được bỏ trống!");
                if (formal < 1 || formal > 5) return errRow(code, "INVALID", "Độ trang trọng phải từ 1 đến 5!");
                String autoCode = "OCC-" + (System.currentTimeMillis() % 1000000L);
                execUpdate(conn,
                        "INSERT INTO occasions (occasion_code, occasion_name, formal_level, season, weather_condition) VALUES (?, ?, ?, ?, 'WARM')",
                        autoCode, occName, formal, season);
                return queryList(conn, "SELECT occasion_id, occasion_code, occasion_name, formal_level, season, weather_condition FROM occasions WHERE occasion_code = ?", autoCode);
            } else {
                int occasionId = numInt(req, "occasionId", 0);
                String occName = str(req, "occName", "");
                int formal = numInt(req, "formalLevel", 5);
                if (occName.isEmpty()) return errRow(code, "INVALID", "Tên hoàn cảnh mới không được bỏ trống!");
                if (formal < 1 || formal > 5) return errRow(code, "INVALID", "Độ trang trọng phải từ 1 đến 5!");
                execUpdate(conn, "UPDATE occasions SET occasion_name = ?, formal_level = ? WHERE occasion_id = ?", occName, formal, occasionId);
                return queryList(conn, "SELECT occasion_id, occasion_code, occasion_name, formal_level, season, weather_condition FROM occasions WHERE occasion_id = ?", occasionId);
            }
        }
    }

    // UC162: Xoa hoan canh + tra ket qua chi tiet
    private static List<Map<String, Object>> handleUc162DeleteOccasion(HttpServletRequest req) throws SQLException {
        int occasionId = numInt(req, "occasionId", 0);
        try (Connection conn = DBConnection.getConnection()) {
            int used = ((Number) queryList(conn, "SELECT (SELECT COUNT(*) FROM outfits WHERE occasion_id = ?) + (SELECT COUNT(*) FROM outfit_recommendation_logs WHERE occasion_id = ?) AS cnt", occasionId, occasionId).get(0).get("cnt")).intValue();
            if (used > 0) {
                return errRow("UC162", "INVALID", "Hoàn cảnh #" + occasionId + " đang được sử dụng bởi " + used + " bộ phối đồ / nhật ký, không thể xóa!");
            }
            execUpdate(conn, "DELETE FROM occasions WHERE occasion_id = ?", occasionId);
            return queryList(conn, "SELECT occasion_id, occasion_code, occasion_name, formal_level, season FROM occasions ORDER BY formal_level ASC");
        }
    }

    // UC164, UC167, UC168, UC170: Outfit CRUD + upload file + bang chi tiet
    private static List<Map<String, Object>> handleOutfitWrite(String code, HttpServletRequest req) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC164".equals(code)) {
                String outfitName = str(req, "outfitName", "");
                if (outfitName.isEmpty()) return errRow(code, "INVALID", "Tên bộ phối đồ không được bỏ trống!");
                int occId = numInt(req, "occasionId", 1);
                String style = str(req, "styleType", "SMART_CASUAL");
                int bsId = numInt(req, "bodyShapeId", 1);
                String autoCode = "OUTFIT-" + (System.currentTimeMillis() % 100000L);
                execUpdate(conn,
                        "INSERT INTO outfits (outfit_code, outfit_name, occasion_id, style_type, target_body_shape_id, description, is_active) VALUES (?, ?, ?, ?, ?, N'Set đồ phối chuẩn DUNA', 1)",
                        autoCode, outfitName, occId, style, bsId);
                return queryList(conn,
                        "SELECT o.outfit_id, o.outfit_code, o.outfit_name, occ.occasion_name, o.style_type, bs.shape_name "
                                + "FROM outfits o JOIN occasions occ ON o.occasion_id = occ.occasion_id LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id "
                                + "WHERE o.outfit_code = ?",
                        autoCode);
            } else if ("UC167".equals(code)) {
                int outfitId = numInt(req, "outfitId", 1);
                int bsId = numInt(req, "bodyShapeId", 2);
                String desc = str(req, "desc", "");
                if (desc.isEmpty()) return errRow(code, "INVALID", "Mô tả phối đồ không được bỏ trống!");
                execUpdate(conn, "UPDATE outfits SET target_body_shape_id = ?, description = ? WHERE outfit_id = ?", bsId, desc, outfitId);
                return queryList(conn,
                        "SELECT o.outfit_id, o.outfit_code, o.outfit_name, bs.shape_name, o.description FROM outfits o LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id WHERE o.outfit_id = ?",
                        outfitId);
            } else if ("UC168".equals(code)) {
                int outfitId = numInt(req, "outfitId", 1);
                String thumbUrl = com.duna.common.util.FileUploadUtil.saveUploadedFile(req, "thumbFile", "outfits");
                String bannerUrl = com.duna.common.util.FileUploadUtil.saveUploadedFile(req, "bannerFile", "outfits");
                if (thumbUrl == null || thumbUrl.isEmpty()) thumbUrl = str(req, "thumbUrl", "");
                if (bannerUrl == null || bannerUrl.isEmpty()) bannerUrl = str(req, "bannerUrl", "");
                if (thumbUrl.isEmpty() && bannerUrl.isEmpty()) {
                    return errRow(code, "INVALID", "Vui lòng chọn ít nhất 1 file ảnh đại diện hoặc banner để tải lên!");
                }
                if (thumbUrl.isEmpty()) thumbUrl = "/uploads/outfits/of1_thumb.jpg";
                if (bannerUrl.isEmpty()) bannerUrl = "/uploads/outfits/of1_banner.jpg";
                execUpdate(conn, "UPDATE outfits SET thumbnail_url = ?, banner_url = ? WHERE outfit_id = ?", thumbUrl, bannerUrl, outfitId);
                return queryList(conn, "SELECT outfit_id, outfit_code, outfit_name, thumbnail_url, banner_url FROM outfits WHERE outfit_id = ?", outfitId);
            } else {
                int outfitId = numInt(req, "outfitId", 0);
                execUpdate(conn, "DELETE FROM outfit_items WHERE outfit_id = ?", outfitId);
                execUpdate(conn, "DELETE FROM outfit_performance_analytics WHERE outfit_id = ?", outfitId);
                execUpdate(conn, "DELETE FROM user_saved_outfits WHERE outfit_id = ?", outfitId);
                execUpdate(conn, "DELETE FROM user_outfit_wishlists WHERE outfit_id = ?", outfitId);
                execUpdate(conn, "DELETE FROM outfits WHERE outfit_id = ?", outfitId);
                return queryList(conn, "SELECT outfit_id, outfit_code, outfit_name, style_type, is_active FROM outfits ORDER BY outfit_id DESC");
            }
        }
    }

    // UC165 & UC169: Them / xoa mon trong outfit + bang chi tiet
    private static List<Map<String, Object>> handleOutfitItemWrite(String code, HttpServletRequest req) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC165".equals(code)) {
                int outfitId = numInt(req, "outfitId", 1);
                int prodId = numInt(req, "productId", 1);
                String role = str(req, "itemRole", "Áo chính");
                execUpdate(conn, "INSERT INTO outfit_items (outfit_id, product_id, item_role, is_optional) VALUES (?, ?, ?, 0)", outfitId, prodId, role);
                return queryList(conn,
                        "SELECT oi.outfit_item_id, o.outfit_code, p.product_name, oi.item_role, oi.is_optional "
                                + "FROM outfit_items oi JOIN outfits o ON oi.outfit_id = o.outfit_id JOIN products p ON oi.product_id = p.product_id "
                                + "WHERE oi.outfit_id = ? ORDER BY oi.outfit_item_id DESC",
                        outfitId);
            } else {
                int itemId = numInt(req, "itemId", 0);
                execUpdate(conn, "DELETE FROM outfit_items WHERE outfit_item_id = ?", itemId);
                return queryList(conn,
                        "SELECT TOP 20 oi.outfit_item_id, o.outfit_code, p.product_name, oi.item_role "
                                + "FROM outfit_items oi JOIN outfits o ON oi.outfit_id = o.outfit_id JOIN products p ON oi.product_id = p.product_id ORDER BY oi.outfit_item_id DESC");
            }
        }
    }

    // UC172 & UC173: Voc dang nam - ma tu sinh, chong trung lap, bang chi tiet
    private static List<Map<String, Object>> handleBodyShapeWrite(String code, HttpServletRequest req) throws SQLException {
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC172".equals(code)) {
                String name = str(req, "shapeName", "");
                String desc = str(req, "desc", "");
                if (name.isEmpty()) return errRow(code, "INVALID", "Tên vóc dáng không được để trống!");
                List<Map<String, Object>> dup = queryList(conn, "SELECT COUNT(*) AS cnt FROM body_shapes WHERE shape_name = ?", name);
                if (((Number) dup.get(0).get("cnt")).intValue() > 0) {
                    return errRow(code, "DUPLICATE", "Vóc dáng '" + name + "' đã tồn tại!");
                }
                String autoCode = "SHAPE-" + (System.currentTimeMillis() % 100000L);
                execUpdate(conn, "INSERT INTO body_shapes (shape_code, shape_name, description) VALUES (?, ?, ?)", autoCode, name, desc);
                return queryList(conn, "SELECT body_shape_id, shape_code, shape_name, description FROM body_shapes WHERE shape_code = ?", autoCode);
            } else {
                int bsId = numInt(req, "bodyShapeId", 1);
                String desc = str(req, "desc", "");
                if (desc.isEmpty()) return errRow(code, "INVALID", "Mô tả mới không được bỏ trống!");
                List<Map<String, Object>> dup = queryList(conn, "SELECT COUNT(*) AS cnt FROM body_shapes WHERE description = ? AND body_shape_id <> ?", desc, bsId);
                if (((Number) dup.get(0).get("cnt")).intValue() > 0) {
                    return errRow(code, "DUPLICATE", "Mô tả này bị trùng với quy chuẩn vóc dáng khác!");
                }
                execUpdate(conn, "UPDATE body_shapes SET description = ? WHERE body_shape_id = ?", desc, bsId);
                return queryList(conn, "SELECT body_shape_id, shape_code, shape_name, description, styling_tip FROM body_shapes WHERE body_shape_id = ?", bsId);
            }
        }
    }

    // UC176, UC177, UC178: Quy tac phoi mau + bang chi tiet
    private static List<Map<String, Object>> handleColorRuleWrite(String code, HttpServletRequest req) throws SQLException {
        int ruleId = numInt(req, "ruleId", 1);
        try (Connection conn = DBConnection.getConnection()) {
            if ("UC176".equals(code)) {
                int score = numInt(req, "score", 4);
                if (score < 1 || score > 5) return errRow(code, "INVALID", "Điểm hài hòa phải từ 1 đến 5!");
                execUpdate(conn, "UPDATE color_matching_rules SET matching_harmony_score = ? WHERE rule_id = ?", score, ruleId);
            } else if ("UC177".equals(code)) {
                String note = str(req, "note", "");
                if (note.isEmpty()) return errRow(code, "INVALID", "Mẹo phối màu không được bỏ trống!");
                execUpdate(conn, "UPDATE color_matching_rules SET style_note = ? WHERE rule_id = ?", note, ruleId);
            } else {
                execUpdate(conn, "DELETE FROM color_matching_rules WHERE rule_id = ?", ruleId);
                return queryList(conn,
                        "SELECT cmr.rule_id, c1.color_name AS top_color, c2.color_name AS bottom_color, cmr.matching_harmony_score, cmr.style_note "
                                + "FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id JOIN colors c2 ON cmr.bottom_color_id = c2.color_id ORDER BY cmr.rule_id");
            }
            return queryList(conn,
                    "SELECT cmr.rule_id, c1.color_name AS top_color, c2.color_name AS bottom_color, cmr.matching_harmony_score, cmr.style_note "
                            + "FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id JOIN colors c2 ON cmr.bottom_color_id = c2.color_id WHERE cmr.rule_id = ?",
                    ruleId);
        }
    }
}
