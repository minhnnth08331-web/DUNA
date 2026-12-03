package com.duna.tv4_nguyen_kieu_an.service;

import com.duna.tv4_nguyen_kieu_an.dao.MarketingDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M12 - Banner, Blog phoi do & Ban tin (UC197 - UC204).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class MarketingService {
    private final MarketingDAO marketingDAO = new MarketingDAO();

    public List<Map<String, Object>> listBanners(String kw) {
        return marketingDAO.uc197_listBanners(kw);
    }

    public int addBanner(String title, String img, String link, String pos, int order, String start, String end) {
        return marketingDAO.uc198_addBanner(title, img, link, pos, order, start, end);
    }

    public int updateBanner(int id, int order, String endDate) {
        return marketingDAO.helper_updateBanner(id, order, endDate);
    }

    public int hideExpiredBanners() {
        return marketingDAO.helper_hideExpiredBanners();
    }

    public int deleteBanner(int bannerId) {
        return marketingDAO.helper_deleteBanner(bannerId);
    }

    public List<Map<String, Object>> listBlogPosts(String kw) {
        return marketingDAO.uc199_listPublishedBlogPosts(kw);
    }

    public int createDraftPost(Integer catId, String title, String slug, String summary, String content, String thumb, int authorId) {
        return marketingDAO.uc200_createDraftPost(catId, title, slug, summary, content, thumb, authorId);
    }

    public int createPost(Integer catId, String title, String slug, String summary, String content, String thumb, int authorId, String status) {
        return marketingDAO.uc200_createPost(catId, title, slug, summary, content, thumb, authorId, status);
    }

    public int publishPost(int postId) {
        return marketingDAO.uc201_publishPost(postId);
    }

    public int deletePost(int postId) {
        return marketingDAO.helper_deletePost(postId);
    }

    public Map<String, Object> viewPost(String slug) {
        return marketingDAO.uc202_viewPostBySlug(slug);
    }

    public int addBlogCategory(String name, String slug) {
        return marketingDAO.uc203_addBlogCategory(name, slug);
    }

    public int subscribeNewsletter(String email) {
        return marketingDAO.uc204_subscribeNewsletter(email);
    }
}
