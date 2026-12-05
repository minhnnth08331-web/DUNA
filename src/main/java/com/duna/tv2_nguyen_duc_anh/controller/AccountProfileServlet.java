package com.duna.tv2_nguyen_duc_anh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.FileUploadUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.AuthAccountService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Map;

/**
 * Controller Ho so & Bao mat Tai khoan ca nhan (/account):
 * Gom UC068 (Doi MK), UC069 (Gui OTP), UC070 (Xac minh OTP), UC071 (Xac thuc SDT),
 * UC081 (Sua dia chi), UC082/UC083 (Mac dinh / Xoa dia chi), UC088 (Cap nhat Avatar & thong tin ca nhan).
 */
@WebServlet(name = "AccountProfileServlet", urlPatterns = {"/account"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 10 * 1024 * 1024)
public class AccountProfileServlet extends BaseServlet {
    private final AuthAccountService authService = new AuthAccountService();

    private int resolveActiveUserId(HttpServletRequest req) {
        int uid = getSessionUserId(req, 0);
        if (uid > 0) return uid;
        HttpSession s = req.getSession(false);
        if (s != null && s.getAttribute("shopUserId") instanceof Number) {
            return ((Number) s.getAttribute("shopUserId")).intValue();
        }
        return 1;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int uid = resolveActiveUserId(req);
        String tab = RequestUtil.getString(req, "tab", "profile");
        String uc = RequestUtil.getString(req, "uc", "").toUpperCase();
        if ("UC068".equals(uc) || "UC069".equals(uc) || "UC070".equals(uc) || "UC071".equals(uc)) {
            tab = "security";
        } else if ("UC081".equals(uc) || "UC082".equals(uc) || "UC083".equals(uc)) {
            tab = "addresses";
        }

        Map<String, Object> profile = authService.getUserProfile(uid);
        req.setAttribute("profile", profile);
        req.setAttribute("activeTab", tab);
        req.setAttribute("addresses", authService.listAddresses(uid));
        req.setAttribute("provinces", authService.listProvinces());
        req.setAttribute("wards", authService.listWardsByProvince(1));
        req.setAttribute("latestOtp", authService.getLatestOtp(uid));

        if (wantsJson(req)) {
            writeOkJson(resp, uc.isEmpty() ? "UC088" : uc, "Thanh cong", profile);
            return;
        }
        forwardView(req, resp, "/WEB-INF/views/tv2_nguyen_duc_anh/account.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        int uid = resolveActiveUserId(req);
        String action = RequestUtil.getString(req, "action", "");
        String tab = "profile";
        String msg = "ok";

        if ("updateProfile".equals(action)) {
            String fullName = RequestUtil.getString(req, "fullName", "");
            String phone = RequestUtil.getString(req, "phone", "");
            String email = RequestUtil.getString(req, "email", "");
            String uploaded = FileUploadUtil.saveUploadedFile(req, "avatarFile", "avatars");
            String avatarUrl = (uploaded != null && !uploaded.isEmpty())
                    ? uploaded
                    : RequestUtil.getString(req, "avatarUrl", "");
            int res = authService.updateProfileAndSync(uid, fullName, phone, email);
            if (res == -3) {
                msg = "invalid_phone";
            } else {
                if (!avatarUrl.isEmpty()) {
                    authService.updateUserAvatar(uid, avatarUrl);
                }
                HttpSession s = req.getSession(false);
                if (s != null && !fullName.isEmpty()) {
                    if (s.getAttribute("userId") != null) s.setAttribute("tenNV", fullName);
                    if (s.getAttribute("shopUserId") != null) s.setAttribute("shopFullName", fullName);
                }
                msg = res > 0 ? "profile_updated" : "skip";
            }
            tab = "profile";
        } else if ("changePassword".equals(action)) {
            String oldPw = RequestUtil.getString(req, "oldPassword", "");
            String newPw = RequestUtil.getString(req, "newPassword", "");
            String confirmPw = RequestUtil.getString(req, "confirmPassword", "");
            if (!newPw.equals(confirmPw)) {
                msg = "pw_mismatch";
            } else {
                int res = authService.changePassword(uid, oldPw, newPw);
                if (res == -1) msg = "weak_password";
                else if (res <= 0) msg = "wrong_old_pw";
                else msg = "pw_changed";
            }
            tab = "security";
        } else if ("sendOtp".equals(action)) {
            String channel = RequestUtil.getString(req, "otpChannel", "PHONE");
            String code = authService.generateAndStoreOtp(uid, channel);
            msg = code != null ? "otp_sent&otpDemo=" + code : "skip";
            tab = "security";
        } else if ("verifyOtp".equals(action)) {
            String code = RequestUtil.getString(req, "otpCode", "");
            boolean ok = authService.verifyOtp(uid, code);
            msg = ok ? "otp_verified" : "otp_invalid";
            tab = "security";
        } else if ("markPhoneVerified".equals(action)) {
            int res = authService.markPhoneVerified(uid);
            msg = res > 0 ? "phone_verified" : "skip";
            tab = "security";
        } else if ("addAddress".equals(action)) {
            int provId = RequestUtil.getInt(req, "provinceId", 0);
            int wardId = RequestUtil.getInt(req, "wardId", 0);
            int res = authService.addAddress(uid,
                    RequestUtil.getString(req, "receiverName", ""),
                    RequestUtil.getString(req, "receiverPhone", ""),
                    provId > 0 ? provId : null,
                    wardId > 0 ? wardId : null,
                    RequestUtil.getString(req, "addressLine", ""),
                    "1".equals(req.getParameter("isDefault")) || "on".equals(req.getParameter("isDefault")));
            msg = res > 0 ? "addr_added" : "skip";
            tab = "addresses";
        } else if ("editAddress".equals(action)) {
            int addrId = RequestUtil.getInt(req, "addressId", 0);
            int res = authService.updateAddressFull(addrId, uid,
                    RequestUtil.getString(req, "receiverName", ""),
                    RequestUtil.getString(req, "receiverPhone", ""),
                    RequestUtil.getString(req, "addressLine", ""));
            msg = res == -3 ? "invalid_phone" : (res > 0 ? "addr_updated" : "skip");
            tab = "addresses";
        } else if ("setDefaultAddress".equals(action)) {
            int addrId = RequestUtil.getInt(req, "addressId", 0);
            int res = authService.setDefaultAddress(uid, addrId, "");
            msg = res > 0 ? "ok" : "skip";
            tab = "addresses";
        } else if ("deleteAddress".equals(action)) {
            int addrId = RequestUtil.getInt(req, "addressId", 0);
            int res = authService.deleteAddress(addrId);
            msg = res > 0 ? "ok" : "skip";
            tab = "addresses";
        }

        if (wantsJson(req)) {
            writeOkJson(resp, action, msg, 1);
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/account?tab=" + tab + "&msg=" + msg);
    }
}
