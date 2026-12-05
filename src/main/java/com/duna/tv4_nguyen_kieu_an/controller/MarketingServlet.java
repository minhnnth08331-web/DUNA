package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv4_nguyen_kieu_an.service.MarketingService;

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
 * Controller M12 - Banner, Blog phoi do & Ban tin Newsletter (UC197 - UC204).
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "MarketingServlet", urlPatterns = {"/marketing"})
public class MarketingServlet extends BaseServlet {
    private final MarketingService service = new MarketingService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC163").toUpperCase();
        String tab = RequestUtil.getString(req, "tab", "");
        if (tab.isEmpty()) {
            if ("UC159".equals(uc) || "UC160".equals(uc) || "UC161".equals(uc) || "UC162".equals(uc)) tab = "occasions";
            else if ("UC171".equals(uc) || "UC172".equals(uc) || "UC173".equals(uc) || "UC174".equals(uc) || "UC175".equals(uc) || "UC176".equals(uc) || "UC177".equals(uc) || "UC178".equals(uc)) tab = "rules";
            else if ("UC179".equals(uc) || "UC180".equals(uc) || "UC181".equals(uc) || "UC182".equals(uc) || "UC183".equals(uc) || "UC184".equals(uc) || "UC185".equals(uc)) tab = "engine";
            else if ("UC199".equals(uc) || "UC240".equals(uc) || "UC241".equals(uc) || "UC242".equals(uc) || "UC243".equals(uc)) tab = "blog";
            else if ("UC197".equals(uc) || "UC198".equals(uc)) tab = "banners";
            else tab = "outfits";
        }
        String keyword = RequestUtil.getString(req, "keyword", "");
        int formalLevel = RequestUtil.getInt(req, "formalLevel", 0);
        int selectedOutfitId = RequestUtil.getInt(req, "outfitId", 0);
        int bodyShapeId = RequestUtil.getInt(req, "bodyShapeId", 0);
        int occasionId = RequestUtil.getInt(req, "occasionId", 0);
        int topColorId = RequestUtil.getInt(req, "topColorId", 0);
        int userId = RequestUtil.getInt(req, "userId", 4);

