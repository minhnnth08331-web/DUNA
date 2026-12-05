package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.PasswordUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.AuthAccountService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;
import java.util.Map;

/**
 * Controller M01 - Quan ly Tai khoan nguoi dung, Bao mat, Dia chi & Audit Log (UC010 - UC025).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "UserServlet", urlPatterns = {"/users"})
public class UserServlet extends BaseServlet {
    private final AuthAccountService authService = new AuthAccountService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("wards".equalsIgnoreCase(req.getParameter("ajax"))) {
            int pid = RequestUtil.getInt(req, "provinceId", 1);
            writeJson(resp, HttpServletResponse.SC_OK, authService.listWardsByProvince(pid));
            return;
        }

        String uc = RequestUtil.getString(req, "uc", "UC010").toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        String roleCode = RequestUtil.getString(req, "roleCode", "");
        String status = RequestUtil.getString(req, "status", "");
        String fromDate = RequestUtil.getSafeDate(req, "fromDate", "2026-01-01");
        String toDate = RequestUtil.getSafeDate(req, "toDate", "2027-12-31");
        int userId = RequestUtil.getInt(req, "userId", 0);
        int page = Math.max(1, RequestUtil.getInt(req, "page", 1));
        int pageSize = 1000;

        List<Map<String, Object>> rows;
        int totalPages = 1;
        if ("UC014".equals(uc) || "UC015".equals(uc)) {
            boolean onlyFailed = "UC015".equals(uc) || "1".equals(req.getParameter("onlyFailed"));
            rows = authService.listLoginHistories(keyword, onlyFailed);
        } else if ("UC064".equals(uc) || "UC065".equals(uc) || "UC066".equals(uc) || "UC067".equals(uc)) {
            List<Map<String, Object>> allAccs = authService.filterUsersPaged("", "", keyword, 0, 200);
            req.setAttribute("authTestUsers", allAccs);
            rows = allAccs;
            int chkUid = RequestUtil.getInt(req, "checkUserId", 0);
            if (chkUid > 0) {
                req.setAttribute("checkedProfile", authService.getUserProfile(chkUid));
            }
            Cookie[] cookies = req.getCookies();
            String rememberVal = "";
            if (cookies != null) {
                for (Cookie c : cookies) {
                    if ("yn_user".equals(c.getName())) {
                        rememberVal = c.getValue();
                        break;
                    }
                }
            }
            req.setAttribute("rememberCookieVal", rememberVal);
            HttpSession sess = req.getSession(false);
            if (sess != null) {
                Object flashAuth = sess.getAttribute("authFlashResult");
                if (flashAuth != null) {
                    req.setAttribute("authFlashResult", flashAuth);
                    sess.removeAttribute("authFlashResult");
                }
            }
        } else if ("UC021".equals(uc) || "UC079".equals(uc) || "UC080".equals(uc) || "UC081".equals(uc) || "UC082".equals(uc) || "UC083".equals(uc)) {
            rows = authService.listAddresses(userId);
        } else if ("UC025".equals(uc)) {
            rows = authService.listAuditLogs(fromDate, toDate, keyword);
        } else {
            rows = authService.filterUsersPaged(roleCode, status, keyword, 0, pageSize);
        }

        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }

        req.setAttribute("userStats", authService.getUserStats());
        req.setAttribute("rolesList", authService.listRoles(""));
        req.setAttribute("provinces", authService.listProvinces());
        req.setAttribute("wards", authService.listWardsByProvince(1));
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("roleCode", roleCode);
        req.setAttribute("statusFilter", status);
        req.setAttribute("keyword", keyword);
        req.setAttribute("fromDate", fromDate);
        req.setAttribute("toDate", toDate);
        req.setAttribute("selectedUserId", userId);
        setResultRows(req, uc, "Quản lý Tài khoản, Bảo mật & Nhật ký (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/users.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = RequestUtil.getString(req, "action", "");
        String returnUc = RequestUtil.getString(req, "returnUc", "UC010");
        int actorId = getSessionUserId(req, 1);
        int affected = 0;
        String extra = "";

        if ("register".equals(action)) {
            long id = authService.registerCustomer(
                    RequestUtil.getString(req, "email", ""),
                    RequestUtil.getString(req, "phone", ""),
                    RequestUtil.getString(req, "password", "Duna123"),
                    RequestUtil.getString(req, "fullName", ""));
            affected = id > 0 ? 1 : 0;
            extra = id == -2L ? "&msg=weak_password" : (id == -3L ? "&msg=invalid_phone" : (id <= 0 ? "&msg=duplicate_user" : "&msg=created"));
        } else if ("updateProfile".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            int upRes = authService.updateProfileAndSync(uid,
                    RequestUtil.getString(req, "fullName", ""),
                    RequestUtil.getString(req, "phone", ""),
                    RequestUtil.getString(req, "email", ""));
            if (upRes == -3) extra = "&msg=invalid_phone";
            affected = upRes > 0 ? 1 : 0;
            String avatarUrl = RequestUtil.getString(req, "avatarUrl", "");
            if (!avatarUrl.isEmpty()) {
                authService.updateUserAvatar(uid, avatarUrl);
            }
            int roleId = RequestUtil.getInt(req, "roleId", 0);
            if (roleId > 0) {
                authService.updateUserRole(uid, roleId);
            }
            String newPw = RequestUtil.getString(req, "newPassword", "");
            if (!newPw.trim().isEmpty()) {
                int pwRes = authService.adminResetPassword(uid, newPw.trim(), actorId);
                if (pwRes < 0) extra = "&msg=weak_password";
            }
        } else if ("verifyPhone".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            affected = authService.markPhoneVerified(uid);
        } else if ("updateRole".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            int roleId = RequestUtil.getInt(req, "roleId", 0);
            affected = authService.updateUserRole(uid, roleId);
        } else if ("editAddress".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            int addrId = RequestUtil.getInt(req, "addressId", 0);
            int res = authService.updateAddressFull(addrId, uid,
                    RequestUtil.getString(req, "receiverName", ""),
                    RequestUtil.getString(req, "receiverPhone", ""),
                    RequestUtil.getString(req, "addressLine", ""));
            if (res == -3) extra = "&msg=invalid_phone";
            affected = res > 0 ? 1 : 0;
            returnUc = uid > 0 ? ("UC081&userId=" + uid) : "UC081";
        } else if ("adminResetPassword".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            int res = authService.adminResetPassword(uid, RequestUtil.getString(req, "newPassword", ""), actorId);
            affected = res > 0 ? 1 : 0;
            if (res < 0) extra = "&msg=weak_password";
        } else if ("createResetToken".equals(action)) {
            String tok = authService.createResetToken(RequestUtil.getString(req, "email", ""));
            affected = tok != null ? 1 : 0;
            if (tok != null) {
                extra = "&msg=token&token=" + URLEncoder.encode(tok, "UTF-8");
            }
        } else if ("toggleStatus".equals(action)) {
            int targetId = RequestUtil.getInt(req, "userId", 0);
            if (targetId == actorId) {
                affected = 0;
                extra = "&flashType=error&flashMessage=" + URLEncoder.encode("Không thể tự khóa tài khoản đang đăng nhập!", "UTF-8");
            } else {
                affected = authService.toggleUserStatus(targetId);
            }
        } else if ("deleteUser".equals(action)) {
            int targetId = RequestUtil.getInt(req, "userId", 0);
            if (targetId == actorId) {
                affected = 0;
                extra = "&flashType=error&flashMessage=" + URLEncoder.encode("Không thể tự xóa tài khoản đang đăng nhập!", "UTF-8");
            } else {
                affected = authService.deleteUser(targetId);
                if (affected == 0) extra = "&msg=has_orders";
            }
        } else if ("addAddress".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", actorId);
            if (uid <= 0) uid = actorId;
            int provId = RequestUtil.getInt(req, "provinceId", 0);
            int wardId = RequestUtil.getInt(req, "wardId", 0);
            affected = authService.addAddress(uid,
                    RequestUtil.getString(req, "receiverName", ""),
                    RequestUtil.getString(req, "receiverPhone", ""),
                    provId > 0 ? provId : null,
                    wardId > 0 ? wardId : null,
                    RequestUtil.getString(req, "addressLine", ""),
                    "1".equals(req.getParameter("isDefault")) || "on".equals(req.getParameter("isDefault")));
            returnUc = "UC021&userId=" + uid;
        } else if ("setDefaultAddress".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", actorId);
            affected = authService.setDefaultAddress(uid,
                    RequestUtil.getInt(req, "addressId", 0),
                    RequestUtil.getString(req, "addressLine", ""));
            returnUc = "UC021&userId=" + uid;
        } else if ("verifyAuthLogin".equals(action)) {
            String loginId = RequestUtil.getString(req, "loginId", "");
            String password = RequestUtil.getString(req, "password", "");
            boolean rem = "1".equals(req.getParameter("rememberMe")) || "true".equalsIgnoreCase(req.getParameter("rememberMe"));
            String hash = PasswordUtil.hashPassword(password);
            Map<String, Object> matched = authService.login(loginId, password, req.getRemoteAddr(), "AuthCheckConsole");
            HttpSession s = req.getSession(true);
            if (matched != null) {
                s.setAttribute("authFlashResult", "OK|Xác thực SHA-256 thành công cho tài khoản " + matched.get("email") + " (Vai trò: " + matched.get("role_code") + ", Trạng thái: " + matched.get("status") + ", Hash prefix: " + hash.substring(0, 12) + "...)");
                if (rem) {
                    Cookie ck = new Cookie("yn_user", URLEncoder.encode(String.valueOf(matched.get("email")), "UTF-8"));
                    ck.setHttpOnly(true);
                    ck.setMaxAge(7 * 24 * 3600);
                    ck.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
                    resp.addCookie(ck);
                }
                affected = 1;
            } else {
                s.setAttribute("authFlashResult", "FAIL|Đăng nhập thất bại cho \"" + loginId + "\": sai mật khẩu SHA-256 hoặc tài khoản đang bị KHÓA.");
            }
            returnUc = "UC064";
        } else if ("setRememberCookie".equals(action)) {
            String emailVal = RequestUtil.getString(req, "rememberEmail", "");
            boolean clear = "1".equals(req.getParameter("clearCookie"));
            Cookie ck = new Cookie("yn_user", clear ? "" : URLEncoder.encode(emailVal, "UTF-8"));
            ck.setHttpOnly(true);
            ck.setMaxAge(clear ? 0 : 7 * 24 * 3600);
            ck.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
            resp.addCookie(ck);
            affected = 1;
            returnUc = "UC066";
        } else if ("deleteAddress".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            affected = authService.deleteAddress(RequestUtil.getInt(req, "addressId", 0));
            returnUc = uid > 0 ? ("UC021&userId=" + uid) : "UC021";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, "Da cap nhat", affected);
            return;
        }
        String suffix = extra.isEmpty() ? ("&msg=" + (affected > 0 ? "ok" : "skip")) : extra;
        resp.sendRedirect(req.getContextPath() + "/users?uc=" + returnUc + suffix);
    }
}
