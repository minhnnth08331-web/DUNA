package com.duna.tv2_nguyen_duc_anh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.CatalogProductService;
import com.duna.tv2_nguyen_duc_anh.service.InventoryProcurementService;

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
 * Controller M03 (Gia) & M04 (Kho hang, Ton kho, Kiem ke, Giu cho, Nhat ky & Excel) (UC052 - UC063).
 * Tac gia: Nguyen Duc Anh - TH08308 & Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "WarehouseInventoryServlet", urlPatterns = {"/inventory", "/warehouses"})
public class WarehouseInventoryServlet extends BaseServlet {
    private final InventoryProcurementService service = new InventoryProcurementService();
    private final CatalogProductService productService = new CatalogProductService();

    /**
     * Điều phối GET /inventory và /warehouses: nạp dữ liệu theo từng tab
     * (stock: tồn kho chi tiết, alerts: cảnh báo sắp hết, logs: nhật ký xuất nhập, sync: tổng hợp SP cha)
     * kèm danh sách biến thể dùng chung cho modal Nhập kho / Xuất kho nhanh và 5 chỉ số KPI kho.
     */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String action = RequestUtil.getString(req, "action", "");
        String uc = RequestUtil.getString(req, "uc", "");
        String tab = resolveInvTab(req.getParameter("tab"), uc, servletPath);
        String keyword = RequestUtil.getString(req, "keyword", "");
        int warehouseId = RequestUtil.getInt(req, "warehouseId", 0);
        int productId = RequestUtil.getInt(req, "productId", 0);

        if ("variantLogs".equalsIgnoreCase(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            List<Map<String, Object>> logs = service.listInventoryLogsFiltered("", "", "", "", variantId);
            writeOkJson(resp, "UC060", "Nhật ký biến thể", logs);
            return;
        }

        if ("exportExcel".equalsIgnoreCase(action)) {
            List<Map<String, Object>> list = service.listInventoriesFiltered(warehouseId, productId, keyword);
            List<Map<String, Object>> excelRows = new ArrayList<>();
            int idx = 1;
            for (Map<String, Object> item : list) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("STT", idx++);
                row.put("Kho Hàng", item.get("warehouse_name"));
                row.put("Mã SP", item.get("product_code"));
                row.put("Tên Sản Phẩm", item.get("product_name"));
                row.put("Mã SKU", item.get("sku"));
                row.put("Mã Barcode", item.get("barcode"));
                row.put("Màu Sắc", item.get("color_name"));
                row.put("Size", item.get("size_code"));
                row.put("Tồn Thực Tế", item.get("stock_quantity"));
                row.put("Đang Giữ Chỗ", item.get("reserved_quantity"));
                row.put("Khả Dụng", item.get("available_qty"));
                row.put("Ngưỡng Cảnh Báo", item.get("low_stock_threshold"));
                long stockQty = item.get("stock_quantity") instanceof Number ? ((Number) item.get("stock_quantity")).longValue() : 0;
                long costPrice = item.get("cost_price") instanceof Number ? ((Number) item.get("cost_price")).longValue() : 0;
                row.put("Giá Trị Tồn Kho (VNĐ)", stockQty * costPrice);
                excelRows.add(row);
            }
            ExcelExportUtil.writeExcel(resp, "DUNA_BaoCaoTonKho.xlsx", "TonKho_DUNA", excelRows);
            return;
        }

        List<Map<String, Object>> rows;
        if ("UC072".equalsIgnoreCase(uc)) {
            rows = service.listPriceHistories(productId, keyword);
        } else if ("/warehouses".equals(servletPath) || "UC073".equalsIgnoreCase(uc)) {
            rows = service.listWarehouses(keyword);
        } else if ("alerts".equals(tab)) {
            rows = service.listLowStock();
        } else if ("logs".equals(tab)) {
            String changeType = RequestUtil.getString(req, "changeType", "");
            String fromDate = RequestUtil.getString(req, "fromDate", "");
            String toDate = RequestUtil.getString(req, "toDate", "");
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            rows = service.listInventoryLogsFiltered(keyword, changeType, fromDate, toDate, variantId);
            req.setAttribute("selectedChangeType", changeType);
            req.setAttribute("fromDate", fromDate);
            req.setAttribute("toDate", toDate);
        } else if ("sync".equals(tab)) {
            rows = service.listParentProductStockSummary();
        } else {
            rows = service.listInventoriesFiltered(warehouseId, productId, keyword);
        }

        if (wantsJson(req)) {
            writeOkJson(resp, uc.isEmpty() ? "UC052" : uc, "Thanh cong", rows);
            return;
        }

        List<Map<String, Object>> invVariantOptions = ("stock".equals(tab) && warehouseId == 0 && productId == 0 && keyword.isEmpty())
                ? rows
                : service.listInventoriesFiltered(0, 0, "");

