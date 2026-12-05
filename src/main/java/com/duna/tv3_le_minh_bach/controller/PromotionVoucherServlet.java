package com.duna.tv3_le_minh_bach.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv3_le_minh_bach.dao.PromotionVoucherDAO;
import com.duna.tv3_le_minh_bach.service.PromotionService;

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
 * Controller M09 - Voucher, Khuyen mai & Flash Sale (UC158 - UC174) & Giao dien Quan ly Voucher.
 * Tac gia: Le Minh Bach - TH08442
 */
@WebServlet(name = "PromotionVoucherServlet", urlPatterns = {"/promotions", "/vouchers", "/VoucherServlet"})
public class PromotionVoucherServlet extends BaseServlet {
    private final PromotionService service = new PromotionService();
    private final PromotionVoucherDAO voucherDAO = new PromotionVoucherDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String uc = req.getParameter("uc");
        String action = RequestUtil.getString(req, "action", "");

        if ("toggleStatus".equalsIgnoreCase(action)) {
            int id = RequestUtil.getInt(req, "id", 0);
            if (id > 0) {
                service.toggleVoucher(id);
            }
            resp.sendRedirect(req.getContextPath() + "/VoucherServlet?success=status");
            return;
        }

        // Classic UI view (/VoucherServlet or /vouchers without uc/json)
        if (("/VoucherServlet".equals(servletPath) || "/vouchers".equals(servletPath))
                && (uc == null || uc.isEmpty()) && !wantsJson(req)) {
            if ("add".equalsIgnoreCase(RequestUtil.getString(req, "view", ""))) {
                forwardView(req, resp, "/them-voucher.jsp");
                return;
            }
            String search = RequestUtil.getString(req, "search", "");
            String giamGia = RequestUtil.getString(req, "giamGia", "");
            String trangThai = RequestUtil.getString(req, "trangThai", "");
            List<Map<String, Object>> vouchers = voucherDAO.listClassicVouchers(search, giamGia, trangThai);

            if ("excel".equalsIgnoreCase(req.getParameter("export"))) {
                ExcelExportUtil.writeExcel(resp, "duna_vouchers.xlsx", "Vouchers", vouchers);
                return;
            }

            Map<String, Object> stats = voucherDAO.getClassicVoucherStats();
            req.setAttribute("vouchers", vouchers);
            req.setAttribute("search", search);
            req.setAttribute("giamGia", giamGia);
            req.setAttribute("trangThai", trangThai);
            req.setAttribute("stat_total", stats.get("stat_total"));
            req.setAttribute("stat_available", stats.get("stat_available"));
            req.setAttribute("stat_used", stats.get("stat_used"));
            req.setAttribute("stat_discount", stats.get("stat_discount"));
            forwardView(req, resp, "/quan-ly-voucher.jsp");
            return;
        }

        String resolvedUc = (uc == null || uc.isEmpty()) ? "UC222" : uc.toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        String trangThai = RequestUtil.getString(req, "trangThai", "");

        if ("UC228".equalsIgnoreCase(resolvedUc) || "exportVip".equalsIgnoreCase(action)) {
            ExcelExportUtil.writeExcel(resp, "DUNA_KhachHang_VIP.xlsx", "KhachHangVIP", voucherDAO.uc228_listVipCustomersForExport());
            return;
        }

        if ("UC162".equalsIgnoreCase(resolvedUc)) {
            Map<String, Object> valid = service.validateVoucher(keyword,
                    RequestUtil.getDouble(req, "orderAmount", 500000), getSessionUserId(req, 1));
            if (wantsJson(req)) {
                writeOkJson(resp, resolvedUc, valid != null ? "Hop le" : "Khong hop le", valid);
                return;
            }
        }

