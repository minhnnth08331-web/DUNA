package com.duna.tv3_le_minh_bach.service;

import com.duna.tv3_le_minh_bach.dao.LoyaltyPointDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M10 - Tich diem thuong & Danh sach qua (UC175 - UC181).
 * Tac gia: Le Minh Bach - TH08442
 */
public class LoyaltyEarnService {
    private final LoyaltyPointDAO loyaltyDAO = new LoyaltyPointDAO();

    public int createAccount(int customerId) {
        return loyaltyDAO.uc175_createLoyaltyAccount(customerId);
    }

    public Map<String, Object> getBalance(int customerId) {
        return loyaltyDAO.uc176_getLoyaltyBalance(customerId);
    }

    public int earnPoints(int accountId, long orderId, int points, String desc) {
        return loyaltyDAO.uc177_earnPoints(accountId, orderId, points, desc);
    }

    public int redeemPoints(int accountId, long orderId, int points, String desc) {
        return loyaltyDAO.uc178_redeemPointsForOrder(accountId, orderId, points, desc);
    }

    public int adjustPoints(int accountId, int delta, String reason) {
        return loyaltyDAO.uc179_adjustPoints(accountId, delta, reason);
    }

    public List<Map<String, Object>> listTransactions(int customerId, String typeFilter) {
        return loyaltyDAO.uc180_listLoyaltyTransactions(customerId, typeFilter);
    }

    public int expireOldPoints() {
        return loyaltyDAO.helper_expireOldPoints();
    }

    public List<Map<String, Object>> listRewards(String kw) {
        return loyaltyDAO.uc181_listRewards(kw);
    }
}
