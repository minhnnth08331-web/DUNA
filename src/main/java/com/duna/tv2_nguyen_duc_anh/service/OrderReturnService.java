package com.duna.tv2_nguyen_duc_anh.service;

import com.duna.tv2_nguyen_duc_anh.dao.OrderDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M06 - Don hang & Hoa don (UC104 - UC121).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class OrderReturnService {
    private final OrderDAO orderDAO = new OrderDAO();

    public List<Map<String, Object>> listOrders(String keyword, int offset, int limit) {
        return orderDAO.uc104_listOrdersPaged(keyword, offset, limit);
    }

    public List<Map<String, Object>> searchOrders(String keyword) {
        return orderDAO.uc105_searchOrders(keyword);
    }

    public List<Map<String, Object>> filterOrders(String status, String channel, String from, String to, String kw) {
        return orderDAO.uc106_filterOrders(status, channel, from, to, kw);
    }

    public Map<String, Object> getOrderHeader(long orderId) {
        return orderDAO.uc107_getOrderHeader(orderId);
    }

    public List<Map<String, Object>> getOrderItems(long orderId) {
        return orderDAO.uc107_getOrderItems(orderId);
    }

    public List<Map<String, Object>> listCustomerOrders(int customerId, String kw) {
        return orderDAO.uc108_listCustomerOrders(customerId, kw);
    }

    public String nextOrderCode() {
        return orderDAO.uc109_generateNextOrderCode();
    }

    public long placeOrderFromCart(int customerId, int userId, String name, String phone, String addr,
                                   double subtotal, double shipFee, int cartId) {
        return orderDAO.uc110_placeOrderFromCart(nextOrderCode(), customerId, userId, name, phone, addr, subtotal, shipFee, cartId);
    }

    public long createPhoneOrder(int customerId, int staffId, String name, String phone, String addr,
                                 double subtotal, double shipFee, String note) {
        return orderDAO.uc111_createPhoneOrder(nextOrderCode(), customerId, staffId, name, phone, addr, subtotal, shipFee, note);
    }

    public int confirmOrder(long orderId, int staffId, String note) {
        return orderDAO.uc112_113_transitionOrderStatus(orderId, "PENDING", "CONFIRMED", staffId, note);
    }

    public int packOrder(long orderId, int staffId) {
        return orderDAO.uc112_113_transitionOrderStatus(orderId, "CONFIRMED", "PACKING", staffId, "Dang dong goi");
    }

    public int shipOrder(long orderId, int staffId) {
        return orderDAO.uc112_113_transitionOrderStatus(orderId, "CONFIRMED", "SHIPPING", staffId, "Da giao DVVC");
    }

    public int deliverOrder(long orderId, int staffId) {
        return orderDAO.uc114_markDelivered(orderId, staffId);
    }

    public int completeOrder(long orderId) {
        return orderDAO.uc115_completeOrder(orderId);
    }

    public int cancelOrder(long orderId, String reasonCode, String reasonDetail, int userId) {
        return orderDAO.uc116_cancelOrder(orderId, reasonCode, reasonDetail, userId);
    }

    public int addNote(long orderId, int userId, String content, boolean internal) {
        return orderDAO.uc117_addOrderNote(orderId, userId, content, internal);
    }

    public List<Map<String, Object>> listNotes(long orderId, String kw) {
        return orderDAO.helper_listOrderNotes(orderId, kw);
    }

    public int updateShippingAddress(long orderId, String name, String phone, String addr) {
        return orderDAO.helper_updateShippingAddress(orderId, name, phone, addr);
    }

    public List<Map<String, Object>> listStatusHistory(long orderId, String kw) {
        return orderDAO.uc118_listStatusHistory(orderId, kw);
    }

    public int issueInvoice(String invNo, long orderId, String buyer, String company, String tax, String addr) {
        return orderDAO.uc119_issueInvoice(invNo, orderId, buyer, company, tax, addr);
    }

    public List<Map<String, Object>> findInvoices(String query) {
        return orderDAO.uc120_findInvoices(query);
    }

    public int cancelInvoice(int invoiceId) {
        return orderDAO.uc121_cancelInvoice(invoiceId);
    }
}
