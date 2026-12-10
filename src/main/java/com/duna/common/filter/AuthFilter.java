package com.duna.common.filter;

import com.duna.common.uc.UcRegistry;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * Bo loc bao mat phan quyen RBAC (UC009, UC014, UC018).
 * Tuyet doi khong luu mat khau tho trong Cookie; chi dung HttpSession va HttpOnly username.
 */
@WebFilter("/*")
public class AuthFilter implements Filter {

    private static final Set<String> ADMIN_ONLY_PATHS = new HashSet<>(Arrays.asList(
            "/roles", "/users", "/hr", "/EmployeeManagementServlet", "/AddEmployeeServlet",
            "/UpdateEmployeeServlet", "/ToggleEmployeeStatusServlet", "/ChangeCredentialsServlet",
            "/finance", "/system", "/notifications", "/procurement", "/categories",
            "/promotions", "/vouchers", "/VoucherServlet", "/uc-run",
            "/order-export", "/loyalty", "/payments", "/refunds", "/returns",
            "/shipping",
            "/bao-cao-thong-ke.jsp", "/add-employee.jsp", "/employee-detail.jsp",
            "/employee-management.jsp", "/quan-ly-voucher.jsp", "/them-voucher.jsp", "/quan-ly-san-pham.jsp",
            "/quan-ly-khach-hang.jsp", "/quan-ly-hoa-don.jsp", "/ban-hang.jsp"
    ));

