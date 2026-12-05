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
 * Controller M01 - Quan ly Vai tro & Ma tran Phan quyen (UC001 - UC009).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
@WebServlet(name = "RolePermissionServlet", urlPatterns = {"/roles"})
public class RolePermissionServlet extends BaseServlet {
    private final AuthAccountService authService = new AuthAccountService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String view = RequestUtil.getString(req, "view", "");
        if ("add".equalsIgnoreCase(view)) {
            req.setAttribute("roles", authService.listRoles(""));
            req.setAttribute("permissions", authService.listPermissions(""));
            forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/them-vai-tro.jsp");
            return;
        }
        String uc = RequestUtil.getString(req, "uc", "UC072").toUpperCase();
        String keyword = RequestUtil.getString(req, "keyword", "");
        int roleId = RequestUtil.getInt(req, "roleId", 1);
        List<Map<String, Object>> rows;
        if ("UC004".equalsIgnoreCase(uc) || "UC075".equalsIgnoreCase(uc)) {
            rows = authService.listPermissions(keyword);
        } else if ("UC008".equalsIgnoreCase(uc) || "UC076".equalsIgnoreCase(uc) || "UC077".equalsIgnoreCase(uc)) {
            rows = authService.getRoleMatrix(roleId);
        } else if ("UC078".equalsIgnoreCase(uc)) {
            rows = buildRbacUrlMatrix(keyword);
        } else {
            rows = authService.listRoles(keyword);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("selectedRoleId", roleId);
        req.setAttribute("roles", authService.listRoles(""));
        req.setAttribute("permissions", authService.listPermissions(""));
        req.setAttribute("usersList", authService.filterUsersPaged("", "", "", 0, 200));
        setResultRows(req, uc, "Phân quyền hệ thống (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/roles.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        if ("createRoleFull".equals(action)) {
            String roleCode = RequestUtil.getString(req, "roleCode", "");
            String roleName = RequestUtil.getString(req, "roleName", "");
            String description = RequestUtil.getString(req, "description", "");
            int[] permIds = parseIntArray(req.getParameterValues("permissionIds"));
            int res = authService.createRoleWithPermissions(roleCode, roleName, description, permIds);
            if (wantsJson(req)) {
                writeOkJson(resp, action, res > 0 ? "Da tao vai tro" : "Khong hop le", Math.max(res, 0));
                return;
            }
            if (res > 0) {
                resp.sendRedirect(req.getContextPath() + "/roles?msg=role_created");
            } else if (res == -1) {
                resp.sendRedirect(req.getContextPath() + "/roles?view=add&error=duplicate");
            } else {
                resp.sendRedirect(req.getContextPath() + "/roles?view=add&error=invalid");
            }
            return;
        }
        int affected = 0;
        String returnUc = RequestUtil.getString(req, "returnUc", "UC072");
        if ("createRole".equals(action)) {
            affected = authService.createRole(RequestUtil.getString(req, "roleCode", ""),
                    RequestUtil.getString(req, "roleName", ""), RequestUtil.getString(req, "description", ""));
        } else if ("updateRole".equals(action)) {
            affected = authService.updateRole(RequestUtil.getInt(req, "roleId", 0),
                    RequestUtil.getString(req, "roleName", ""), RequestUtil.getString(req, "description", ""));
        } else if ("deleteRole".equals(action)) {
            affected = authService.deleteRole(RequestUtil.getInt(req, "roleId", 0));
        } else if ("createPermission".equals(action)) {
            String pCode = RequestUtil.getString(req, "permissionCode", "").trim();
            String pName = RequestUtil.getString(req, "permissionName", "").trim();
            String mod = RequestUtil.getString(req, "moduleName", "").trim();
            if (!pCode.isEmpty() && !pName.isEmpty()) {
                affected = authService.createPermission(pCode, pName, mod.isEmpty() ? "M16" : mod);
            }
            returnUc = "UC075";
        } else if ("grant".equals(action)) {
            int rid = RequestUtil.getInt(req, "roleId", 0);
            int pid = RequestUtil.getInt(req, "permissionId", 0);
            if (rid > 0 && pid > 0) {
                affected = authService.grantPermission(rid, pid);
            }
            returnUc = "UC076&roleId=" + rid;
        } else if ("revoke".equals(action)) {
            int rid = RequestUtil.getInt(req, "roleId", 0);
            int pid = RequestUtil.getInt(req, "permissionId", 0);
            if (rid > 0 && pid > 0) {
                if (rid == 1 && authService.getRoleMatrix(1).size() <= 1) {
                    affected = 0;
                } else {
                    affected = authService.revokePermission(rid, pid);
                }
            }
            returnUc = "UC076&roleId=" + rid;
        } else if ("assignUserRole".equals(action)) {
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

    private int[] parseIntArray(String[] raw) {
        if (raw == null || raw.length == 0) {
            return new int[0];
        }
        int[] parsed = new int[raw.length];
        int idx = 0;
        for (String item : raw) {
            if (item == null || item.trim().isEmpty()) {
                continue;
            }
            try {
                int val = Integer.parseInt(item.trim());
                if (val > 0) {
                    parsed[idx++] = val;
                }
            } catch (NumberFormatException ignored) {
                // Bo qua gia tri id khong hop le
            }
        }
        int[] result = new int[idx];
        System.arraycopy(parsed, 0, result, 0, idx);
        return result;
    }

    private List<Map<String, Object>> buildRbacUrlMatrix(String keyword) {
        List<Map<String, Object>> list = new java.util.ArrayList<>();
        String[][] rules = {
            {"/roles, /users, /hr, /finance, /system, /marketing, /uc-hub", "ADMIN, MANAGER", "Khu vực quản trị toàn hệ thống (ADMIN_ONLY_PATHS)"},
            {"/payments, /refunds, /returns, /promotions, /vouchers, /loyalty, /reviews, /support", "ADMIN, MANAGER", "Nghiệp vụ tài chính, đổi trả, khuyến mãi & hỗ trợ"},
            {"/OrderServlet, /orders, /ThanhVien2Servlet", "ADMIN, MANAGER, STAFF", "Quầy thu ngân POS, hóa đơn & quét Barcode"},
            {"/CustomerServlet, /customers, /inventory, /warehouses, /pos", "ADMIN, MANAGER, STAFF", "Tra cứu khách hàng & kiểm tra tồn kho cửa hàng"},
            {"/account", "ADMIN, MANAGER, STAFF, CUSTOMER", "Hồ sơ cá nhân, Đổi mật khẩu, OTP & Sổ địa chỉ"},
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
