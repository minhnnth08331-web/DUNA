package com.duna.tv2_nguyen_duc_anh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv2_nguyen_duc_anh.service.InventoryProcurementService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;
import java.util.Map;

/**
 * Controller M04 - Nha cung cap, Nhap hang PO, Dieu chuyen & Kiem ke (UC082 - UC093).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
@WebServlet(name = "ProcurementServlet", urlPatterns = {"/procurement"})
public class ProcurementServlet extends BaseServlet {
    private final InventoryProcurementService service = new InventoryProcurementService();

    /**
     * Điều phối GET /procurement: phân nhánh theo tab uc=UC082 (Nhà cung cấp),
     * uc=UC086 (Đơn đặt hàng nhập PO), uc=UC091 (Lịch sử kiểm kê kho).
     */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC082").trim().toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        String status = RequestUtil.getString(req, "status", "");
        List<Map<String, Object>> rows;
        if ("UC086".equals(uc)) {
            rows = service.listPurchaseOrders(status, keyword);
        } else if ("UC091".equals(uc)) {
            rows = service.listStocktakes(keyword);
        } else {
            uc = "UC082";
            rows = service.listSuppliers(keyword);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("activeUc", uc);
        req.setAttribute("keyword", keyword);
        req.setAttribute("status", status);
        req.setAttribute("rows", rows);
        req.setAttribute("suppliers", service.listSuppliers(""));
        req.setAttribute("warehouses", service.listWarehouses(""));
        req.setAttribute("variants", service.listInventories(0));
        setResultRows(req, uc, "Nhà cung cấp & Nhập hàng (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv2_nguyen_duc_anh/procurement.jsp");
    }

    /**
     * Điều phối POST /procurement: tạo NCC, tạo PO, xác nhận PO, nhận hàng nhập kho từ PO,
     * mở phiếu kiểm kê và chốt phiếu kiểm kê kho.
     */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        long res = 0;
        String redirectUc = "UC082";
        String notice = "";
        int userId = getSessionUserId(req, 1);

        if ("createSupplier".equals(action)) {
            redirectUc = "UC082";
            String supCode = RequestUtil.getString(req, "supplierCode", "").trim();
            String supName = RequestUtil.getString(req, "supplierName", "").trim();
            if (!supCode.isEmpty() && !supName.isEmpty()) {
                res = service.createSupplier(supCode,
                        supName,
                        RequestUtil.getString(req, "contactPerson", ""),
                        RequestUtil.getString(req, "phone", ""),
                        RequestUtil.getString(req, "email", ""),
                        RequestUtil.getString(req, "address", ""),
                        RequestUtil.getString(req, "taxCode", ""),
                        RequestUtil.getString(req, "paymentTerms", "Công nợ 30 ngày"));
            }
            notice = res > 0 ? "Đã thêm nhà cung cấp " + supName + "." : "Mã nhà cung cấp đã tồn tại hoặc thông tin chưa hợp lệ.";
        } else if ("createPO".equals(action)) {
            redirectUc = "UC086";
            String poCode = RequestUtil.getString(req, "poCode", "").trim();
            if (poCode.isEmpty()) {
                poCode = "PO-" + (System.currentTimeMillis() % 100000000L);
            }
            res = service.createPurchaseOrder(poCode,
                    RequestUtil.getInt(req, "supplierId", 1),
                    RequestUtil.getInt(req, "warehouseId", 1),
                    RequestUtil.getString(req, "expectedDate", "2026-12-30"),
                    RequestUtil.getString(req, "note", "Nhập hàng DUNA"),
                    userId,
                    RequestUtil.getInt(req, "variantId", 1),
                    RequestUtil.getInt(req, "quantity", 20),
                    RequestUtil.getDouble(req, "unitCost", 180000));
            notice = res > 0 ? "Đã tạo đơn đặt hàng nhập (PO) " + poCode + "." : "Không thể tạo đơn đặt hàng nhập (kiểm tra lại thông tin).";
        } else if ("confirmPO".equals(action)) {
            redirectUc = "UC086";
            int poId = RequestUtil.getInt(req, "poId", 0);
            res = service.confirmPurchaseOrder(poId);
            notice = res > 0 ? "Đã xác nhận đơn đặt hàng nhập #" + poId + "." : "Chỉ có thể xác nhận đơn ở trạng thái DRAFT.";
        } else if ("receivePO".equals(action)) {
            redirectUc = "UC086";
            int poId = RequestUtil.getInt(req, "poId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            int varId = RequestUtil.getInt(req, "variantId", 0);
            int qty = RequestUtil.getInt(req, "quantity", 0);
            double unitCost = RequestUtil.getDouble(req, "unitCost", 180000);
            String poCode = RequestUtil.getString(req, "poCode", "PO");
            if (poId > 0 && varId > 0 && qty > 0) {
                String receiptCode = "GR-" + (System.currentTimeMillis() % 10000000L);
                res = service.receiveGoodsAndRestock(receiptCode, poId, whId, userId, varId, qty, unitCost, "Nhập kho theo đơn " + poCode);
            }
            notice = res > 0 ? "Đã lập phiếu nhập kho +" + qty + " SP từ đơn " + poCode + " & cộng tồn kho." : "Không thể lập phiếu nhập kho cho đơn PO này.";
        } else if ("createStocktake".equals(action)) {
            redirectUc = "UC091";
            String kkCode = "KK-" + (System.currentTimeMillis() % 100000000L);
            res = service.createStocktake(kkCode,
                    RequestUtil.getInt(req, "warehouseId", 1), userId);
            notice = res > 0 ? "Đã mở phiếu kiểm kê " + kkCode + " thành công." : "Không thể mở phiếu kiểm kê.";
        } else if ("completeStocktake".equals(action)) {
            redirectUc = "UC091";
            int stId = RequestUtil.getInt(req, "stocktakeId", 0);
            int whId = RequestUtil.getInt(req, "warehouseId", 1);
            res = service.completeStocktake(stId, whId);
            notice = res > 0 ? "Đã chốt hoàn tất phiếu kiểm kê #" + stId + "." : "Không thể chốt phiếu kiểm kê này.";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, notice.isEmpty() ? "Thanh cong" : notice, res);
        } else {
            String encodedNotice = notice.isEmpty() ? "" : "&notice=" + URLEncoder.encode(notice, "UTF-8");
            resp.sendRedirect(req.getContextPath() + "/procurement?uc=" + redirectUc + "&msg=" + (res > 0 ? "ok" : "skip") + encodedNotice);
        }
    }
}