        req.setAttribute("activeInvTab", tab);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedWarehouseId", warehouseId);
        req.setAttribute("selectedProductId", productId);
        req.setAttribute("rows", rows);
        req.setAttribute("invVariantOptions", invVariantOptions);
        req.setAttribute("invStats", service.getInventorySummaryStats());
        req.setAttribute("warehouses", service.listWarehouses(""));
        req.setAttribute("productsList", productService.listProductsShort());
        req.setAttribute("lowStockCount", service.listLowStock().size());
        setResultRows(req, uc.isEmpty() ? "UC052" : uc, "Quản lý Kho & Tồn kho", rows);
        forwardView(req, resp, "/warehouses".equals(servletPath)
                ? "/WEB-INF/views/tv2_nguyen_duc_anh/warehouses.jsp"
                : "/WEB-INF/views/tv2_nguyen_duc_anh/inventory.jsp");
    }

    /**
     * Điều phối POST /inventory và /warehouses: xử lý Nhập kho (restock), Xuất kho (exportDamage),
     * Giữ chỗ / Giải phóng, Kiểm kê điều chỉnh (adjustStock), Cập nhật ngưỡng và Đồng bộ SP cha.
     */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String tab = RequestUtil.getString(req, "tab", "stock");
        int affected = 0;
        String notice = "";
        int userId = getSessionUserId(req, 1);

        if ("createWarehouse".equals(action)) {
            affected = service.createWarehouse(RequestUtil.getString(req, "warehouseCode", ""),
                    RequestUtil.getString(req, "warehouseName", ""),
                    RequestUtil.getString(req, "address", ""),
                    RequestUtil.getString(req, "phone", ""));
            if (wantsJson(req)) {
                writeOkJson(resp, action, "Thanh cong", affected);
            } else {
                resp.sendRedirect(req.getContextPath() + "/warehouses?msg=" + (affected > 0 ? "ok" : "skip"));
            }
            return;
        } else if ("restock".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int addQty = RequestUtil.getInt(req, "qty", 0);
            String reason = RequestUtil.getString(req, "reason", "Nhập kho bổ sung");
            affected = service.restockInventory(variantId, whId, addQty, reason, userId);
            notice = affected > 0 ? "Đã nhập bổ sung +" + addQty + " SP và ghi nhật ký RESTOCK." : "Số lượng nhập phải lớn hơn 0.";
        } else if ("exportDamage".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int qty = RequestUtil.getInt(req, "qty", 0);
            String changeType = RequestUtil.getString(req, "changeType", "TRANSFER_OUT");
            if (changeType.trim().isEmpty()) {
                changeType = "TRANSFER_OUT";
            }
            String reason = RequestUtil.getString(req, "reason", "Xuất kho điều chuyển / cửa hàng");
            affected = service.exportSampleOrDamage(variantId, whId, qty, changeType, reason, userId);
            String typeLabel = "TRANSFER_OUT".equalsIgnoreCase(changeType) ? "Xuất điều chuyển / cửa hàng" : "Xuất hủy hàng lỗi";
            notice = affected > 0 ? "Đã xuất kho -" + qty + " SP (" + typeLabel + ") và ghi nhật ký." : "Tồn khả dụng không đủ để xuất số lượng này.";
        } else if ("reserveStock".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int qty = RequestUtil.getInt(req, "qty", 0);
            affected = service.reserveStock(variantId, whId, qty);
            notice = affected > 0 ? "Đã giữ chỗ +" + qty + " SP cho đơn hàng." : "Tồn khả dụng không đủ để giữ chỗ.";
        } else if ("releaseStock".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int qty = RequestUtil.getInt(req, "qty", 0);
            affected = service.releaseStock(variantId, whId, qty);
            notice = affected > 0 ? "Đã giải phóng " + qty + " SP giữ chỗ về tồn khả dụng." : "Không thể giải phóng giữ chỗ.";
        } else if ("adjustStock".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 1);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int newQty = RequestUtil.getInt(req, "newQty", 0);
            int delta = RequestUtil.getInt(req, "delta", 0);
            String reason = RequestUtil.getString(req, "reason", "Kiểm kê kho định kỳ");
            affected = service.adjustStock(variantId, whId, newQty, delta, reason, userId);
            notice = affected > 0 ? "Đã điều chỉnh tồn thực tế thành " + newQty + " SP & ghi nhật ký kiểm kê." : "Tồn thực tế không được nhỏ hơn số lượng đang giữ chỗ.";
        } else if ("updateThreshold".equals(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 1);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int threshold = RequestUtil.getInt(req, "threshold", 5);
            affected = service.updateThreshold(variantId, whId, threshold);
            notice = affected > 0 ? "Đã cập nhật ngưỡng cảnh báo hết hàng = " + threshold + " SP." : "Không thể cập nhật ngưỡng cảnh báo.";
        } else if ("syncParentStock".equals(action)) {
            tab = "sync";
            int productId = RequestUtil.getInt(req, "productId", 0);
            affected = service.syncParentProductStock(productId);
            notice = affected > 0
                    ? (productId > 0 ? "Đã đồng bộ tồn kho từ biến thể cho sản phẩm #" + productId + "." : "Đã đồng bộ tổng tồn kho toàn bộ sản phẩm cha.")
                    : "Không có biến thể nào cần đồng bộ.";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, notice.isEmpty() ? "Thanh cong" : notice, affected);
        } else {
            String encodedNotice = notice.isEmpty() ? "" : "&notice=" + URLEncoder.encode(notice, "UTF-8");
            resp.sendRedirect(req.getContextPath() + "/inventory?tab=" + tab + "&msg=" + (affected > 0 ? "ok" : "skip") + encodedNotice);
        }
    }

    private String resolveInvTab(String rawTab, String uc, String servletPath) {
        if ("/warehouses".equals(servletPath)) return "warehouses";
        if (rawTab != null && !rawTab.trim().isEmpty()) return rawTab.trim().toLowerCase();
        if ("UC078".equalsIgnoreCase(uc) || "UC053".equalsIgnoreCase(uc)) return "alerts";
        if ("UC080".equalsIgnoreCase(uc) || "UC060".equalsIgnoreCase(uc) || "UC061".equalsIgnoreCase(uc)) return "logs";
        if ("UC062".equalsIgnoreCase(uc)) return "sync";
        return "stock";
    }
}
