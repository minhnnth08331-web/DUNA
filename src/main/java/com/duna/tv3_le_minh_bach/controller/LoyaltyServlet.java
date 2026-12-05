package com.duna.tv3_le_minh_bach.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.CustomerService;
import com.duna.tv3_le_minh_bach.service.LoyaltyEarnService;
import com.duna.tv4_nguyen_kieu_an.service.RewardSupportService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * Controller M10 - Khach hang VIP & Tich diem thuong Loyalty (UC209 - UC215).
 * Tac gia: Le Minh Bach - TH08442 (phoi hop TV4)
 */
@WebServlet(name = "LoyaltyServlet", urlPatterns = {"/loyalty"})
public class LoyaltyServlet extends BaseServlet {
    private final LoyaltyEarnService earnService = new LoyaltyEarnService();
    private final RewardSupportService rewardService = new RewardSupportService();
    private final CustomerService customerService = new CustomerService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC209").toUpperCase();
        int customerId = RequestUtil.getInt(req, "customerId", 0);
        String keyword = RequestUtil.getString(req, "keyword", "");

        if ("UC176".equalsIgnoreCase(uc)) {
            Map<String, Object> bal = earnService.getBalance(customerId > 0 ? customerId : 1);
            if (wantsJson(req)) {
                writeOkJson(resp, uc, "So du diem", bal);
                return;
            }
            req.setAttribute("balance", bal);
        }

        List<Map<String, Object>> rows;
        if ("UC181".equalsIgnoreCase(uc)) {
            rows = earnService.listRewards(keyword);
        } else if ("UC213".equalsIgnoreCase(uc) || "UC180".equalsIgnoreCase(uc)) {
            rows = customerService.listLoyaltyTransactions(customerId);
        } else {
            rows = customerService.listLoyaltyAccounts(keyword);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("customerList", customerService.listCustomerDropdown());
        req.setAttribute("loyaltyTxns", customerService.listLoyaltyTransactions(customerId));
        req.setAttribute("rewards", earnService.listRewards(""));
        req.setAttribute("selectedCustomerId", customerId);
        req.setAttribute("keyword", keyword);
        setResultRows(req, uc, "Hạng VIP & Tích điểm Loyalty (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv3_le_minh_bach/loyalty.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String returnUc = RequestUtil.getString(req, "returnUc", "UC209");
        int affected = 0;
        String msg = "Thao tác hoàn tất";

        if ("earnPoints".equals(action)) {
            returnUc = "UC211";
            int cid = RequestUtil.getInt(req, "customerId", 1);
            long amt = RequestUtil.getLong(req, "orderAmount", 650000);
            affected = customerService.earnLoyaltyByOrderAmount(cid, amt, "Tích điểm từ đơn hàng tại quầy DUNA");
            msg = affected > 0 ? "Đã tích lũy " + (amt / 10000) + " điểm thưởng (10K=1đ) (UC211)" : "Giá trị đơn chưa đủ 10.000đ";
        } else if ("redeemPoints".equals(action)) {
            returnUc = "UC212";
            int cid = RequestUtil.getInt(req, "customerId", 1);
            int pts = RequestUtil.getInt(req, "points", 100);
            String code = customerService.redeemPointsToVoucher(cid, pts);
            affected = code != null ? 1 : 0;
            msg = code != null ? "Đổi điểm thành công! Mã Voucher: " + code + " (UC212)" : "Số dư điểm không đủ để đổi Voucher";
        } else if ("adjustPoints".equals(action) || "adjust".equals(action)) {
            returnUc = "UC214";
            int cid = RequestUtil.getInt(req, "customerId", 1);
            int delta = RequestUtil.getInt(req, "delta", 50);
            String reason = RequestUtil.getString(req, "reason", "Điều chỉnh điểm bởi Quản lý");
            affected = customerService.adjustLoyaltyPoints(cid, delta, reason);
            msg = affected > 0 ? "Đã điều chỉnh " + delta + " điểm thưởng (UC214)" : "Không thể điều chỉnh điểm";
        } else if ("autoUpgrade".equals(action)) {
            returnUc = "UC210";
            affected = Math.max(1, customerService.autoUpgradeTiers());
            msg = "Đã rà soát và phân hạng thành viên BRONZE/SILVER/GOLD/VIP tự động (UC210)";
        } else if ("resetRolling3Months".equals(action)) {
            returnUc = "UC215";
            int resetCount = customerService.resetExpiredCustomerTiers(3);
            affected = 1;
            msg = "Đã chạy Job kiểm tra chu kỳ 3 tháng cuốn chiếu (" + resetCount + " tài khoản hạ hạng) (UC215)";
        } else if ("addReward".equals(action)) {
            returnUc = "UC181";
            int vid = RequestUtil.getInt(req, "voucherId", 0);
            affected = rewardService.addReward(RequestUtil.getString(req, "rewardName", ""),
                    RequestUtil.getInt(req, "pointsRequired", 200), vid > 0 ? vid : null,
                    RequestUtil.getInt(req, "stockQuantity", 100));
            msg = affected > 0 ? "Đã thêm quà đổi điểm" : "Không thêm được quà";
        } else if ("redeem".equals(action)) {
            returnUc = "UC181";
            affected = rewardService.redeemReward(RequestUtil.getInt(req, "accountId", 1),
                    RequestUtil.getInt(req, "rewardId", 1), RequestUtil.getInt(req, "pointsCost", 200));
            msg = affected > 0 ? "Đã đổi quà thành công" : "Điểm không đủ";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, affected);
        } else {
            resp.sendRedirect(req.getContextPath() + "/loyalty?uc=" + returnUc
                    + "&flashType=" + (affected > 0 ? "success" : "error")
                    + "&flashMessage=" + URLEncoder.encode(msg, StandardCharsets.UTF_8.name()));
        }
    }
}