        List<Map<String, Object>> rows;
        if ("UC164".equalsIgnoreCase(resolvedUc) || "UC227".equalsIgnoreCase(resolvedUc)) {
            rows = service.getVoucherAnalytics();
        } else if ("UC225".equalsIgnoreCase(resolvedUc)) {
            rows = voucherDAO.uc225_listVoucherUsageHistory(RequestUtil.getInt(req, "voucherId", 0), keyword);
        } else if ("UC165".equalsIgnoreCase(resolvedUc)) {
            rows = service.listPromotions(keyword);
        } else if ("UC169".equalsIgnoreCase(resolvedUc)) {
            rows = service.listFlashSales(keyword);
        } else if ("UC174".equalsIgnoreCase(resolvedUc)) {
            rows = service.listRunningFlashItems();
        } else {
            rows = voucherDAO.listClassicVouchers(keyword, "", trangThai);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, resolvedUc, "Thanh cong", rows);
            return;
        }
        Map<String, Object> stats = voucherDAO.getClassicVoucherStats();
        req.setAttribute("stat_total", stats.get("stat_total"));
        req.setAttribute("stat_available", stats.get("stat_available"));
        req.setAttribute("stat_used", stats.get("stat_used"));
        req.setAttribute("stat_discount", stats.get("stat_discount"));
        req.setAttribute("keyword", keyword);
        req.setAttribute("trangThai", trangThai);
        setResultRows(req, resolvedUc, "Voucher, Khuyến mãi & Flash Sale (" + resolvedUc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv3_le_minh_bach/promotions.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String servletPath = req.getServletPath();
        int affected = 0;

        if ("addFull".equals(action) || "createFullVoucher".equals(action)) {
            String code = RequestUtil.getString(req, "voucherCode", "");
            String tenCT = RequestUtil.getString(req, "tenChuongTrinh", "");
            String loaiGiam = RequestUtil.getString(req, "loaiGiam", "PERCENT");
            double giamGia = RequestUtil.getDouble(req, "giamGia", 10);
            String maxRaw = RequestUtil.getString(req, "giamToiDa", "");
            Double giamToiDa = null;
            if (!maxRaw.isEmpty()) {
                try {
                    double parsedMax = Double.parseDouble(maxRaw.replace(",", "").trim());
                    if (parsedMax > 0) giamToiDa = parsedMax;
                } catch (NumberFormatException ignored) {}
            }
            double donToiThieu = RequestUtil.getDouble(req, "donToiThieu", 0);
            int soLuong = RequestUtil.getInt(req, "soLuong", 100);
            String ngayBatDau = RequestUtil.getString(req, "ngayBatDau", "").trim();
            String ngayKetThuc = RequestUtil.getString(req, "ngayKetThuc", "").trim();
            int res = voucherDAO.createFullClassicVoucher(code, tenCT, loaiGiam, giamGia, giamToiDa, donToiThieu, soLuong, ngayBatDau, ngayKetThuc);
            if (res > 0) {
                resp.sendRedirect(req.getContextPath() + "/VoucherServlet?msg=created");
            } else {
                String errCode = res == -1 ? "exist" : (res == -3 ? "date" : "invalid");
                resp.sendRedirect(req.getContextPath() + "/VoucherServlet?view=add&error=" + errCode);
            }
            return;
        }

        if ("addCustom".equals(action)) {
            String vipNumber = RequestUtil.getString(req, "vipNumber", "");
            String tenCT = RequestUtil.getString(req, "tenChuongTrinh", "Voucher VIP DUNA");
            double giamGia = RequestUtil.getDouble(req, "giamGia", 100000);
            double donToiThieu = RequestUtil.getDouble(req, "donToiThieu", 500000);
            double giamToiDa = RequestUtil.getDouble(req, "giamToiDa", 0);
            int soLuong = RequestUtil.getInt(req, "soLuong", 1);
            affected = voucherDAO.createClassicVipVoucher("VIP" + vipNumber, tenCT, giamGia, donToiThieu, giamToiDa, soLuong);
            resp.sendRedirect(req.getContextPath() + "/VoucherServlet?" + (affected > 0 ? "success=added" : "error=exist"));
            return;
        } else if ("generateBatch".equals(action)) {
            String prefix = RequestUtil.getString(req, "batchPrefix", "YN100");
            String campaign = RequestUtil.getString(req, "batchTen", "Lô voucher ưu đãi DUNA");
            double amount = RequestUtil.getDouble(req, "batchAmount", 100000);
            double minOrder = RequestUtil.getDouble(req, "batchMinOrder", 0);
            double maxDiscount = RequestUtil.getDouble(req, "batchMaxDiscount", 0);
            int qty = RequestUtil.getInt(req, "batchQty", 10);
            affected = voucherDAO.generateClassicBatchVouchers(prefix, campaign, amount, minOrder, maxDiscount, qty);
            resp.sendRedirect(req.getContextPath() + "/VoucherServlet?success=batch&count=" + affected);
            return;
        }
        String errMsg = null;
        if ("createVoucher".equals(action)) {
            String vCode = RequestUtil.getString(req, "voucherCode", "").trim();
            String vName = RequestUtil.getString(req, "voucherName", "").trim();
            String dType = RequestUtil.getString(req, "discountType", "PERCENT");
            double dVal = RequestUtil.getDouble(req, "discountValue", 0);
            double minOrd = RequestUtil.getDouble(req, "minOrderValue", 0);
            double maxDisc = RequestUtil.getDouble(req, "maxDiscountAmount", 100000);
            int limit = RequestUtil.getInt(req, "usageLimit", 500);
            String startDate = RequestUtil.getSafeDate(req, "startDate", java.time.LocalDate.now().toString());
            String endDate = RequestUtil.getSafeDate(req, "endDate", java.time.LocalDate.now().plusDays(30).toString());
            if (vCode.isEmpty() || vName.isEmpty()) {
                errMsg = "Mã và tên Voucher không được để trống";
            } else if ("PERCENT".equalsIgnoreCase(dType) && (dVal <= 0 || dVal > 100)) {
                errMsg = "Phần trăm giảm giá phải nằm trong khoảng 1% đến 100%";
            } else if (!"PERCENT".equalsIgnoreCase(dType) && dVal <= 0) {
                errMsg = "Giá trị giảm tiền mặt phải lớn hơn 0";
            } else if (minOrd < 0 || maxDisc < 0 || limit <= 0) {
                errMsg = "Đơn tối thiểu, giảm tối đa >= 0 và lượt dùng > 0";
            } else if (startDate.compareTo(endDate) > 0) {
                errMsg = "Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu";
            } else {
                String endDateSql = endDate.matches("\\d{4}-\\d{2}-\\d{2}") ? (endDate + " 23:59:59") : endDate;
                affected = service.createVoucher(vCode, vName, dType, dVal, maxDisc, minOrd, limit,
                        RequestUtil.getInt(req, "perUserLimit", 1), startDate, endDateSql);
                if (affected <= 0) errMsg = "Mã Voucher đã tồn tại hoặc không thể tạo";
            }
        } else if ("toggleVoucher".equals(action)) {
            affected = service.toggleVoucher(RequestUtil.getInt(req, "voucherId", 0));
        } else if ("createPromotion".equals(action)) {
            String pName = RequestUtil.getString(req, "promotionName", "").trim();
            String pType = RequestUtil.getString(req, "promoType", "PERCENT");
            double pVal = RequestUtil.getDouble(req, "discountValue", 15);
            if (pName.isEmpty() || pVal <= 0 || ("PERCENT".equalsIgnoreCase(pType) && pVal > 100)) {
                errMsg = "Tên khuyến mãi và mức giảm không hợp lệ";
            } else {
                affected = service.createPromotion(pName, pType, pVal,
                        RequestUtil.getSafeDate(req, "startDate", "2026-11-01"),
                        RequestUtil.getSafeDate(req, "endDate", "2027-01-31"),
                        RequestUtil.getString(req, "bannerUrl", ""));
            }
        } else if ("createFlashSale".equals(action)) {
            affected = service.createFlashSale(RequestUtil.getString(req, "title", ""),
                    RequestUtil.getString(req, "startTime", "2026-11-27 20:00"),
                    RequestUtil.getString(req, "endTime", "2026-11-27 22:00"));
        } else if ("updateVoucherConfig".equals(action)) {
            int vid = RequestUtil.getInt(req, "voucherId", 0);
            double minOrd = RequestUtil.getDouble(req, "minOrderValue", 0);
            double maxDisc = RequestUtil.getDouble(req, "maxDiscountAmount", 0);
            int addDays = RequestUtil.getInt(req, "addDays", 0);
            int limit = RequestUtil.getInt(req, "usageLimit", 500);
            String startDate = RequestUtil.getString(req, "startDate", "").trim();
            String endDate = RequestUtil.getString(req, "endDate", "").trim();
            if (vid <= 0 || minOrd < 0 || maxDisc < 0 || addDays < 0 || limit < 1) {
                errMsg = "Cấu hình Voucher không hợp lệ (không nhận giá trị âm, lượt tối đa >= 1)";
            } else if (!startDate.isEmpty() && !endDate.isEmpty() && startDate.compareTo(endDate) > 0) {
                errMsg = "Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu";
            } else {
                affected = voucherDAO.uc219_221_updateVoucherConfig(vid, minOrd, maxDisc, addDays, limit, startDate, endDate);
            }
        } else if ("disableVoucherEarly".equals(action)) {
            affected = voucherDAO.uc224_disableVoucherEarly(RequestUtil.getInt(req, "voucherId", 0));
        } else if ("createPromoBatch".equals(action)) {
            double bAmt = RequestUtil.getDouble(req, "batchAmount", 0);
            int bQty = RequestUtil.getInt(req, "batchQty", 0);
            if (bAmt <= 0 || bQty < 1 || bQty > 200) {
                errMsg = "Mức giảm lô phải > 0 và số lượng phát hành từ 1 đến 200";
            } else {
                affected = voucherDAO.generateClassicBatchVouchers(
                        RequestUtil.getString(req, "batchPrefix", "DUNA"),
                        RequestUtil.getString(req, "batchTen", "Sự kiện DUNA"),
                        bAmt,
                        RequestUtil.getDouble(req, "batchMinOrder", 500000),
                        RequestUtil.getDouble(req, "batchMaxDiscount", 100000),
                        bQty);
            }
        } else if ("syncFlash".equals(action)) {
            affected = service.syncFlashSaleStatuses();
        }
        if (wantsJson(req)) {
            if (errMsg != null) writeErrJson(resp, 400, errMsg);
            else writeOkJson(resp, action, "Thanh cong", affected);
        } else {
            String target = "/VoucherServlet".equals(servletPath) ? "/VoucherServlet" : "/promotions";
            if (errMsg != null) {
                resp.sendRedirect(req.getContextPath() + target + "?flashType=error&flashMessage="
                        + URLEncoder.encode(errMsg, StandardCharsets.UTF_8.name()));
            } else {
                String okMsg = affected > 0 ? "Đã cập nhật dữ liệu khuyến mãi / Voucher thành công" : "Không có thay đổi nào được áp dụng";
                resp.sendRedirect(req.getContextPath() + target + "?msg=" + (affected > 0 ? "ok" : "skip")
                        + "&flashType=" + (affected > 0 ? "success" : "error")
                        + "&flashMessage=" + URLEncoder.encode(okMsg, StandardCharsets.UTF_8.name()));
            }
        }
    }
}
