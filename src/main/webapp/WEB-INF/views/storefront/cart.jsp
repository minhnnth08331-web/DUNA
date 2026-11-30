<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_1">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container" style="padding: 28px 24px 56px;">
        <h1 style="font-size:26px; font-weight:800; margin:0 0 6px;">Giỏ hàng của bạn</h1>
        <p style="font-size:13.5px; color:var(--sf-muted); margin:0 0 24px;">Kiểm tra sản phẩm, màu sắc, size trước khi tiến hành đặt hàng.</p>

        <c:choose>
            <c:when test="${empty cartItems}">
                <div style="background:var(--sf-muted-bg); border-radius:16px; padding:56px 24px; text-align:center;">
                    <h3 style="margin:0 0 8px;">Giỏ hàng chưa có sản phẩm nào</h3>
                    <p style="color:var(--sf-muted); margin:0 0 18px;">Khám phá các mẫu Áo Polo, Sơ Mi, Quần Âu và Đồ Thể Thao mới nhất của DUNA.</p>
                    <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary">Tiếp tục mua sắm</a>
                </div>
            </c:when>
            <c:otherwise>
                <div style="display:grid; grid-template-columns: 1.5fr 1fr; gap:28px; align-items:start;">
                    <!-- DANH SACH SAN PHAM -->
                    <div style="border:1px solid var(--sf-border); border-radius:16px; overflow:hidden; background:#ffffff;">
                        <c:forEach items="${cartItems}" var="it">
                            <div style="display:flex; gap:16px; padding:18px 20px; border-bottom:1px solid var(--sf-border); align-items:center;">
                                <a href="${ctx}/chi-tiet-san-pham?id=${it.product_id}" style="width:84px; height:102px; border-radius:12px; background:var(--sf-muted-bg); display:flex; align-items:center; justify-content:center; padding:8px; flex-shrink:0;">
                                    <div class="js-garment-art" data-cat="${it.category_id}" data-hex="${it.hex_code}" style="width:100%; height:100%;"></div>
                                </a>
                                <div style="flex:1; min-width:0;">
                                    <div style="font-size:11.5px; color:var(--sf-muted); font-family:var(--sf-mono);">${it.product_code} &bull; ${it.sku}</div>
                                    <a href="${ctx}/chi-tiet-san-pham?id=${it.product_id}" style="font-size:15px; font-weight:700; text-decoration:none; display:block; margin:2px 0 4px;">
                                        <c:out value="${it.product_name}"/>
                                    </a>
                                    <div style="font-size:13px; color:var(--sf-muted);">
                                        Màu: <strong>${it.color_name}</strong> &bull; Size: <strong>${it.size_code}</strong> &bull; Tồn kho: ${it.available_qty}
                                    </div>
                                    <div style="margin-top:10px; display:flex; align-items:center; gap:16px; flex-wrap:wrap;">
                                        <form action="${ctx}/shop" method="post" style="display:inline-flex; align-items:center; border:1px solid var(--sf-border); border-radius:999px; height:34px; padding:0 4px;">
                                            <input type="hidden" name="action" value="updateCartQty">
                                            <input type="hidden" name="variantId" value="${it.variant_id}">
                                            <button type="submit" name="qty" value="${it.quantity - 1}" style="width:28px; height:28px; border:none; background:none; cursor:pointer; font-size:16px;">-</button>
                                            <span style="padding:0 10px; font-weight:700; font-size:13px;">${it.quantity}</span>
                                            <button type="submit" name="qty" value="${it.quantity + 1}" style="width:28px; height:28px; border:none; background:none; cursor:pointer; font-size:16px;">+</button>
                                        </form>
                                        <form action="${ctx}/shop" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="removeFromCart">
                                            <input type="hidden" name="variantId" value="${it.variant_id}">
                                            <button type="submit" style="border:none; background:none; color:var(--sf-danger); font-size:12.5px; font-weight:600; cursor:pointer;">Xóa</button>
                                        </form>
                                    </div>
                                </div>
                                <div style="text-align:right; flex-shrink:0;">
                                    <div style="font-size:12px; color:var(--sf-muted);"><fmt:formatNumber value="${it.price}" type="number" maxFractionDigits="0"/> đ / sp</div>
                                    <div style="font-family:var(--sf-mono); font-size:16px; font-weight:800; color:var(--sf-navy); margin-top:4px;">
                                        <fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- TOM TAT GIO HANG -->
                    <aside style="border:1px solid var(--sf-border); border-radius:16px; padding:22px; background:var(--sf-muted-bg); position:sticky; top:86px;">
                        <h3 style="margin:0 0 14px; font-size:17px; font-weight:800;">Tóm tắt đơn hàng</h3>
                        <c:choose>
                            <c:when test="${cartSubtotal >= 499000}">
                                <div style="padding:10px 12px; border-radius:10px; background:#dcfce7; color:#166534; font-size:12.5px; font-weight:600; margin-bottom:14px;">
                                    Đơn hàng đã đạt mức MIỄN PHÍ VẬN CHUYỂN (từ 499.000 đ)!
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div style="padding:10px 12px; border-radius:10px; background:#eff6ff; color:#1e40af; font-size:12.5px; font-weight:600; margin-bottom:14px;">
                                    Mua thêm <fmt:formatNumber value="${499000 - cartSubtotal}" type="number" maxFractionDigits="0"/> đ để được miễn phí vận chuyển.
                                </div>
                            </c:otherwise>
                        </c:choose>

                        <div style="display:flex; justify-content:space-between; margin-bottom:8px; font-size:14px;">
                            <span style="color:var(--sf-muted);">Tạm tính (${cartCount} sản phẩm)</span>
                            <strong class="font-mono"><fmt:formatNumber value="${cartSubtotal}" type="number" maxFractionDigits="0"/> đ</strong>
                        </div>
                        <div style="display:flex; justify-content:space-between; margin-bottom:16px; font-size:14px;">
                            <span style="color:var(--sf-muted);">Phí vận chuyển dự kiến</span>
                            <strong class="font-mono">${cartSubtotal >= 499000 ? '0 đ (Freeship)' : '30.000 đ'}</strong>
                        </div>
                        <div style="border-top:1px solid var(--sf-border); padding-top:14px; display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
                            <span style="font-weight:700; font-size:15px;">Tổng dự kiến</span>
                            <span style="font-family:var(--sf-mono); font-size:22px; font-weight:800; color:var(--sf-navy);">
                                <fmt:formatNumber value="${cartSubtotal + (cartSubtotal >= 499000 ? 0 : 30000)}" type="number" maxFractionDigits="0"/> đ
                            </span>
                        </div>
                        <a href="${ctx}/thanh-toan" class="sf-btn sf-btn-primary" style="width:100%; height:44px; margin-bottom:10px;">Tiến hành thanh toán &rarr;</a>
                        <a href="${ctx}/san-pham" class="sf-btn sf-btn-outline" style="width:100%; height:40px;">Tiếp tục chọn thêm đồ</a>
                    </aside>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>
</body>
</html>
