<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn hàng &amp; Hóa đơn — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_7">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container sf-page-main">
        <c:if test="${param.success == '1'}">
            <c:choose>
                <c:when test="${not empty successOrder}">
                    <section id="sfSuccessInvoice" class="sf-invoice-box" style="border-color:${successOrder.payment_status == 'PAID' ? '#86efac' : '#bfdbfe'};">
                        <div style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:14px; padding-bottom:16px; border-bottom:1px solid var(--sf-border); margin-bottom:16px;">
                            <div style="display:flex; align-items:center; gap:12px;">
                                <div style="width:44px; height:44px; border-radius:50%; background:#dcfce7; color:#15803d; display:inline-flex; align-items:center; justify-content:center; flex-shrink:0;">
                                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg>
                                </div>
                                <div>
                                    <h2 style="margin:0; font-size:20px; font-weight:800; color:#15803d;">
                                        <c:choose>
                                            <c:when test="${successOrder.payment_status == 'PAID'}">Thanh toán thành công &mdash; Đã nhận chuyển khoản!</c:when>
                                            <c:otherwise>Đặt hàng thành công!</c:otherwise>
                                        </c:choose>
                                    </h2>
                                    <p style="margin:4px 0 0; font-size:13px; color:var(--sf-muted);">
                                        <c:choose>
                                            <c:when test="${successOrder.payment_status == 'PAID'}">
                                                Hệ thống DUNA đã ghi nhận thanh toán chuyển khoản VietQR của quý khách và xuất hóa đơn điện tử bên dưới.
                                            </c:when>
                                            <c:otherwise>
                                                Đơn hàng <strong class="font-mono">#${successOrder.order_code}</strong> đã được tiếp nhận. Nhân viên DUNA sẽ xác nhận và giao hàng sớm nhất.
                                            </c:otherwise>
                                        </c:choose>
                                    </p>
                                </div>
                            </div>
                            <div class="sf-no-print" style="display:flex; gap:8px; flex-wrap:wrap;">
                                <button type="button" class="sf-btn sf-btn-primary" style="height:38px; font-size:13px;" onclick="printSuccessInvoice()">
                                    In hóa đơn / Lưu PDF
                                </button>
                                <a href="${ctx}/san-pham" class="sf-btn sf-btn-outline" style="height:38px; font-size:13px;">Tiếp tục mua sắm</a>
                            </div>
                        </div>

                        <!-- HOA DON DIEN TU -->
                        <div style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:14px; margin-bottom:14px;">
                            <div style="display:flex; align-items:center; gap:10px;">
                                <img src="${ctx}/img/duna-logo.png" alt="DUNA" width="38" height="38" style="border-radius:8px;">
                                <div>
                                    <div style="font-size:15px; font-weight:800; color:var(--sf-navy);">DUNA MEN'S WEAR</div>
                                    <div style="font-size:12px; color:var(--sf-muted);">120 Phố Huế, Hà Nội &bull; Hotline: 037 888 5173</div>
                                </div>
                            </div>
                            <div style="text-align:right;">
                                <div style="font-size:14px; font-weight:800; color:var(--sf-navy); letter-spacing:0.04em;">HÓA ĐƠN BÁN HÀNG ONLINE</div>
                                <div style="font-size:12px; color:var(--sf-muted); margin-top:2px;">
                                    Mã đơn: <strong class="font-mono" style="color:var(--sf-navy);">#${successOrder.order_code}</strong> &bull; ${successOrder.ordered_at_str}
                                </div>
                                <span style="display:inline-block; margin-top:6px; font-size:11.5px; font-weight:700; padding:3px 10px; border-radius:999px; background:${successOrder.payment_status == 'PAID' ? '#dcfce7' : '#fef3c7'}; color:${successOrder.payment_status == 'PAID' ? '#166534' : '#92400e'};">
                                    ${successOrder.payment_status == 'PAID' ? 'ĐÃ THANH TOÁN' : 'CHƯA THANH TOÁN (COD)'}
                                </span>
                            </div>
                        </div>

                        <div style="display:grid; grid-template-columns:repeat(auto-fit, minmax(220px, 1fr)); gap:12px; padding:12px 14px; border-radius:12px; background:var(--sf-muted-bg); font-size:12.5px; margin-bottom:12px;">
                            <div>
                                <div style="color:var(--sf-muted); margin-bottom:2px;">Khách hàng nhận</div>
                                <div style="font-weight:700; color:var(--sf-ink);"><c:out value="${successOrder.receiver_name}"/> &bull; <span class="font-mono">${successOrder.receiver_phone}</span></div>
                                <div style="color:var(--sf-muted); margin-top:2px;"><c:out value="${successOrder.shipping_address}"/></div>
                            </div>
                            <div>
                                <div style="color:var(--sf-muted); margin-bottom:2px;">Phương thức thanh toán</div>
                                <div style="font-weight:700; color:var(--sf-ink);"><c:out value="${successOrder.payment_method_name}"/></div>
                                <c:if test="${not empty successOrder.transaction_ref}">
                                    <div style="color:var(--sf-muted); margin-top:2px;">Mã GD: <span class="font-mono"><c:out value="${successOrder.transaction_ref}"/></span>
                                        <c:if test="${not empty successOrder.paid_at_str}"> &bull; ${successOrder.paid_at_str}</c:if>
                                    </div>
                                </c:if>
                            </div>
                        </div>

                        <table class="sf-invoice-table">
                            <thead>
                            <tr>
                                <th>Sản phẩm</th>
                                <th style="text-align:center;">SL</th>
                                <th style="text-align:right;">Đơn giá</th>
                                <th style="text-align:right;">Thành tiền</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach items="${successOrder.items}" var="it">
                                <tr>
                                    <td>
                                        <div style="font-weight:600;"><c:out value="${it.product_name}"/></div>
                                        <div style="font-size:11.5px; color:var(--sf-muted);">${it.color_name} / Size ${it.size_code}</div>
                                    </td>
                                    <td style="text-align:center;" class="font-mono">${it.quantity}</td>
                                    <td style="text-align:right;" class="font-mono"><fmt:formatNumber value="${it.unit_price}" type="number" maxFractionDigits="0"/> đ</td>
                                    <td style="text-align:right; font-weight:700;" class="font-mono"><fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ</td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>

                        <div style="max-width:340px; margin-left:auto; display:flex; flex-direction:column; gap:6px; font-size:13px;">
                            <div style="display:flex; justify-content:space-between;">
                                <span style="color:var(--sf-muted);">Tạm tính</span>
                                <span class="font-mono"><fmt:formatNumber value="${successOrder.subtotal}" type="number" maxFractionDigits="0"/> đ</span>
                            </div>
                            <c:if test="${successOrder.discount_amount > 0}">
                                <div style="display:flex; justify-content:space-between;">
                                    <span style="color:var(--sf-muted);">Giảm giá / VIP</span>
                                    <span class="font-mono" style="color:var(--sf-positive);">-<fmt:formatNumber value="${successOrder.discount_amount}" type="number" maxFractionDigits="0"/> đ</span>
                                </div>
                            </c:if>
                            <div style="display:flex; justify-content:space-between;">
                                <span style="color:var(--sf-muted);">Phí vận chuyển</span>
                                <span class="font-mono"><fmt:formatNumber value="${successOrder.shipping_fee}" type="number" maxFractionDigits="0"/> đ</span>
                            </div>
                            <div style="display:flex; justify-content:space-between; border-top:1.5px solid var(--sf-navy); padding-top:8px; margin-top:4px; font-size:15px;">
                                <strong>Tổng thanh toán</strong>
                                <strong class="font-mono" style="font-size:18px; color:var(--sf-navy);"><fmt:formatNumber value="${successOrder.total_amount}" type="number" maxFractionDigits="0"/> đ</strong>
                            </div>
                        </div>
                    </section>
                </c:when>
                <c:otherwise>
                    <div style="padding:16px 20px; border-radius:14px; background:#dcfce7; color:#166534; font-weight:600; margin-bottom:20px;">
                        <c:choose>
                            <c:when test="${param.paid == '1'}">Thanh toán chuyển khoản thành công!</c:when>
                            <c:otherwise>Đặt hàng thành công!</c:otherwise>
                        </c:choose>
                        Mã đơn hàng của bạn là <strong class="font-mono"><c:out value="${param.code}"/></strong>. Nhân viên DUNA sẽ xác nhận và giao hàng sớm nhất.
                    </div>
                </c:otherwise>
            </c:choose>
        </c:if>
        <c:if test="${param.cancelled == '1'}">
            <div style="padding:14px 18px; border-radius:12px; background:#fef3c7; color:#92400e; font-weight:600; margin-bottom:20px;">
                Đã hủy đơn hàng và hoàn trả giữ chỗ tồn kho thành công.
            </div>
        </c:if>
        <c:if test="${param.cancelled == '0'}">
            <div style="padding:14px 18px; border-radius:12px; background:#fee2e2; color:#991b1b; font-weight:600; margin-bottom:20px;">
                Không thể hủy đơn hàng này (đơn đã được xử lý hoặc thông tin tra cứu không khớp).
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
                        <input type="text" name="lookupCode" value="<c:out value='${lookupCode}'/>" placeholder="Mã đơn (tùy chọn, VD: DN261208-0001)"
                               style="height:38px; flex:1 1 200px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff; text-transform:uppercase;">
                        <input type="tel" name="lookupPhone" value="<c:out value='${lookupPhone}'/>" placeholder="SĐT người nhận (10 số)" required maxlength="10"
                               oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)"
                               style="height:38px; flex:1 1 180px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px; background:#fff;">
                        <button type="submit" class="sf-btn sf-btn-primary" style="height:38px; padding:0 18px;">Tra cứu đơn</button>
                    </form>
                </section>
            </c:otherwise>
        </c:choose>

        <h2 style="font-size:20px; font-weight:800; margin:0 0 16px;">Lịch sử đơn hàng của bạn</h2>

        <c:choose>
            <c:when test="${empty orders}">
                <div style="background:var(--sf-muted-bg); border-radius:14px; padding:42px 24px; text-align:center;">
                    <c:choose>
                        <c:when test="${not empty lookupPhone || not empty lookupCode}">
                            <p style="color:var(--sf-danger); font-weight:600; margin:0 0 14px;">Không tìm thấy đơn hàng nào khớp với thông tin bạn vừa nhập.</p>
                        </c:when>
                        <c:otherwise>
                            <p style="color:var(--sf-muted); margin:0 0 14px;">Bạn chưa có đơn hàng nào trên hệ thống DUNA.</p>
                        </c:otherwise>
                    </c:choose>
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
                                            <c:when test="${o.status == 'CONFIRMED' || o.status == 'PACKING'}">Đã xác nhận</c:when>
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
                                <c:if test="${o.status != 'CANCELLED'}">
                                    <c:set var="stepIdx" value="${o.status == 'COMPLETED' || o.status == 'DELIVERED' ? 4 : (o.status == 'SHIPPING' ? 3 : (o.status == 'CONFIRMED' || o.status == 'PACKING' ? 2 : 1))}" />
                                    <div class="sf-order-steps">
                                        <div class="sf-order-step ${stepIdx > 1 ? 'done' : 'current'}"><span class="sf-order-step-dot">${stepIdx > 1 ? '&#10003;' : '1'}</span><span>Chờ xác nhận</span></div>
                                        <div class="sf-order-step ${stepIdx > 2 ? 'done' : (stepIdx == 2 ? 'current' : '')}"><span class="sf-order-step-dot">${stepIdx > 2 ? '&#10003;' : '2'}</span><span>Đã xác nhận</span></div>
                                        <div class="sf-order-step ${stepIdx > 3 ? 'done' : (stepIdx == 3 ? 'current' : '')}"><span class="sf-order-step-dot">${stepIdx > 3 ? '&#10003;' : '3'}</span><span>Đang giao</span></div>
                                        <div class="sf-order-step ${stepIdx == 4 ? 'done' : ''}"><span class="sf-order-step-dot">${stepIdx == 4 ? '&#10003;' : '4'}</span><span>Hoàn thành</span></div>
                                    </div>
                                </c:if>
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
                                    <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                                        <button type="button" class="sf-btn sf-btn-outline" style="height:34px; font-size:12.5px;" onclick="openOrderInvoiceModal('${o.order_id}')">
                                            Xem / In hóa đơn
                                        </button>
                                        <c:if test="${o.status == 'PENDING'}">
                                            <form action="${ctx}/shop" method="post" onsubmit="return confirm('Xác nhận hủy đơn hàng #${o.order_code}?');">
                                                <input type="hidden" name="action" value="cancelOrder">
                                                <input type="hidden" name="orderId" value="${o.order_id}">
                                                <input type="hidden" name="lookupCode" value="<c:out value='${lookupCode}'/>">
                                                <input type="hidden" name="lookupPhone" value="<c:out value='${lookupPhone}'/>">
                                                <button type="submit" class="sf-btn sf-btn-outline" style="height:34px; color:var(--sf-danger); border-color:#fecaca;">Hủy đơn</button>
                                            </form>
                                        </c:if>
                                        <div style="text-align:right; margin-left:4px;">
                                            <span style="font-size:12.5px; color:var(--sf-muted);">Tổng thanh toán: </span>
                                            <strong class="font-mono" style="font-size:17px; color:var(--sf-navy);">
                                                <fmt:formatNumber value="${o.total_amount}" type="number" maxFractionDigits="0"/> đ
                                            </strong>
                                        </div>
                                    </div>
                                </div>
                            </div>

                            <!-- NOI DUNG HOA DON AN DE XEM / IN NHANH -->
                            <div id="invTpl-${o.order_id}" style="display:none;">
                                <div style="display:flex; justify-content:space-between; align-items:flex-start; flex-wrap:wrap; gap:12px; padding-bottom:14px; border-bottom:1px solid var(--sf-border); margin-bottom:14px;">
                                    <div style="display:flex; align-items:center; gap:10px;">
                                        <img src="${ctx}/img/duna-logo.png" alt="DUNA" width="36" height="36" style="border-radius:8px;">
                                        <div>
                                            <div style="font-size:15px; font-weight:800; color:var(--sf-navy);">DUNA MEN'S WEAR</div>
                                            <div style="font-size:11.5px; color:var(--sf-muted);">120 Phố Huế, Hà Nội &bull; 037 888 5173</div>
                                        </div>
                                    </div>
                                    <div style="text-align:right;">
                                        <div style="font-weight:800; font-size:14px; color:var(--sf-navy);">HÓA ĐƠN BÁN HÀNG</div>
                                        <div class="font-mono" style="font-size:12px; color:var(--sf-muted);">#${o.order_code} &bull; ${o.ordered_at_str}</div>
                                        <span style="display:inline-block; margin-top:4px; font-size:11px; font-weight:700; padding:2px 9px; border-radius:999px; background:${o.payment_status == 'PAID' ? '#dcfce7' : '#fef3c7'}; color:${o.payment_status == 'PAID' ? '#166534' : '#92400e'};">
                                            ${o.payment_status == 'PAID' ? 'ĐÃ THANH TOÁN' : 'CHƯA THANH TOÁN'}
                                        </span>
                                    </div>
                                </div>
                                <div style="padding:10px 12px; border-radius:10px; background:var(--sf-muted-bg); font-size:12.5px; margin-bottom:10px; line-height:1.55;">
                                    <div><strong>Người nhận:</strong> <c:out value="${o.receiver_name}"/> &bull; <span class="font-mono">${o.receiver_phone}</span></div>
                                    <c:if test="${not empty o.shipping_address}">
                                        <div><strong>Địa chỉ:</strong> <c:out value="${o.shipping_address}"/></div>
                                    </c:if>
                                    <div><strong>Thanh toán:</strong> <c:out value="${o.payment_method_name}"/>
                                        <c:if test="${not empty o.transaction_ref}"> &bull; <span class="font-mono"><c:out value="${o.transaction_ref}"/></span></c:if>
                                    </div>
                                </div>
                                <table class="sf-invoice-table">
                                    <thead>
                                    <tr>
                                        <th>Sản phẩm</th>
                                        <th style="text-align:center;">SL</th>
                                        <th style="text-align:right;">Đơn giá</th>
                                        <th style="text-align:right;">Thành tiền</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach items="${o.items}" var="it">
                                        <tr>
                                            <td>
                                                <div style="font-weight:600;"><c:out value="${it.product_name}"/></div>
                                                <div style="font-size:11px; color:var(--sf-muted);">${it.color_name} / Size ${it.size_code}</div>
                                            </td>
                                            <td style="text-align:center;" class="font-mono">${it.quantity}</td>
                                            <td style="text-align:right;" class="font-mono"><fmt:formatNumber value="${it.unit_price}" type="number" maxFractionDigits="0"/> đ</td>
                                            <td style="text-align:right; font-weight:700;" class="font-mono"><fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ</td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                                <div style="max-width:300px; margin-left:auto; display:flex; flex-direction:column; gap:5px; font-size:12.5px;">
                                    <div style="display:flex; justify-content:space-between;">
                                        <span style="color:var(--sf-muted);">Tạm tính</span>
                                        <span class="font-mono"><fmt:formatNumber value="${o.subtotal}" type="number" maxFractionDigits="0"/> đ</span>
                                    </div>
                                    <c:if test="${o.discount_amount > 0}">
                                        <div style="display:flex; justify-content:space-between;">
                                            <span style="color:var(--sf-muted);">Giảm giá</span>
                                            <span class="font-mono" style="color:var(--sf-positive);">-<fmt:formatNumber value="${o.discount_amount}" type="number" maxFractionDigits="0"/> đ</span>
                                        </div>
                                    </c:if>
                                    <div style="display:flex; justify-content:space-between;">
                                        <span style="color:var(--sf-muted);">Phí vận chuyển</span>
                                        <span class="font-mono"><fmt:formatNumber value="${o.shipping_fee}" type="number" maxFractionDigits="0"/> đ</span>
                                    </div>
                                    <div style="display:flex; justify-content:space-between; border-top:1.5px solid var(--sf-navy); padding-top:7px; margin-top:3px; font-size:14.5px;">
                                        <strong>Tổng thanh toán</strong>
                                        <strong class="font-mono" style="font-size:17px; color:var(--sf-navy);"><fmt:formatNumber value="${o.total_amount}" type="number" maxFractionDigits="0"/> đ</strong>
                                    </div>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <!-- MODAL XEM / IN HOA DON -->
    <div id="sfInvoiceModal" class="sf-modal-backdrop" aria-hidden="true">
        <div class="sf-modal-card">
            <div class="sf-no-print" style="display:flex; justify-content:space-between; align-items:center; padding-bottom:10px; border-bottom:1px solid var(--sf-border); margin-bottom:14px;">
                <h3 style="margin:0; font-size:16px; font-weight:800; color:var(--sf-navy);">Chi tiết hóa đơn điện tử</h3>
                <button type="button" class="sf-drawer-close" aria-label="Đóng" onclick="closeOrderInvoiceModal()">&times;</button>
            </div>
            <div id="sfInvoiceModalBody"></div>
            <div class="sf-no-print" style="display:flex; justify-content:flex-end; gap:10px; margin-top:16px; padding-top:12px; border-top:1px solid var(--sf-border);">
                <button type="button" class="sf-btn sf-btn-outline" style="height:38px;" onclick="closeOrderInvoiceModal()">Đóng</button>
                <button type="button" class="sf-btn sf-btn-primary" style="height:38px;" onclick="printModalInvoice()">In hóa đơn / Lưu PDF</button>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        function printSuccessInvoice() {
            document.body.classList.remove('printing-sf-modal');
            window.print();
        }
        function openOrderInvoiceModal(orderId) {
            var tpl = document.getElementById('invTpl-' + orderId);
            var body = document.getElementById('sfInvoiceModalBody');
            var modal = document.getElementById('sfInvoiceModal');
            if (!tpl || !body || !modal) return;
            body.innerHTML = tpl.innerHTML;
            modal.classList.add('open');
        }
        function closeOrderInvoiceModal() {
            var modal = document.getElementById('sfInvoiceModal');
            if (modal) modal.classList.remove('open');
            document.body.classList.remove('printing-sf-modal');
        }
        function printModalInvoice() {
            document.body.classList.add('printing-sf-modal');
            window.print();
        }
    </script>
</body>
</html>
