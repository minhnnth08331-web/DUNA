package com.duna.tv4_nguyen_kieu_an.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M12 - Banner, Blog phoi do & Ban tin Newsletter (UC197 - UC204).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class MarketingDAO extends BaseDAO {

    // UC197: Xem danh sach banner theo vi tri hien thi tren website
    public List<Map<String, Object>> uc197_listBanners(String keyword) {
        String sql = "SELECT banner_id, title, image_url, link_url, banner_position, display_order, start_date, end_date, is_active "
                + "FROM banners WHERE title LIKE ? ORDER BY banner_position, display_order";
        return queryRows(sql, likePattern(keyword));
    }

    // UC198: Them moi banner quang cao kem anh va lien ket
    public int uc198_addBanner(String title, String imageUrl, String linkUrl, String position,
                               int displayOrder, String startDate, String endDate) {
        if (title == null || title.trim().isEmpty()) {
            return 0;
        }
        String pos = position == null ? "HOME_HERO" : position.trim().toUpperCase();
        if (!"HOME_HERO".equals(pos) && !"HOME_MID".equals(pos) && !"SIDEBAR".equals(pos) && !"POPUP".equals(pos)) {
            pos = "HOME_HERO";
        }
        return executeUpdate("INSERT INTO banners (title, image_url, link_url, banner_position, display_order, start_date, end_date) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)", title.trim(), imageUrl, linkUrl, pos, displayOrder, startDate, endDate);
    }

    // Helper: Xoa banner quang cao
    public int helper_deleteBanner(int bannerId) {
        return executeUpdate("DELETE FROM banners WHERE banner_id = ?", bannerId);
    }

    // Helper: Cap nhat thoi gian hien thi va thu tu banner
    public int helper_updateBanner(int bannerId, int displayOrder, String endDate) {
        return executeUpdate("UPDATE banners SET display_order = ?, end_date = ? WHERE banner_id = ?",
                displayOrder, endDate, bannerId);
    }

    // Helper: Tu dong an banner het han hien thi
    public int helper_hideExpiredBanners() {
        return executeUpdate("UPDATE banners SET is_active = 0 WHERE is_active = 1 AND end_date < GETDATE()");
    }

    // UC199: Xem danh sach bai viet phoi do theo chuyen muc (hien thi ca PUBLISHED va DRAFT cho CMS)
    public List<Map<String, Object>> uc199_listPublishedBlogPosts(String keyword) {
        String sql = "SELECT p.post_id, p.title, p.slug, ISNULL(c.category_name, N'Cẩm nang DUNA') AS category_name, "
                + "p.summary, p.status, p.published_at, p.view_count "
                + "FROM blog_posts p LEFT JOIN blog_categories c ON p.blog_category_id = c.blog_category_id "
                + "WHERE (p.title LIKE ? OR ISNULL(p.summary, N'') LIKE ?) ORDER BY p.post_id DESC";
        String kw = likePattern(keyword);
        return queryRows(sql, kw, kw);
    }

    // UC200: Soan bai viet moi (DRAFT hoac PUBLISHED)
    public int uc200_createDraftPost(Integer categoryId, String title, String slug, String summary,
                                     String content, String thumbUrl, int authorId) {
        return uc200_createPost(categoryId, title, slug, summary, content, thumbUrl, authorId, "PUBLISHED");
    }

    public int uc200_createPost(Integer categoryId, String title, String slug, String summary,
                                String content, String thumbUrl, int authorId, String status) {
        if (title == null || title.trim().isEmpty()) {
            return 0;
        }
        String finalSlug = (slug == null || slug.trim().isEmpty()) ? ("post-" + System.currentTimeMillis()) : slug.trim();
        String finalStatus = "DRAFT".equalsIgnoreCase(status) ? "DRAFT" : "PUBLISHED";
        String sql = "IF NOT EXISTS (SELECT 1 FROM blog_posts WHERE slug = ?) "
                + "INSERT INTO blog_posts (blog_category_id, title, slug, summary, content, thumbnail_url, author_id, status, published_at) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, CASE WHEN ? = 'PUBLISHED' THEN GETDATE() ELSE NULL END)";
        return executeUpdate(sql, finalSlug, categoryId, title.trim(), finalSlug, summary, content, thumbUrl, authorId, finalStatus, finalStatus);
    }

    // UC201: Xuat ban bai viet len website
    public int uc201_publishPost(int postId) {
        return executeUpdate("UPDATE blog_posts SET status = 'PUBLISHED', published_at = GETDATE(), updated_at = GETDATE() "
                + "WHERE post_id = ?", postId);
    }

    // Helper: Xoa bai viet Blog
    public int helper_deletePost(int postId) {
        return executeUpdate("DELETE FROM blog_posts WHERE post_id = ?", postId);
    }

    // UC202: Xem bai viet theo duong dan va tang luot xem
    public Map<String, Object> uc202_viewPostBySlug(String slug) {
        executeUpdate("UPDATE blog_posts SET view_count = view_count + 1 WHERE slug = ?", slug);
        return queryFirstRow("SELECT post_id, title, summary, content, view_count, published_at FROM blog_posts WHERE slug = ? AND status = 'PUBLISHED'", slug);
    }

    // UC203: Them moi chuyen muc bai viet
    public int uc203_addBlogCategory(String name, String slug) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM blog_categories WHERE slug = ?) INSERT INTO blog_categories (category_name, slug) VALUES (?, ?)";
        return executeUpdate(sql, slug, name, slug);
    }

    // UC204: Dang ky nhan ban tin khuyen mai qua email
    public int uc204_subscribeNewsletter(String email) {
        executeUpdate("IF NOT EXISTS (SELECT 1 FROM newsletter_subscribers WHERE email = ?) INSERT INTO newsletter_subscribers (email) VALUES (?)",
                email, email);
        return executeUpdate("UPDATE newsletter_subscribers SET is_active = 1 WHERE email = ?", email);
    }

    // UC242: Cap nhat bai viet & thumbnail CMS
    public int uc242_updateBlogPost(int postId, String title, String summary, String thumbUrl, String status) {
        if (postId <= 0 || title == null || title.trim().isEmpty()) return 0;
        String finalStatus = "DRAFT".equalsIgnoreCase(status) ? "DRAFT" : "PUBLISHED";
        return executeUpdate(
                "UPDATE blog_posts SET title = ?, summary = ?, thumbnail_url = CASE WHEN ? <> '' THEN ? ELSE thumbnail_url END, "
                        + "status = ?, updated_at = GETDATE() WHERE post_id = ?",
                title.trim(), summary, thumbUrl == null ? "" : thumbUrl.trim(), thumbUrl == null ? "" : thumbUrl.trim(), finalStatus, postId);
    }

    // ================= PHAN HE PHONG CACH & PHỐI ĐỒ (UC159 - UC188) =================

    public List<Map<String, Object>> uc159_listOccasions(String kw) {
        String p = likePattern(kw);
        return queryRows("SELECT occasion_id, occasion_code, occasion_name, formal_level, season, weather_condition "
                + "FROM occasions WHERE occasion_name LIKE ? OR occasion_code LIKE ? ORDER BY formal_level ASC, occasion_id ASC", p, p);
    }

    public int uc160_addOccasion(String name, int formalLevel, String season, String weather) {
        if (name == null || name.trim().isEmpty()) return 0;
        if (queryInt("SELECT COUNT(*) FROM occasions WHERE occasion_name = ?", name.trim()) > 0) return -1;
        String code = "OCC-" + (System.currentTimeMillis() % 100000L);
        return executeUpdate("INSERT INTO occasions (occasion_code, occasion_name, formal_level, season, weather_condition) VALUES (?, ?, ?, ?, ?)",
                code, name.trim(), Math.max(1, Math.min(5, formalLevel)), season, weather);
    }

    public int uc161_updateOccasion(int id, int formalLevel, String season, String weather) {
        return executeUpdate("UPDATE occasions SET formal_level = ?, season = ?, weather_condition = ? WHERE occasion_id = ?",
                Math.max(1, Math.min(5, formalLevel)), season, weather, id);
    }

    public int uc162_deleteOccasion(int id) {
        if (queryInt("SELECT COUNT(*) FROM outfits WHERE occasion_id = ?", id) > 0) return -1;
        return executeUpdate("DELETE FROM occasions WHERE occasion_id = ?", id);
    }

    public List<Map<String, Object>> uc163_listOutfits(String kw, int formalLevel) {
        String p = likePattern(kw);
        return queryRows("SELECT o.outfit_id, o.outfit_code, o.outfit_name, o.occasion_id, occ.occasion_name, occ.formal_level, "
                + "o.style_type, o.target_body_shape_id, ISNULL(bs.shape_name, N'Mọi vóc dáng') AS shape_name, "
                + "ISNULL(o.description, N'') AS description, ISNULL(o.thumbnail_url, '') AS thumbnail_url, "
                + "ISNULL(o.banner_url, '') AS banner_url, o.is_active, "
                + "(SELECT COUNT(*) FROM outfit_items oi WHERE oi.outfit_id = o.outfit_id) AS item_count, "
                + "(SELECT ISNULL(SUM(p2.base_price), 0) FROM outfit_items oi2 JOIN products p2 ON oi2.product_id = p2.product_id WHERE oi2.outfit_id = o.outfit_id) AS combo_price "
                + "FROM outfits o JOIN occasions occ ON o.occasion_id = occ.occasion_id "
                + "LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id "
                + "WHERE (o.outfit_name LIKE ? OR o.outfit_code LIKE ? OR occ.occasion_name LIKE ?) "
                + "AND (? <= 0 OR occ.formal_level >= ?) "
                + "ORDER BY o.outfit_id DESC", p, p, p, formalLevel, formalLevel);
    }

    public List<Map<String, Object>> uc188_outfitStatsByOccasion() {
        return queryRows("SELECT occ.occasion_id, occ.occasion_name, occ.formal_level, COUNT(o.outfit_id) AS total_outfits "
                + "FROM occasions occ LEFT JOIN outfits o ON occ.occasion_id = o.occasion_id "
                + "GROUP BY occ.occasion_id, occ.occasion_name, occ.formal_level ORDER BY total_outfits DESC, occ.formal_level ASC");
    }

    public int uc164_addOutfit(String name, int occasionId, String styleType, int bodyShapeId, String desc) {
        if (name == null || name.trim().isEmpty()) return 0;
        String code = "OUTFIT-" + (System.currentTimeMillis() % 100000L);
        return executeUpdate("INSERT INTO outfits (outfit_code, outfit_name, occasion_id, style_type, target_body_shape_id, description, is_active) "
                + "VALUES (?, ?, ?, ?, ?, ?, 1)", code, name.trim(), occasionId, styleType, bodyShapeId, desc);
    }

    public int uc167_updateOutfit(int outfitId, int bodyShapeId, String desc, String thumbUrl, String bannerUrl) {
        return executeUpdate("UPDATE outfits SET target_body_shape_id = ?, description = ?, "
                + "thumbnail_url = CASE WHEN ? <> '' THEN ? ELSE thumbnail_url END, "
                + "banner_url = CASE WHEN ? <> '' THEN ? ELSE banner_url END WHERE outfit_id = ?",
                bodyShapeId, desc,
                thumbUrl == null ? "" : thumbUrl.trim(), thumbUrl == null ? "" : thumbUrl.trim(),
                bannerUrl == null ? "" : bannerUrl.trim(), bannerUrl == null ? "" : bannerUrl.trim(),
                outfitId);
    }

    public int uc170_deleteOutfit(int outfitId) {
        executeUpdate("DELETE FROM outfit_items WHERE outfit_id = ?", outfitId);
        executeUpdate("DELETE FROM outfit_performance_analytics WHERE outfit_id = ?", outfitId);
        executeUpdate("DELETE FROM user_saved_outfits WHERE outfit_id = ?", outfitId);
        executeUpdate("DELETE FROM user_outfit_wishlists WHERE outfit_id = ?", outfitId);
        return executeUpdate("DELETE FROM outfits WHERE outfit_id = ?", outfitId);
    }

    public List<Map<String, Object>> uc165_listOutfitItems(int outfitId) {
        return queryRows("SELECT oi.outfit_item_id, oi.outfit_id, o.outfit_code, o.outfit_name, oi.product_id, "
                + "p.product_code, p.product_name, p.base_price, oi.item_role, oi.is_optional "
                + "FROM outfit_items oi JOIN outfits o ON oi.outfit_id = o.outfit_id JOIN products p ON oi.product_id = p.product_id "
                + "WHERE (? <= 0 OR oi.outfit_id = ?) ORDER BY oi.outfit_id DESC, oi.is_optional ASC, oi.outfit_item_id ASC",
                outfitId, outfitId);
    }

    public int uc165_addOutfitItem(int outfitId, int productId, String itemRole, boolean isOptional) {
        return executeUpdate("INSERT INTO outfit_items (outfit_id, product_id, item_role, is_optional) VALUES (?, ?, ?, ?)",
                outfitId, productId, itemRole, isOptional ? 1 : 0);
    }

    public int uc166_toggleOutfitItemOptional(int itemId) {
        return executeUpdate("UPDATE outfit_items SET is_optional = CASE WHEN is_optional = 1 THEN 0 ELSE 1 END WHERE outfit_item_id = ?", itemId);
    }

    public int uc169_deleteOutfitItem(int itemId) {
        return executeUpdate("DELETE FROM outfit_items WHERE outfit_item_id = ?", itemId);
    }

    public List<Map<String, Object>> uc171_listBodyShapes() {
        return queryRows("SELECT body_shape_id, shape_code, shape_name, description, styling_tip FROM body_shapes ORDER BY body_shape_id ASC");
    }

    public int uc172_addBodyShape(String name, String desc, String stylingTip) {
        if (name == null || name.trim().isEmpty()) return 0;
        if (queryInt("SELECT COUNT(*) FROM body_shapes WHERE shape_name = ?", name.trim()) > 0) return -1;
        String code = "SHAPE-" + (System.currentTimeMillis() % 100000L);
        return executeUpdate("INSERT INTO body_shapes (shape_code, shape_name, description, styling_tip) VALUES (?, ?, ?, ?)",
                code, name.trim(), desc, stylingTip);
    }

    public int uc173_updateBodyShape(int id, String desc, String stylingTip) {
        return executeUpdate("UPDATE body_shapes SET description = ?, styling_tip = ? WHERE body_shape_id = ?",
                desc, stylingTip, id);
    }

    public List<Map<String, Object>> uc174_listColorRules() {
        return queryRows("SELECT cmr.rule_id, cmr.top_color_id, c1.color_name AS top_color, ISNULL(c1.hex_code, '#111827') AS top_hex, "
                + "cmr.bottom_color_id, c2.color_name AS bottom_color, ISNULL(c2.hex_code, '#374151') AS bottom_hex, "
                + "cmr.matching_harmony_score, cmr.style_note "
                + "FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id "
                + "JOIN colors c2 ON cmr.bottom_color_id = c2.color_id ORDER BY cmr.matching_harmony_score DESC, cmr.rule_id ASC");
    }

    public int uc175_addColorRule(int topColorId, int bottomColorId, int score, String styleNote) {
        return executeUpdate("IF NOT EXISTS (SELECT 1 FROM color_matching_rules WHERE top_color_id = ? AND bottom_color_id = ?) "
                + "INSERT INTO color_matching_rules (top_color_id, bottom_color_id, matching_harmony_score, style_note) VALUES (?, ?, ?, ?)",
                topColorId, bottomColorId, topColorId, bottomColorId, Math.max(1, Math.min(5, score)), styleNote);
    }

    public int uc176_updateColorRule(int ruleId, int score, String styleNote) {
        return executeUpdate("UPDATE color_matching_rules SET matching_harmony_score = ?, style_note = ? WHERE rule_id = ?",
                Math.max(1, Math.min(5, score)), styleNote, ruleId);
    }

    public int uc178_deleteColorRule(int ruleId) {
        return executeUpdate("DELETE FROM color_matching_rules WHERE rule_id = ?", ruleId);
    }

    public List<Map<String, Object>> uc179_recommendOutfits(int bodyShapeId, int occasionId) {
        return queryRows("SELECT o.outfit_id, o.outfit_code, o.outfit_name, occ.occasion_name, o.style_type, bs.shape_name, "
                + "ISNULL(o.description, N'') AS description "
                + "FROM outfits o JOIN occasions occ ON o.occasion_id = occ.occasion_id "
                + "LEFT JOIN body_shapes bs ON o.target_body_shape_id = bs.body_shape_id "
                + "WHERE (? <= 0 OR o.target_body_shape_id = ?) AND (? <= 0 OR o.occasion_id = ?) AND o.is_active = 1 "
                + "ORDER BY o.outfit_id DESC", bodyShapeId, bodyShapeId, occasionId, occasionId);
    }

    public List<Map<String, Object>> uc180_recommendBottomColors(int topColorId) {
        return queryRows("SELECT cmr.rule_id, c1.color_name AS top_color, c2.color_name AS bottom_color, ISNULL(c2.hex_code, '#1f2937') AS bottom_hex, "
                + "cmr.matching_harmony_score, cmr.style_note "
                + "FROM color_matching_rules cmr JOIN colors c1 ON cmr.top_color_id = c1.color_id "
                + "JOIN colors c2 ON cmr.bottom_color_id = c2.color_id "
                + "WHERE (? <= 0 OR cmr.top_color_id = ?) ORDER BY cmr.matching_harmony_score DESC", topColorId, topColorId);
    }

    public int uc181_logRecommendation(int userId, int outfitId, String reason) {
        return executeUpdate("INSERT INTO outfit_recommendation_logs (user_id, outfit_id, recommendation_reason) VALUES (?, ?, ?)",
                userId > 0 ? userId : 4, outfitId, reason);
    }

    public List<Map<String, Object>> uc183_listSavedOutfits(int userId) {
        return queryRows("SELECT uso.saved_outfit_id, uso.user_id, u.full_name AS user_name, uso.outfit_id, uso.outfit_name, "
                + "o.outfit_code, o.style_type, uso.created_at "
                + "FROM user_saved_outfits uso JOIN outfits o ON uso.outfit_id = o.outfit_id "
                + "LEFT JOIN users u ON uso.user_id = u.user_id "
                + "WHERE (? <= 0 OR uso.user_id = ?) ORDER BY uso.saved_outfit_id DESC", userId, userId);
    }

    public int uc182_saveUserOutfit(int userId, int outfitId, String customName) {
        int uid = userId > 0 ? userId : 4;
        return executeUpdate("IF NOT EXISTS (SELECT 1 FROM user_saved_outfits WHERE user_id = ? AND outfit_id = ?) "
                + "INSERT INTO user_saved_outfits (user_id, outfit_id, outfit_name) VALUES (?, ?, ?)",
                uid, outfitId, uid, outfitId, customName);
    }

    public int uc184_deleteSavedOutfit(int savedOutfitId) {
        return executeUpdate("DELETE FROM user_saved_outfits WHERE saved_outfit_id = ?", savedOutfitId);
    }

    public int uc185_addOutfitToCart(int outfitId) {
        return executeUpdate("INSERT INTO cart_items (cart_id, variant_id, outfit_id, quantity, unit_price) "
                + "SELECT (SELECT TOP 1 cart_id FROM carts WHERE status = 'ACTIVE'), pv.variant_id, oi.outfit_id, 1, pv.price "
                + "FROM outfit_items oi JOIN product_variants pv ON oi.product_id = pv.product_id "
                + "WHERE oi.outfit_id = ? AND pv.variant_id = (SELECT MIN(variant_id) FROM product_variants WHERE product_id = oi.product_id) "
                + "AND NOT EXISTS (SELECT 1 FROM cart_items ci WHERE ci.cart_id = (SELECT TOP 1 cart_id FROM carts WHERE status = 'ACTIVE') AND ci.variant_id = pv.variant_id)",
                outfitId);
    }

    public List<Map<String, Object>> helper_listColors() {
        return queryRows("SELECT color_id, color_name, hex_code FROM colors ORDER BY color_id ASC");
    }

    public List<Map<String, Object>> helper_listProducts() {
        return queryRows("SELECT TOP 120 product_id, product_code, product_name, base_price FROM products WHERE is_active = 1 ORDER BY product_code ASC");
    }

    public List<Map<String, Object>> helper_listUsers() {
        return queryRows("SELECT TOP 100 user_id, full_name, email FROM users ORDER BY user_id ASC");
    }
}
