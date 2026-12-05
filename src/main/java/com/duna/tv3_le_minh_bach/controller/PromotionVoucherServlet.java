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
            rows = voucherDAO.listClassicVouchers(keyword, "", "");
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
        } else if ("createVoucher".equals(action)) {
            affected = service.createVoucher(RequestUtil.getString(req, "voucherCode", ""),
                    RequestUtil.getString(req, "voucherName", ""),
                    RequestUtil.getString(req, "discountType", "PERCENT"),
                    RequestUtil.getDouble(req, "discountValue", 10),
                    RequestUtil.getDouble(req, "maxDiscountAmount", 100000),
                    RequestUtil.getDouble(req, "minOrderValue", 300000),
                    RequestUtil.getInt(req, "usageLimit", 500),
                    RequestUtil.getInt(req, "perUserLimit", 1),
                    RequestUtil.getSafeDate(req, "startDate", "2026-11-01"),
                    RequestUtil.getSafeDate(req, "endDate", "2027-03-31"));
        } else if ("toggleVoucher".equals(action)) {
            affected = service.toggleVoucher(RequestUtil.getInt(req, "voucherId", 0));
        } else if ("createPromotion".equals(action)) {
            affected = service.createPromotion(RequestUtil.getString(req, "promotionName", ""),
                    RequestUtil.getString(req, "promoType", "PERCENT"),
                    RequestUtil.getDouble(req, "discountValue", 15),
                    RequestUtil.getSafeDate(req, "startDate", "2026-11-01"),
                    RequestUtil.getSafeDate(req, "endDate", "2027-01-31"),
                    RequestUtil.getString(req, "bannerUrl", ""));
        } else if ("createFlashSale".equals(action)) {
            affected = service.createFlashSale(RequestUtil.getString(req, "title", ""),
                    RequestUtil.getString(req, "startTime", "2026-11-27 20:00"),
                    RequestUtil.getString(req, "endTime", "2026-11-27 22:00"));
        } else if ("updateVoucherConfig".equals(action)) {
            affected = voucherDAO.uc219_221_updateVoucherConfig(
                    RequestUtil.getInt(req, "voucherId", 0),
                    RequestUtil.getDouble(req, "minOrderValue", 500000),
                    RequestUtil.getDouble(req, "maxDiscountAmount", 150000),
                    RequestUtil.getInt(req, "addDays", 0),
                    RequestUtil.getInt(req, "usageLimit", 500));
        } else if ("disableVoucherEarly".equals(action)) {
            affected = voucherDAO.uc224_disableVoucherEarly(RequestUtil.getInt(req, "voucherId", 0));
        } else if ("createPromoBatch".equals(action)) {
            affected = voucherDAO.generateClassicBatchVouchers(
                    RequestUtil.getString(req, "batchPrefix", "DUNA"),
                    RequestUtil.getString(req, "batchTen", "Sự kiện DUNA"),
                    RequestUtil.getDouble(req, "batchAmount", 100000),
                    RequestUtil.getDouble(req, "batchMinOrder", 500000),
                    RequestUtil.getDouble(req, "batchMaxDiscount", 100000),
                    RequestUtil.getInt(req, "batchQty", 10));
        } else if ("syncFlash".equals(action)) {
            affected = service.syncFlashSaleStatuses();
        }
        if (wantsJson(req)) {
            writeOkJson(resp, action, "Thanh cong", affected);
        } else {
            String target = "/VoucherServlet".equals(servletPath) ? "/VoucherServlet" : "/promotions";
            resp.sendRedirect(req.getContextPath() + target + "?msg=" + (affected > 0 ? "ok" : "skip"));
        }
    }
}
