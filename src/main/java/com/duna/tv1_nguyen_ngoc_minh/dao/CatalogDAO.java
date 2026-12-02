package com.duna.tv1_nguyen_ngoc_minh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M03 - Danh muc, Bo suu tap, Thuong hieu, Mau sac, Size & Tu van size (UC039 - UC052).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class CatalogDAO extends BaseDAO {

    // UC039 / UC001: Xem cay danh muc san pham da cap (cha - con) kem bo loc
    public List<Map<String, Object>> uc039_listCategoryTree() {
        return listCategoriesFiltered("");
    }

    public List<Map<String, Object>> listCategoriesFiltered(String keyword) {
        String sql = "SELECT c.category_id, c.category_name, c.slug, c.parent_id, p.category_name AS parent_name, "
                + "p.display_order AS parent_order, c.description, c.display_order, c.is_active, "
                + "(SELECT COUNT(*) FROM products pr WHERE pr.category_id = c.category_id) AS product_count "
                + "FROM categories c LEFT JOIN categories p ON c.parent_id = p.category_id "
                + "WHERE (? = '' OR c.category_name LIKE ? OR c.slug LIKE ?) "
                + "ORDER BY ISNULL(p.display_order, c.display_order) ASC, ISNULL(c.parent_id, c.category_id) ASC, "
                + "CASE WHEN c.parent_id IS NULL THEN 0 ELSE 1 END ASC, c.display_order ASC, c.category_id ASC";
        String kw = keyword == null ? "" : keyword.trim();
        String pat = likePattern(kw);
        return queryRows(sql, kw, pat, pat);
    }

    // UC040 / UC002: Them moi danh muc san pham kem slug chuan SEO
    public int uc040_createCategory(String name, String slug, Integer parentId, String description, int displayOrder) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM categories WHERE slug = ?) "
                + "INSERT INTO categories (category_name, slug, parent_id, description, display_order) VALUES (?, ?, ?, ?, ?)";
        return executeUpdate(sql, slug, name, slug, parentId, description, displayOrder);
    }

    // UC041 / UC003: Cap nhat ten, mo ta va anh dai dien danh muc
    public int uc041_updateCategory(int categoryId, String name, String description, String imageUrl) {
        String img = imageUrl == null ? "" : imageUrl.trim();
        String sql = "UPDATE categories SET category_name = ?, description = ?, "
                + "image_url = CASE WHEN ? <> '' THEN ? ELSE image_url END WHERE category_id = ?";
        return executeUpdate(sql, name, description, img, img, categoryId);
    }

    // UC003 & UC005: Cap nhat day du danh muc va cay phan cap Cha - Con
    public int updateCategoryFull(int categoryId, String name, String slug, Integer parentId, String description,
                                  int displayOrder, boolean active) {
        Integer safeParent = (parentId != null && parentId > 0 && parentId != categoryId) ? parentId : null;
        String safeSlug = (slug == null || slug.trim().isEmpty()) ? ("cat-" + categoryId) : slug.trim().toLowerCase();
        String sql = "IF NOT EXISTS (SELECT 1 FROM categories WHERE slug = ? AND category_id <> ?) "
                + "UPDATE categories SET category_name = ?, slug = ?, parent_id = ?, description = ?, "
                + "display_order = ?, is_active = ? WHERE category_id = ?";
        return executeUpdate(sql, safeSlug, categoryId, name, safeSlug, safeParent, description, displayOrder, active ? 1 : 0, categoryId);
    }

    // Helper / UC004: Xoa danh muc va kiem tra san pham, danh muc con
    public int helper_deleteCategoryIfUnused(int categoryId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM products WHERE category_id = ?) "
                + "AND NOT EXISTS (SELECT 1 FROM categories WHERE parent_id = ?) "
                + "DELETE FROM categories WHERE category_id = ?";
        return executeUpdate(sql, categoryId, categoryId, categoryId);
    }

    // UC042 / UC006: Xem danh sach bo suu tap thoi trang theo mua
    public List<Map<String, Object>> uc042_listCollections(String keyword) {
        String sql = "SELECT c.collection_id, c.collection_name, c.season, c.banner_image_url, c.description, "
                + "c.start_date, c.end_date, c.is_active, "
                + "(SELECT COUNT(*) FROM products p WHERE p.collection_id = c.collection_id) AS product_count "
                + "FROM collections c WHERE c.collection_name LIKE ? ORDER BY c.collection_id DESC";
        return queryRows(sql, likePattern(keyword));
    }

    // UC043 / UC007: Them moi bo suu tap Xuan He / Thu Dong kem banner
    public int uc043_createCollection(String name, String season, String bannerUrl, String desc, String startDate, String endDate) {
        String normSeason = normalizeCollectionSeason(season);
        String sd = (startDate == null || startDate.trim().isEmpty()) ? null : startDate.trim();
        String ed = (endDate == null || endDate.trim().isEmpty()) ? null : endDate.trim();
        String sql = "INSERT INTO collections (collection_name, season, banner_image_url, description, start_date, end_date) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, name, normSeason, bannerUrl, desc, sd, ed);
    }

    private String normalizeCollectionSeason(String raw) {
        if (raw == null) return "ALL_SEASON";
        String u = raw.trim().toUpperCase();
        if ("SPRING_SUMMER".equals(u) || "FALL_WINTER".equals(u) || "ALL_SEASON".equals(u)) {
            return u;
        }
        String lower = raw.trim().toLowerCase();
        if (lower.contains("xuân") || lower.contains("xuan") || lower.contains("hè") || lower.contains("he") || lower.contains("spring") || lower.contains("summer")) {
            return "SPRING_SUMMER";
        }
        if (lower.contains("thu") || lower.contains("đông") || lower.contains("dong") || lower.contains("fall") || lower.contains("winter")) {
            return "FALL_WINTER";
        }
        return "ALL_SEASON";
    }

    // Helper: Cap nhat thoi gian ap dung va banner bo suu tap
    public int helper_updateCollection(int collectionId, String endDate, String bannerUrl) {
        String sql = "UPDATE collections SET end_date = ?, banner_image_url = ? WHERE collection_id = ?";
        return executeUpdate(sql, endDate, bannerUrl, collectionId);
    }

    // UC008: Cap nhat day du bo suu tap
    public int updateCollectionFull(int collectionId, String name, String season, String bannerUrl,
                                    String description, String startDate, String endDate, boolean active) {
        String normSeason = normalizeCollectionSeason(season);
        String sd = (startDate == null || startDate.trim().isEmpty()) ? null : startDate.trim();
        String ed = (endDate == null || endDate.trim().isEmpty()) ? null : endDate.trim();
        String sql = "UPDATE collections SET collection_name = ?, season = ?, banner_image_url = ?, description = ?, "
                + "start_date = ?, end_date = ?, is_active = ? WHERE collection_id = ?";
        return executeUpdate(sql, name, normSeason, bannerUrl, description, sd, ed, active ? 1 : 0, collectionId);
    }

    // Helper / UC009: Xoa bo suu tap va go lien ket san pham
    public int helper_deleteCollection(int collectionId) {
        executeUpdate("UPDATE products SET collection_id = NULL WHERE collection_id = ?", collectionId);
        return executeUpdate("DELETE FROM collections WHERE collection_id = ?", collectionId);
    }

    // UC044: Xem danh sach thuong hieu kem so luong san pham
    public List<Map<String, Object>> uc044_listBrands(String keyword) {
        String sql = "SELECT b.brand_id, b.brand_name, b.description, COUNT(p.product_id) AS total_products "
                + "FROM brands b LEFT JOIN products p ON b.brand_id = p.brand_id "
                + "WHERE b.brand_name LIKE ? GROUP BY b.brand_id, b.brand_name, b.description ORDER BY total_products DESC";
        return queryRows(sql, likePattern(keyword));
    }

    // UC045: Them moi thuong hieu hoac dong san pham
    public int uc045_createBrand(String brandName, String logoUrl, String description) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM brands WHERE brand_name = ?) "
                + "INSERT INTO brands (brand_name, logo_url, description) VALUES (?, ?, ?)";
        return executeUpdate(sql, brandName, brandName, logoUrl, description);
    }

    // UC046 / UC010: Xem bang mau sac chuan kem ma hex
    public List<Map<String, Object>> uc046_listColors() {
        return listColorsFiltered("");
    }

    public List<Map<String, Object>> listColorsFiltered(String keyword) {
        String kw = keyword == null ? "" : keyword.trim();
        String pat = likePattern(kw);
        String sql = "SELECT c.color_id, c.color_name, c.hex_code, c.color_group, "
                + "(SELECT COUNT(*) FROM product_variants pv WHERE pv.color_id = c.color_id) AS variant_count "
                + "FROM colors c WHERE (? = '' OR c.color_name LIKE ? OR ISNULL(c.color_group, '') LIKE ? OR c.hex_code LIKE ?) "
                + "ORDER BY c.color_group, c.color_id ASC";
        return queryRows(sql, kw, pat, pat, pat);
    }

    // UC047 / UC011: Them moi mau sac va ma hex truc quan
    public int uc047_createColor(String colorName, String hexCode, String colorGroup) {
        String sql = "INSERT INTO colors (color_name, hex_code, color_group) VALUES (?, ?, ?)";
        return executeUpdate(sql, colorName, hexCode, colorGroup);
    }

    // UC012: Cap nhat ten mau sac, ma hex va nhom mau
    public int updateColor(int colorId, String colorName, String hexCode, String colorGroup) {
        String sql = "UPDATE colors SET color_name = ?, hex_code = ?, color_group = ? WHERE color_id = ?";
        return executeUpdate(sql, colorName, hexCode, colorGroup, colorId);
    }

    // Helper / UC013: Xoa mau sac va kiem tra bien the + media dang su dung
    public int helper_deleteColorIfUnused(int colorId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM product_variants WHERE color_id = ?) "
                + "AND NOT EXISTS (SELECT 1 FROM product_media WHERE color_id = ?) "
                + "DELETE FROM colors WHERE color_id = ?";
        return executeUpdate(sql, colorId, colorId, colorId);
    }

    // UC048 / UC014: Xem danh sach kich co theo loai trang phuc
    public List<Map<String, Object>> uc048_listSizes(String keyword) {
        return listSizesFiltered(keyword, "");
    }

    public List<Map<String, Object>> listSizesFiltered(String keyword, String categoryType) {
        String kw = keyword == null ? "" : keyword.trim();
        String ct = categoryType == null ? "" : categoryType.trim().toUpperCase();
        String sql = "SELECT s.size_id, s.size_code, s.category_type, s.display_order, "
                + "(SELECT COUNT(*) FROM product_variants pv WHERE pv.size_id = s.size_id) AS variant_count "
                + "FROM sizes s WHERE (? = '' OR s.size_code LIKE ?) AND (? = '' OR s.category_type = ?) "
                + "ORDER BY s.category_type, s.display_order ASC, s.size_id ASC";
        return queryRows(sql, kw, likePattern(kw), ct, ct);
    }

    // UC049 / UC015: Them moi kich co
    public int uc049_createSize(String sizeCode, String categoryType, int displayOrder) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM sizes WHERE size_code = ? AND category_type = ?) "
                + "INSERT INTO sizes (size_code, category_type, display_order) VALUES (?, ?, ?)";
        return executeUpdate(sql, sizeCode, categoryType, sizeCode, categoryType, displayOrder);
    }

    // UC016: Cap nhat ma size, nhom trang phuc va thu tu sap xep
    public int updateSize(int sizeId, String sizeCode, String categoryType, int displayOrder) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM sizes WHERE size_code = ? AND category_type = ? AND size_id <> ?) "
                + "UPDATE sizes SET size_code = ?, category_type = ?, display_order = ? WHERE size_id = ?";
        return executeUpdate(sql, sizeCode, categoryType, sizeId, sizeCode, categoryType, displayOrder, sizeId);
    }

    // Helper / UC017: Xoa kich co va kiem tra rang buoc voi bien the, size chart, size rules
    public int helper_deleteSizeIfUnused(int sizeId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM product_variants WHERE size_id = ?) "
                + "AND NOT EXISTS (SELECT 1 FROM size_chart_details WHERE size_id = ?) "
                + "AND NOT EXISTS (SELECT 1 FROM size_recommendation_rules WHERE recommended_size_id = ?) "
                + "DELETE FROM sizes WHERE size_id = ?";
        return executeUpdate(sql, sizeId, sizeId, sizeId, sizeId);
    }

    // UC050 / UC018: Xem bang thong so size chuan theo danh muc (0 = tat ca)
    public List<Map<String, Object>> uc050_getSizeChart(int categoryId) {
        String sql = "SELECT d.chart_detail_id, d.category_id, d.size_id, c.category_name, s.size_code, "
                + "d.min_height_cm, d.max_height_cm, d.min_weight_kg, d.max_weight_kg, "
                + "d.min_chest_cm, d.max_chest_cm, d.min_waist_cm, d.max_waist_cm "
                + "FROM size_chart_details d JOIN sizes s ON d.size_id = s.size_id "
                + "JOIN categories c ON d.category_id = c.category_id "
                + "WHERE (? <= 0 OR d.category_id = ?) ORDER BY c.category_name, s.display_order";
        return queryRows(sql, categoryId, categoryId);
    }

    // UC019: Them moi dong thong so chuan Size Chart
    public int createSizeChartDetail(int categoryId, int sizeId, double minH, double maxH,
                                     double minW, double maxW, double minChest, double maxChest,
                                     double minWaist, double maxWaist) {
        String sql = "INSERT INTO size_chart_details (category_id, size_id, min_height_cm, max_height_cm, "
                + "min_weight_kg, max_weight_kg, min_chest_cm, max_chest_cm, min_waist_cm, max_waist_cm) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, categoryId, sizeId, minH, maxH, minW, maxW, minChest, maxChest, minWaist, maxWaist);
    }

    // Helper / UC020: Cap nhat khoang chieu cao, can nang, vong nguc trong bang size
    public int helper_updateSizeChart(int chartDetailId, double minH, double maxH, double minChest, double maxChest) {
        String sql = "UPDATE size_chart_details SET min_height_cm = ?, max_height_cm = ?, min_chest_cm = ?, max_chest_cm = ? "
                + "WHERE chart_detail_id = ?";
        return executeUpdate(sql, minH, maxH, minChest, maxChest, chartDetailId);
    }

    // UC020: Cap nhat day du Size Chart
    public int updateSizeChartDetailFull(int chartDetailId, int categoryId, int sizeId,
                                         double minH, double maxH, double minW, double maxW,
                                         double minChest, double maxChest, double minWaist, double maxWaist) {
        String sql = "UPDATE size_chart_details SET category_id = ?, size_id = ?, min_height_cm = ?, max_height_cm = ?, "
                + "min_weight_kg = ?, max_weight_kg = ?, min_chest_cm = ?, max_chest_cm = ?, min_waist_cm = ?, max_waist_cm = ? "
                + "WHERE chart_detail_id = ?";
        return executeUpdate(sql, categoryId, sizeId, minH, maxH, minW, maxW, minChest, maxChest, minWaist, maxWaist, chartDetailId);
    }

    // UC021: Xoa quy chuan khoang do khoi Size Chart
    public int deleteSizeChartDetail(int chartDetailId) {
        return executeUpdate("DELETE FROM size_chart_details WHERE chart_detail_id = ?", chartDetailId);
    }

    // UC022: Xem bang ma tran quy tac tu van size
    public List<Map<String, Object>> listSizeRules(int categoryId, String formFit) {
        String ff = formFit == null ? "" : formFit.trim().toUpperCase();
        String sql = "SELECT r.rule_id, r.category_id, c.category_name, r.form_fit, r.height_min, r.height_max, "
                + "r.weight_min, r.weight_max, r.recommended_size_id, s.size_code "
                + "FROM size_recommendation_rules r "
                + "JOIN categories c ON r.category_id = c.category_id "
                + "JOIN sizes s ON r.recommended_size_id = s.size_id "
                + "WHERE (? <= 0 OR r.category_id = ?) AND (? = '' OR r.form_fit = ?) "
                + "ORDER BY c.category_name, r.form_fit, r.height_min ASC";
        return queryRows(sql, categoryId, categoryId, ff, ff);
    }

    // UC051: Tu van size tu dong theo chieu cao va can nang khach nhap
    public Map<String, Object> uc051_recommendSize(int categoryId, String formFit, double heightCm, double weightKg) {
        String sql = "SELECT TOP 1 s.size_id, s.size_code, r.form_fit FROM size_recommendation_rules r "
                + "JOIN sizes s ON r.recommended_size_id = s.size_id "
                + "WHERE r.category_id = ? AND r.form_fit = ? AND ? BETWEEN r.height_min AND r.height_max "
                + "AND ? BETWEEN r.weight_min AND r.weight_max";
        return queryFirstRow(sql, categoryId, formFit, heightCm, weightKg);
    }

    // UC052 / UC023: Them moi quy tac tu van size cho form dang Slim fit / Oversize
    public int uc052_addSizeRecommendationRule(int categoryId, String formFit, double hMin, double hMax,
                                               double wMin, double wMax, int recommendedSizeId) {
        String sql = "INSERT INTO size_recommendation_rules (category_id, form_fit, height_min, height_max, weight_min, weight_max, recommended_size_id) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, categoryId, formFit, hMin, hMax, wMin, wMax, recommendedSizeId);
    }

    // UC024: Dieu chinh nguong chieu cao & can nang quy tac tu van size
    public int updateSizeRule(int ruleId, int categoryId, String formFit, double hMin, double hMax,
                              double wMin, double wMax, int recommendedSizeId) {
        String sql = "UPDATE size_recommendation_rules SET category_id = ?, form_fit = ?, height_min = ?, height_max = ?, "
                + "weight_min = ?, weight_max = ?, recommended_size_id = ? WHERE rule_id = ?";
        return executeUpdate(sql, categoryId, formFit, hMin, hMax, wMin, wMax, recommendedSizeId, ruleId);
    }

    // UC025: Xoa quy tac tu van size loi thoi
    public int deleteSizeRule(int ruleId) {
        return executeUpdate("DELETE FROM size_recommendation_rules WHERE rule_id = ?", ruleId);
    }
}
