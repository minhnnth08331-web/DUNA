<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn hàng &amp; Tài khoản Thành viên — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_1">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container" style="padding: 28px 24px 56px;">
        <c:if test="${param.success == '1'}">
            <div style="padding:16px 20px; border-radius:14px; background:#dcfce7; color:#166534; font-weight:600; margin-bottom:20px;">
                Đặt hàng thành công! Mã đơn hàng của bạn là <strong class="font-mono"><c:out value="${param.code}"/></strong>. Nhân viên DUNA sẽ xác nhận và giao hàng sớm nhất.
            </div>
        </c:if>
        <c:if test="${param.cancelled == '1'}">
            <div style="padding:14px 18px; border-radius:12px; background:#fef3c7; color:#92400e; font-weight:600; margin-bottom:20px;">
                Đã hủy đơn hàng và hoàn trả giữ chỗ tồn kho thành công.
            </div>
        </c:if>

        <!-- THONG TIN THANH VIEN HOAC TRA CUU KHACH VANG LAI -->
        <c:choose>
            <c:when test="${not empty sessionScope.shopUserId}">
                <section style="background:var(--sf-muted-bg); border-radius:16px; padding:22px 26px; margin-bottom:28px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;">
                    <div>
                        <div style="font-size:12px; font-weight:700; color:var(--sf-accent); letter-spacing:0.06em;">
                            TÀI KHOẢN THÀNH VIÊN DUNA
                        </div>
                        <h1 style="margin:4px 0; font-size:24px; font-weight:800;">
                            <c:out value="${not empty customerProfile.full_name ? customerProfile.full_name : sessionScope.shopFullName}"/>
                        </h1>
                        <div style="font-size:13px; color:var(--sf-muted);">
                            Hạng VIP: <strong style="color:var(--sf-navy);"><c:out value="${not empty customerProfile.tier_name ? customerProfile.tier_name : 'Thành Viên'}"/></strong>
                            &bull; Ưu đãi giảm: <strong>${not empty customerProfile.discount_percent ? customerProfile.discount_percent : 0}%</strong>
                            &bull; Điểm tích lũy: <strong class="font-mono">${not empty customerProfile.points_balance ? customerProfile.points_balance : 0}</strong> điểm
                        </div>
                    </div>
                    <div style="display:flex; gap:10px;">
                        <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary" style="height:38px;">Tiếp tục mua sắm</a>
                        <a href="${ctx}/LogoutServlet?next=shop" class="sf-btn sf-btn-outline" style="height:38px;">Đăng xuất</a>
                    </div>
                </section>
            </c:when>
            <c:otherwise>
                <section style="background:var(--sf-muted-bg); border-radius:16px; padding:22px 26px; margin-bottom:28px;">
                    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom:14px;">
                        <div>
                            <h1 style="margin:0 0 4px; font-size:22px; font-weight:800;">Tra cứu &amp; Theo dõi đơn hàng</h1>
                            <p style="margin:0; font-size:13px; color:var(--sf-muted);">Xem đơn bạn vừa đặt trên trình duyệt này hoặc tra cứu bằng Mã đơn hàng &amp; Số điện thoại.</p>
                        </div>
                        <a href="${ctx}/shop?view=auth&next=/don-mua" class="sf-btn sf-btn-outline" style="height:36px;">Đăng nhập thành viên</a>
                    </div>
                    <form action="${ctx}/don-mua" method="get" style="display:flex; flex-wrap:wrap; gap:10px; align-items:center;">
                        <input type="text" name="lookupCode" value="<c:out value='${lookupCode}'/>" placeholder="Mã đơn (VD: DN261129-0001)" required
                               style="height:38px; min-width:210px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff; text-transform:uppercase;">
                        <input type="tel" name="lookupPhone" value="<c:out value='${lookupPhone}'/>" placeholder="SĐT người nhận (10 số)" required maxlength="10"
                               oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)"
                               style="height:38px; min-width:190px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                        <button type="submit" class="sf-btn sf-btn-primary" style="height:38px; padding:0 18px;">Tra cứu đơn</button>
                    </form>
                </section>
            </c:otherwise>
        </c:choose>

        <h2 style="font-size:20px; font-weight:800; margin:0 0 16px;">Lịch sử đơn hàng của bạn</h2>

        <c:choose>
            <c:when test="${empty orders}">
                <div style="background:var(--sf-muted-bg); border-radius:14px; padding:42px 24px; text-align:center;">
                    <p style="color:var(--sf-muted); margin:0 0 14px;">Bạn chưa có đơn hàng nào trên hệ thống DUNA.</p>
                    <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary" style="height:38px;">Khám phá sản phẩm ngay</a>
                </div>
            </c:when>
            <c:otherwise>
                <div style="display:flex; flex-direction:column; gap:16px;">
                    <c:forEach items="${orders}" var="o">
                        <article style="border:1px solid var(--sf-border); border-radius:14px; overflow:hidden; background:#fff;">
                            <div style="padding:14px 20px; background:var(--sf-muted-bg); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; border-bottom:1px solid var(--sf-border);">
                                <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
                                    <strong class="font-mono" style="font-size:14.5px; color:var(--sf-navy);">#${o.order_code}</strong>
                                    <span style="font-size:12.5px; color:var(--sf-muted);">${o.ordered_at_str}</span>
                                    <span style="font-size:11.5px; padding:3px 9px; border-radius:999px; font-weight:700; background:#e2e8f0; color:#1e293b;">
                                        ${o.channel == 'WEB' ? 'Đơn Online' : 'Mua tại quầy POS'}
                                    </span>
                                </div>
                                <div style="display:flex; align-items:center; gap:8px;">
                                    <span style="font-size:12px; font-weight:700; padding:4px 10px; border-radius:999px; background:${o.payment_status == 'PAID' ? '#dcfce7' : '#fef3c7'}; color:${o.payment_status == 'PAID' ? '#166534' : '#92400e'};">
                                        ${o.payment_status == 'PAID' ? 'Đã thanh toán' : 'Chưa thanh toán'}
                                    </span>
                                    <span style="font-size:12px; font-weight:700; padding:4px 10px; border-radius:999px; background:#eff6ff; color:#1e40af;">
                                        <c:choose>
                                            <c:when test="${o.status == 'PENDING'}">Chờ xác nhận</c:when>
                                            <c:when test="${o.status == 'CONFIRMED'}">Đã xác nhận</c:when>
                                            <c:when test="${o.status == 'PACKING'}">Đang đóng gói</c:when>
                                            <c:when test="${o.status == 'SHIPPING'}">Đang giao hàng</c:when>
                                            <c:when test="${o.status == 'DELIVERED'}">Đã giao hàng</c:when>
                                            <c:when test="${o.status == 'COMPLETED'}">Hoàn thành</c:when>
                                            <c:when test="${o.status == 'CANCELLED'}">Đã hủy</c:when>
                                            <c:otherwise>${o.status}</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                            </div>
                            <div style="padding:16px 20px;">
                                <c:forEach items="${o.items}" var="it">
                                    <div style="display:flex; justify-content:space-between; padding:6px 0; font-size:13.5px; border-bottom:1px dashed var(--sf-border);">
                                        <div>
                                            <strong><c:out value="${it.product_name}"/></strong>
                                            <span style="color:var(--sf-muted);">(${it.color_name} / Size ${it.size_code}) &times; ${it.quantity}</span>
                                        </div>
                                        <div class="font-mono" style="font-weight:600;">
                                            <fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ
                                        </div>
                                    </div>
                                </c:forEach>
                                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-top:14px;">
                                    <div style="font-size:12.5px; color:var(--sf-muted);">
                                        Người nhận: <strong style="color:var(--sf-ink);"><c:out value="${o.receiver_name}"/></strong> (${o.receiver_phone})
                                        <c:if test="${not empty o.shipping_address}"> &bull; <c:out value="${o.shipping_address}"/></c:if>
                                    </div>
                                    <div style="display:flex; align-items:center; gap:14px;">
                                        <c:if test="${o.status == 'PENDING'}">
                                            <form action="${ctx}/shop" method="post" onsubmit="return confirm('Xác nhận hủy đơn hàng #${o.order_code}?');">
                                                <input type="hidden" name="action" value="cancelOrder">
                                                <input type="hidden" name="orderId" value="${o.order_id}">
                                                <button type="submit" class="sf-btn sf-btn-outline" style="height:34px; color:var(--sf-danger); border-color:#fecaca;">Hủy đơn</button>
                                            </form>
                                        </c:if>
                                        <div style="text-align:right;">
                                            <span style="font-size:12.5px; color:var(--sf-muted);">Tổng thanh toán: </span>
                                            <strong class="font-mono" style="font-size:17px; color:var(--sf-navy);">
                                                <fmt:formatNumber value="${o.total_amount}" type="number" maxFractionDigits="0"/> đ
                                            </strong>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>
</body>
</html>