    @Override
    public void init(FilterConfig filterConfig) {
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;
        String ctx = request.getContextPath();
        String uri = request.getRequestURI();
        String rawPath = uri.startsWith(ctx) ? uri.substring(ctx.length()) : uri;
        // Chuan hoa duong dan, loai bo matrix param (;jsessionid=..., ;x=.css) chong bypass RBAC
        String path = rawPath.replaceAll(";[^/]*", "").replaceAll("/+", "/");

        // Ho tro tach 2 Subdomain tren VPS (admin.tenmien.vn / pos.tenmien.vn vs tenmien.vn)
        if (isAdminSubdomain(request) && (path.isEmpty() || "/".equals(path) || "/index.jsp".equals(path))) {
            response.sendRedirect(ctx + "/admin");
            return;
        }

        if (isPublicResource(path)) {
            chain.doFilter(req, res);
            return;
        }

        HttpSession session = request.getSession(false);
        String role = (session != null && session.getAttribute("role") != null)
                ? String.valueOf(session.getAttribute("role")).toUpperCase()
                : null;

        if (role == null || role.isEmpty()) {
            if (isJsonRequest(request)) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"message\":\"Vui long dang nhap he thong DUNA\"}");
                return;
            }
            response.sendRedirect(ctx + "/login.jsp");
            return;
        }

        boolean isAdminOrManager = "ADMIN".equals(role) || "MANAGER".equals(role);
        boolean isStaff = "STAFF".equals(role) || "EMPLOYEE".equals(role);
        boolean isCustomer = "CUSTOMER".equals(role);

        if (isCustomer) {
            if (isCustomerAllowedPath(path)) {
                chain.doFilter(req, res);
                return;
            }
            if (isJsonRequest(request)) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"message\":\"Tai khoan khach hang khong co quyen truy cap khu vuc noi bo POS/Admin\"}");
                return;
            }
            response.sendRedirect(ctx + "/shop?error=access_denied");
            return;
        }

        if (!isAdminOrManager && !isStaff) {
            if (session != null) {
                session.invalidate();
            }
            if (isJsonRequest(request)) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"message\":\"Vai tro khong hop le trong he thong DUNA\"}");
                return;
            }
            response.sendRedirect(ctx + "/login.jsp?error=internal_only");
            return;
        }

        if (!isAdminOrManager && isRestrictedForNonAdmin(path, request, session, isStaff)) {
            if (isJsonRequest(request)) {
                response.setStatus(HttpServletResponse.SC_FORBIDDEN);
                response.setContentType("application/json; charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"message\":\"Tu choi truy cap: Tai khoan khong du quyen quan tri (RBAC)\"}");
                return;
            }
            String fallback = isStaff ? "/OrderServlet?view=sell&error=access_denied" : "/shop?error=access_denied";
            response.sendRedirect(ctx + fallback);
            return;
        }

        chain.doFilter(req, res);
    }

    private boolean isCustomerAllowedPath(String path) {
        return "/shop".equals(path) || "/san-pham".equals(path) || "/chi-tiet-san-pham".equals(path)
                || "/gio-hang".equals(path) || "/thanh-toan".equals(path) || "/don-mua".equals(path)
                || "/account".equals(path)
                || "/auth".equals(path) || "/LoginServlet".equals(path) || "/LogoutServlet".equals(path)
                || "/QRConfirmServlet".equals(path);
    }

    private boolean isPublicResource(String path) {
        if (path.isEmpty() || "/".equals(path) || "/index.jsp".equals(path) || "/login.jsp".equals(path)) {
            return true;
        }
        if ("/shop".equals(path) || "/san-pham".equals(path) || "/chi-tiet-san-pham".equals(path)
                || "/gio-hang".equals(path) || "/thanh-toan".equals(path) || "/don-mua".equals(path)) {
            return true;
        }
        if ("/auth".equals(path) || "/LoginServlet".equals(path) || "/LogoutServlet".equals(path)
                || "/QRConfirmServlet".equals(path) || "/qr-mobile.jsp".equals(path)) {
            return true;
        }
        if ("/actuator".equals(path) || path.startsWith("/actuator/")) {
            return true;
        }
        return path.endsWith(".css") || path.endsWith(".js") || path.endsWith(".png")
                || path.endsWith(".jpg") || path.endsWith(".jpeg") || path.endsWith(".webp")
                || path.endsWith(".ico") || path.endsWith(".svg") || path.endsWith(".woff2")
                || path.startsWith("/img/") || path.startsWith("/css/");
    }

    private boolean isAdminSubdomain(HttpServletRequest request) {
        String host = request.getHeader("X-Forwarded-Host");
        if (host == null || host.trim().isEmpty()) {
            host = request.getHeader("Host");
        }
        if (host == null) {
            return false;
        }
        String cleanHost = host.trim().toLowerCase();
        int comma = cleanHost.indexOf(',');
        if (comma > 0) {
            cleanHost = cleanHost.substring(0, comma).trim();
        }
        int colon = cleanHost.indexOf(':');
        if (colon > 0) {
            cleanHost = cleanHost.substring(0, colon);
        }
        return cleanHost.startsWith("admin.") || cleanHost.startsWith("pos.");
    }

    private boolean isRestrictedForNonAdmin(String path, HttpServletRequest request, HttpSession session, boolean isStaff) {
        if (ADMIN_ONLY_PATHS.contains(path)) {
            return true;
        }
        if ("/EmployeeDetailServlet".equals(path)) {
            if (!isStaff || !"GET".equalsIgnoreCase(request.getMethod())) {
                return true;
            }
            if ("edit".equalsIgnoreCase(request.getParameter("mode"))
                    || "1".equals(request.getParameter("ajaxVerifyAdmin"))) {
                return true;
            }
            String reqId = request.getParameter("id");
            if (reqId != null && !reqId.trim().isEmpty()) {
                Object ownEmp = session != null ? session.getAttribute("nhanVienID") : null;
                Object ownUser = session != null ? session.getAttribute("userId") : null;
                String trimmed = reqId.trim();
                boolean matchesOwn = (ownEmp != null && trimmed.equals(String.valueOf(ownEmp)))
                        || (ownUser != null && trimmed.equals(String.valueOf(ownUser)));
                if (!matchesOwn) {
                    return true;
                }
            }
            return false;
        }
        if ("/OrderServlet".equals(path) || "/orders".equals(path)) {
            if (!isStaff) {
                return true;
            }
            if ("report".equalsIgnoreCase(request.getParameter("view"))) {
                return true;
            }
            if ("POST".equalsIgnoreCase(request.getMethod())
                    && "updateVAT".equalsIgnoreCase(request.getParameter("action"))) {
                return true;
            }
        }
        if ("/ThanhVien2Servlet".equals(path) || "/thanhvien2".equals(path)) {
            if (!isStaff) {
                return true;
            }
        }
        if ("/ProductServlet".equals(path)) {
            String act = request.getParameter("action");
            boolean allowedVariantRead = "GET".equalsIgnoreCase(request.getMethod())
                    && ("uc12".equalsIgnoreCase(act) || "uc16".equalsIgnoreCase(act) || "1".equals(request.getParameter("ajaxDetailAll")));
            if (!allowedVariantRead) {
                return true;
            }
        }
        if (("/products".equals(path) || "/variants".equals(path)) && "POST".equalsIgnoreCase(request.getMethod())) {
            return true;
        }
        // Chan goi UC ghi hoac UC cheo phan he qua tham so ?uc=... doi voi tai khoan khong phai Admin/Manager
        String ucParam = request.getParameter("uc");
        if (ucParam != null && !ucParam.trim().isEmpty()) {
            UcRegistry.UcMeta meta = UcRegistry.findByCode(ucParam.trim().toUpperCase());
            if (meta == null || !"READ".equalsIgnoreCase(meta.getMode())) {
                return true;
            }
            String normalizedPath = "/OrderServlet".equals(path) ? "/orders"
                    : ("/CustomerServlet".equals(path) ? "/customers"
                    : ("/ProductServlet".equals(path) ? "/products" : path));
            if (!normalizedPath.equals(meta.getRoute())) {
                return true;
            }
        }
        if (!isStaff && ("/pos".equals(path) || "/stores".equals(path) || "/inventory".equals(path)
                || "/warehouses".equals(path) || "/customers".equals(path) || "/CustomerServlet".equals(path))) {
            return true;
        }
        return false;
    }

    private boolean isJsonRequest(HttpServletRequest req) {
        return "json".equalsIgnoreCase(req.getParameter("format"))
                || "1".equals(req.getParameter("ajax"))
                || (req.getHeader("Accept") != null && req.getHeader("Accept").contains("application/json"));
    }

    @Override
    public void destroy() {
    }
}
