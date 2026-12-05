package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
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
 * Controller M11 - Danh gia san pham, Ticket ho tro & FAQ (UC184 - UC196).
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "ReviewSupportServlet", urlPatterns = {"/reviews", "/support"})
public class ReviewSupportServlet extends BaseServlet {
    private final RewardSupportService service = new RewardSupportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        boolean isSupport = "/support".equals(servletPath);
        String uc = RequestUtil.getString(req, "uc", isSupport ? "UC236" : "UC230").toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        String statusFilter = RequestUtil.getString(req, "status", "");
        String sortBy = RequestUtil.getString(req, "sortBy", "default");
        int productId = RequestUtil.getInt(req, "productId", 0);
        int ticketId = RequestUtil.getInt(req, "ticketId", 0);

        List<Map<String, Object>> rows;
        if ("UC184".equalsIgnoreCase(uc)) {
            rows = service.listApprovedReviews(productId);
        } else if ("UC189".equalsIgnoreCase(uc)) {
            rows = service.getReviewSummary();
        } else if ("UC195".equalsIgnoreCase(uc)) {
            rows = service.listFaqs(keyword, sortBy);
        } else if ("UC186".equalsIgnoreCase(uc)) {
            rows = service.listPendingReviews(keyword);
        } else if (isSupport) {
            rows = service.listTickets(keyword, statusFilter);
        } else {
            rows = service.listAllReviews(keyword);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        if (!isSupport) {
            req.setAttribute("productsList", service.listProductsForReview());
            req.setAttribute("usersList", service.listUsersForReview());
            req.setAttribute("reviewSummary", service.getReviewSummary());
        }

        if (isSupport && !"UC195".equalsIgnoreCase(uc)) {
            req.setAttribute("staffList", service.listStaffMembers());
            if (ticketId <= 0 && !rows.isEmpty() && rows.get(0).get("ticket_id") != null) {
                ticketId = ((Number) rows.get(0).get("ticket_id")).intValue();
            }
            req.setAttribute("selectedTicketId", ticketId);
            if (ticketId > 0) {
                req.setAttribute("chatMessages", service.listTicketMessages(ticketId, ""));
            }
        }
        req.setAttribute("keyword", keyword);
        req.setAttribute("status", statusFilter);
        req.setAttribute("sortBy", sortBy);
        setResultRows(req, uc, (isSupport ? "Hỗ trợ khách hàng" : "Đánh giá sản phẩm") + " (" + uc + ")", rows);
        forwardView(req, resp, isSupport
                ? "/WEB-INF/views/tv4_nguyen_kieu_an/support.jsp"
                : "/WEB-INF/views/tv4_nguyen_kieu_an/reviews.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        String ucTab = RequestUtil.getString(req, "uc", "");
        int userId = getSessionUserId(req, 1);
        long res = 0;
        String msg = "Thao tác hoàn tất";
        String extraParams = "";

        if ("submitReview".equals(action)) {
            ucTab = "UC230";
            String content = RequestUtil.getString(req, "content", "").trim();
            int rating = Math.max(1, Math.min(5, RequestUtil.getInt(req, "rating", 5)));
            if (content.isEmpty()) {
                res = 0;
                msg = "Vui lòng nhập nội dung nhận xét sản phẩm";
            } else {
                res = service.submitReview(
                        RequestUtil.getInt(req, "productId", 1),
                        RequestUtil.getInt(req, "reviewUserId", userId),
                        rating,
                        RequestUtil.getString(req, "title", "Đánh giá sản phẩm DUNA"),
                        content,
                        RequestUtil.getString(req, "fitFeedback", "TRUE_TO_SIZE"));
                msg = res > 0 ? "Đã gửi đánh giá sản phẩm mới" : "Không thể gửi đánh giá";
            }
        } else if ("approveReview".equals(action)) {
            if (ucTab.isEmpty()) ucTab = "UC230";
            res = service.approveReview(RequestUtil.getInt(req, "reviewId", 0));
            msg = res > 0 ? "Đã duyệt hiển thị đánh giá" : "Không tìm thấy đánh giá";
        } else if ("rejectReview".equals(action)) {
            if (ucTab.isEmpty()) ucTab = "UC230";
            res = service.rejectReview(RequestUtil.getInt(req, "reviewId", 0));
            msg = res > 0 ? "Đã ẩn bình luận vi phạm" : "Không thể cập nhật đánh giá";
        } else if ("createTicket".equals(action)) {
            String subject = RequestUtil.getString(req, "subject", "");
            String message = RequestUtil.getString(req, "message", "");
            if (subject.isEmpty()) {
                msg = "Vui lòng nhập tiêu đề Ticket";
            } else {
                res = service.createTicket("TK-" + (System.currentTimeMillis() % 1000000L),
                        null, null, null,
                        subject,
                        RequestUtil.getString(req, "priority", "NORMAL"),
                        userId, message.isEmpty() ? subject : message);
                msg = res > 0 ? "Đã tiếp nhận Ticket hỗ trợ mới" : "Không thể tạo Ticket";
            }
        } else if ("assignTicket".equals(action)) {
            int ticketId = RequestUtil.getInt(req, "ticketId", 0);
            int staffId = RequestUtil.getInt(req, "staffUserId", 0);
            if (ticketId > 0 && staffId > 0) {
                res = service.assignTicket(ticketId, staffId);
            }
            msg = res > 0 ? "Đã phân công nhân viên phụ trách Ticket" : "Không thể phân công Ticket";
            extraParams = "&ticketId=" + ticketId;
        } else if ("updateTicketStatus".equals(action)) {
            int ticketId = RequestUtil.getInt(req, "ticketId", 0);
            String newStatus = RequestUtil.getString(req, "newStatus", "OPEN");
            res = service.updateTicketStatus(ticketId, newStatus);
            msg = res > 0 ? "Đã cập nhật trạng thái Ticket -> " + newStatus : "Không thể đổi trạng thái Ticket";
            extraParams = "&ticketId=" + ticketId;
        } else if ("replyTicket".equals(action)) {
            int ticketId = RequestUtil.getInt(req, "ticketId", 0);
            String replyMsg = RequestUtil.getString(req, "messageContent", "");
            res = service.addTicketMessage(ticketId, userId, replyMsg, true);
            msg = res > 0 ? "Đã gửi phản hồi trực tuyến trong Ticket" : "Vui lòng nhập nội dung phản hồi";
            extraParams = "&ticketId=" + ticketId;
        } else if ("closeTicket".equals(action)) {
            int ticketId = RequestUtil.getInt(req, "ticketId", 0);
            res = service.closeTicket(ticketId);
            msg = res > 0 ? "Đã đóng Ticket hỗ trợ" : "Không thể đóng Ticket";
            extraParams = "&ticketId=" + ticketId;
        } else if ("addFaq".equals(action)) {
            ucTab = "UC195";
            res = service.addFaq(RequestUtil.getString(req, "faqGroup", "Chung"),
                    RequestUtil.getString(req, "question", ""),
                    RequestUtil.getString(req, "answer", ""),
                    RequestUtil.getInt(req, "displayOrder", 1));
            msg = res > 0 ? "Đã thêm câu hỏi thường gặp (FAQ)" : "Vui lòng nhập đầy đủ câu hỏi và nội dung giải đáp";
        } else if ("voteFaq".equals(action)) {
            ucTab = "UC195";
            res = service.voteFaq(RequestUtil.getInt(req, "faqId", 0), RequestUtil.getString(req, "voteType", "helpful"));
            msg = res > 0 ? "Đã ghi nhận đánh giá cho câu hỏi FAQ" : "Không cập nhật được FAQ";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, res);
        } else {
            StringBuilder redirect = new StringBuilder(req.getContextPath()).append(req.getServletPath()).append("?");
            if (!ucTab.isEmpty()) {
                redirect.append("uc=").append(URLEncoder.encode(ucTab, StandardCharsets.UTF_8.name())).append("&");
            }
            redirect.append("flashType=").append(res > 0 ? "success" : "error")
                    .append("&flashMessage=").append(URLEncoder.encode(msg, StandardCharsets.UTF_8.name()))
                    .append(extraParams);
            resp.sendRedirect(redirect.toString());
        }
    }
}
