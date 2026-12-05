package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.CatalogProductService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.text.Normalizer;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller M03 - Danh muc, Bo suu tap, Mau sac, Size, Size Chart & Quy tac tu van size (UC001 - UC025).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "CategoryCatalogServlet", urlPatterns = {"/categories"})
public class CategoryCatalogServlet extends BaseServlet {
    private final CatalogProductService catalogService = new CatalogProductService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = RequestUtil.getString(req, "action", "");
        String uc = RequestUtil.getString(req, "uc", "");
        String tab = resolveTab(req.getParameter("tab"), uc);
        String keyword = RequestUtil.getString(req, "keyword", "");
        int catId = RequestUtil.getInt(req, "categoryId", 0);

        if ("testRecommendSize".equalsIgnoreCase(action) || "UC051".equalsIgnoreCase(uc)) {
            int testCatId = catId > 0 ? catId : 1;
            String formFit = RequestUtil.getString(req, "formFit", "REGULAR_FIT");
            double h = RequestUtil.getDouble(req, "heightCm", 172);
            double w = RequestUtil.getDouble(req, "weightKg", 68);
            Map<String, Object> rec = catalogService.recommendSize(testCatId, formFit, h, w);
            if (wantsJson(req) || "testRecommendSize".equalsIgnoreCase(action)) {
                Map<String, Object> payload = new LinkedHashMap<>();
                payload.put("ok", rec != null && !rec.isEmpty());
                payload.put("size", rec != null ? rec.get("size_code") : null);
                payload.put("formFit", formFit);
                payload.put("data", rec);
                writeJson(resp, 200, payload);
                return;
            }
            req.setAttribute("recommendedSize", rec);
        }

        List<Map<String, Object>> rows;
        if ("collections".equals(tab)) {
            rows = catalogService.listCollections(keyword);
        } else if ("colors".equals(tab)) {
            rows = catalogService.listColorsFiltered(keyword);
        } else if ("sizes".equals(tab)) {
            String catType = RequestUtil.getString(req, "categoryType", "");
            rows = catalogService.listSizesFiltered(keyword, catType);
            req.setAttribute("selectedCategoryType", catType);
        } else if ("sizechart".equals(tab)) {
            rows = catalogService.getSizeChart(catId);
        } else if ("sizerules".equals(tab)) {
            String formFit = RequestUtil.getString(req, "formFit", "");
            rows = catalogService.listSizeRules(catId, formFit);
            req.setAttribute("selectedFormFit", formFit);
        } else if ("brands".equals(tab)) {
            rows = catalogService.listBrands(keyword);
        } else {
            rows = catalogService.listCategoriesFiltered(keyword);
        }

        if (wantsJson(req)) {
            writeOkJson(resp, uc.isEmpty() ? tab.toUpperCase() : uc, "Thanh cong", rows);
            return;
        }

        req.setAttribute("activeCatTab", tab);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedCategoryId", catId);
        req.setAttribute("rows", rows);
        req.setAttribute("categories", catalogService.listCategoryTree());
        req.setAttribute("colors", catalogService.listColors());
        req.setAttribute("sizes", catalogService.listSizes(""));
        setResultRows(req, uc.isEmpty() ? "UC001" : uc, "Danh mục & Thuộc tính Thời trang", rows);
        forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/categories.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String tab = RequestUtil.getString(req, "tab", "categories");
        int affected = 0;
        String notice = "";

