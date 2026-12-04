package com.duna.tv4_nguyen_kieu_an.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M11 - Danh gia san pham, Ticket ho tro & FAQ (UC184 - UC196).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class ReviewSupportDAO extends BaseDAO {

    // UC184: Xem danh gia da duyet cua san pham kem anh khach hang
    public List<Map<String, Object>> uc184_listApprovedReviews(int productId) {
        String sql = "SELECT r.review_id, p.product_name, u.full_name, r.rating, r.title, r.content, "
                + "r.fit_feedback, r.created_at, rm.media_url "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "JOIN users u ON r.user_id = u.user_id "
                + "LEFT JOIN review_media rm ON r.review_id = rm.review_id "
                + "WHERE (? <= 0 OR r.product_id = ?) AND r.status = 'APPROVED' ORDER BY r.created_at DESC";
        return queryRows(sql, productId, productId);
    }

    // UC185: Gui danh gia san pham sau khi mua hang thanh cong
    public long uc185_submitReview(int productId, int userId, Long orderItemId, int rating,
                                   String title, String content, String fitFeedback) {
        String sql = "INSERT INTO product_reviews (product_id, user_id, order_item_id, rating, title, content, fit_feedback) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        return executeInsertGetId(sql, productId, userId, orderItemId, rating, title, content, fitFeedback);
    }

    // Helper: Tai anh thuc te cua khach len danh gia
    public int helper_addReviewMedia(int reviewId, String mediaUrl) {
        return executeUpdate("INSERT INTO review_media (review_id, media_url, media_type) VALUES (?, ?, 'IMAGE')",
                reviewId, mediaUrl);
    }

    // UC186: Xem danh sach danh gia cho kiem duyet
    public List<Map<String, Object>> uc186_listPendingReviews(String keyword) {
        String sql = "SELECT r.review_id, p.product_name, u.full_name, r.rating, r.content, r.status, r.created_at "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "JOIN users u ON r.user_id = u.user_id WHERE r.status = 'PENDING' AND p.product_name LIKE ? ORDER BY r.created_at ASC";
        return queryRows(sql, likePattern(keyword));
    }

    // UC187-UC231: Duyet hoac an/hien thi binh luan
    public int uc187_moderateReview(int reviewId, String newStatus) {
        return executeUpdate("UPDATE product_reviews SET status = ? WHERE review_id = ?",
                newStatus, reviewId);
    }

    public List<Map<String, Object>> helper_listAllReviews(String keyword) {
        String kw = likePattern(keyword);
        String sql = "SELECT r.review_id, r.product_id, p.product_name, u.full_name, r.rating, r.title, r.content, "
                + "r.fit_feedback, r.status, r.created_at "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "JOIN users u ON r.user_id = u.user_id "
                + "WHERE p.product_name LIKE ? OR ISNULL(r.content, N'') LIKE ? OR ISNULL(u.full_name, N'') LIKE ? "
                + "ORDER BY r.review_id DESC";
        return queryRows(sql, kw, kw, kw);
    }

    public List<Map<String, Object>> helper_listProductsForReview() {
        return queryRows("SELECT TOP 100 product_id, product_code, product_name FROM products WHERE is_active = 1 ORDER BY product_code");
    }

    public List<Map<String, Object>> helper_listUsersForReview() {
        return queryRows("SELECT TOP 100 user_id, full_name, email FROM users ORDER BY user_id ASC");
    }

    // Helper: Tu choi danh gia vi pham noi quy
    public int helper_rejectReview(int reviewId) {
        return uc187_moderateReview(reviewId, "REJECTED");
    }

    // UC188: Shop phan hoi danh gia cua khach hang
    public int uc188_replyReview(int reviewId, int userId, String content) {
        return executeUpdate("INSERT INTO review_replies (review_id, user_id, content) VALUES (?, ?, ?)",
                reviewId, userId, content);
    }

    // UC189: Thong ke diem danh gia trung binh va phan hoi ve size cua san pham
    public List<Map<String, Object>> uc189_getReviewSummaryByProduct() {
        String sql = "SELECT r.product_id, p.product_name, COUNT(*) AS total_reviews, "
                + "AVG(CAST(r.rating AS DECIMAL(3,2))) AS avg_rating, "
                + "SUM(CASE WHEN r.fit_feedback = 'TOO_SMALL' THEN 1 ELSE 0 END) AS too_small, "
                + "SUM(CASE WHEN r.fit_feedback = 'TRUE_TO_SIZE' THEN 1 ELSE 0 END) AS true_to_size, "
                + "SUM(CASE WHEN r.fit_feedback = 'TOO_LARGE' THEN 1 ELSE 0 END) AS too_large "
                + "FROM product_reviews r JOIN products p ON r.product_id = p.product_id "
                + "WHERE r.status = 'APPROVED' GROUP BY r.product_id, p.product_name";
        return queryRows(sql);
    }

    // UC190: Khach hang tao yeu cau ho tro gan voi don hang
    public long uc190_createSupportTicket(String ticketCode, Integer customerId, Long orderId,
                                          Integer categoryId, String subject, String priority,
                                          int senderUserId, String firstMessage) {
        String p = priority == null ? "NORMAL" : priority.trim().toUpperCase();
        if ("MEDIUM".equals(p)) {
            p = "NORMAL";
        }
        if (!"LOW".equals(p) && !"NORMAL".equals(p) && !"HIGH".equals(p) && !"URGENT".equals(p)) {
            p = "NORMAL";
        }
        long ticketId = executeInsertGetId(
                "INSERT INTO support_tickets (ticket_code, customer_id, order_id, ticket_category_id, subject, priority) "
                        + "VALUES (?, ?, ?, ?, ?, ?)",
                ticketCode, customerId, orderId, categoryId, subject, p);
        if (ticketId > 0) {
            executeUpdate("INSERT INTO support_ticket_messages (ticket_id, sender_user_id, message_content, is_staff) VALUES (?, ?, ?, 0)",
                    ticketId, senderUserId, firstMessage);
        }
        return ticketId;
    }

    // UC191: Xem danh sach yeu cau ho tro theo trang thai va muc uu tien
    public List<Map<String, Object>> uc191_listTickets(String codeKeyword) {
        return uc191_listTickets(codeKeyword, "");
    }

    public List<Map<String, Object>> uc191_listTickets(String codeKeyword, String statusFilter) {
        String st = statusFilter == null ? "" : statusFilter.trim().toUpperCase();
        String kw = likePattern(codeKeyword);
        String sql = "SELECT t.ticket_id, t.ticket_code, c.full_name, tc.category_name, t.subject, "
                + "t.priority, t.status, t.assigned_to, u.email AS assigned_username, u.full_name AS assigned_name, t.created_at, t.updated_at "
                + "FROM support_tickets t LEFT JOIN customers c ON t.customer_id = c.customer_id "
                + "LEFT JOIN ticket_categories tc ON t.ticket_category_id = tc.ticket_category_id "
                + "LEFT JOIN users u ON t.assigned_to = u.user_id "
                + "WHERE (? = '' OR t.status = ?) "
                + "AND (t.ticket_code LIKE ? OR t.subject LIKE ? OR ISNULL(c.full_name, N'') LIKE ?) "
                + "ORDER BY CASE t.status WHEN 'OPEN' THEN 1 WHEN 'IN_PROGRESS' THEN 2 WHEN 'RESOLVED' THEN 3 ELSE 4 END, "
                + "t.priority DESC, t.created_at DESC";
        return queryRows(sql, st, st, kw, kw, kw);
    }

    // UC192: Phan cong nhan vien cham soc xu ly yeu cau ho tro
    public int uc192_assignTicket(int ticketId, int staffUserId) {
        return executeUpdate(
                "UPDATE support_tickets SET assigned_to = ?, "
                        + "status = CASE WHEN status = 'OPEN' THEN 'IN_PROGRESS' ELSE status END, "
                        + "updated_at = GETDATE() WHERE ticket_id = ?",
                staffUserId, ticketId);
    }

    // UC193: Gui tin nhan phan hoi trong yeu cau ho tro
    public int uc193_addTicketMessage(int ticketId, int senderUserId, String content, boolean isStaff) {
        if (content == null || content.trim().isEmpty()) {
            return 0;
        }
        int inserted = executeUpdate(
                "INSERT INTO support_ticket_messages (ticket_id, sender_user_id, message_content, is_staff) VALUES (?, ?, ?, ?)",
                ticketId, senderUserId, content.trim(), isStaff ? 1 : 0);
        if (inserted > 0 && isStaff) {
            executeUpdate(
                    "UPDATE support_tickets SET status = CASE WHEN status = 'OPEN' THEN 'IN_PROGRESS' ELSE status END, "
                            + "updated_at = GETDATE() WHERE ticket_id = ?",
                    ticketId);
        }
        return inserted;
    }

    // UC194: Xem toan bo hoi thoai cua mot yeu cau ho tro
    public List<Map<String, Object>> uc194_listTicketMessages(int ticketId, String keyword) {
        String sql = "SELECT m.message_id, m.sender_user_id, ISNULL(u.email, 'KH') AS sender_code, "
                + "ISNULL(u.full_name, N'Khách hàng') AS full_name, m.message_content, m.is_staff, m.attachment_url, m.created_at "
                + "FROM support_ticket_messages m LEFT JOIN users u ON m.sender_user_id = u.user_id "
                + "WHERE m.ticket_id = ? AND m.message_content LIKE ? ORDER BY m.created_at ASC, m.message_id ASC";
        return queryRows(sql, ticketId, likePattern(keyword));
    }

    // Helper: Cap nhat trang thai ticket (Mo lai / Dang xu ly / Da giai quyet / Dong)
    public int helper_updateTicketStatus(int ticketId, String status) {
        String st = status == null ? "" : status.trim().toUpperCase();
        if (!"OPEN".equals(st) && !"IN_PROGRESS".equals(st) && !"RESOLVED".equals(st) && !"CLOSED".equals(st)) {
            return 0;
        }
        return executeUpdate("UPDATE support_tickets SET status = ?, updated_at = GETDATE() WHERE ticket_id = ?", st, ticketId);
    }

    // Helper: Dong yeu cau ho tro sau khi giai quyet xong
    public int helper_closeTicket(int ticketId) {
        return executeUpdate("UPDATE support_tickets SET status = 'CLOSED', updated_at = GETDATE() WHERE ticket_id = ?",
                ticketId);
    }

    public List<Map<String, Object>> helper_listStaffMembers() {
        String sql = "SELECT DISTINCT u.user_id, u.email AS username, u.full_name "
                + "FROM users u LEFT JOIN roles r ON u.role_id = r.role_id "
                + "WHERE u.status = 'ACTIVE' AND (r.role_code IS NULL OR UPPER(r.role_code) <> 'CUSTOMER') "
                + "ORDER BY u.user_id ASC";
        return queryRows(sql);
    }

    // UC195: Xem danh sach cau hoi thuong gap theo nhom va sap xep theo muc do quan tam / phan hoi
    public List<Map<String, Object>> uc195_listFaqs(String keyword) {
        return uc195_listFaqs(keyword, "default");
    }

    public List<Map<String, Object>> uc195_listFaqs(String keyword, String sortBy) {
        String orderClause;
        if ("most_asked".equalsIgnoreCase(sortBy)) {
            orderClause = "ISNULL(view_count, 0) DESC, display_order ASC, faq_id ASC";
        } else if ("best_rated".equalsIgnoreCase(sortBy)) {
            orderClause = "ISNULL(helpful_count, 0) DESC, ISNULL(bad_feedback_count, 0) ASC, faq_id ASC";
        } else if ("worst_rated".equalsIgnoreCase(sortBy)) {
            orderClause = "ISNULL(bad_feedback_count, 0) DESC, ISNULL(helpful_count, 0) ASC, faq_id ASC";
        } else if ("least_viewed".equalsIgnoreCase(sortBy)) {
            orderClause = "ISNULL(view_count, 0) ASC, display_order ASC, faq_id ASC";
        } else {
            orderClause = "faq_group ASC, display_order ASC, faq_id ASC";
        }
        String kw = likePattern(keyword);
        String sql = "SELECT faq_id, faq_group, question, answer, display_order, "
                + "ISNULL(view_count, 0) AS view_count, ISNULL(helpful_count, 0) AS helpful_count, "
                + "ISNULL(bad_feedback_count, 0) AS bad_feedback_count "
                + "FROM faqs WHERE is_active = 1 AND (question LIKE ? OR ISNULL(faq_group, N'') LIKE ?) "
                + "ORDER BY " + orderClause;
        return queryRows(sql, kw, kw);
    }

    public int helper_voteFaq(int faqId, String voteType) {
        if ("helpful".equalsIgnoreCase(voteType)) {
            return executeUpdate("UPDATE faqs SET helpful_count = ISNULL(helpful_count, 0) + 1, view_count = ISNULL(view_count, 0) + 1 WHERE faq_id = ?", faqId);
        }
        if ("bad".equalsIgnoreCase(voteType)) {
            return executeUpdate("UPDATE faqs SET bad_feedback_count = ISNULL(bad_feedback_count, 0) + 1, view_count = ISNULL(view_count, 0) + 1 WHERE faq_id = ?", faqId);
        }
        return executeUpdate("UPDATE faqs SET view_count = ISNULL(view_count, 0) + 1 WHERE faq_id = ?", faqId);
    }

    // UC196: Them moi cau hoi thuong gap
    public int uc196_addFaq(String group, String question, String answer, int displayOrder) {
        if (question == null || question.trim().isEmpty() || answer == null || answer.trim().isEmpty()) {
            return 0;
        }
        return executeUpdate("INSERT INTO faqs (faq_group, question, answer, display_order) VALUES (?, ?, ?, ?)",
                (group == null || group.trim().isEmpty()) ? "Chung" : group.trim(), question.trim(), answer.trim(), displayOrder);
    }
}
