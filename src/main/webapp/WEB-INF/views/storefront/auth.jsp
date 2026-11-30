<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập &amp; Đăng ký Khách hàng — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_1">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container" style="padding: 40px 24px 56px; max-width: 960px;">
        <c:if test="${param.error == 'invalid_credentials'}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; margin-bottom:20px; font-weight:600;">
                Email / Số điện thoại hoặc mật khẩu không đúng, hoặc tài khoản đang bị khóa.
            </div>
        </c:if>
        <c:if test="${param.error == 'weak_password'}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; margin-bottom:20px; font-weight:600;">
                Mật khẩu phải dài tối thiểu 6 ký tự, bao gồm cả chữ và số.
            </div>
        </c:if>
        <c:if test="${param.error == 'invalid_phone'}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; margin-bottom:20px; font-weight:600;">
                Số điện thoại không hợp lệ (bắt đầu bằng 0 và gồm đúng 10 chữ số đầu 03, 05, 07, 08, 09).
            </div>
        </c:if>
        <c:if test="${param.error == 'duplicate'}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; margin-bottom:20px; font-weight:600;">
                Email hoặc Số điện thoại này đã được đăng ký trước đó.
            </div>
        </c:if>

        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:28px;">
            <!-- DANG NHAP -->
            <section style="border:1px solid var(--sf-border); border-radius:16px; padding:28px; background:#ffffff;">
                <h2 style="margin:0 0 6px; font-size:20px; font-weight:800;">Đăng nhập Thành viên DUNA</h2>
                <p style="font-size:13px; color:var(--sf-muted); margin:0 0 20px;">Đặt hàng nhanh, áp dụng hạng VIP &amp; theo dõi đơn hàng.</p>
                <form action="${ctx}/auth" method="post" style="display:flex; flex-direction:column; gap:14px;">
                    <input type="hidden" name="action" value="login">
                    <input type="hidden" name="portal" value="storefront">
                    <input type="hidden" name="next" value="<c:out value='${not empty nextUrl ? nextUrl : "/shop"}'/>">
                    <div>
                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Email hoặc Số điện thoại</label>
                        <input type="text" name="username" required placeholder="khach0600@duna-member.vn" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                    </div>
                    <div>
                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Mật khẩu</label>
                        <input type="password" name="password" required placeholder="Nhập mật khẩu" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                    </div>
                    <button type="submit" class="sf-btn sf-btn-primary" style="width:100%; margin-top:4px;">Đăng nhập</button>
                </form>
                <div style="margin-top:16px; padding-top:14px; border-top:1px solid var(--sf-border); font-size:12px; color:var(--sf-muted);">
                    Bạn là Nhân viên cửa hàng? <a href="${ctx}/admin" target="_blank" rel="noopener" style="color:var(--sf-accent); font-weight:700;">Vào cổng đăng nhập POS nội bộ &rarr;</a>
                </div>
            </section>

            <!-- DANG KY -->
            <section style="border:1px solid var(--sf-border); border-radius:16px; padding:28px; background:var(--sf-muted-bg);">
                <h2 style="margin:0 0 6px; font-size:20px; font-weight:800;">Đăng ký Khách hàng mới</h2>
                <p style="font-size:13px; color:var(--sf-muted); margin:0 0 20px;">Nhận mã ưu đãi thành viên và tự động tích điểm mỗi đơn hàng.</p>
                <form action="${ctx}/auth" method="post" style="display:flex; flex-direction:column; gap:14px;">
                    <input type="hidden" name="action" value="register">
                    <input type="hidden" name="portal" value="storefront">
                    <input type="hidden" name="next" value="<c:out value='${not empty nextUrl ? nextUrl : "/shop"}'/>">
                    <div>
                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Họ và tên <span style="color:var(--sf-danger);">*</span></label>
                        <input type="text" name="fullName" required placeholder="Nguyễn Văn An" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                    </div>
                    <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px;">
                        <div>
                            <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Số điện thoại <span style="color:var(--sf-danger);">*</span></label>
                            <input type="tel" name="phone" required maxlength="10" pattern="0[35789][0-9]{8}" placeholder="0912345678" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                        </div>
                        <div>
                            <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Email <span style="color:var(--sf-danger);">*</span></label>
                            <input type="email" name="email" required placeholder="an@example.com" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                        </div>
                    </div>
                    <div>
                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Mật khẩu (&ge; 6 ký tự, gồm chữ và số)</label>
                        <input type="password" name="password" required placeholder="VD: Khach123" style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                    </div>
                    <button type="submit" class="sf-btn sf-btn-outline" style="width:100%; border-color:var(--sf-navy); margin-top:4px;">Tạo tài khoản DUNA</button>
                </form>
            </section>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>
</body>
</html>