        if ("createCategory".equals(action)) {
            tab = "categories";
            String name = RequestUtil.getString(req, "categoryName", "");
            String rawSlug = RequestUtil.getString(req, "slug", "");
            String slug = rawSlug.isEmpty() ? slugify(name) : rawSlug.toLowerCase();
            int pId = RequestUtil.getInt(req, "parentId", 0);
            affected = catalogService.createCategory(
                    name, slug, pId > 0 ? pId : null,
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getInt(req, "displayOrder", 0));
            notice = affected > 0 ? "Đã thêm danh mục \"" + name + "\"." : "Slug danh mục đã tồn tại hoặc dữ liệu không hợp lệ.";
        } else if ("updateCategory".equals(action)) {
            tab = "categories";
            int id = RequestUtil.getInt(req, "categoryId", 0);
            String name = RequestUtil.getString(req, "categoryName", "");
            String rawSlug = RequestUtil.getString(req, "slug", "");
            String slug = rawSlug.isEmpty() ? slugify(name) : rawSlug.toLowerCase();
            int pId = RequestUtil.getInt(req, "parentId", 0);
            boolean active = !"0".equals(req.getParameter("isActive"));
            affected = catalogService.updateCategoryFull(
                    id, name, slug, pId > 0 ? pId : null,
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getInt(req, "displayOrder", 0), active);
            notice = affected > 0 ? "Đã cập nhật danh mục #" + id + "." : "Không thể cập nhật (trùng slug hoặc lỗi dữ liệu).";
        } else if ("deleteCategory".equals(action)) {
            tab = "categories";
            int id = RequestUtil.getInt(req, "categoryId", 0);
            affected = catalogService.deleteCategory(id);
            notice = affected > 0 ? "Đã xóa danh mục thành công." : "Không thể xóa: Danh mục đang có sản phẩm hoặc danh mục con.";
        } else if ("createCollection".equals(action)) {
            tab = "collections";
            String name = RequestUtil.getString(req, "collectionName", "");
            affected = catalogService.createCollection(
                    name,
                    RequestUtil.getString(req, "season", "ALL_SEASON"),
                    RequestUtil.getString(req, "bannerImageUrl", "/assets/banner_duna.jpg"),
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getString(req, "startDate", ""),
                    RequestUtil.getString(req, "endDate", ""));
            notice = affected > 0 ? "Đã thêm bộ sưu tập \"" + name + "\"." : "Không thể thêm bộ sưu tập.";
        } else if ("updateCollection".equals(action)) {
            tab = "collections";
            int id = RequestUtil.getInt(req, "collectionId", 0);
            boolean active = !"0".equals(req.getParameter("isActive"));
            affected = catalogService.updateCollectionFull(
                    id,
                    RequestUtil.getString(req, "collectionName", ""),
                    RequestUtil.getString(req, "season", "ALL_SEASON"),
                    RequestUtil.getString(req, "bannerImageUrl", ""),
                    RequestUtil.getString(req, "description", ""),
                    RequestUtil.getString(req, "startDate", ""),
                    RequestUtil.getString(req, "endDate", ""),
                    active);
            notice = affected > 0 ? "Đã cập nhật bộ sưu tập." : "Không thể cập nhật bộ sưu tập.";
        } else if ("deleteCollection".equals(action)) {
            tab = "collections";
            int id = RequestUtil.getInt(req, "collectionId", 0);
            affected = catalogService.deleteCollection(id);
            notice = affected > 0 ? "Đã xóa bộ sưu tập và gỡ liên kết sản phẩm về mặc định." : "Không tìm thấy bộ sưu tập.";
        } else if ("createColor".equals(action)) {
            tab = "colors";
            String colorName = RequestUtil.getString(req, "colorName", "");
            String hex = RequestUtil.getString(req, "hexCode", "#1F4E79");
            if (!hex.startsWith("#")) hex = "#" + hex;
            affected = catalogService.createColor(colorName, hex.toUpperCase(), RequestUtil.getString(req, "colorGroup", "OTHER").toUpperCase());
            notice = affected > 0 ? "Đã thêm màu \"" + colorName + "\"." : "Không thể thêm màu sắc.";
        } else if ("updateColor".equals(action)) {
            tab = "colors";
            int colorId = RequestUtil.getInt(req, "colorId", 0);
            String hex = RequestUtil.getString(req, "hexCode", "#1F4E79");
            if (!hex.startsWith("#")) hex = "#" + hex;
            affected = catalogService.updateColor(colorId,
                    RequestUtil.getString(req, "colorName", ""),
                    hex.toUpperCase(),
                    RequestUtil.getString(req, "colorGroup", "OTHER").toUpperCase());
            notice = affected > 0 ? "Đã cập nhật mã màu." : "Không thể cập nhật màu sắc.";
        } else if ("deleteColor".equals(action)) {
            tab = "colors";
            int colorId = RequestUtil.getInt(req, "colorId", 0);
            affected = catalogService.deleteColor(colorId);
            notice = affected > 0 ? "Đã xóa mã màu." : "Không thể xóa: Màu đang được sử dụng bởi biến thể hoặc ảnh sản phẩm.";
        } else if ("createSize".equals(action)) {
            tab = "sizes";
            String code = RequestUtil.getString(req, "sizeCode", "").toUpperCase();
            String type = RequestUtil.getString(req, "categoryType", "SHIRT").toUpperCase();
            affected = catalogService.createSize(code, type, RequestUtil.getInt(req, "displayOrder", 1));
            notice = affected > 0 ? "Đã thêm kích cỡ " + code + " (" + type + ")." : "Kích cỡ này đã tồn tại trong nhóm trang phục.";
        } else if ("updateSize".equals(action)) {
            tab = "sizes";
            int sizeId = RequestUtil.getInt(req, "sizeId", 0);
            String code = RequestUtil.getString(req, "sizeCode", "").toUpperCase();
            String type = RequestUtil.getString(req, "categoryType", "SHIRT").toUpperCase();
            affected = catalogService.updateSize(sizeId, code, type, RequestUtil.getInt(req, "displayOrder", 1));
            notice = affected > 0 ? "Đã cập nhật kích cỡ & thứ tự hiển thị." : "Không thể cập nhật (trùng mã trong cùng nhóm).";
        } else if ("deleteSize".equals(action)) {
            tab = "sizes";
            int sizeId = RequestUtil.getInt(req, "sizeId", 0);
            affected = catalogService.deleteSize(sizeId);
            notice = affected > 0 ? "Đã xóa kích cỡ." : "Không thể xóa: Kích cỡ đang gắn với biến thể hoặc bảng tư vấn size.";
        } else if ("createSizeChart".equals(action)) {
            tab = "sizechart";
            affected = catalogService.createSizeChart(
                    RequestUtil.getInt(req, "categoryId", 1),
                    RequestUtil.getInt(req, "sizeId", 1),
                    RequestUtil.getDouble(req, "minHeightCm", 160),
                    RequestUtil.getDouble(req, "maxHeightCm", 170),
                    RequestUtil.getDouble(req, "minWeightKg", 50),
                    RequestUtil.getDouble(req, "maxWeightKg", 60),
                    RequestUtil.getDouble(req, "minChestCm", 88),
                    RequestUtil.getDouble(req, "maxChestCm", 94),
                    RequestUtil.getDouble(req, "minWaistCm", 74),
                    RequestUtil.getDouble(req, "maxWaistCm", 80));
            notice = affected > 0 ? "Đã thêm thông số Size Chart." : "Không thể thêm thông số Size Chart.";
        } else if ("updateSizeChart".equals(action)) {
            tab = "sizechart";
            affected = catalogService.updateSizeChartFull(
                    RequestUtil.getInt(req, "chartDetailId", 0),
                    RequestUtil.getInt(req, "categoryId", 1),
                    RequestUtil.getInt(req, "sizeId", 1),
                    RequestUtil.getDouble(req, "minHeightCm", 160),
                    RequestUtil.getDouble(req, "maxHeightCm", 170),
                    RequestUtil.getDouble(req, "minWeightKg", 50),
                    RequestUtil.getDouble(req, "maxWeightKg", 60),
                    RequestUtil.getDouble(req, "minChestCm", 88),
                    RequestUtil.getDouble(req, "maxChestCm", 94),
                    RequestUtil.getDouble(req, "minWaistCm", 74),
                    RequestUtil.getDouble(req, "maxWaistCm", 80));
            notice = affected > 0 ? "Đã cập nhật bảng số đo Size Chart." : "Không thể cập nhật Size Chart.";
        } else if ("deleteSizeChart".equals(action)) {
            tab = "sizechart";
            affected = catalogService.deleteSizeChart(RequestUtil.getInt(req, "chartDetailId", 0));
            notice = affected > 0 ? "Đã xóa dòng thông số Size Chart." : "Không tìm thấy bản ghi Size Chart.";
        } else if ("createSizeRule".equals(action)) {
            tab = "sizerules";
            affected = catalogService.addSizeRule(
                    RequestUtil.getInt(req, "categoryId", 1),
                    RequestUtil.getString(req, "formFit", "REGULAR_FIT"),
                    RequestUtil.getDouble(req, "heightMin", 160),
                    RequestUtil.getDouble(req, "heightMax", 170),
                    RequestUtil.getDouble(req, "weightMin", 50),
                    RequestUtil.getDouble(req, "weightMax", 60),
                    RequestUtil.getInt(req, "recommendedSizeId", 1));
            notice = affected > 0 ? "Đã thêm quy tắc tư vấn Size mới." : "Không thể thêm quy tắc tư vấn Size.";
        } else if ("updateSizeRule".equals(action)) {
            tab = "sizerules";
            affected = catalogService.updateSizeRule(
                    RequestUtil.getInt(req, "ruleId", 0),
                    RequestUtil.getInt(req, "categoryId", 1),
                    RequestUtil.getString(req, "formFit", "REGULAR_FIT"),
                    RequestUtil.getDouble(req, "heightMin", 160),
                    RequestUtil.getDouble(req, "heightMax", 170),
                    RequestUtil.getDouble(req, "weightMin", 50),
                    RequestUtil.getDouble(req, "weightMax", 60),
                    RequestUtil.getInt(req, "recommendedSizeId", 1));
            notice = affected > 0 ? "Đã cập nhật quy tắc tư vấn Size." : "Không thể cập nhật quy tắc tư vấn Size.";
        } else if ("deleteSizeRule".equals(action)) {
            tab = "sizerules";
            affected = catalogService.deleteSizeRule(RequestUtil.getInt(req, "ruleId", 0));
            notice = affected > 0 ? "Đã xóa quy tắc tư vấn Size." : "Không tìm thấy quy tắc cần xóa.";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, notice.isEmpty() ? "Thanh cong" : notice, affected);
        } else {
            String encodedNotice = URLEncoder.encode(notice, "UTF-8");
            resp.sendRedirect(req.getContextPath() + "/categories?tab=" + tab
                    + "&msg=" + (affected > 0 ? "ok" : "skip")
                    + (notice.isEmpty() ? "" : "&notice=" + encodedNotice));
        }
    }

    private String resolveTab(String rawTab, String uc) {
        if (rawTab != null && !rawTab.trim().isEmpty()) {
            return rawTab.trim().toLowerCase();
        }
        if ("UC042".equalsIgnoreCase(uc)) return "collections";
        if ("UC044".equalsIgnoreCase(uc)) return "brands";
        if ("UC046".equalsIgnoreCase(uc)) return "colors";
        if ("UC048".equalsIgnoreCase(uc)) return "sizes";
        if ("UC050".equalsIgnoreCase(uc)) return "sizechart";
        if ("UC051".equalsIgnoreCase(uc) || "UC022".equalsIgnoreCase(uc)) return "sizerules";
        return "categories";
    }

    private String slugify(String input) {
        if (input == null || input.trim().isEmpty()) {
            return "danh-muc-" + (System.currentTimeMillis() % 10000L);
        }
        String norm = Normalizer.normalize(input.trim().toLowerCase(), Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd')
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("^-+|-+$", "");
        return norm.isEmpty() ? "danh-muc-" + (System.currentTimeMillis() % 10000L) : norm;
    }
}
