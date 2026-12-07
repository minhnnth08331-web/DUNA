package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.uc.Tv1UcDispatcher;
import com.duna.common.uc.UcRegistry;
import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.CustomerDAO;
import com.duna.tv1_nguyen_ngoc_minh.service.CustomerService;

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
 * Controller M02 - Khach hang, Hang thanh vien & Tich diem VIP.
 * Tac gia: Nguyen Ngoc Minh - TH08331 & Nguyen Kieu An - TH08490
 */
@WebServlet(name = "CustomerServlet", urlPatterns = {"/customers", "/CustomerServlet"})
public class CustomerServlet extends BaseServlet {
    private final CustomerService customerService = new CustomerService();
    private final CustomerDAO customerDAO = new CustomerDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "");
        String tab = RequestUtil.getString(req, "tab", "");
        String search = RequestUtil.getString(req, "search", RequestUtil.getString(req, "keyword", ""));
        String rank = RequestUtil.getString(req, "rank", "");
        String status = RequestUtil.getString(req, "status", "");
        int customerId = RequestUtil.getInt(req, "customerId", 0);
        int page = Math.max(1, RequestUtil.getInt(req, "page", 1));
        int pageSize = 1000;

        if ("/customers".equals(req.getServletPath())) {
            String activeUc = uc.isEmpty() ? "UC026" : uc.toUpperCase();
            String activeTab = resolveTab(tab, activeUc);
            UcRegistry.UcMeta meta = UcRegistry.findByCode(activeUc);
            List<Map<String, Object>> rows = Tv1UcDispatcher.execute(activeUc, req);
            if (wantsJson(req)) {
                writeOkJson(resp, activeUc, "Thanh cong", rows);
                return;
            }
            req.setAttribute("activeTab", activeTab);
            req.setAttribute("selectedCustomerId", customerId);
            req.setAttribute("keyword", search);
            req.setAttribute("customerList", customerService.listCustomerDropdown());

            if ("loyalty".equals(activeTab)) {
                req.setAttribute("loyaltyAccounts", customerService.listLoyaltyAccounts(search));
                req.setAttribute("loyaltyTxns", customerService.listLoyaltyTransactions(customerId));
            }

            setResultRows(req, activeUc, meta != null ? activeUc + " — " + meta.getTitle() : "Hồ sơ Khách hàng & Hạng VIP", rows);
            forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/customers.jsp");
            return;
        }

        if ("UC031".equalsIgnoreCase(uc) || "UC035".equalsIgnoreCase(uc)) {
            List<Map<String, Object>> rows = "UC031".equalsIgnoreCase(uc)
                    ? customerService.listTiers(search)
                    : customerService.listGroups(search);
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }

        String searchType = RequestUtil.getString(req, "searchType", "");
        String expiring = RequestUtil.getString(req, "expiring", "");

        List<Map<String, Object>> listKH = customerDAO.listClassicCustomers(search, searchType, rank, status, expiring, (page - 1) * pageSize, pageSize);
        int total = customerDAO.countClassicCustomers(search, searchType, rank, status, expiring);
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) pageSize));

        if (wantsJson(req)) {
            writeOkJson(resp, "UC026", "Thanh cong", listKH);
            return;
        }
        req.setAttribute("listKH", listKH);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("search", search);
        req.setAttribute("p_search", search);
        req.setAttribute("p_searchType", searchType);
        req.setAttribute("rank", rank);
        req.setAttribute("p_rank", rank);
        req.setAttribute("status", status);
        req.setAttribute("p_status", status);
        req.setAttribute("p_expiring", expiring);
        req.setAttribute("upcomingBirthdayCount", customerService.countUpcomingBirthdayCustomers(7));
        forwardView(req, resp, "/quan-ly-khach-hang.jsp");
    }

    private String resolveTab(String tab, String uc) {
        if ("loyalty".equalsIgnoreCase(tab)) return "loyalty";
        if (uc.matches("UC209|UC210|UC211|UC212|UC213|UC214|UC215")) return "loyalty";
        return "list";
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        String tab = RequestUtil.getString(req, "tab", "");
        int cid = RequestUtil.getInt(req, "customerId", 1);
        String baseTarget = "/customers".equals(req.getServletPath()) ? "/customers" : "/CustomerServlet";
        int affected = 0;
        String errorMsg = null;
        String successMsg = "Thao tác thành công";

        if ("add".equals(action) || "addCustomer".equals(action)) {
            String fullName = RequestUtil.getString(req, "hoTen", RequestUtil.getString(req, "fullName", ""));
            String rawPhone = RequestUtil.getString(req, "sdt", RequestUtil.getString(req, "phone", ""));
            String email = RequestUtil.getString(req, "email", "");
            String gender = "Nữ".equalsIgnoreCase(RequestUtil.getString(req, "gioiTinh", RequestUtil.getString(req, "gender", "Nam")))
                    || "FEMALE".equalsIgnoreCase(RequestUtil.getString(req, "gender", "")) ? "FEMALE" : "MALE";
            String birthDate = RequestUtil.getString(req, "ngaySinh", RequestUtil.getString(req, "birthDate", ""));
            String address = RequestUtil.getString(req, "diaChi", "");

            if (fullName.isEmpty()) {
                errorMsg = "Vui lòng nhập họ và tên khách hàng!";
            } else if (!RequestUtil.isValidVnPhone(rawPhone)) {
                errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
            } else {
                affected = customerService.addCustomerFull(fullName, rawPhone, email, gender, birthDate, address);
                if (affected == -2) {
                    errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
                } else if (affected <= 0) {
                    errorMsg = "Số điện thoại " + RequestUtil.normalizePhone(rawPhone) + " đã tồn tại trong hệ thống!";
                } else {
                    successMsg = "added";
                }
            }
        } else if ("edit".equals(action) || "update".equals(action)) {
            int id = RequestUtil.getInt(req, "id", RequestUtil.getInt(req, "customerId", 0));
            String fullName = RequestUtil.getString(req, "hoTen", "");
            String rawPhone = RequestUtil.getString(req, "sdt", RequestUtil.getString(req, "phone", ""));
            if (!RequestUtil.isValidVnPhone(rawPhone)) {
                errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
            } else {
                affected = customerDAO.updateClassicCustomerFull(id, fullName, rawPhone,
                        RequestUtil.getString(req, "email", ""),
                        RequestUtil.getString(req, "gioiTinh", "Nam"),
                        RequestUtil.getString(req, "ngaySinh", RequestUtil.getString(req, "birthDate", "")));
                if (affected == -2) {
                    errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số.";
                } else if (affected == -4) {
                    errorMsg = "Số điện thoại " + RequestUtil.normalizePhone(rawPhone) + " đã thuộc về khách hàng khác!";
                } else if (affected > 0) {
                    successMsg = "updated";
                }
            }
        } else if ("lock".equals(action)) {
            int id = RequestUtil.getInt(req, "id", 0);
            Map<String, Object> cur = customerService.getCustomerDetail(id);
            boolean activeNow = cur != null && Boolean.TRUE.equals(cur.get("is_active"));
            affected = customerService.setCustomerActive(id, !activeNow);
            successMsg = "locked";
        } else if ("autoUpgrade".equals(action)) {
            affected = customerService.autoUpgradeTiers();
            successMsg = "Đã đồng bộ nâng hạng VIP cho " + affected + " khách hàng";
        } else if ("resetExpiredTiers".equals(action)) {
            affected = customerService.resetExpiredCustomerTiers(3);
            successMsg = affected > 0
                    ? "Đã reset " + affected + " hội viên quá chu kỳ 3 tháng không phát sinh đơn về hạng Thành Viên!"
                    : "Không có hội viên nào quá hạn chu kỳ 3 tháng cần reset.";
        } else if ("sendBirthdayVouchers".equals(action)) {
            affected = customerService.issueBirthdayVouchers(7);
            successMsg = affected > 0
                    ? "Đã phát hành & gửi thông báo voucher sinh nhật cho " + affected + " khách hàng sắp sinh nhật!"
                    : "Không có khách hàng nào sắp sinh nhật (7 ngày tới) chưa nhận voucher năm nay.";
        } else if ("earnPoints".equals(action)) {
            tab = "loyalty";
            long orderAmt = (long) RequestUtil.getDouble(req, "orderAmount", 500000);
            if (orderAmt < 10000) {
                errorMsg = "Giá trị đơn hàng tối thiểu 10.000đ để tích điểm (10K = 1 điểm)";
            } else {
                affected = customerService.earnLoyaltyByOrderAmount(cid, orderAmt, RequestUtil.getString(req, "note", ""));
                successMsg = "Đã cộng +" + affected + " điểm (10K = 1 điểm) & tự động kiểm tra thăng hạng VIP";
            }
        } else if ("redeemPoints".equals(action)) {
            tab = "loyalty";
            int pts = RequestUtil.getInt(req, "points", 100);
            String resCode = customerService.redeemPointsToVoucher(cid, pts);
            if ("INSUFFICIENT".equals(resCode)) {
                errorMsg = "Số điểm hiện tại không đủ để đổi " + pts + " điểm";
            } else if ("INVALID".equals(resCode) || "NO_ACCOUNT".equals(resCode)) {
                errorMsg = "Tài khoản điểm thưởng chưa hợp lệ";
            } else {
                affected = 1;
                successMsg = "Đổi điểm thành công! Mã Voucher mới: " + resCode;
            }
        } else if ("adjustPoints".equals(action)) {
            tab = "loyalty";
            int delta = RequestUtil.getInt(req, "delta", 0);
            int r = customerService.adjustLoyaltyPoints(cid, delta, RequestUtil.getString(req, "reason", ""));
            if (r == -1) errorMsg = "Không được trừ vượt quá số điểm hiện có";
            else if (r <= 0) errorMsg = "Số điểm điều chỉnh phải khác 0";
            else {
                affected = r;
                successMsg = "Đã điều chỉnh điểm thưởng (" + (delta > 0 ? "+" : "") + delta + " điểm)";
            }
        }

        if (wantsJson(req)) {
            if (errorMsg != null) writeErrJson(resp, 400, errorMsg);
            else writeOkJson(resp, action, successMsg, affected);
        } else if ("/customers".equals(req.getServletPath())) {
            StringBuilder url = new StringBuilder(req.getContextPath()).append("/customers?");
            if (tab != null && !tab.isEmpty()) url.append("tab=").append(tab).append("&");
            if (cid > 0 && !"list".equals(tab) && !tab.isEmpty()) url.append("customerId=").append(cid).append("&");
            if (errorMsg != null) {
                url.append("flashType=error&flashMessage=").append(URLEncoder.encode(errorMsg, StandardCharsets.UTF_8.name()));
            } else {
                url.append("flashType=success&flashMessage=").append(URLEncoder.encode(successMsg, StandardCharsets.UTF_8.name()));
            }
            resp.sendRedirect(url.toString());
        } else {
            if (errorMsg != null) {
                resp.sendRedirect(req.getContextPath() + baseTarget + "?error=" + URLEncoder.encode(errorMsg, "UTF-8"));
            } else {
                resp.sendRedirect(req.getContextPath() + baseTarget + "?success=" + URLEncoder.encode(successMsg, "UTF-8"));
            }
        }
    }
}
