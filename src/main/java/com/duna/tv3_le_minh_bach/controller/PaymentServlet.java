package com.duna.tv3_le_minh_bach.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv3_le_minh_bach.service.PaymentRefundService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

/**
 * Controller M06 (Hoan tien/Doi size) & M07 (Thanh toan, VNPay/MoMo & Doi soat COD) (UC127 - UC142).
 * Tac gia: Le Minh Bach - TH08442
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/payments", "/refunds"})
public class PaymentServlet extends BaseServlet {
    private final PaymentRefundService service = new PaymentRefundService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String uc = RequestUtil.getString(req, "uc", "/refunds".equals(servletPath) ? "UC141" : "UC127").toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        String methodCode = RequestUtil.getString(req, "methodCode", "");
        String payStatus = RequestUtil.getString(req, "payStatus", "");
        String action = RequestUtil.getString(req, "action", "");

        if ("export".equalsIgnoreCase(action) || "UC142".equalsIgnoreCase(uc)) {
            List<Map<String, Object>> exportRows = service.filterTransactions(keyword, methodCode, payStatus);
            ExcelExportUtil.writeExcel(resp, "DUNA_ThanhToan_DoiSoat.xlsx", "ThanhToan", exportRows);
            return;
        }

        List<Map<String, Object>> rows;
        if ("UC130".equalsIgnoreCase(uc)) {
            rows = service.getOrderStatsByStatus();
        } else if ("UC137".equalsIgnoreCase(uc) || "UC138".equalsIgnoreCase(uc) && "summary".equals(req.getParameter("mode")) || "UC139".equalsIgnoreCase(uc)) {
            rows = service.getDailyReconciliationSummary();
        } else if ("UC141".equalsIgnoreCase(uc) || "/refunds".equals(servletPath)) {
            rows = service.listRefunds();
        } else if ("UC132".equalsIgnoreCase(uc)) {
            rows = service.listPaymentMethods(keyword);
        } else if ("UC127".equalsIgnoreCase(uc) || "UC128".equalsIgnoreCase(uc) || "UC129".equalsIgnoreCase(uc) || "UC131".equalsIgnoreCase(uc)) {
            rows = service.listPayableOrders();
        } else {
            rows = service.filterTransactions(keyword, methodCode, payStatus);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("paymentMethods", service.listPaymentMethods(""));
        req.setAttribute("payableOrders", service.listPayableOrders());
        req.setAttribute("dailySummary", service.getDailyReconciliationSummary());
        req.setAttribute("methodCode", methodCode);
        req.setAttribute("payStatus", payStatus);
        setResultRows(req, uc, "Thanh toán, Hoàn tiền & Đối soát COD (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv3_le_minh_bach/payments.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String returnUc = RequestUtil.getString(req, "returnUc", "UC133");
        long res = 0;
        if ("payOrder".equals(action)) {
            long orderId = RequestUtil.getLong(req, "orderId", 0L);
            String mc = RequestUtil.getString(req, "methodCode", "CASH");
            double amt = RequestUtil.getDouble(req, "amount", 0);
            String txRef = RequestUtil.getString(req, "txRef", "");
            Map<String, Object> payRes = service.processPosPayment(orderId, mc, amt, txRef, getSessionUserId(req, 1));
            boolean ok = Boolean.TRUE.equals(payRes.get("ok"));
            if (wantsJson(req)) {
                writeOkJson(resp, action, String.valueOf(payRes.get("message")), payRes);
            } else {
                String msgParam = ok ? "ok" : "pay_error&err=" + java.net.URLEncoder.encode(String.valueOf(payRes.get("message")), "UTF-8");
                resp.sendRedirect(req.getContextPath() + "/payments?uc=UC127&msg=" + msgParam);
            }
            return;
        } else if ("confirmQr".equals(action)) {
            res = service.confirmPaymentSuccess(RequestUtil.getLong(req, "paymentId", 0L));
        } else if ("updateTxRef".equals(action)) {
            res = service.updateTxRef(RequestUtil.getLong(req, "paymentId", 0L), RequestUtil.getString(req, "txRef", ""));
        } else if ("updatePayStatus".equals(action)) {
            res = service.updatePaymentStatus(RequestUtil.getLong(req, "paymentId", 0L), RequestUtil.getString(req, "status", "FAILED"));
        }
        String flashMsg = null;
        if ("addMethod".equals(action)) {
            returnUc = "UC132";
            String mCode = RequestUtil.getString(req, "methodCode", "").trim();
            String mName = RequestUtil.getString(req, "methodName", "").trim();
            if (mCode.isEmpty() || mName.isEmpty()) {
                flashMsg = "Mã và tên phương thức thanh toán không được để trống";
            } else {
                res = service.addPaymentMethod(mCode, mName,
                        "1".equals(req.getParameter("isOnline")),
                        RequestUtil.getInt(req, "displayOrder", 4));
                flashMsg = res > 0 ? "Đã thêm phương thức thanh toán mới" : "Mã phương thức đã tồn tại hoặc không hợp lệ";
            }
        } else if ("toggleMethod".equals(action)) {
            returnUc = "UC132";
            res = service.togglePaymentMethod(RequestUtil.getInt(req, "methodId", 0));
        } else if ("createRefund".equals(action)) {
            returnUc = "UC141";
            double refAmt = RequestUtil.getDouble(req, "amount", 0);
            if (refAmt <= 0) {
                res = -1L;
                flashMsg = "Số tiền hoàn phải lớn hơn 0";
            } else {
                res = service.createRefund(RequestUtil.getLong(req, "orderId", 0L),
                        null, null, refAmt,
                        RequestUtil.getString(req, "refundMethod", "BANK_TRANSFER"));
                if (res == -2L) flashMsg = "Số tiền hoàn vượt quá tổng giá trị đơn hàng";
                else if (res == -3L) flashMsg = "Giao dịch hoàn tiền đã tồn tại";
                else if (res > 0) flashMsg = "Đã tạo phiếu hoàn tiền #" + res;
                else flashMsg = "Không thể tạo phiếu hoàn tiền";
            }
        } else if ("completeRefund".equals(action)) {
            returnUc = "UC141";
            res = service.completeRefund(RequestUtil.getInt(req, "refundId", 0));
            flashMsg = res > 0 ? "Đã xác nhận hoàn tiền thành công" : "Không thể hoàn tất giao dịch hoàn tiền";
        } else if ("autoCancel".equals(action)) {
            res = service.autoCancelUnpaidOrders();
        } else if ("autoComplete".equals(action)) {
            res = service.autoCompleteDeliveredOrders();
        }
        if (wantsJson(req)) {
            writeOkJson(resp, action, flashMsg != null ? flashMsg : "Thanh cong", res);
        } else {
            StringBuilder rd = new StringBuilder(req.getContextPath())
                    .append("/payments?uc=").append(returnUc)
                    .append("&msg=").append(res > 0 ? "ok" : "skip");
            if (flashMsg != null) {
                rd.append("&flashType=").append(res > 0 ? "success" : "error")
                        .append("&flashMessage=").append(URLEncoder.encode(flashMsg, StandardCharsets.UTF_8.name()));
            }
            resp.sendRedirect(rd.toString());
        }
    }
}
