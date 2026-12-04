package com.duna.tv3_le_minh_bach.service;

import com.duna.tv3_le_minh_bach.dao.PaymentDAO;
import com.duna.tv3_le_minh_bach.dao.RefundExportDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M06 (Hoan tien/Doi size) & M07 (Thanh toan & Doi soat COD) (UC126 - UC141).
 * Tac gia: Le Minh Bach - TH08442
 */
public class PaymentRefundService {
    private final RefundExportDAO refundExportDAO = new RefundExportDAO();
    private final PaymentDAO paymentDAO = new PaymentDAO();

    public long createRefund(long orderId, Integer returnId, Long paymentId, double amount, String method) {
        return refundExportDAO.uc126_createRefund(orderId, returnId, paymentId, amount, method);
    }

    public int completeRefund(int refundId) {
        return refundExportDAO.uc127_completeRefund(refundId);
    }

    public int processSizeExchange(int returnId, int warehouseId) {
        return refundExportDAO.uc128_processSizeExchange(returnId, warehouseId);
    }

    public int autoCancelUnpaidOrders() {
        return refundExportDAO.uc129_autoCancelUnpaidOnlineOrders();
    }

    public int autoCompleteDeliveredOrders() {
        return refundExportDAO.helper_autoCompleteDeliveredOrders();
    }

    public List<Map<String, Object>> getOrderStatsByStatus() {
        return refundExportDAO.uc130_getOrderStatsByStatus();
    }

    public List<Map<String, Object>> getOrdersForExport(String fromDate, String toDate) {
        return refundExportDAO.uc131_getOrdersForExport(fromDate, toDate);
    }

    public List<Map<String, Object>> listPaymentMethods(String keyword) {
        return paymentDAO.uc132_listPaymentMethods(keyword);
    }

    public int addPaymentMethod(String code, String name, boolean online, int order) {
        return paymentDAO.uc133_addPaymentMethod(code.toUpperCase(), name, online, order);
    }

    public int togglePaymentMethod(int methodId) {
        return paymentDAO.helper_togglePaymentMethod(methodId);
    }

    public long createCodPayment(long orderId, double amount) {
        return paymentDAO.uc134_createCodPayment(orderId, amount);
    }

    public long createOnlinePayment(long orderId, String methodCode, double amount, String txnRef) {
        return paymentDAO.uc135_137_createOnlinePayment(orderId, methodCode.toUpperCase(), amount, txnRef);
    }

    public int handleIpnSuccess(String txnRef, String gateway, String gatewayTxnNo, double amount) {
        return paymentDAO.uc136_handlePaymentIpnSuccess(txnRef, gateway, gatewayTxnNo, amount);
    }

    public int markPaymentFailed(long paymentId, String gateway, String code, double amount) {
        return paymentDAO.helper_markPaymentFailed(paymentId, gateway, code, amount);
    }

    public List<Map<String, Object>> listTransactions(long orderId, String kw) {
        return paymentDAO.uc138_listPaymentTransactions(orderId, kw);
    }

    public int createCodReconciliation(int carrierId, String from, String to, int createdBy) {
        return paymentDAO.uc139_createCodReconciliation(carrierId, from, to, createdBy);
    }

    public int completeCodReconciliation(int reconciliationId) {
        return paymentDAO.uc140_completeCodReconciliation(reconciliationId);
    }

    public int refundOnlinePayment(long paymentId, String gateway, String refundTxnNo, double amount) {
        return paymentDAO.uc141_refundOnlinePayment(paymentId, gateway, refundTxnNo, amount);
    }

    public List<Map<String, Object>> listPayableOrders() {
        return paymentDAO.listPayableOrders();
    }

    public List<Map<String, Object>> getDailyReconciliationSummary() {
        return paymentDAO.getDailyReconciliationSummary();
    }

    public List<Map<String, Object>> filterTransactions(String kw, String methodCode, String payStatus) {
        return paymentDAO.uc133_135_filterTransactions(kw, methodCode, payStatus);
    }

    public int confirmPaymentSuccess(long paymentId) { return paymentDAO.uc130_confirmPaymentSuccess(paymentId); }
    public int updateTxRef(long paymentId, String txRef) { return paymentDAO.uc132_updateTxRef(paymentId, txRef); }
    public int updatePaymentStatus(long paymentId, String status) { return paymentDAO.uc136_140_updatePaymentStatus(paymentId, status); }
    public List<Map<String, Object>> listRefunds() { return paymentDAO.uc141_listRefunds(); }

    public Map<String, Object> processPosPayment(long orderId, String methodCode, double amountReceived, String txRef, int staffUserId) {
        return paymentDAO.processPosPayment(orderId, methodCode, amountReceived, txRef, staffUserId);
    }
}
