package com.duna.tv2_nguyen_duc_anh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.FileUploadUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv2_nguyen_duc_anh.service.OrderReturnService;
import com.duna.tv3_le_minh_bach.service.PaymentRefundService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * Controller M06 - Yeu cau doi tra hang (UC143 - UC158).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
@WebServlet(name = "ReturnServlet", urlPatterns = {"/returns"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class ReturnServlet extends BaseServlet {
    private final OrderReturnService service = new OrderReturnService();
    private final PaymentRefundService payService = new PaymentRefundService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC156");
        String status = RequestUtil.getString(req, "status", "");
        String keyword = RequestUtil.getString(req, "keyword", "");
        List<Map<String, Object>> rows = service.listReturns(status, keyword);
        if ("export".equalsIgnoreCase(RequestUtil.getString(req, "action", "")) || "UC158".equalsIgnoreCase(uc)) {
            ExcelExportUtil.writeExcel(resp, "DUNA_ThongKe_DoiTraHang.xlsx", "DoiTraHang", rows);
            return;
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("status", status);
        req.setAttribute("keyword", keyword);
        req.setAttribute("recentOrders", service.listOrders("", 0, 25));
        req.setAttribute("exchangeVariants", service.listVariantsForExchange());
        setResultRows(req, uc, "Quản lý Đổi trả hàng (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv2_nguyen_duc_anh/returns.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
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
            String reason = RequestUtil.getString(req, "reason", "").trim();
            String note = RequestUtil.getString(req, "conditionNote", "Nguyên tem mác");
            String evidencePath = FileUploadUtil.saveUploadedFile(req, "evidenceFile", "returns");
            if (evidencePath != null && !evidencePath.isEmpty()) {
                note = note + " | Bằng chứng: " + evidencePath;
            }
            String code = RequestUtil.getString(req, "returnCode", "");
            if (orderId <= 0) {
                msg = "Vui lòng chọn đơn hàng hợp lệ";
            } else if (reason.isEmpty()) {
                msg = "Vui lòng nhập lý do đổi/trả hàng";
            } else if ("EXCHANGE".equalsIgnoreCase(type) && exVar <= 0) {
                msg = "Vui lòng chọn biến thể Size/Màu thay thế khi tạo phiếu đổi hàng";
            } else {
                affected = service.createReturnRequest(code, orderId, customerId, type, reason, orderItemId, qty,
                        exVar > 0 ? exVar : null, note);
                msg = affected > 0 ? "Đã tạo yêu cầu đổi/trả hàng thành công" : "Đơn hàng chưa có dòng sản phẩm để đổi trả";
            }
        } else if ("approve".equals(action)) {
            affected = service.approveReturn(returnId, userId);
            msg = affected > 0 ? "Đã duyệt phiếu đổi/trả (APPROVED)" : "Không thể duyệt (phiếu không ở trạng thái chờ duyệt)";
        } else if ("reject".equals(action)) {
            String rejectReason = RequestUtil.getString(req, "reason", "").trim();
            if (rejectReason.isEmpty()) {
                msg = "Vui lòng nhập lý do từ chối cụ thể";
            } else {
                affected = service.rejectReturn(returnId, userId, rejectReason);
                msg = affected > 0 ? "Đã từ chối phiếu đổi/trả (REJECTED)" : "Không thể từ chối phiếu này";
            }
        } else if ("receive".equals(action)) {
            affected = service.receiveReturn(returnId, RequestUtil.getInt(req, "warehouseId", 1),
                    RequestUtil.getInt(req, "variantId", 0), RequestUtil.getInt(req, "quantity", 0));
            msg = affected > 0 ? "Đã nhận hàng và cộng lại tồn kho cũ" : "Chỉ nhập kho được phiếu đã duyệt (APPROVED)";
        } else if ("exchangeStock".equals(action)) {
            int exVar = RequestUtil.getInt(req, "exchangeVariantId", 0);
            if (exVar > 0) service.setExchangeVariant(returnId, exVar);
            affected = payService.processSizeExchange(returnId, RequestUtil.getInt(req, "warehouseId", 1));
            if (affected == -1) {
                affected = 0;
                msg = "Biến thể Size/Màu đổi thay thế đã hết tồn kho trong kho đã chọn";
            } else {
                msg = affected > 0 ? "Đã xuất đổi Size và trừ kho biến thể mới" : "Phiếu chưa chọn biến thể đổi thay thế";
            }
        } else if ("createRefundFromReturn".equals(action)) {
            long orderId = RequestUtil.getLong(req, "orderId", 1);
            double amt = RequestUtil.getDouble(req, "refundAmount", 0);
            long refId = amt <= 0 ? -1L : payService.createRefund(orderId, returnId, null, amt, "CASH");
            if (refId == -3L) {
                msg = "Phiếu đổi trả này đã được hoàn tiền trước đó";
            } else if (refId == -2L) {
                msg = "Số tiền hoàn không hợp lệ hoặc vượt quá tổng giá trị đơn hàng";
            } else if (refId > 0) {
                payService.completeRefund((int) refId);
                affected = 1;
                msg = "Đã tạo và hoàn tất giao dịch hoàn tiền #" + refId;
            } else {
                msg = "Không thể tạo giao dịch hoàn tiền";
            }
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
