package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv4_nguyen_kieu_an.service.MarketingService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * Controller M12 - Banner, Blog phoi do & Ban tin Newsletter (UC197 - UC204).
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "MarketingServlet", urlPatterns = {"/marketing"})
public class MarketingServlet extends BaseServlet {
    private final MarketingService service = new MarketingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC197");
        String keyword = RequestUtil.getString(req, "keyword", "");
        List<Map<String, Object>> rows = "UC199".equalsIgnoreCase(uc)
                ? service.listBlogPosts(keyword)
                : service.listBanners(keyword);
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("keyword", keyword);
        setResultRows(req, uc, "Nội dung & Marketing Web (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv4_nguyen_kieu_an/marketing.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        String targetUc = RequestUtil.getString(req, "uc", "UC197");
        int affected = 0;
        String msg = "Thao tác hoàn tất";

        if ("addBanner".equals(action)) {
            targetUc = "UC197";
            affected = service.addBanner(RequestUtil.getString(req, "title", ""),
                    RequestUtil.getString(req, "imageUrl", "/img/duna-logo.png"),
                    RequestUtil.getString(req, "linkUrl", "/products"),
                    RequestUtil.getString(req, "bannerPosition", "HOME_HERO"),
                    RequestUtil.getInt(req, "displayOrder", 1),
                    RequestUtil.getSafeDate(req, "startDate", "2026-11-01"),
                    RequestUtil.getSafeDate(req, "endDate", "2027-03-31"));
            msg = affected > 0 ? "Đã thêm Banner quảng cáo mới" : "Vui lòng nhập tiêu đề Banner";
        } else if ("deleteBanner".equals(action)) {
            targetUc = "UC197";
            affected = service.deleteBanner(RequestUtil.getInt(req, "bannerId", 0));
            msg = affected > 0 ? "Đã xóa Banner khỏi hệ thống" : "Không tìm thấy Banner cần xóa";
        } else if ("hideExpired".equals(action)) {
            targetUc = "UC197";
            affected = service.hideExpiredBanners();
            msg = affected > 0 ? "Đã ẩn " + affected + " Banner hết hạn" : "Không có Banner hết hạn cần ẩn";
        } else if ("subscribe".equals(action)) {
            affected = service.subscribeNewsletter(RequestUtil.getString(req, "email", ""));
            msg = affected > 0 ? "Đã đăng ký nhận bản tin thành công" : "Email không hợp lệ";
        } else if ("createPost".equals(action)) {
            targetUc = "UC199";
            String title = RequestUtil.getString(req, "title", "");
            String slug = RequestUtil.getString(req, "slug", "");
            if (slug.isEmpty()) {
                slug = "duna-blog-" + (System.currentTimeMillis() % 1000000L);
            }
            affected = service.createPost(null, title, slug,
                    RequestUtil.getString(req, "summary", ""),
                    RequestUtil.getString(req, "content", "Nội dung cẩm nang phối đồ nam giới DUNA Men's Wear"),
                    "/img/duna-logo.png",
                    getSessionUserId(req, 1),
                    RequestUtil.getString(req, "status", "PUBLISHED"));
            msg = affected > 0 ? "Đã thêm bài viết Blog mới" : "Trùng Slug hoặc thiếu tiêu đề bài viết";
        } else if ("publishPost".equals(action)) {
            targetUc = "UC199";
            affected = service.publishPost(RequestUtil.getInt(req, "postId", 0));
            msg = affected > 0 ? "Đã xuất bản bài viết lên website" : "Không thể xuất bản bài viết";
        } else if ("deletePost".equals(action)) {
            targetUc = "UC199";
            affected = service.deletePost(RequestUtil.getInt(req, "postId", 0));
            msg = affected > 0 ? "Đã xóa bài viết Blog" : "Không tìm thấy bài viết cần xóa";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, affected);
        } else {
            String flashType = affected > 0 ? "success" : "error";
            resp.sendRedirect(req.getContextPath() + "/marketing?uc=" + targetUc
                    + "&flashType=" + flashType
                    + "&flashMessage=" + URLEncoder.encode(msg, StandardCharsets.UTF_8.name()));
        }
    }
}
