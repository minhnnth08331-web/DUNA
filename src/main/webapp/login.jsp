<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
</head>
<body>
    <div class="login-page-container">
        <div class="login-card">
            <img src="${pageContext.request.contextPath}/img/duna-logo.png" alt="DUNA Men's Wear" class="login-brand-logo" width="56" height="56">
            <h1 class="login-brand-title">DU<span>NA</span></h1>
            <p class="login-brand-subtitle">Bán hàng tại quầy và quản trị nội bộ</p>

            <form action="${pageContext.request.contextPath}/auth" method="POST" class="login-form" id="loginForm" onsubmit="return handleLoginSubmit(event)">
                <input type="hidden" name="action" value="login">
                <div class="form-group">
                    <label for="username">Email hoặc số điện thoại</label>
                    <input type="text" id="username" name="username" class="form-control" required placeholder="nhanvien@duna.vn" autocomplete="username" value="${not empty cookie.yn_user ? cookie.yn_user.value : ''}">
                </div>

                <div class="form-group">
                    <label for="password">Mật khẩu</label>
                    <input type="password" id="password" name="password" class="form-control" required placeholder="Nhập mật khẩu" autocomplete="current-password">
                </div>

                <div class="form-group" style="flex-direction: row; align-items: center; justify-content: space-between; margin-top: 4px; margin-bottom: 16px;">
                    <label style="display: flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 400; color: var(--muted); cursor: pointer;">
                        <input type="checkbox" name="rememberMe" value="true" id="rememberMe" ${not empty cookie.yn_user ? 'checked' : ''}>
                        Ghi nhớ tài khoản đăng nhập
                    </label>
                </div>

                <c:if test="${param.error == 'internal_only'}">
                    <div class="alert alert-danger" style="margin-top: 12px; margin-bottom: 12px;">
                        Cổng đăng nhập này chỉ dành cho nhân viên và quản lý nội bộ cửa hàng DUNA
                    </div>
                </c:if>

                <c:if test="${not empty requestScope.errorMessage}">
                    <div class="alert alert-danger" style="margin-top: 12px; margin-bottom: 12px;">
                        ${requestScope.errorMessage}
                    </div>
                </c:if>

                <div class="login-btn-container">
                    <button type="submit" class="btn btn-primary">Đăng nhập</button>
                </div>

                <div style="margin-top: 12px; display: flex; justify-content: space-between; align-items: center; font-size: 12.5px; gap: 8px;">
                    <a href="${pageContext.request.contextPath}/shop" style="color: var(--text-primary); font-weight: 500; text-decoration: none;">&larr; Xem Cửa hàng Online</a>
                    <a href="${pageContext.request.contextPath}/shop?view=auth&tab=register" style="color: var(--brand-accent); font-weight: 600; text-decoration: none;">Đăng ký khách hàng</a>
                </div>
            </form>
        </div>
    </div>

    <script>
        function getCookie(name) {
            var v = document.cookie.match('(^|;) ?' + name + '=([^;]*)(;|$)');
            return v ? decodeURIComponent(v[2]) : null;
        }

        document.addEventListener("DOMContentLoaded", function() {
            var u = document.getElementById("username");
            var cb = document.getElementById("rememberMe");

            try {
                localStorage.removeItem("yn_pass");
                document.cookie = "yn_pass=; Max-Age=0; path=/;";
            } catch(e) {}

            var savedUser = getCookie("yn_user") || localStorage.getItem("yn_user");
            if (savedUser && !u.value) {
                u.value = savedUser;
                if (cb) cb.checked = true;
            }
        });

        function handleLoginSubmit(event) {
            var rememberCb = document.getElementById("rememberMe");
            var u = document.getElementById("username").value.trim();
            var p = document.getElementById("password").value;
            var form = document.getElementById("loginForm");

            localStorage.removeItem("yn_pass");

            if (rememberCb && rememberCb.checked) {
                localStorage.setItem("yn_user", u);

                if (window.PasswordCredential && navigator.credentials && navigator.credentials.store) {
                    try {
                        var cred = new PasswordCredential(form);
                        navigator.credentials.store(cred).catch(function(){});
                    } catch(e) {
                        try {
                            var c = new PasswordCredential({ id: u, password: p, name: u });
                            navigator.credentials.store(c).catch(function(){});
                        } catch(ex){}
                    }
                }
            } else {
                localStorage.removeItem("yn_user");
            }
            return true;
        }
    </script>
    <jsp:include page="footer.jsp" />
</body>
</html>
