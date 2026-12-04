package com.duna.tv4_nguyen_kieu_an.service;

import com.duna.tv4_nguyen_kieu_an.dao.LoyaltyRewardDAO;
import com.duna.tv4_nguyen_kieu_an.dao.ReviewSupportDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M10 (Qua) & M11 (Danh gia & Ticket ho tro) (UC182 - UC196).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class RewardSupportService {
    private final LoyaltyRewardDAO rewardDAO = new LoyaltyRewardDAO();
    private final ReviewSupportDAO reviewSupportDAO = new ReviewSupportDAO();

    public int addReward(String name, int pts, Integer voucherId, int stock) {
        return rewardDAO.uc182_addReward(name, pts, voucherId, stock);
    }

    public int redeemReward(int accountId, int rewardId, int cost) {
        return rewardDAO.uc183_redeemReward(accountId, rewardId, cost);
    }

    public List<Map<String, Object>> listApprovedReviews(int productId) {
        return reviewSupportDAO.uc184_listApprovedReviews(productId);
    }

    public long submitReview(int productId, int userId, Long orderItemId, int rating, String title, String content, String fit) {
        return reviewSupportDAO.uc185_submitReview(productId, userId, orderItemId, rating, title, content, fit);
    }

    public int addReviewMedia(int reviewId, String url) {
        return reviewSupportDAO.helper_addReviewMedia(reviewId, url);
    }

    public List<Map<String, Object>> listPendingReviews(String kw) {
        return reviewSupportDAO.uc186_listPendingReviews(kw);
    }

    public int approveReview(int reviewId) {
        return reviewSupportDAO.uc187_moderateReview(reviewId, "APPROVED");
    }

    public int rejectReview(int reviewId) {
        return reviewSupportDAO.uc187_moderateReview(reviewId, "REJECTED");
    }

    public int replyReview(int reviewId, int userId, String content) {
        return reviewSupportDAO.uc188_replyReview(reviewId, userId, content);
    }

    public List<Map<String, Object>> getReviewSummary() {
        return reviewSupportDAO.uc189_getReviewSummaryByProduct();
    }

    public List<Map<String, Object>> listAllReviews(String kw) {
        return reviewSupportDAO.helper_listAllReviews(kw);
    }

    public List<Map<String, Object>> listProductsForReview() {
        return reviewSupportDAO.helper_listProductsForReview();
    }

    public List<Map<String, Object>> listUsersForReview() {
        return reviewSupportDAO.helper_listUsersForReview();
    }

    public long submitReview(int productId, int userId, int rating, String title, String content, String fitFeedback) {
        return reviewSupportDAO.uc185_submitReview(productId, userId, null, Math.max(1, Math.min(5, rating)), title, content, fitFeedback);
    }

    public long createTicket(String code, Integer custId, Long ordId, Integer catId, String subj, String prio, int uid, String msg) {
        return reviewSupportDAO.uc190_createSupportTicket(code, custId, ordId, catId, subj, prio, uid, msg);
    }

    public List<Map<String, Object>> listTickets(String kw) {
        return reviewSupportDAO.uc191_listTickets(kw);
    }

    public List<Map<String, Object>> listTickets(String kw, String statusFilter) {
        return reviewSupportDAO.uc191_listTickets(kw, statusFilter);
    }

    public int assignTicket(int ticketId, int staffId) {
        return reviewSupportDAO.uc192_assignTicket(ticketId, staffId);
    }

    public int addTicketMessage(int ticketId, int uid, String msg, boolean isStaff) {
        return reviewSupportDAO.uc193_addTicketMessage(ticketId, uid, msg, isStaff);
    }

    public List<Map<String, Object>> listTicketMessages(int ticketId, String kw) {
        return reviewSupportDAO.uc194_listTicketMessages(ticketId, kw);
    }

    public int updateTicketStatus(int ticketId, String status) {
        return reviewSupportDAO.helper_updateTicketStatus(ticketId, status);
    }

    public int closeTicket(int ticketId) {
        return reviewSupportDAO.helper_closeTicket(ticketId);
    }

    public List<Map<String, Object>> listStaffMembers() {
        return reviewSupportDAO.helper_listStaffMembers();
    }

    public List<Map<String, Object>> listFaqs(String kw) {
        return reviewSupportDAO.uc195_listFaqs(kw);
    }

    public List<Map<String, Object>> listFaqs(String kw, String sortBy) {
        return reviewSupportDAO.uc195_listFaqs(kw, sortBy);
    }

    public int voteFaq(int faqId, String voteType) {
        return reviewSupportDAO.helper_voteFaq(faqId, voteType);
    }

    public int addFaq(String group, String q, String a, int order) {
        return reviewSupportDAO.uc196_addFaq(group, q, a, order);
    }
}
