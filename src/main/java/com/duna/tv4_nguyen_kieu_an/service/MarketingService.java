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

    public int updateBlogPost(int postId, String title, String summary, String thumbUrl, String status) {
        return marketingDAO.uc242_updateBlogPost(postId, title, summary, thumbUrl, status);
    }

    public List<Map<String, Object>> listOccasions(String kw) { return marketingDAO.uc159_listOccasions(kw); }
    public int addOccasion(String name, int level, String season, String weather) { return marketingDAO.uc160_addOccasion(name, level, season, weather); }
    public int updateOccasion(int id, int level, String season, String weather) { return marketingDAO.uc161_updateOccasion(id, level, season, weather); }
    public int deleteOccasion(int id) { return marketingDAO.uc162_deleteOccasion(id); }

    public List<Map<String, Object>> listOutfits(String kw, int level) { return marketingDAO.uc163_listOutfits(kw, level); }
    public List<Map<String, Object>> outfitStatsByOccasion() { return marketingDAO.uc188_outfitStatsByOccasion(); }
    public int addOutfit(String name, int occId, String style, int bsId, String desc) { return marketingDAO.uc164_addOutfit(name, occId, style, bsId, desc); }
    public int updateOutfit(int outfitId, int bsId, String desc, String thumb, String banner) { return marketingDAO.uc167_updateOutfit(outfitId, bsId, desc, thumb, banner); }
    public int deleteOutfit(int outfitId) { return marketingDAO.uc170_deleteOutfit(outfitId); }

    public List<Map<String, Object>> listOutfitItems(int outfitId) { return marketingDAO.uc165_listOutfitItems(outfitId); }
    public int addOutfitItem(int outfitId, int productId, String role, boolean opt) { return marketingDAO.uc165_addOutfitItem(outfitId, productId, role, opt); }
    public int toggleOutfitItemOptional(int itemId) { return marketingDAO.uc166_toggleOutfitItemOptional(itemId); }
    public int deleteOutfitItem(int itemId) { return marketingDAO.uc169_deleteOutfitItem(itemId); }

    public List<Map<String, Object>> listBodyShapes() { return marketingDAO.uc171_listBodyShapes(); }
    public int addBodyShape(String name, String desc, String tip) { return marketingDAO.uc172_addBodyShape(name, desc, tip); }
    public int updateBodyShape(int id, String desc, String tip) { return marketingDAO.uc173_updateBodyShape(id, desc, tip); }

    public List<Map<String, Object>> listColorRules() { return marketingDAO.uc174_listColorRules(); }
    public int addColorRule(int topId, int botId, int score, String note) { return marketingDAO.uc175_addColorRule(topId, botId, score, note); }
    public int updateColorRule(int ruleId, int score, String note) { return marketingDAO.uc176_updateColorRule(ruleId, score, note); }
    public int deleteColorRule(int ruleId) { return marketingDAO.uc178_deleteColorRule(ruleId); }

    public List<Map<String, Object>> recommendOutfits(int bsId, int occId) { return marketingDAO.uc179_recommendOutfits(bsId, occId); }
    public List<Map<String, Object>> recommendBottomColors(int topId) { return marketingDAO.uc180_recommendBottomColors(topId); }
    public int logRecommendation(int uid, int oid, String reason) { return marketingDAO.uc181_logRecommendation(uid, oid, reason); }
    public List<Map<String, Object>> listSavedOutfits(int uid) { return marketingDAO.uc183_listSavedOutfits(uid); }
    public int saveUserOutfit(int uid, int oid, String name) { return marketingDAO.uc182_saveUserOutfit(uid, oid, name); }
    public int deleteSavedOutfit(int id) { return marketingDAO.uc184_deleteSavedOutfit(id); }
    public int addOutfitToCart(int oid) { return marketingDAO.uc185_addOutfitToCart(oid); }

    public List<Map<String, Object>> listColors() { return marketingDAO.helper_listColors(); }
    public List<Map<String, Object>> listProducts() { return marketingDAO.helper_listProducts(); }
    public List<Map<String, Object>> listUsers() { return marketingDAO.helper_listUsers(); }
}
