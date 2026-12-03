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
}
