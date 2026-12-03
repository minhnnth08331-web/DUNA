package com.duna.tv2_nguyen_duc_anh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv2_nguyen_duc_anh.service.OrderReturnService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * Controller M06 - Yeu cau doi tra hang (UC122 - UC125).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
@WebServlet(name = "ReturnServlet", urlPatterns = {"/returns"})
public class ReturnServlet extends BaseServlet {
    private final OrderReturnService service = new OrderReturnService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC123");
        String status = RequestUtil.getString(req, "status", "");
        String keyword = RequestUtil.getString(req, "keyword", "");
        List<Map<String, Object>> rows = service.listReturns(status, keyword);
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("status", status);
        req.setAttribute("keyword", keyword);
        req.setAttribute("recentOrders", service.listOrders("", 0, 25));
        setResultRows(req, uc, "Quản lý Đổi trả hàng (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv2_nguyen_duc_anh/returns.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        int returnId = RequestUtil.getInt(req, "returnId", 0);
        int userId = getSessionUserId(req, 1);
        long affected = 0;
        String msg;
        if ("create".equals(action)) {
            long orderId = RequestUtil.getLong(req, "orderId", 0);
            int customerId = RequestUtil.getInt(req, "customerId", 0);
            long orderItemId = RequestUtil.getLong(req, "orderItemId", 0);
            int qty = Math.max(1, RequestUtil.getInt(req, "quantity", 1));
            int exVar = RequestUtil.getInt(req, "exchangeVariantId", 0);
            String type = RequestUtil.getString(req, "requestType", "RETURN");
            String reason = RequestUtil.getString(req, "reason", "Đổi size / trả hàng tại quầy");
            String note = RequestUtil.getString(req, "conditionNote", "Nguyên tem mác");
            String code = RequestUtil.getString(req, "returnCode", "");
            if (orderId <= 0) {
                msg = "Vui lòng chọn đơn hàng hợp lệ";
            } else {
                affected = service.createReturnRequest(code, orderId, customerId, type, reason, orderItemId, qty,
                        exVar > 0 ? exVar : null, note);
                msg = affected > 0 ? "Đã tạo yêu cầu đổi/trả hàng thành công" : "Đơn hàng chưa có dòng sản phẩm để đổi trả";
            }
        } else if ("approve".equals(action)) {
            affected = service.approveReturn(returnId, userId);
            msg = affected > 0 ? "Đã duyệt phiếu đổi/trả (APPROVED)" : "Không thể duyệt (phiếu không ở trạng thái PENDING)";
        } else if ("reject".equals(action)) {
            affected = service.rejectReturn(returnId, userId, RequestUtil.getString(req, "reason", "Từ chối đổi trả"));
            msg = affected > 0 ? "Đã từ chối phiếu đổi/trả (REJECTED)" : "Không thể từ chối phiếu này";
        } else if ("receive".equals(action)) {
            affected = service.receiveReturn(returnId, RequestUtil.getInt(req, "warehouseId", 1),
                    RequestUtil.getInt(req, "variantId", 0), RequestUtil.getInt(req, "quantity", 0));
            msg = affected > 0 ? "Đã nhận hàng & đồng bộ cộng lại tồn kho" : "Chỉ nhập kho được phiếu đã duyệt (APPROVED)";
        } else {
            msg = "Thao tác không hợp lệ";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, affected);
        } else {
            String flashType = affected > 0 ? "success" : "error";
            resp.sendRedirect(req.getContextPath() + "/returns?flashType=" + flashType
                    + "&flashMessage=" + URLEncoder.encode(msg, StandardCharsets.UTF_8.name()));
        }
    }
}
