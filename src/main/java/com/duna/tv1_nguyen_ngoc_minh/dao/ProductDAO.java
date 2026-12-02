package com.duna.tv1_nguyen_ngoc_minh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M03 - San pham, Bien the SKU/Barcode, Media & Tag (UC053 - UC071).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class ProductDAO extends BaseDAO {

    // UC053: Xem danh sach san pham phan trang va sap xep moi nhat
    public List<Map<String, Object>> uc053_listProductsPaged(String keyword, int offset, int limit) {
        String sql = "SELECT p.product_id, p.product_code, p.product_name, c.category_name, "
                + "ISNULL(b.brand_name, N'DUNA') AS brand_name, p.base_price, p.cost_price, p.form_fit, "
                + "p.is_featured, p.is_active, p.sold_count "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN brands b ON p.brand_id = b.brand_id "
                + "WHERE p.product_name LIKE ? OR p.product_code LIKE ? "
                + "ORDER BY p.product_id DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat, Math.max(0, offset), Math.max(1, limit));
    }

    public int uc053_countProducts(String keyword) {
        String pat = likePattern(keyword);
        return queryInt("SELECT COUNT(*) FROM products p WHERE p.product_name LIKE ? OR p.product_code LIKE ?", pat, pat);
    }

    // UC054: Tim kiem san pham theo ma san pham hoac ten
    public List<Map<String, Object>> uc054_searchProducts(String keyword) {
        String sql = "SELECT p.product_id, p.product_code, p.product_name, c.category_name, p.base_price, p.cost_price, p.form_fit, p.is_active "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "WHERE p.product_code LIKE ? OR p.product_name LIKE ? ORDER BY p.product_id DESC";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat);
    }

    // UC055: Loc san pham theo danh muc, bo suu tap va khoang gia
    public List<Map<String, Object>> uc055_filterProducts(Integer categoryId, Integer collectionId,
                                                          double minPrice, double maxPrice, String keyword) {
        String sql = "SELECT p.product_id, p.product_code, p.product_name, p.base_price, p.cost_price, c.category_name, p.is_active "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "WHERE (? IS NULL OR p.category_id = ?) AND (? IS NULL OR p.collection_id = ?) "
                + "AND p.base_price BETWEEN ? AND ? AND p.is_active = 1 AND p.product_name LIKE ? "
                + "ORDER BY p.product_id DESC";
        return queryRows(sql, categoryId, categoryId, collectionId, collectionId, minPrice, maxPrice, likePattern(keyword));
    }

    // UC056: Xem chi tiet san pham kem danh muc, thuong hieu va bo suu tap
    public Map<String, Object> uc056_getProductDetail(int productId) {
        String sql = "SELECT p.*, c.category_name, b.brand_name, col.collection_name "
                + "FROM products p JOIN categories c ON p.category_id = c.category_id "
                + "LEFT JOIN brands b ON p.brand_id = b.brand_id "
                + "LEFT JOIN collections col ON p.collection_id = col.collection_id WHERE p.product_id = ?";
        return queryFirstRow(sql, productId);
    }

    // UC057: Them moi san pham thoi trang nam voi ma san pham duy nhat
    public int uc057_createProduct(String code, String name, String slug, int categoryId,
                                   Integer collectionId, Integer brandId, double basePrice,
                                   double costPrice, String material, String formFit, String desc, String care) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM products WHERE product_code = ?) "
                + "INSERT INTO products (product_code, product_name, slug, category_id, collection_id, brand_id, "
                + "base_price, cost_price, material_info, form_fit, description, care_instructions) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, code, code, name, slug, categoryId, collectionId, brandId,
                basePrice, costPrice, material, formFit, desc, care);
    }

    // UC058: Cap nhat thong tin, chat lieu, form dang va huong dan giat ui
    public int uc058_updateProductInfo(int productId, String materialInfo, String formFit, String careInstructions) {
        String sql = "UPDATE products SET material_info = ?, form_fit = ?, care_instructions = ?, updated_at = GETDATE() WHERE product_id = ?";
        return executeUpdate(sql, materialInfo, formFit, careInstructions, productId);
    }

    // UC059: Cap nhat gia ban niem yet va luu lich su thay doi gia
    public int uc059_updatePriceWithHistory(int productId, double newPrice, int changedByUserId, String reason) {
        String logSql = "INSERT INTO price_histories (product_id, old_price, new_price, changed_by, reason) "
                + "SELECT product_id, base_price, ?, ?, ? FROM products WHERE product_id = ?";
        executeUpdate(logSql, newPrice, changedByUserId, reason, productId);
        return executeUpdate("UPDATE products SET base_price = ?, updated_at = GETDATE() WHERE product_id = ?", newPrice, productId);
    }

    // Helper: Bat tat trang thai kinh doanh va danh dau san pham noi bat
    public int helper_toggleActiveAndFeature(int productId, boolean featured) {
        String sql = "UPDATE products SET is_active = CASE WHEN is_active = 1 THEN 0 ELSE 1 END, "
                + "is_featured = ?, updated_at = GETDATE() WHERE product_id = ?";
        return executeUpdate(sql, featured ? 1 : 0, productId);
    }

    // UC060: Ngung kinh doanh san pham (xoa mem) va an toan bo bien the
    public int uc060_softDeleteProduct(int productId) {
        int rows = executeUpdate("UPDATE products SET is_active = 0, updated_at = GETDATE() WHERE product_id = ?", productId);
        executeUpdate("UPDATE product_variants SET is_active = 0 WHERE product_id = ?", productId);
        return rows;
    }

    // Helper: Xoa vinh vien san pham chua tao bien the
    public int helper_deleteProductIfNoVariants(int productId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM product_variants WHERE product_id = ?) DELETE FROM products WHERE product_id = ?";
        return executeUpdate(sql, productId, productId);
    }

    // UC061: Xem top san pham ban chay theo so luong da ban
    public List<Map<String, Object>> uc061_getTopSellingProducts(int topN) {
        String sql = "SELECT TOP (?) product_id, product_code, product_name, sold_count, base_price "
                + "FROM products WHERE is_active = 1 ORDER BY sold_count DESC";
        return queryRows(sql, Math.max(1, topN));
    }

    // Helper: Tang luot xem san pham khi khach mo trang chi tiet
    public int helper_incrementViewCount(int productId) {
        return executeUpdate("UPDATE products SET view_count = view_count + 1 WHERE product_id = ?", productId);
    }

    // UC062: Xem danh sach bien the mau va size kem ton kho
    public List<Map<String, Object>> uc062_listVariantsWithStock(int productId, String skuKeyword) {
        String sql = "SELECT pv.variant_id, pv.sku, pv.barcode, c.color_name, s.size_code, "
                + "ISNULL(pv.price, p.base_price) AS sell_price, ISNULL(SUM(inv.stock_quantity), 0) AS stock_qty "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE pv.product_id = ? AND pv.sku LIKE ? "
                + "GROUP BY pv.variant_id, pv.sku, pv.barcode, c.color_name, s.size_code, pv.price, p.base_price";
        return queryRows(sql, productId, likePattern(skuKeyword));
    }

    // UC063: Them moi bien the san pham rang buoc duy nhat mau - size
    public int uc063_addUniqueVariant(int productId, int colorId, int sizeId, String sku, String barcode, double price) {
        return addUniqueVariantWithStock(productId, colorId, sizeId, sku, barcode, price, 0);
    }

    public int addUniqueVariantWithStock(int productId, int colorId, int sizeId, String sku, String barcode, double price, int initialStock) {
        if (queryInt("SELECT COUNT(*) FROM product_variants WHERE product_id = ? AND color_id = ? AND size_id = ?", productId, colorId, sizeId) > 0) {
            return -1;
        }
        String sql = "INSERT INTO product_variants (product_id, color_id, size_id, sku, barcode, price) VALUES (?, ?, ?, ?, ?, ?)";
        long vid = executeInsertGetId(sql, productId, colorId, sizeId, sku, barcode, price);
        if (vid > 0) {
            executeUpdate(
                    "INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) "
                            + "SELECT ?, (SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id ASC), ?",
                    vid, Math.max(0, initialStock));
            return 1;
        }
        return 0;
    }

    // UC033/UC034: Cap nhat dong thoi gia von COGS va gia ban niem yet + luu lich su gia
    public int updateCostAndBasePrice(int productId, double costPrice, double basePrice, int changedByUserId, String reason) {
        executeUpdate("UPDATE products SET cost_price = ?, updated_at = GETDATE() WHERE product_id = ?", costPrice, productId);
        return uc059_updatePriceWithHistory(productId, basePrice, changedByUserId, reason);
    }

    // UC038: Bo danh dau anh dai dien chinh truoc khi them anh chinh moi
    public int clearPrimaryMedia(int productId) {
        return executeUpdate("UPDATE product_media SET is_primary = 0 WHERE product_id = ?", productId);
    }

    // UC033/UC034: Xem lich su thay doi gia cua san pham
    public List<Map<String, Object>> getProductPriceHistory(int productId) {
        String sql = "SELECT ph.price_history_id, ph.old_price, ph.new_price, ph.reason, ph.changed_at, "
                + "ISNULL(u.full_name, N'Hệ thống') AS changed_by_name "
                + "FROM price_histories ph LEFT JOIN users u ON ph.changed_by = u.user_id "
                + "WHERE ph.product_id = ? ORDER BY ph.changed_at DESC, ph.price_history_id DESC";
        return queryRows(sql, productId);
    }

    // UC036: Dem so luong don hang da phat sinh cua san pham
    public int countOrdersForProduct(int productId) {
        return queryInt("SELECT COUNT(DISTINCT oi.order_id) FROM order_items oi JOIN product_variants pv ON oi.variant_id = pv.variant_id WHERE pv.product_id = ?", productId);
    }

    // UC064: Tu dong sinh ma SKU va barcode cho bien the moi
    public String uc064_generateSkuAndBackfillBarcodes(int productId, int colorId, int sizeId) {
        executeUpdate("UPDATE product_variants SET barcode = '8936' + RIGHT('00000000' + CAST(variant_id AS VARCHAR(8)), 8) WHERE barcode IS NULL");
        Map<String, Object> row = queryFirstRow(
                "SELECT p.product_code + '-' + UPPER(LEFT(c.color_group, 3)) + '-' + s.size_code AS generated_sku "
                        + "FROM products p, colors c, sizes s WHERE p.product_id = ? AND c.color_id = ? AND s.size_id = ?",
                productId, colorId, sizeId);
        return row == null ? "" : String.valueOf(row.get("generated_sku"));
    }

    // UC065: Cap nhat gia ban rieng cho bien the
    public int uc065_updateVariantPrice(int variantId, double price) {
        return executeUpdate("UPDATE product_variants SET price = ? WHERE variant_id = ?", price, variantId);
    }

    // UC066: Xoa bien the chua co ton kho va chua phat sinh don hang
    public int uc066_deleteVariantIfUnused(int variantId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM inventories WHERE variant_id = ? AND stock_quantity > 0) "
                + "AND NOT EXISTS (SELECT 1 FROM order_items WHERE variant_id = ?) "
                + "BEGIN DELETE FROM inventories WHERE variant_id = ?; DELETE FROM product_variants WHERE variant_id = ?; END";
        return executeUpdate(sql, variantId, variantId, variantId, variantId);
    }

    // UC067: Xem thu vien anh va video cua san pham theo mau sac
    public List<Map<String, Object>> uc067_listProductMedia(int productId) {
        String sql = "SELECT pm.media_id, pm.media_type, pm.media_url, pm.is_primary, c.color_name "
                + "FROM product_media pm LEFT JOIN colors c ON pm.color_id = c.color_id "
                + "WHERE pm.product_id = ? ORDER BY pm.is_primary DESC, pm.display_order";
        return queryRows(sql, productId);
    }

    // UC068: Tai len anh san pham gan voi tung mau sac
    public int uc068_addProductMedia(int productId, Integer colorId, String mediaUrl, boolean primary, int displayOrder) {
        String sql = "INSERT INTO product_media (product_id, color_id, media_type, media_url, is_primary, display_order) "
                + "VALUES (?, ?, 'IMAGE', ?, ?, ?)";
        return executeUpdate(sql, productId, colorId, mediaUrl, primary ? 1 : 0, displayOrder);
    }

    // Helper: Dat anh dai dien chinh hien thi tren website
    public int helper_setPrimaryMedia(int productId, int mediaId) {
        executeUpdate("UPDATE product_media SET is_primary = 0 WHERE product_id = ?", productId);
        return executeUpdate("UPDATE product_media SET is_primary = 1 WHERE media_id = ? AND product_id = ?", mediaId, productId);
    }

    // UC069: Xem danh sach the san pham kem so san pham duoc gan
    public List<Map<String, Object>> uc069_listProductTags(String keyword) {
        String sql = "SELECT t.tag_id, t.tag_name, t.slug, COUNT(m.product_id) AS total_products "
                + "FROM product_tags t LEFT JOIN product_tag_map m ON t.tag_id = m.tag_id "
                + "WHERE t.tag_name LIKE ? GROUP BY t.tag_id, t.tag_name, t.slug ORDER BY total_products DESC";
        return queryRows(sql, likePattern(keyword));
    }

    // UC070: Gan the cho san pham
    public int uc070_assignTagToProduct(int productId, int tagId) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM product_tag_map WHERE product_id = ? AND tag_id = ?) "
                + "INSERT INTO product_tag_map (product_id, tag_id) VALUES (?, ?)";
        return executeUpdate(sql, productId, tagId, productId, tagId);
    }

    // UC071: Go the khoi san pham
    public int uc071_removeTagFromProduct(int productId, int tagId) {
        return executeUpdate("DELETE FROM product_tag_map WHERE product_id = ? AND tag_id = ?", productId, tagId);
    }

    // UC041: Xoa hinh anh khoi thu vien media (khong xoa anh dai dien chinh neu dang co anh khac)
    public int deleteProductMedia(int mediaId) {
        return executeUpdate("DELETE FROM product_media WHERE media_id = ? AND is_primary = 0", mediaId);
    }

    // UC042: Thong ke tong so luong san pham theo tung danh muc
    public List<Map<String, Object>> getCategoryProductStats() {
        String sql = "SELECT c.category_id, c.category_name, "
                + "COUNT(p.product_id) AS total_products, "
                + "SUM(CASE WHEN p.is_active = 1 THEN 1 ELSE 0 END) AS active_products, "
                + "ISNULL(SUM(invAgg.so_luong), 0) AS total_stock "
                + "FROM categories c LEFT JOIN products p ON c.category_id = p.category_id "
                + "LEFT JOIN (SELECT pv.product_id, SUM(inv.stock_quantity) AS so_luong FROM product_variants pv JOIN inventories inv ON pv.variant_id = inv.variant_id GROUP BY pv.product_id) invAgg ON invAgg.product_id = p.product_id "
                + "GROUP BY c.category_id, c.category_name ORDER BY total_products DESC, c.category_name ASC";
        return queryRows(sql);
    }

    // UC045: Dong bang san pham khi het vai hoac xuong ngung gia cong
    public int freezeProduct(int productId, String reason) {
        String note = (reason == null || reason.trim().isEmpty()) ? "NGỪNG SẢN XUẤT" : reason.trim();
        int rows = executeUpdate(
                "UPDATE products SET is_active = 0, "
                        + "description = CASE WHEN ISNULL(description, N'') LIKE N'%[NGỪNG SẢN XUẤT]%' THEN ISNULL(description, N'') ELSE ISNULL(description, N'') + N' [NGỪNG SẢN XUẤT: ' + ? + N']' END, "
                        + "updated_at = GETDATE() WHERE product_id = ?",
                note, productId);
        executeUpdate("UPDATE product_variants SET is_active = 0 WHERE product_id = ?", productId);
        return rows;
    }

    // UC049: Cap nhat ma vach Barcode chuan hoa cho cac bien the con thieu
    public int backfillBarcodesForProduct(int productId) {
        String sql = "UPDATE pv SET pv.barcode = LEFT(UPPER(p.product_code) + '-' + CAST(pv.color_id AS VARCHAR(4)) + '-' + s.size_code, 20) "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE (? <= 0 OR pv.product_id = ?) AND (pv.barcode IS NULL OR LTRIM(RTRIM(pv.barcode)) = '')";
        return executeUpdate(sql, productId, productId);
    }

    // UC048: Sinh ma SKU chuan hoa
    public String generateSkuPreview(int productId, int colorId, int sizeId) {
        Map<String, Object> row = queryFirstRow(
                "SELECT p.product_code + '-' + UPPER(LEFT(ISNULL(c.color_group, 'C' + CAST(c.color_id AS VARCHAR(4))), 3)) + '-' + s.size_code AS sku, "
                        + "LEFT(UPPER(p.product_code) + '-' + CAST(c.color_id AS VARCHAR(4)) + '-' + s.size_code, 20) AS barcode "
                        + "FROM products p, colors c, sizes s WHERE p.product_id = ? AND c.color_id = ? AND s.size_id = ?",
                productId, colorId, sizeId);
        return row == null ? "" : String.valueOf(row.get("sku"));
    }

    // Danh sach rut gon tat ca san pham cho dropdown
    public List<Map<String, Object>> listProductsShort() {
        return queryRows("SELECT product_id, product_code, product_name, CAST(base_price AS BIGINT) AS base_price FROM products ORDER BY product_id DESC");
    }

    // UC046 (nang cao cho /variants): Xem bien the kem thong tin san pham, color_id, size_id
    public List<Map<String, Object>> listVariantsDetailed(int productId, String keyword) {
        String kw = keyword == null ? "" : keyword.trim();
        String pat = likePattern(kw);
        String sql = "SELECT pv.variant_id, pv.product_id, p.product_code, p.product_name, pv.color_id, pv.size_id, "
                + "pv.sku, ISNULL(pv.barcode, '') AS barcode, c.color_name, c.hex_code, s.size_code, "
                + "CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS sell_price, "
                + "ISNULL(SUM(inv.stock_quantity), 0) AS stock_qty, pv.is_active "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE (? <= 0 OR pv.product_id = ?) AND (? = '' OR pv.sku LIKE ? OR ISNULL(pv.barcode, '') LIKE ? OR p.product_name LIKE ?) "
                + "GROUP BY pv.variant_id, pv.product_id, p.product_code, p.product_name, pv.color_id, pv.size_id, "
                + "pv.sku, pv.barcode, c.color_name, c.hex_code, s.size_code, s.display_order, pv.price, p.base_price, pv.is_active "
                + "ORDER BY pv.product_id DESC, c.color_name, s.display_order";
        return queryRows(sql, productId, productId, kw, pat, pat, pat);
    }

    // --- Adapter cho giao dien quan-ly-san-pham.jsp (DUNA_MensWear 100 bang) ---
    public List<Map<String, Object>> listClassicProducts(String search, String cat, String status, int offset, int limit) {
        return listClassicProducts(search, cat, status, 0, -1, -1, "", offset, limit);
    }

    public List<Map<String, Object>> listClassicProducts(String search, String cat, String status,
                                                         int collectionId, double minPrice, double maxPrice,
                                                         String sortBy, int offset, int limit) {
        String kw = likePattern(search);
        String c = cat == null ? "" : cat.trim();
        String st = status == null ? "" : status.trim();
        String orderClause = "margin_desc".equalsIgnoreCase(sortBy)
                ? "ORDER BY (p.base_price - p.cost_price) DESC, p.product_id DESC "
                : ("price_asc".equalsIgnoreCase(sortBy) ? "ORDER BY p.base_price ASC, p.product_id DESC "
                : ("price_desc".equalsIgnoreCase(sortBy) ? "ORDER BY p.base_price DESC, p.product_id DESC "
                : "ORDER BY p.product_id DESC "));
        String sql = "SELECT p.product_id AS id, p.product_code AS maSP, p.product_name AS tenSP, "
                + "cat.category_name AS danhMuc, p.collection_id AS collectionId, ISNULL(col.collection_name, N'') AS boSuuTap, "
                + "ISNULL(b.brand_name, N'DUNA Basic') AS thuongHieu, "
                + "ISNULL(p.material_info, N'Cotton') AS chatLieu, ISNULL(p.form_fit, 'REGULAR_FIT') AS formDang, "
                + "ISNULL(p.care_instructions, N'') AS huongDanGiatUi, "
                + "CAST(p.base_price AS BIGINT) AS giaBan, CAST(p.cost_price AS BIGINT) AS giaNhap, "
                + "CAST((p.base_price - p.cost_price) AS BIGINT) AS loiNhuanGop, "
                + "CAST(ROUND(((p.base_price - p.cost_price) * 100.0 / NULLIF(p.base_price, 0)), 1) AS DECIMAL(5,1)) AS bienLoiNhuan, "
                + "ISNULL(invAgg.so_luong, 0) AS soLuong, "
                + "ISNULL(mediaOne.media_url, 'img/duna-logo.png') AS hinhAnh, "
                + "ISNULL(p.description, N'') AS moTa, "
                + "CASE WHEN p.is_active = 0 THEN N'Ngừng bán' "
                + "WHEN ISNULL(invAgg.so_luong, 0) <= 0 THEN N'Hết hàng' "
                + "ELSE N'Còn hàng' END AS trangThai, "
                + "CONVERT(VARCHAR(10), p.created_at, 120) AS ngayTao "
                + "FROM products p JOIN categories cat ON p.category_id = cat.category_id "
                + "LEFT JOIN categories pcat ON cat.parent_id = pcat.category_id "
                + "LEFT JOIN collections col ON p.collection_id = col.collection_id "
                + "LEFT JOIN brands b ON p.brand_id = b.brand_id "
                + "LEFT JOIN (SELECT pv.product_id, SUM(inv.stock_quantity) AS so_luong FROM product_variants pv JOIN inventories inv ON pv.variant_id = inv.variant_id GROUP BY pv.product_id) invAgg ON invAgg.product_id = p.product_id "
                + "OUTER APPLY (SELECT TOP 1 pm.media_url FROM product_media pm WHERE pm.product_id = p.product_id ORDER BY pm.is_primary DESC, pm.media_id ASC) mediaOne "
                + "WHERE (p.product_code LIKE ? OR p.product_name LIKE ? OR ISNULL(p.material_info, '') LIKE ?) "
                + "AND (? = '' OR cat.category_name = ? OR pcat.category_name = ?) "
                + "AND (? <= 0 OR p.collection_id = ?) "
                + "AND (? < 0 OR p.base_price >= ?) "
                + "AND (? < 0 OR p.base_price <= ?) "
                + "AND (? = '' "
                + "  OR (? = N'Ngừng bán' AND p.is_active = 0) "
                + "  OR (? = N'Hết hàng' AND p.is_active = 1 AND ISNULL(invAgg.so_luong, 0) <= 0) "
                + "  OR (? = N'Còn hàng' AND p.is_active = 1 AND ISNULL(invAgg.so_luong, 0) > 0)) "
                + orderClause + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        return queryRows(sql, kw, kw, kw, c, c, c, collectionId, collectionId, minPrice, minPrice, maxPrice, maxPrice,
                st, st, st, st, Math.max(0, offset), Math.max(1, limit));
    }

    public int countClassicProducts(String search, String cat, String status) {
        return countClassicProducts(search, cat, status, 0, -1, -1);
    }

    public int countClassicProducts(String search, String cat, String status, int collectionId, double minPrice, double maxPrice) {
        String kw = likePattern(search);
        String c = cat == null ? "" : cat.trim();
        String st = status == null ? "" : status.trim();
        String sql = "SELECT COUNT(*) FROM products p JOIN categories cat ON p.category_id = cat.category_id "
                + "LEFT JOIN categories pcat ON cat.parent_id = pcat.category_id "
                + "LEFT JOIN (SELECT pv.product_id, SUM(inv.stock_quantity) AS so_luong FROM product_variants pv JOIN inventories inv ON pv.variant_id = inv.variant_id GROUP BY pv.product_id) invAgg ON invAgg.product_id = p.product_id "
                + "WHERE (p.product_code LIKE ? OR p.product_name LIKE ? OR ISNULL(p.material_info, '') LIKE ?) "
                + "AND (? = '' OR cat.category_name = ? OR pcat.category_name = ?) "
                + "AND (? <= 0 OR p.collection_id = ?) "
                + "AND (? < 0 OR p.base_price >= ?) "
                + "AND (? < 0 OR p.base_price <= ?) "
                + "AND (? = '' "
                + "  OR (? = N'Ngừng bán' AND p.is_active = 0) "
                + "  OR (? = N'Hết hàng' AND p.is_active = 1 AND ISNULL(invAgg.so_luong, 0) <= 0) "
                + "  OR (? = N'Còn hàng' AND p.is_active = 1 AND ISNULL(invAgg.so_luong, 0) > 0))";
        return queryInt(sql, kw, kw, kw, c, c, c, collectionId, collectionId, minPrice, minPrice, maxPrice, maxPrice, st, st, st, st);
    }

    public List<Map<String, Object>> listClassicVariants(int productId) {
        String sql = "SELECT pv.variant_id AS id, pv.variant_id AS idBienThe, c.color_name AS mauSac, "
                + "s.size_code AS trongLuong, s.size_code AS size, pv.sku AS maBienThe, "
                + "ISNULL(NULLIF(pv.barcode, ''), pv.sku) AS barcode, "
                + "CAST(ISNULL(pv.price, p.base_price) AS BIGINT) AS giaBan, "
                + "ISNULL(SUM(inv.stock_quantity), 0) AS soLuong "
                + "FROM product_variants pv JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id JOIN sizes s ON pv.size_id = s.size_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "WHERE pv.product_id = ? AND pv.is_active = 1 "
                + "GROUP BY pv.variant_id, c.color_name, s.size_code, pv.sku, pv.barcode, pv.price, p.base_price "
                + "ORDER BY c.color_name, s.size_code";
        return queryRows(sql, productId);
    }

    public int saveClassicProduct(String maSP, String tenSP, String catName, String brandName,
                                  double giaBan, double giaNhap, String chatLieu, String formDang,
                                  String hinhAnh, String moTa, boolean active) {
        return saveClassicProduct(maSP, tenSP, catName, 0, brandName, giaBan, giaNhap, chatLieu, formDang, "", hinhAnh, moTa, active);
    }

    public int saveClassicProduct(String maSP, String tenSP, String catName, int collectionId, String brandName,
                                  double giaBan, double giaNhap, String chatLieu, String formDang,
                                  String careInstructions, String hinhAnh, String moTa, boolean active) {
        Integer catId = queryOne("SELECT TOP 1 category_id FROM categories WHERE category_name = ?", rs -> rs.getInt(1), catName);
        if (catId == null) catId = queryOne("SELECT TOP 1 category_id FROM categories ORDER BY category_id", rs -> rs.getInt(1));
        Integer brandId = queryOne("SELECT TOP 1 brand_id FROM brands WHERE brand_name = ?", rs -> rs.getInt(1), brandName);
        if (brandId == null) brandId = queryOne("SELECT TOP 1 brand_id FROM brands ORDER BY brand_id", rs -> rs.getInt(1));
        String safeCode;
        if (maSP == null || maSP.trim().isEmpty()) {
            Integer nextNum = queryOne("SELECT ISNULL(MAX(product_id), 0) + 1 FROM products", rs -> rs.getInt(1));
            int n = nextNum != null ? nextNum : 101;
            safeCode = String.format("SP%03d", n);
            while (queryInt("SELECT COUNT(*) FROM products WHERE product_code = ?", safeCode) > 0) {
                n++;
                safeCode = String.format("SP%03d", n);
            }
        } else {
            safeCode = maSP.trim().toUpperCase();
        }
        String safeForm = ("SLIM_FIT".equalsIgnoreCase(formDang) || "OVERSIZE".equalsIgnoreCase(formDang)) ? formDang.toUpperCase() : "REGULAR_FIT";
        String slug = safeCode.toLowerCase() + "-" + (System.currentTimeMillis() % 10000);
        Integer safeColId = collectionId > 0 ? collectionId : null;
        long pid = executeInsertGetId(
                "IF NOT EXISTS (SELECT 1 FROM products WHERE product_code = ?) "
                        + "INSERT INTO products (product_code, product_name, slug, category_id, collection_id, brand_id, base_price, cost_price, material_info, form_fit, care_instructions, description, is_active) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                safeCode, safeCode, tenSP, slug, catId, safeColId, brandId, giaBan, giaNhap, chatLieu, safeForm, careInstructions, moTa, active ? 1 : 0);
        if (pid > 0 && hinhAnh != null && !hinhAnh.trim().isEmpty()) {
            executeUpdate("INSERT INTO product_media (product_id, media_type, media_url, is_primary, display_order) VALUES (?, 'IMAGE', ?, 1, 1)",
                    pid, hinhAnh.trim());
        }
        return pid > 0 ? (int) pid : 0;
    }

    public int updateClassicProduct(int id, String tenSP, String catName, String brandName,
                                    double giaBan, double giaNhap, String chatLieu, String formDang,
                                    String hinhAnh, String moTa, boolean active) {
        return updateClassicProduct(id, tenSP, catName, 0, brandName, giaBan, giaNhap, chatLieu, formDang, "", hinhAnh, moTa, active, 1);
    }

    public int updateClassicProduct(int id, String tenSP, String catName, int collectionId, String brandName,
                                    double giaBan, double giaNhap, String chatLieu, String formDang,
                                    String careInstructions, String hinhAnh, String moTa, boolean active, int changedByUserId) {
        Integer catId = queryOne("SELECT TOP 1 category_id FROM categories WHERE category_name = ?", rs -> rs.getInt(1), catName);
        Integer brandId = queryOne("SELECT TOP 1 brand_id FROM brands WHERE brand_name = ?", rs -> rs.getInt(1), brandName);
        String safeForm = ("SLIM_FIT".equalsIgnoreCase(formDang) || "OVERSIZE".equalsIgnoreCase(formDang)) ? formDang.toUpperCase() : "REGULAR_FIT";
        Integer safeColId = collectionId > 0 ? collectionId : null;
        Number oldPriceNum = queryOne("SELECT base_price FROM products WHERE product_id = ?", rs -> rs.getBigDecimal(1), id);
        int updated = executeUpdate(
                "UPDATE products SET product_name = ?, category_id = ISNULL(?, category_id), collection_id = ?, brand_id = ISNULL(?, brand_id), "
                        + "base_price = ?, cost_price = ?, material_info = ?, form_fit = ?, care_instructions = ?, description = ?, is_active = ?, updated_at = GETDATE() "
                        + "WHERE product_id = ?",
                tenSP, catId, safeColId, brandId, giaBan, giaNhap, chatLieu, safeForm, careInstructions, moTa, active ? 1 : 0, id);
        if (updated > 0 && oldPriceNum != null && Math.round(oldPriceNum.doubleValue()) != Math.round(giaBan)) {
            executeUpdate("INSERT INTO price_histories (product_id, old_price, new_price, changed_by, reason) VALUES (?, ?, ?, ?, N'Cập nhật giá bán từ Quản lý sản phẩm')",
                    id, oldPriceNum.doubleValue(), giaBan, changedByUserId > 0 ? changedByUserId : 1);
        }
        if (updated > 0 && hinhAnh != null && !hinhAnh.trim().isEmpty()) {
            String newUrl = hinhAnh.trim();
            String currentUrl = queryOne(
                    "SELECT TOP 1 media_url FROM product_media WHERE product_id = ? ORDER BY is_primary DESC, media_id ASC",
                    rs -> rs.getString(1), id);
            if (currentUrl == null || !currentUrl.trim().equals(newUrl)) {
                executeUpdate("UPDATE product_media SET is_primary = 0 WHERE product_id = ?", id);
                executeUpdate("INSERT INTO product_media (product_id, media_type, media_url, is_primary, display_order) VALUES (?, 'IMAGE', ?, 1, 1)",
                        id, newUrl);
            }
        }
        return updated;
    }

    public int addClassicVariant(int productId, String colorName, String sizeCode, double giaBan, int soLuong, String barcode) {
        Integer colorId = queryOne("SELECT TOP 1 color_id FROM colors WHERE color_name = ?", rs -> rs.getInt(1), colorName);
        if (colorId == null) {
            colorId = (int) executeInsertGetId("INSERT INTO colors (color_name, hex_code, color_group) VALUES (?, '#1E293B', 'OTHER')", colorName);
        }
        Integer sizeId = queryOne("SELECT TOP 1 size_id FROM sizes WHERE size_code = ?", rs -> rs.getInt(1), sizeCode);
        if (sizeId == null) {
            sizeId = (int) executeInsertGetId("INSERT INTO sizes (size_code, category_type, display_order) VALUES (?, 'SHIRT', 99)", sizeCode);
        }
        String pCode = queryOne("SELECT product_code FROM products WHERE product_id = ?", rs -> rs.getString(1), productId);
        if (pCode == null || pCode.trim().isEmpty()) {
            pCode = String.format("SP%03d", productId);
        }
        String sku = pCode.trim().toUpperCase() + "-" + colorId + "-" + sizeCode.toUpperCase();
        String bc = (barcode == null || barcode.trim().isEmpty()) ? ("8936" + System.currentTimeMillis() % 100000000L) : barcode.trim();
        long vid = executeInsertGetId(
                "IF NOT EXISTS (SELECT 1 FROM product_variants WHERE product_id = ? AND color_id = ? AND size_id = ?) "
                        + "INSERT INTO product_variants (product_id, color_id, size_id, sku, barcode, price) VALUES (?, ?, ?, ?, ?, ?)",
                productId, colorId, sizeId, productId, colorId, sizeId, sku, bc, giaBan);
        if (vid > 0) {
            executeUpdate("INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, (SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id), ?)",
                    vid, Math.max(0, soLuong));
            return 1;
        }
        return 0;
    }

    public int editClassicVariant(int variantId, double giaBan, int soLuong, String barcode) {
        return editClassicVariant(variantId, null, null, giaBan, soLuong, barcode);
    }

    public int editClassicVariant(int variantId, String colorName, String sizeCode, double giaBan, int soLuong, String barcode) {
        Map<String, Object> cur = queryFirstRow("SELECT product_id, color_id, size_id FROM product_variants WHERE variant_id = ?", variantId);
        if (cur == null) {
            return 0;
        }
        int productId = ((Number) cur.get("product_id")).intValue();
        int newColorId = ((Number) cur.get("color_id")).intValue();
        int newSizeId = ((Number) cur.get("size_id")).intValue();
        if (colorName != null && !colorName.trim().isEmpty()) {
            Integer cId = queryOne("SELECT TOP 1 color_id FROM colors WHERE color_name = ?", rs -> rs.getInt(1), colorName.trim());
            if (cId == null) {
                cId = (int) executeInsertGetId("INSERT INTO colors (color_name, hex_code, color_group) VALUES (?, '#1E293B', 'OTHER')", colorName.trim());
            }
            if (cId != null && cId > 0) {
                newColorId = cId;
            }
        }
        if (sizeCode != null && !sizeCode.trim().isEmpty()) {
            Integer sId = queryOne("SELECT TOP 1 size_id FROM sizes WHERE size_code = ?", rs -> rs.getInt(1), sizeCode.trim());
            if (sId == null) {
                sId = (int) executeInsertGetId("INSERT INTO sizes (size_code, category_type, display_order) VALUES (?, 'SHIRT', 99)", sizeCode.trim());
            }
            if (sId != null && sId > 0) {
                newSizeId = sId;
            }
        }
        if (queryInt("SELECT COUNT(*) FROM product_variants WHERE product_id = ? AND color_id = ? AND size_id = ? AND variant_id <> ?",
                productId, newColorId, newSizeId, variantId) > 0) {
            return -1;
        }
        String bc = barcode == null ? "" : barcode.trim();
        executeUpdate("UPDATE product_variants SET color_id = ?, size_id = ?, price = ?, barcode = CASE WHEN ? <> '' THEN ? ELSE barcode END WHERE variant_id = ?",
                newColorId, newSizeId, giaBan, bc, bc, variantId);
        return updateClassicVariantStock(variantId, soLuong);
    }

    public int updateClassicVariantStock(int variantId, int newQty) {
        int safeQty = Math.max(0, newQty);
        Integer oldQtyObj = queryOne("SELECT TOP 1 stock_quantity FROM inventories WHERE variant_id = ? ORDER BY warehouse_id ASC",
                rs -> rs.getInt(1), variantId);
        int updated = executeUpdate(
                "UPDATE inventories SET stock_quantity = ?, updated_at = GETDATE() "
                        + "WHERE inventory_id = (SELECT TOP 1 inventory_id FROM inventories WHERE variant_id = ? ORDER BY warehouse_id ASC)",
                safeQty, variantId);
        Integer whId = queryOne("SELECT TOP 1 warehouse_id FROM inventories WHERE variant_id = ? ORDER BY warehouse_id ASC",
                rs -> rs.getInt(1), variantId);
        if (updated == 0) {
            whId = queryOne("SELECT TOP 1 warehouse_id FROM warehouses ORDER BY warehouse_id ASC", rs -> rs.getInt(1));
            if (whId != null) {
                updated = executeUpdate("INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                        variantId, whId, safeQty);
            }
        }
        if (updated > 0 && whId != null) {
            int delta = safeQty - (oldQtyObj != null ? oldQtyObj : 0);
            if (delta != 0) {
                executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reason) "
                                + "VALUES (?, ?, ?, ?, 'MANUAL_MATRIX', N'Cập nhật tồn kho từ Ma trận/Biến thể')",
                        variantId, whId, delta > 0 ? "RESTOCK" : "ADJUSTMENT", delta);
            }
        }
        return updated;
    }

    public int deleteClassicVariant(int variantId) {
        int refCount = queryInt(
                "SELECT (SELECT COUNT(*) FROM order_items WHERE variant_id = ?) "
                        + "+ (SELECT COUNT(*) FROM cart_items WHERE variant_id = ?) "
                        + "+ (SELECT COUNT(*) FROM purchase_order_items WHERE variant_id = ?) "
                        + "+ (SELECT COUNT(*) FROM stocktake_items WHERE variant_id = ?) "
                        + "+ (SELECT COUNT(*) FROM flash_sale_items WHERE variant_id = ?)",
                variantId, variantId, variantId, variantId, variantId);
        if (refCount == 0) {
            executeUpdate("DELETE FROM inventory_logs WHERE variant_id = ?", variantId);
            executeUpdate("DELETE FROM inventories WHERE variant_id = ?", variantId);
            return executeUpdate("DELETE FROM product_variants WHERE variant_id = ?", variantId);
        }
        executeUpdate("UPDATE inventories SET stock_quantity = 0, updated_at = GETDATE() WHERE variant_id = ?", variantId);
        return executeUpdate("UPDATE product_variants SET is_active = 0 WHERE variant_id = ?", variantId);
    }
}