        List<Map<String, Object>> rows;
        if ("occasions".equals(tab)) {
            rows = service.listOccasions(keyword);
        } else if ("rules".equals(tab)) {
            rows = service.listColorRules();
            req.setAttribute("bodyShapes", service.listBodyShapes());
            req.setAttribute("colorsList", service.listColors());
        } else if ("engine".equals(tab)) {
            rows = service.recommendOutfits(bodyShapeId, occasionId);
            req.setAttribute("bottomColors", service.recommendBottomColors(topColorId));
            req.setAttribute("savedOutfits", service.listSavedOutfits(userId));
            req.setAttribute("bodyShapes", service.listBodyShapes());
            req.setAttribute("occasionsList", service.listOccasions(""));
            req.setAttribute("colorsList", service.listColors());
            req.setAttribute("outfitsList", service.listOutfits("", 0));
            req.setAttribute("usersList", service.listUsers());
        } else if ("blog".equals(tab)) {
            rows = service.listBlogPosts(keyword);
        } else if ("banners".equals(tab)) {
            rows = service.listBanners(keyword);
        } else {
            tab = "outfits";
            rows = service.listOutfits(keyword, formalLevel);
            req.setAttribute("outfitItems", service.listOutfitItems(selectedOutfitId));
            req.setAttribute("occasionStats", service.outfitStatsByOccasion());
            req.setAttribute("occasionsList", service.listOccasions(""));
            req.setAttribute("bodyShapes", service.listBodyShapes());
            req.setAttribute("productsList", service.listProducts());
        }

        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("activeTab", tab);
        req.setAttribute("keyword", keyword);
        req.setAttribute("formalLevel", formalLevel);
        req.setAttribute("selectedOutfitId", selectedOutfitId);
        req.setAttribute("selectedBodyShapeId", bodyShapeId);
        req.setAttribute("selectedOccasionId", occasionId);
        req.setAttribute("selectedTopColorId", topColorId);
        req.setAttribute("selectedUserId", userId);
        setResultRows(req, uc, "Phối đồ, Phối màu & CMS (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv4_nguyen_kieu_an/marketing.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String targetUc = RequestUtil.getString(req, "uc", "UC163");
        String extraParams = "";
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
            targetUc = "UC241";
            String title = RequestUtil.getString(req, "title", "");
            String slug = RequestUtil.getString(req, "slug", "");
            if (slug.isEmpty()) {
                slug = "duna-blog-" + (System.currentTimeMillis() % 1000000L);
            }
            affected = service.createPost(null, title, slug,
                    RequestUtil.getString(req, "summary", ""),
                    RequestUtil.getString(req, "content", "Nội dung cẩm nang phối đồ nam giới DUNA Men's Wear"),
                    RequestUtil.getString(req, "thumbnailUrl", "/img/duna-logo.png"),
                    getSessionUserId(req, 1),
                    RequestUtil.getString(req, "status", "PUBLISHED"));
            msg = affected > 0 ? "Đã thêm bài viết Blog mới" : "Trùng Slug hoặc thiếu tiêu đề bài viết";
        } else if ("updatePost".equals(action)) {
            targetUc = "UC242";
            affected = service.updateBlogPost(
                    RequestUtil.getInt(req, "postId", 0),
                    RequestUtil.getString(req, "title", ""),
                    RequestUtil.getString(req, "summary", ""),
                    RequestUtil.getString(req, "thumbnailUrl", ""),
                    RequestUtil.getString(req, "status", "PUBLISHED"));
            msg = affected > 0 ? "Đã cập nhật bài viết & ảnh thumbnail (UC242)" : "Không thể cập nhật bài viết";
        } else if ("publishPost".equals(action)) {
            targetUc = "UC240";
            affected = service.publishPost(RequestUtil.getInt(req, "postId", 0));
            msg = affected > 0 ? "Đã xuất bản bài viết lên website" : "Không thể xuất bản bài viết";
        } else if ("deletePost".equals(action)) {
            targetUc = "UC243";
            affected = service.deletePost(RequestUtil.getInt(req, "postId", 0));
            msg = affected > 0 ? "Đã xóa bài viết Blog (UC243)" : "Không tìm thấy bài viết cần xóa";
        } else if ("addOccasion".equals(action)) {
            targetUc = "UC160";
            affected = service.addOccasion(RequestUtil.getString(req, "occasionName", ""),
                    RequestUtil.getInt(req, "formalLevel", 3),
                    RequestUtil.getString(req, "season", "ALL_SEASON"),
                    RequestUtil.getString(req, "weatherCondition", "Thoáng mát"));
            msg = affected == -1 ? "Tên hoàn cảnh đã tồn tại" : (affected > 0 ? "Đã thêm hoàn cảnh diện đồ (UC160)" : "Thiếu tên hoàn cảnh");
        } else if ("updateOccasion".equals(action)) {
            targetUc = "UC161";
            affected = service.updateOccasion(RequestUtil.getInt(req, "occasionId", 0),
                    RequestUtil.getInt(req, "formalLevel", 3),
                    RequestUtil.getString(req, "season", "ALL_SEASON"),
                    RequestUtil.getString(req, "weatherCondition", "Thoáng mát"));
            msg = affected > 0 ? "Đã cập nhật hoàn cảnh theo mùa (UC161)" : "Không cập nhật được hoàn cảnh";
        } else if ("deleteOccasion".equals(action)) {
            targetUc = "UC162";
            affected = service.deleteOccasion(RequestUtil.getInt(req, "occasionId", 0));
            msg = affected == -1 ? "Hoàn cảnh đang được gán cho Outfit nên không thể xóa" : (affected > 0 ? "Đã xóa hoàn cảnh (UC162)" : "Không xóa được");
        } else if ("addOutfit".equals(action)) {
            targetUc = "UC164";
            affected = service.addOutfit(RequestUtil.getString(req, "outfitName", ""),
                    RequestUtil.getInt(req, "occasionId", 1),
                    RequestUtil.getString(req, "styleType", "SMART_CASUAL"),
                    RequestUtil.getInt(req, "bodyShapeId", 1),
                    RequestUtil.getString(req, "description", "Set đồ phối chuẩn DUNA"));
            msg = affected > 0 ? "Đã tạo bộ phối đồ mới (UC164)" : "Thiếu tên bộ phối đồ";
        } else if ("updateOutfit".equals(action)) {
            targetUc = "UC167";
            int oid = RequestUtil.getInt(req, "outfitId", 0);
            affected = service.updateOutfit(oid,
                    RequestUtil.getInt(req, "bodyShapeId", 1),
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getString(req, "thumbnailUrl", ""),
                    RequestUtil.getString(req, "bannerUrl", ""));
            extraParams = "&outfitId=" + oid;
            msg = affected > 0 ? "Đã cập nhật thông tin & ảnh Lookbook Outfit (UC167–168)" : "Không cập nhật được Outfit";
        } else if ("deleteOutfit".equals(action)) {
            targetUc = "UC170";
            affected = service.deleteOutfit(RequestUtil.getInt(req, "outfitId", 0));
            msg = affected > 0 ? "Đã xóa bộ phối đồ (UC170)" : "Không xóa được Outfit";
        } else if ("addOutfitItem".equals(action)) {
            targetUc = "UC165";
            int oid = RequestUtil.getInt(req, "outfitId", 1);
            affected = service.addOutfitItem(oid,
                    RequestUtil.getInt(req, "productId", 1),
                    RequestUtil.getString(req, "itemRole", "Áo chính"),
                    "1".equals(req.getParameter("isOptional")));
            extraParams = "&outfitId=" + oid;
            msg = affected > 0 ? "Đã thêm sản phẩm vào bộ phối đồ (UC165)" : "Không thêm được sản phẩm vào Outfit";
        } else if ("toggleOutfitItemOptional".equals(action)) {
            targetUc = "UC166";
            affected = service.toggleOutfitItemOptional(RequestUtil.getInt(req, "itemId", 0));
            msg = affected > 0 ? "Đã chuyển trạng thái Bắt buộc/Tùy chọn (UC166)" : "Không cập nhật được";
        } else if ("deleteOutfitItem".equals(action)) {
            targetUc = "UC169";
            affected = service.deleteOutfitItem(RequestUtil.getInt(req, "itemId", 0));
            msg = affected > 0 ? "Đã xóa món đồ khỏi Outfit (UC169)" : "Không xóa được món đồ";
        } else if ("addBodyShape".equals(action)) {
            targetUc = "UC172";
            affected = service.addBodyShape(RequestUtil.getString(req, "shapeName", ""),
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getString(req, "stylingTip", ""));
            msg = affected == -1 ? "Tên vóc dáng đã tồn tại" : (affected > 0 ? "Đã thêm quy chuẩn vóc dáng (UC172)" : "Thiếu tên vóc dáng");
        } else if ("updateBodyShape".equals(action)) {
            targetUc = "UC173";
            affected = service.updateBodyShape(RequestUtil.getInt(req, "bodyShapeId", 0),
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getString(req, "stylingTip", ""));
            msg = affected > 0 ? "Đã cập nhật mô tả & lời khuyên vóc dáng (UC173)" : "Không cập nhật được";
        } else if ("addColorRule".equals(action)) {
            targetUc = "UC175";
            affected = service.addColorRule(RequestUtil.getInt(req, "topColorId", 1),
                    RequestUtil.getInt(req, "bottomColorId", 2),
                    RequestUtil.getInt(req, "score", 4),
                    RequestUtil.getString(req, "styleNote", ""));
            msg = affected > 0 ? "Đã thêm quy tắc phối màu Áo - Quần (UC175)" : "Quy tắc cặp màu đã tồn tại";
        } else if ("updateColorRule".equals(action)) {
            targetUc = "UC176";
            affected = service.updateColorRule(RequestUtil.getInt(req, "ruleId", 0),
                    RequestUtil.getInt(req, "score", 4),
                    RequestUtil.getString(req, "styleNote", ""));
            msg = affected > 0 ? "Đã cập nhật điểm hài hòa & mẹo phối màu (UC176–177)" : "Không cập nhật được";
        } else if ("deleteColorRule".equals(action)) {
            targetUc = "UC178";
            affected = service.deleteColorRule(RequestUtil.getInt(req, "ruleId", 0));
            msg = affected > 0 ? "Đã xóa quy tắc phối màu (UC178)" : "Không xóa được";
        } else if ("logRecommendation".equals(action)) {
            targetUc = "UC181";
            int uid = RequestUtil.getInt(req, "userId", 4);
            affected = service.logRecommendation(uid,
                    RequestUtil.getInt(req, "outfitId", 1),
                    RequestUtil.getString(req, "reason", "Gợi ý theo vóc dáng & hoàn cảnh"));
            extraParams = "&userId=" + uid;
            msg = affected > 0 ? "Đã ghi nhận nhật ký gợi ý Outfit (UC181)" : "Không ghi nhận được log";
        } else if ("saveUserOutfit".equals(action)) {
            targetUc = "UC182";
            int uid = RequestUtil.getInt(req, "userId", 4);
            affected = service.saveUserOutfit(uid,
                    RequestUtil.getInt(req, "outfitId", 1),
                    RequestUtil.getString(req, "customName", "Set đồ yêu thích DUNA"));
            extraParams = "&userId=" + uid;
            msg = affected > 0 ? "Đã lưu Outfit vào tủ đồ cá nhân (UC182)" : "Outfit đã có trong tủ đồ cá nhân";
        } else if ("deleteSavedOutfit".equals(action)) {
            targetUc = "UC184";
            affected = service.deleteSavedOutfit(RequestUtil.getInt(req, "savedOutfitId", 0));
            msg = affected > 0 ? "Đã xóa Outfit khỏi tủ đồ cá nhân (UC184)" : "Không xóa được";
        } else if ("addOutfitToCart".equals(action)) {
            targetUc = "UC185";
            affected = service.addOutfitToCart(RequestUtil.getInt(req, "outfitId", 1));
            msg = affected > 0 ? "Đã thêm trọn bộ Outfit vào giỏ hàng 1 chạm (" + affected + " SP) (UC185)" : "Sản phẩm trong Outfit đã có trong giỏ hàng hoạt động";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, affected);
        } else {
            String flashType = affected > 0 ? "success" : "error";
            resp.sendRedirect(req.getContextPath() + "/marketing?uc=" + targetUc + extraParams
                    + "&flashType=" + flashType
                    + "&flashMessage=" + URLEncoder.encode(msg, StandardCharsets.UTF_8.name()));
        }
    }
}
