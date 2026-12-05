package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.uc.Tv1UcDispatcher;
import com.duna.common.uc.UcRegistry;
import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.ProductDAO;
import com.duna.tv1_nguyen_ngoc_minh.service.CatalogProductService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller M03 - Quan ly San pham, Gia von/VAT, Gallery Anh, Bien the SKU/Barcode & Excel (UC026 - UC051).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "ProductServlet", urlPatterns = {"/products", "/ProductServlet", "/variants"})
public class ProductServlet extends BaseServlet {
    private final CatalogProductService productService = new CatalogProductService();
    private final ProductDAO productDAO = new ProductDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String action = RequestUtil.getString(req, "action", "");
        String uc = RequestUtil.getString(req, "uc", "");

        if ("1".equals(req.getParameter("ajaxDetailAll"))) {
            int pid = RequestUtil.getInt(req, "id", RequestUtil.getInt(req, "productId", 1));
            Map<String, Object> prod = productService.getProductDetail(pid);
            List<Map<String, Object>> variants = productDAO.listClassicVariants(pid);
            List<Map<String, Object>> specs = new ArrayList<>();
            specs.add(spec("Chất liệu vải", prod != null && prod.get("material_info") != null ? String.valueOf(prod.get("material_info")) : "Cotton cao cấp DUNA"));
            String rawForm = prod != null && prod.get("form_fit") != null ? String.valueOf(prod.get("form_fit")) : "REGULAR_FIT";
            specs.add(spec("Form dáng", formatFormFitVi(rawForm)));
            specs.add(spec("Thương hiệu", prod != null && prod.get("brand_name") != null ? String.valueOf(prod.get("brand_name")) : "DUNA Men's Wear"));
            specs.add(spec("Hướng dẫn giặt ủi", prod != null && prod.get("care_instructions") != null ? String.valueOf(prod.get("care_instructions")) : "Giặt máy nhẹ, ủi nhiệt độ vừa"));
            Map<String, Object> payload = new LinkedHashMap<>();
            payload.put("variants", variants);
            payload.put("specs", specs);
            writeJson(resp, 200, payload);
            return;
        }

        if ("uc12".equalsIgnoreCase(action)) {
            int pid = RequestUtil.getInt(req, "id", RequestUtil.getInt(req, "productId", 1));
            List<Map<String, Object>> variants = productDAO.listClassicVariants(pid);
            writeJson(resp, 200, variants);
            return;
        }

        if ("getMedia".equalsIgnoreCase(action)) {
            int pid = RequestUtil.getInt(req, "productId", RequestUtil.getInt(req, "id", 1));
            List<Map<String, Object>> media = productService.listMedia(pid);
            writeOkJson(resp, "UC037", "Danh sách ảnh sản phẩm", media);
            return;
        }

        if ("getPriceHistory".equalsIgnoreCase(action)) {
            int pid = RequestUtil.getInt(req, "productId", RequestUtil.getInt(req, "id", 1));
            Map<String, Object> prod = productService.getProductDetail(pid);
            List<Map<String, Object>> history = productDAO.getProductPriceHistory(pid);
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("product", prod);
            data.put("history", history);
            writeOkJson(resp, "UC033", "Lịch sử giá & giá vốn", data);
            return;
        }

        if ("generateSku".equalsIgnoreCase(action)) {
            int pid = RequestUtil.getInt(req, "productId", 1);
            int colorId = RequestUtil.getInt(req, "colorId", 1);
            int sizeId = RequestUtil.getInt(req, "sizeId", 1);
            String sku = productService.generateSkuPreview(pid, colorId, sizeId);
            Map<String, Object> data = new LinkedHashMap<>();
            data.put("sku", sku);
            data.put("barcode", "8936" + String.format("%04d%02d%02d", pid, colorId, sizeId));
            writeOkJson(resp, "UC048", "Sinh mã SKU thành công", data);
            return;
        }

        if ("uc16".equalsIgnoreCase(action)) {
            double h = RequestUtil.getDouble(req, "height", 170);
            double w = RequestUtil.getDouble(req, "weight", 65);
            String size = (h >= 178 || w >= 78) ? "XL" : ((h >= 172 || w >= 68) ? "L" : ((h >= 165 || w >= 58) ? "M" : "S"));
            Map<String, Object> res = new LinkedHashMap<>();
            res.put("height", h);
            res.put("weight", w);
            res.put("recommendedSize", size);
            writeJson(resp, 200, res);
            return;
        }

