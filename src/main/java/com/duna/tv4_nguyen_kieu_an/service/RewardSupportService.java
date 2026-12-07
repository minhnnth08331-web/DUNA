package com.duna.tv4_nguyen_kieu_an.service;

import com.duna.tv4_nguyen_kieu_an.dao.LoyaltyRewardDAO;

/**
 * Service phan he M10 (Qua doi diem Loyalty).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class RewardSupportService {
    private final LoyaltyRewardDAO rewardDAO = new LoyaltyRewardDAO();

    public int addReward(String name, int pts, Integer voucherId, int stock) {
        return rewardDAO.uc182_addReward(name, pts, voucherId, stock);
    }

    public int redeemReward(int accountId, int rewardId, int cost) {
        return rewardDAO.uc183_redeemReward(accountId, rewardId, cost);
    }
}
