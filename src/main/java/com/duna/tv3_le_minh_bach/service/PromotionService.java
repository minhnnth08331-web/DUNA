package com.duna.tv3_le_minh_bach.service;

import com.duna.tv3_le_minh_bach.dao.PromotionVoucherDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M09 - Voucher, Khuyen mai & Flash Sale (UC158 - UC174).
 * Tac gia: Le Minh Bach - TH08442
 */
public class PromotionService {
    private final PromotionVoucherDAO promoDAO = new PromotionVoucherDAO();

    public List<Map<String, Object>> listVouchers(String kw) {
        return promoDAO.uc158_listVouchers(kw);
    }

    public int createVoucher(String code, String name, String type, double val, double maxD, double minOrd, int limit, int perUser, String start, String end) {
        return promoDAO.uc159_createVoucher(code.toUpperCase(), name, type, val, maxD, minOrd, limit, perUser, start, end);
    }

    public int updateVoucher(int id, double minOrd, String end, int limit) {
        return promoDAO.uc160_updateVoucher(id, minOrd, end, limit);
    }

    public int toggleVoucher(int id) {
        return promoDAO.uc161_toggleVoucher(id);
    }

    public int deleteVoucher(int id) {
        return promoDAO.helper_deleteVoucherIfUnused(id);
    }

    public Map<String, Object> validateVoucher(String code, double orderAmount, int userId) {
        return promoDAO.uc162_validateVoucher(code == null ? "" : code.toUpperCase(), orderAmount, userId);
    }

    public Map<String, Object> validateVoucherDetailed(String code, double orderAmount, Integer customerUserId) {
        return promoDAO.validateVoucherDetailed(code, orderAmount, customerUserId);
    }

    public List<Map<String, Object>> listClassicVouchers(String search, String giamGia, String trangThai) {
        return promoDAO.listClassicVouchers(search, giamGia, trangThai);
    }

    public int recordVoucherUsage(int voucherId, int userId, long orderId, double discount) {
        return promoDAO.uc163_recordVoucherUsage(voucherId, userId, orderId, discount);
    }

    public List<Map<String, Object>> getVoucherAnalytics() {
        return promoDAO.uc164_getVoucherAnalytics();
    }

    public List<Map<String, Object>> listPromotions(String kw) {
        return promoDAO.uc165_listActivePromotions(kw);
    }

    public int createPromotion(String name, String type, double val, String start, String end, String banner) {
        return promoDAO.uc166_createPromotion(name, type, val, start, end, banner);
    }

    public int assignProduct(int promoId, int productId) {
        return promoDAO.uc167_assignProductToPromotion(promoId, productId);
    }

    public int removeProduct(int promoId, int productId) {
        return promoDAO.helper_removeProductFromPromotion(promoId, productId);
    }

    public Map<String, Object> getPromoPrice(int productId) {
        return promoDAO.uc168_getProductPromoPrice(productId);
    }

    public int endPromotionEarly(int promoId) {
        return promoDAO.helper_endPromotionEarly(promoId);
    }

    public List<Map<String, Object>> listFlashSales(String kw) {
        return promoDAO.uc169_listFlashSales(kw);
    }

    public int createFlashSale(String title, String start, String end) {
        return promoDAO.uc170_createFlashSale(title, start, end);
    }

    public int addFlashSaleItem(int fsId, int varId, double price, int limit) {
        return promoDAO.uc171_addFlashSaleItem(fsId, varId, price, limit);
    }

    public int syncFlashSaleStatuses() {
        return promoDAO.uc172_syncFlashSaleStatuses();
    }

    public int incrementFlashSaleSold(int flashItemId) {
        return promoDAO.uc173_incrementFlashSaleSold(flashItemId);
    }

    public List<Map<String, Object>> listRunningFlashItems() {
        return promoDAO.uc174_listRunningFlashSaleItems();
    }

    public Map<String, Object> findBestVoucherForOrder(double subtotal, Integer customerId) {
        return promoDAO.findBestVoucherForOrder(subtotal, customerId);
    }

    public Map<String, Object> recheckVoucherBeforeCheckout(String voucherCode, double subtotal) {
        return promoDAO.recheckVoucherBeforeCheckout(voucherCode, subtotal);
    }
}