        if ("exportExcel".equalsIgnoreCase(action)) {
            String search = RequestUtil.getString(req, "search", RequestUtil.getString(req, "keyword", ""));
            String cat = RequestUtil.getString(req, "cat", "");
            String status = RequestUtil.getString(req, "status", "");
            int colId = RequestUtil.getInt(req, "collectionId", 0);
            double minP = parseOptionalPrice(req.getParameter("minPrice"));
            double maxP = parseOptionalPrice(req.getParameter("maxPrice"));
            String sortBy = RequestUtil.getString(req, "sort", "");
            List<Map<String, Object>> listSP = productDAO.listClassicProducts(search, cat, status, colId, minP, maxP, sortBy, 0, 2000);
            List<Map<String, Object>> excelRows = new ArrayList<>();
            int idx = 1;
            for (Map<String, Object> sp : listSP) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("STT", idx++);
                row.put("Mã SP", sp.get("maSP"));
                row.put("Tên Sản Phẩm", sp.get("tenSP"));
                row.put("Danh Mục", sp.get("danhMuc"));
                row.put("Bộ Sưu Tập", sp.get("boSuuTap"));
                row.put("Thương Hiệu", sp.get("thuongHieu"));
                row.put("Chất Liệu", sp.get("chatLieu"));
                row.put("Form Dáng", formatFormFitVi(String.valueOf(sp.get("formDang"))));
                row.put("Hướng Dẫn Giặt Ủi", sp.get("huongDanGiatUi"));
                row.put("Giá Vốn (VNĐ)", sp.get("giaNhap"));
                row.put("Giá Bán Niêm Yết (VNĐ)", sp.get("giaBan"));
                double giaBanVal = sp.get("giaBan") instanceof Number ? ((Number) sp.get("giaBan")).doubleValue() : 0;
                row.put("Giá Sau VAT 8% (VNĐ)", Math.round(giaBanVal * 1.08));
                row.put("Lợi Nhuận Gộp (VNĐ)", sp.get("loiNhuanGop"));
                row.put("Biên Lợi Nhuận (%)", sp.get("bienLoiNhuan"));
                row.put("Tồn Kho", sp.get("soLuong"));
                row.put("Trạng Thái", sp.get("trangThai"));
                excelRows.add(row);
            }
            ExcelExportUtil.writeExcel(resp, "DUNA_DanhSachSanPham.xlsx", "SanPham_DUNA", excelRows);
            return;
        }

        if ("/variants".equals(servletPath) || "UC062".equalsIgnoreCase(uc)) {
            int productId = RequestUtil.getInt(req, "productId", RequestUtil.getInt(req, "id", 0));
            String kw = RequestUtil.getString(req, "keyword", "");
            List<Map<String, Object>> rows = productService.listVariantsDetailed(productId, kw);
            if (wantsJson(req)) {
                writeOkJson(resp, "UC046", "Thanh cong", rows);
                return;
            }
            req.setAttribute("productsList", productService.listProductsShort());
            req.setAttribute("colors", productService.listColors());
            req.setAttribute("sizes", productService.listSizes(""));
            req.setAttribute("selectedProductId", productId);
            req.setAttribute("variants", rows);
            setResultRows(req, "UC046", "Biến thể SKU & Barcode", rows);
            forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/variants.jsp");
            return;
        }

        String search = RequestUtil.getString(req, "search", RequestUtil.getString(req, "keyword", ""));
        if ("/products".equals(servletPath) && !uc.isEmpty()) {
            String activeUc = uc.toUpperCase();
            UcRegistry.UcMeta meta = UcRegistry.findByCode(activeUc);
            List<Map<String, Object>> rows = Tv1UcDispatcher.execute(activeUc, req);
            if (wantsJson(req)) {
                writeOkJson(resp, activeUc, "Thanh cong", rows);
                return;
            }
            if ("UC053".equals(activeUc) || "UC026".equals(activeUc)) {
                int ucPage = Math.max(1, RequestUtil.getInt(req, "page", 1));
                int ucPageSize = Math.max(1, RequestUtil.getInt(req, "limit", 20));
                int ucTotal = productService.countProducts(search);
                int ucTotalPages = Math.max(1, (int) Math.ceil(ucTotal / (double) ucPageSize));
                req.setAttribute("currentPage", ucPage);
                req.setAttribute("totalPages", ucTotalPages);
                req.setAttribute("totalProducts", ucTotal);
            }
            req.setAttribute("p_keyword", search);
            req.setAttribute("categories", productService.listCategoryTree());
            req.setAttribute("selectedProductId", RequestUtil.getInt(req, "productId", 1));
            setResultRows(req, activeUc, meta != null ? activeUc + " — " + meta.getTitle() : "Nghiệp vụ Sản phẩm M03", rows);
            forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/products.jsp");
            return;
        }

        String cat = RequestUtil.getString(req, "cat", "");
        String status = RequestUtil.getString(req, "status", "");
        int collectionId = RequestUtil.getInt(req, "collectionId", 0);
        double minPrice = parseOptionalPrice(req.getParameter("minPrice"));
        double maxPrice = parseOptionalPrice(req.getParameter("maxPrice"));
        String sortBy = RequestUtil.getString(req, "sort", "");
        int page = Math.max(1, RequestUtil.getInt(req, "page", 1));
        int pageSize = 500;

        List<Map<String, Object>> listSP = productDAO.listClassicProducts(search, cat, status, collectionId, minPrice, maxPrice, sortBy, (page - 1) * pageSize, pageSize);
        int total = productDAO.countClassicProducts(search, cat, status, collectionId, minPrice, maxPrice);
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) pageSize));

        if (wantsJson(req)) {
            writeOkJson(resp, "UC026", "Thanh cong", listSP);
            return;
        }
        req.setAttribute("listSP", listSP);
        req.setAttribute("categories", productService.listCategoryTree());
        req.setAttribute("collections", productService.listCollections(""));
        req.setAttribute("colors", productService.listColors());
        req.setAttribute("categoryStats", productService.getCategoryProductStats());
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("p_search", search);
        req.setAttribute("p_cat", cat);
        req.setAttribute("p_status", status);
        req.setAttribute("p_collectionId", collectionId);
        req.setAttribute("p_minPrice", req.getParameter("minPrice") != null ? req.getParameter("minPrice") : "");
        req.setAttribute("p_maxPrice", req.getParameter("maxPrice") != null ? req.getParameter("maxPrice") : "");
        req.setAttribute("p_sort", sortBy);
        forwardView(req, resp, "/quan-ly-san-pham.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        int affected = 0;
        boolean jsonOnly = false;
        String notice = "";
        int userId = getSessionUserId(req, 1);

        if ("createProduct".equals(action)) {
            String code = RequestUtil.getString(req, "productCode", "SP-NEW").toUpperCase();
            String name = RequestUtil.getString(req, "productName", "Sản phẩm mới DUNA");
            String slug = code.toLowerCase() + "-" + (System.currentTimeMillis() % 10000L);
            int catId = RequestUtil.getInt(req, "categoryId", 1);
            double baseP = RequestUtil.getDouble(req, "basePrice", 390000);
            double costP = RequestUtil.getDouble(req, "costPrice", 185000);
            String fit = RequestUtil.getString(req, "formFit", "REGULAR_FIT");
            affected = productService.createProduct(code, name, slug, catId, null, 1, baseP, costP, "Cotton", fit, "", "");
            notice = affected > 0 ? "Đã tạo sản phẩm " + code : "Mã sản phẩm đã tồn tại.";
        } else if ("add".equals(action)) {
            boolean active = !"Ngừng bán".equals(RequestUtil.getString(req, "trangThai", "Còn hàng"));
            double giaBan = RequestUtil.getDouble(req, "giaBan", 390000);
            int newPid = productDAO.saveClassicProduct(
                    RequestUtil.getString(req, "maSP", RequestUtil.getString(req, "productCode", "")),
                    RequestUtil.getString(req, "tenSP", RequestUtil.getString(req, "productName", "")),
                    RequestUtil.getString(req, "cat", "Áo Sơ Mi Nam"),
                    RequestUtil.getInt(req, "collectionId", 0),
                    RequestUtil.getString(req, "thuongHieu", "DUNA Basic"),
                    giaBan,
                    RequestUtil.getDouble(req, "giaNhap", 190000),
                    RequestUtil.getString(req, "chatLieu", "Cotton"),
                    RequestUtil.getString(req, "formDang", "REGULAR_FIT"),
                    RequestUtil.getString(req, "careInstructions", ""),
                    RequestUtil.getString(req, "hinhAnh", "img/duna-logo.png"),
                    RequestUtil.getString(req, "moTa", ""),
                    active);
            if (newPid > 0) {
                String defMau = RequestUtil.getString(req, "mauSac", RequestUtil.getString(req, "defMauSac", "Trắng"));
                String defSize = RequestUtil.getString(req, "trongLuong", RequestUtil.getString(req, "defTrongLuong", "L"));
                int defQty = RequestUtil.getInt(req, "soLuong", 20);
                productDAO.addClassicVariant(newPid, defMau, defSize, giaBan, defQty, "");
            }
            affected = newPid > 0 ? 1 : 0;
            notice = affected > 0 ? "Đã thêm sản phẩm mới thành công." : "Không thể thêm sản phẩm (trùng mã SP hoặc dữ liệu không hợp lệ).";
        } else if ("edit".equals(action)) {
            boolean active = !"Ngừng bán".equals(RequestUtil.getString(req, "trangThai", "Còn hàng"));
            affected = productDAO.updateClassicProduct(
                    RequestUtil.getInt(req, "id", 0),
                    RequestUtil.getString(req, "tenSP", ""),
                    RequestUtil.getString(req, "cat", "Áo Sơ Mi Nam"),
                    RequestUtil.getInt(req, "collectionId", 0),
                    RequestUtil.getString(req, "thuongHieu", "DUNA Basic"),
                    RequestUtil.getDouble(req, "giaBan", 390000),
                    RequestUtil.getDouble(req, "giaNhap", 190000),
                    RequestUtil.getString(req, "chatLieu", "Cotton"),
                    RequestUtil.getString(req, "formDang", "REGULAR_FIT"),
                    RequestUtil.getString(req, "careInstructions", ""),
                    RequestUtil.getString(req, "hinhAnh", ""),
                    RequestUtil.getString(req, "moTa", ""),
                    active, userId);
            notice = affected > 0 ? "Đã cập nhật thông tin sản phẩm." : "Không tìm thấy sản phẩm để cập nhật.";
        } else if ("updatePricing".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "productId", RequestUtil.getInt(req, "id", 0));
            double costPrice = RequestUtil.getDouble(req, "costPrice", 0);
            double basePrice = RequestUtil.getDouble(req, "basePrice", 0);
            String reason = RequestUtil.getString(req, "reason", "Cấu hình giá bán & giá vốn COGS");
            if (pid > 0 && basePrice > 0) {
                affected = productService.updateCostAndBasePrice(pid, costPrice, basePrice, userId, reason);
            }
            notice = affected > 0 ? "Đã cập nhật giá vốn COGS & giá niêm yết (đã lưu lịch sử giá)." : "Giá bán phải lớn hơn 0.";
        } else if ("freezeProduct".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "id", RequestUtil.getInt(req, "productId", 0));
            String reason = RequestUtil.getString(req, "reason", "Hết vải / Ngừng gia công");
            affected = productService.freezeProduct(pid, reason);
            notice = affected > 0 ? "Đã đóng băng ngừng sản xuất sản phẩm." : "Không tìm thấy sản phẩm.";
        } else if ("delete".equals(action)) {
            int pid = RequestUtil.getInt(req, "id", 0);
            int orderCount = productDAO.countOrdersForProduct(pid);
            affected = productService.softDeleteProduct(pid);
            notice = affected > 0
                    ? (orderCount > 0 ? "Sản phẩm đã có " + orderCount + " đơn hàng nên hệ thống chuyển sang Ngừng bán (xóa mềm) để bảo toàn lịch sử." : "Đã chuyển sản phẩm sang trạng thái Ngừng bán.")
                    : "Không tìm thấy sản phẩm.";
        } else if ("addMedia".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "productId", 0);
            int colorId = RequestUtil.getInt(req, "colorId", 0);
            String url = RequestUtil.getString(req, "mediaUrl", "");
            boolean isPrimary = "1".equals(req.getParameter("isPrimary")) || "true".equalsIgnoreCase(req.getParameter("isPrimary"));
            if (pid > 0 && !url.isEmpty()) {
                if (isPrimary) {
                    productService.clearPrimaryMedia(pid);
                }
                affected = productService.addMedia(pid, colorId > 0 ? colorId : null, url, isPrimary, 1);
            }
            notice = affected > 0 ? "Đã thêm ảnh vào thư viện sản phẩm." : "Vui lòng nhập đường dẫn hình ảnh hợp lệ.";
        } else if ("setPrimaryMedia".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "productId", 0);
            int mediaId = RequestUtil.getInt(req, "mediaId", 0);
            affected = productService.setPrimaryMedia(pid, mediaId);
            notice = affected > 0 ? "Đã đặt làm ảnh đại diện chính." : "Không thể đổi ảnh đại diện.";
        } else if ("deleteMedia".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int mediaId = RequestUtil.getInt(req, "mediaId", 0);
            affected = productService.deleteMedia(mediaId);
            notice = affected > 0 ? "Đã xóa hình ảnh khỏi thư viện." : "Không thể xóa ảnh đại diện chính (hãy chọn ảnh khác làm chính trước).";
        } else if ("addVariant".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "idSP", RequestUtil.getInt(req, "productId", 1));
            if (req.getParameter("colorId") != null && req.getParameter("sizeId") != null) {
                int colorId = RequestUtil.getInt(req, "colorId", 1);
                int sizeId = RequestUtil.getInt(req, "sizeId", 1);
                String sku = RequestUtil.getString(req, "sku", "");
                String barcode = RequestUtil.getString(req, "barcode", "");
                double price = RequestUtil.getDouble(req, "price", RequestUtil.getDouble(req, "giaBan", 390000));
                int initStock = RequestUtil.getInt(req, "stock", RequestUtil.getInt(req, "soLuong", 0));
                affected = productService.addUniqueVariantWithStock(pid, colorId, sizeId, sku, barcode, price, initStock);
                if (!jsonOnly && !wantsJson(req)) {
                    String msgParam = affected > 0 ? "&success=1" : (affected == -1 ? "&error=duplicate_variant" : "&msg=skip");
                    resp.sendRedirect(req.getContextPath() + "/variants?productId=" + pid + msgParam);
                    return;
                }
            } else {
                String color = RequestUtil.getString(req, "mauSac", "Đen");
                String size = RequestUtil.getString(req, "trongLuong", "M");
                affected = productDAO.addClassicVariant(pid, color, size,
                        RequestUtil.getDouble(req, "giaBan", 390000),
                        RequestUtil.getInt(req, "soLuong", 10), "");
            }
            notice = affected > 0 ? "Đã thêm biến thể mới." : (affected == -1 ? "Cặp Màu sắc & Size này đã tồn tại!" : "Không thể thêm biến thể.");
        } else if ("backfillBarcodes".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int pid = RequestUtil.getInt(req, "productId", 0);
            affected = productService.backfillBarcodes(pid);
            notice = affected > 0 ? "Đã tự động sinh " + affected + " mã Barcode còn thiếu." : "Tất cả biến thể đã có mã Barcode.";
            if (!jsonOnly && "/variants".equals(req.getServletPath())) {
                resp.sendRedirect(req.getContextPath() + "/variants?productId=" + pid + "&msg=ok&notice=" + URLEncoder.encode(notice, "UTF-8"));
                return;
            }
        } else if ("updateVariantPrice".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int vid = RequestUtil.getInt(req, "variantId", 0);
            int pid = RequestUtil.getInt(req, "productId", 0);
            double price = RequestUtil.getDouble(req, "price", 390000);
            affected = productService.updateVariantPrice(vid, price);
            notice = affected > 0 ? "Đã cập nhật giá riêng cho biến thể." : "Không thể cập nhật giá biến thể.";
            if (!jsonOnly && "/variants".equals(req.getServletPath())) {
                resp.sendRedirect(req.getContextPath() + "/variants?productId=" + pid + "&msg=" + (affected > 0 ? "ok" : "skip") + "&notice=" + URLEncoder.encode(notice, "UTF-8"));
                return;
            }
        } else if ("uc14".equalsIgnoreCase(action)) {
            jsonOnly = true;
            int vid = RequestUtil.getInt(req, "idBienThe", RequestUtil.getInt(req, "idBT", RequestUtil.getInt(req, "id", 0)));
            int newQty = RequestUtil.getInt(req, "soLuong", -1);
            if (vid > 0 && newQty >= 0) {
                affected = productDAO.updateClassicVariantStock(vid, newQty);
            }
            notice = affected > 0 ? "Đã cập nhật tồn kho biến thể." : "Không thể cập nhật tồn kho.";
        } else if ("editVariant".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int vid = RequestUtil.getInt(req, "idBT", RequestUtil.getInt(req, "variantId", RequestUtil.getInt(req, "id", 0)));
            int pid = RequestUtil.getInt(req, "productId", 0);
            String color = RequestUtil.getString(req, "mauSac", "");
            String size = RequestUtil.getString(req, "trongLuong", "");
            affected = productDAO.editClassicVariant(vid, color, size,
                    RequestUtil.getDouble(req, "giaBan", RequestUtil.getDouble(req, "price", 390000)),
                    RequestUtil.getInt(req, "soLuong", RequestUtil.getInt(req, "stock", 0)),
                    RequestUtil.getString(req, "barcode", ""));
            notice = affected > 0 ? "Đã cập nhật biến thể." : (affected == -1 ? "Cặp Màu sắc & Size bị trùng!" : "Không thể cập nhật biến thể.");
            if (!jsonOnly && "/variants".equals(req.getServletPath())) {
                resp.sendRedirect(req.getContextPath() + "/variants?productId=" + pid
                        + (affected == -1 ? "&error=duplicate_variant" : "&msg=" + (affected > 0 ? "ok" : "skip") + "&notice=" + URLEncoder.encode(notice, "UTF-8")));
                return;
            }
        } else if ("deleteVariant".equals(action)) {
            jsonOnly = wantsJson(req) || "1".equals(req.getParameter("ajax"));
            int vid = RequestUtil.getInt(req, "idBT", RequestUtil.getInt(req, "variantId", RequestUtil.getInt(req, "id", 0)));
            int pid = RequestUtil.getInt(req, "productId", 0);
            affected = productDAO.deleteClassicVariant(vid);
            notice = affected > 0 ? "Đã xóa / ngừng kinh doanh biến thể." : "Không tìm thấy biến thể.";
            if (!jsonOnly && "/variants".equals(req.getServletPath())) {
                resp.sendRedirect(req.getContextPath() + "/variants?productId=" + pid + "&msg=" + (affected > 0 ? "ok" : "skip") + "&notice=" + URLEncoder.encode(notice, "UTF-8"));
                return;
            }
        }

        if (jsonOnly || wantsJson(req)) {
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("success", affected > 0);
            out.put("ok", affected > 0);
            out.put("affected", affected);
            out.put("message", notice.isEmpty() ? (affected > 0 ? "Thao tác thành công." : "Không thể thực hiện thao tác.") : notice);
            writeJson(resp, 200, out);
        } else {
            String base = "/products".equals(req.getServletPath()) ? "/products" : "/ProductServlet";
            String encodedNotice = notice.isEmpty() ? "" : "&notice=" + URLEncoder.encode(notice, "UTF-8");
            String suffix = affected == -1 ? "?error=duplicate_variant" : (affected > 0 ? "?success=1" : "?msg=skip") + encodedNotice;
            resp.sendRedirect(req.getContextPath() + base + suffix);
        }
    }

    private double parseOptionalPrice(String raw) {
        if (raw == null || raw.trim().isEmpty()) return -1;
        try {
            return Double.parseDouble(raw.trim());
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private String formatFormFitVi(String raw) {
        if ("SLIM_FIT".equalsIgnoreCase(raw)) return "Dáng ôm";
        if ("OVERSIZE".equalsIgnoreCase(raw)) return "Form rộng";
        return "Dáng suông";
    }

    private Map<String, Object> spec(String k, String v) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("ten", k);
        m.put("giaTri", v);
        return m;
    }
}
