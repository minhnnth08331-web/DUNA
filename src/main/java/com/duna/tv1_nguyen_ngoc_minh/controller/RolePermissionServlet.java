package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.service.AuthAccountService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Controller M01 - Vai tro he thong & Giam sat URL RBAC (UC072, UC076, UC078).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "RolePermissionServlet", urlPatterns = {"/roles"})
public class RolePermissionServlet extends BaseServlet {
    private final AuthAccountService authService = new AuthAccountService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC072").toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        int roleId = RequestUtil.getInt(req, "roleId", 1);
        List<Map<String, Object>> rows;
        if ("UC078".equalsIgnoreCase(uc)) {
            rows = buildRbacUrlMatrix(keyword);
        } else if ("UC076".equalsIgnoreCase(uc)) {
            rows = authService.filterUsersPaged("", "", keyword, 0, 200);
        } else {
            rows = authService.listRoles(keyword);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("selectedRoleId", roleId);
        req.setAttribute("roles", authService.listRoles(""));
        req.setAttribute("usersList", authService.filterUsersPaged("", "", "", 0, 200));
        setResultRows(req, uc, "Phân quyền hệ thống (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/roles.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        int affected = 0;
        String returnUc = RequestUtil.getString(req, "returnUc", "UC076");
        if ("assignUserRole".equals(action)) {
            int uid = RequestUtil.getInt(req, "userId", 0);
            int rid = RequestUtil.getInt(req, "roleId", 0);
            if (uid > 0 && rid > 0) {
                affected = authService.updateUserRole(uid, rid);
            }
            returnUc = "UC076&roleId=" + rid;
        }
        if (wantsJson(req)) {
            writeOkJson(resp, action, "Da xu ly", affected);
        } else {
            resp.sendRedirect(req.getContextPath() + "/roles?uc=" + returnUc + "&msg=" + (affected > 0 ? "ok" : "skip"));
        }
    }

    private List<Map<String, Object>> buildRbacUrlMatrix(String keyword) {
        List<Map<String, Object>> list = new java.util.ArrayList<>();
        String[][] rules = {
            {"/roles, /users, /hr, /finance, /system, /uc-hub", "ADMIN, MANAGER", "Khu vực quản trị toàn hệ thống (ADMIN_ONLY_PATHS)"},
            {"/payments, /refunds, /returns, /promotions, /vouchers, /loyalty", "ADMIN, MANAGER", "Nghiệp vụ tài chính, đổi trả, khuyến mãi & tích điểm"},
            {"/OrderServlet, /orders, /ThanhVien2Servlet", "ADMIN, MANAGER, STAFF", "Quầy thu ngân POS, hóa đơn & quét Barcode"},
            {"/CustomerServlet, /customers, /inventory, /warehouses, /pos", "ADMIN, MANAGER, STAFF", "Tra cứu khách hàng & kiểm tra tồn kho cửa hàng"},
            {"/account", "ADMIN, MANAGER, STAFF, CUSTOMER", "Hồ sơ cá nhân, Đổi mật khẩu & Sổ địa chỉ"},
            {"/shop, /san-pham, /chi-tiet-san-pham, /gio-hang, /thanh-toan, /don-mua", "PUBLIC / CUSTOMER", "Kênh mua sắm trực tuyến Storefront DUNA"}
        };
        String kw = keyword == null ? "" : keyword.trim().toLowerCase();
        for (String[] r : rules) {
            if (!kw.isEmpty() && !r[0].toLowerCase().contains(kw) && !r[1].toLowerCase().contains(kw) && !r[2].toLowerCase().contains(kw)) {
                continue;
            }
            Map<String, Object> m = new java.util.LinkedHashMap<>();
            m.put("url_pattern", r[0]);
            m.put("allowed_roles", r[1]);
            m.put("description", r[2]);
            list.add(m);
        }
        return list;
    }
}
