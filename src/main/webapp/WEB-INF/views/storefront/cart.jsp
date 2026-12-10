<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_7">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container sf-page-main">
        <h1 style="font-size:26px; font-weight:800; margin:0 0 6px;">Giỏ hàng của bạn</h1>
        <p style="font-size:13.5px; color:var(--sf-muted); margin:0 0 20px;">Tích chọn những sản phẩm bạn muốn thanh toán. Sản phẩm không chọn sẽ vẫn được giữ lại trong giỏ hàng.</p>

        <c:if test="${not empty param.error}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; font-weight:600; margin-bottom:18px;">
                <c:out value="${param.error}"/>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty cartItems}">
                <div style="background:var(--sf-muted-bg); border-radius:16px; padding:56px 24px; text-align:center;">
                    <h3 style="margin:0 0 8px;">Giỏ hàng chưa có sản phẩm nào</h3>
                    <p style="color:var(--sf-muted); margin:0 0 18px;">Khám phá các mẫu Áo Polo, Sơ Mi, Quần Âu và Đồ Thể Thao mới nhất của DUNA.</p>
                    <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary">Tiếp tục mua sắm</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="sf-cart-grid">
                    <!-- DANH SACH SAN PHAM CO CHECKBOX CHON MUA -->
                    <div style="border:1px solid var(--sf-border); border-radius:16px; overflow:hidden; background:#ffffff;">
                        <div class="sf-cart-select-bar">
                            <label style="display:inline-flex; align-items:center; gap:10px; cursor:pointer; font-weight:700; font-size:14px;">
                                <input type="checkbox" id="sfSelectAllCart" class="sf-cart-check" checked onchange="toggleAllCartItems(this.checked)">
                                <span>Chọn tất cả (<span id="sfCartSelectedKinds">${cartItems.size()}</span>/${cartItems.size()} sản phẩm)</span>
                            </label>
                            <span style="font-size:12.5px; color:var(--sf-muted);">Bỏ tích những món bạn chưa muốn mua</span>
                        </div>
                        <c:forEach items="${cartItems}" var="it">
                            <div class="sf-cart-item" data-cart-row="${it.variant_id}">
                                <div class="sf-cart-check-wrap">
                                    <input type="checkbox" class="sf-cart-check js-cart-item-check"
                                           value="${it.variant_id}"
                                           data-vid="${it.variant_id}"
                                           data-qty="${it.quantity}"
                                           data-line="${it.line_total}"
                                           checked
                                           aria-label="Chọn mua ${it.product_name}"
                                           onchange="onCartItemToggle()">
                                </div>
                                <a href="${ctx}/chi-tiet-san-pham?id=${it.product_id}" class="sf-cart-item-thumb">
                                    <div class="js-garment-art" data-cat="${it.category_id}" data-hex="${it.hex_code}" style="width:100%; height:100%;"></div>
                                </a>
                                <div class="sf-cart-item-info">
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
                                            <button type="submit" name="qty" value="${it.quantity - 1}" class="sf-qty-btn">-</button>
                                            <span style="padding:0 10px; font-weight:700; font-size:13px;">${it.quantity}</span>
                                            <button type="submit" name="qty" value="${it.quantity + 1}" class="sf-qty-btn">+</button>
                                        </form>
                                        <form action="${ctx}/shop" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="removeFromCart">
                                            <input type="hidden" name="variantId" value="${it.variant_id}">
                                            <button type="submit" class="sf-cart-remove">Xóa</button>
                                        </form>
                                    </div>
                                </div>
                                <div class="sf-cart-item-price">
                                    <div style="font-size:12px; color:var(--sf-muted);"><fmt:formatNumber value="${it.price}" type="number" maxFractionDigits="0"/> đ / sp</div>
                                    <div style="font-family:var(--sf-mono); font-size:16px; font-weight:800; color:var(--sf-navy); margin-top:4px;">
                                        <fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <!-- TOM TAT GIO HANG THEO CAC MON DA TICH CHON -->
                    <aside class="sf-section-pad" style="border:1px solid var(--sf-border); border-radius:16px; background:var(--sf-muted-bg); position:sticky; top:86px;">
                        <h3 style="margin:0 0 14px; font-size:17px; font-weight:800;">Tóm tắt thanh toán</h3>
                        <div id="sfCartShipBanner" style="padding:10px 12px; border-radius:10px; background:#eff6ff; color:#1e40af; font-size:12.5px; font-weight:600; margin-bottom:14px;">
                            Đang tính ưu đãi vận chuyển...
                        </div>

                        <div style="display:flex; justify-content:space-between; margin-bottom:8px; font-size:14px;">
                            <span style="color:var(--sf-muted);">Tạm tính (<span id="sfCartSelectedQty">${cartCount}</span> sản phẩm đã chọn)</span>
                            <strong class="font-mono" id="sfCartSelectedSub"><fmt:formatNumber value="${cartSubtotal}" type="number" maxFractionDigits="0"/> đ</strong>
                        </div>
                        <div style="display:flex; justify-content:space-between; margin-bottom:16px; font-size:14px;">
                            <span style="color:var(--sf-muted);">Phí vận chuyển dự kiến</span>
                            <strong class="font-mono" id="sfCartSelectedShip">${cartSubtotal >= 499000 ? '0 đ (Freeship)' : '30.000 đ'}</strong>
                        </div>
                        <div style="border-top:1px solid var(--sf-border); padding-top:14px; display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
                            <span style="font-weight:700; font-size:15px;">Tổng dự kiến</span>
                            <span id="sfCartSelectedTotal" style="font-family:var(--sf-mono); font-size:22px; font-weight:800; color:var(--sf-navy);">
                                <fmt:formatNumber value="${cartSubtotal + (cartSubtotal >= 499000 ? 0 : 30000)}" type="number" maxFractionDigits="0"/> đ
                            </span>
                        </div>

                        <form id="cartCheckoutForm" action="${ctx}/shop" method="post" onsubmit="return submitSelectedCartCheckout()">
                            <input type="hidden" name="action" value="checkoutSelected">
                            <div id="cartSelectedHiddenInputs"></div>
                            <button type="submit" id="sfCartCheckoutBtn" class="sf-btn sf-btn-primary" style="width:100%; height:44px; margin-bottom:10px;">
                                Tiến hành thanh toán (<span id="sfCartCheckoutBtnCnt">${cartCount}</span>) &rarr;
                            </button>
                        </form>
                        <a href="${ctx}/san-pham" class="sf-btn sf-btn-outline" style="width:100%; height:40px;">Tiếp tục chọn thêm đồ</a>
                    </aside>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        var CART_UNCHECKED_KEY = 'duna_cart_unchecked_vids';

        function loadUncheckedCartIds() {
            try {
                var raw = sessionStorage.getItem(CART_UNCHECKED_KEY);
                var arr = raw ? JSON.parse(raw) : [];
                return Array.isArray(arr) ? arr.map(String) : [];
            } catch (e) {
                return [];
            }
        }

        function saveUncheckedCartIds() {
            try {
                var boxes = document.querySelectorAll('.js-cart-item-check');
                var unchecked = [];
                for (var i = 0; i < boxes.length; i++) {
                    if (!boxes[i].checked) unchecked.push(String(boxes[i].value));
                }
                sessionStorage.setItem(CART_UNCHECKED_KEY, JSON.stringify(unchecked));
            } catch (e) {}
        }

        function toggleAllCartItems(checked) {
            var boxes = document.querySelectorAll('.js-cart-item-check');
            for (var i = 0; i < boxes.length; i++) {
                boxes[i].checked = !!checked;
            }
            saveUncheckedCartIds();
            recalcSelectedCart();
        }

        function onCartItemToggle() {
            saveUncheckedCartIds();
            recalcSelectedCart();
        }

        function recalcSelectedCart() {
            var boxes = document.querySelectorAll('.js-cart-item-check');
            if (!boxes.length) return;
            var checkedKinds = 0;
            var totalQty = 0;
            var subtotal = 0;

            for (var i = 0; i < boxes.length; i++) {
                var cb = boxes[i];
                var row = document.querySelector('[data-cart-row="' + cb.value + '"]');
                if (cb.checked) {
                    checkedKinds++;
                    totalQty += Number(cb.getAttribute('data-qty') || 0);
                    subtotal += Number(cb.getAttribute('data-line') || 0);
                    if (row) row.classList.remove('is-unchecked');
                } else {
                    if (row) row.classList.add('is-unchecked');
                }
            }

            var selectAll = document.getElementById('sfSelectAllCart');
            if (selectAll) {
                selectAll.checked = checkedKinds === boxes.length;
                selectAll.indeterminate = checkedKinds > 0 && checkedKinds < boxes.length;
            }

            var kindsEl = document.getElementById('sfCartSelectedKinds');
            var qtyEl = document.getElementById('sfCartSelectedQty');
            var subEl = document.getElementById('sfCartSelectedSub');
            var shipEl = document.getElementById('sfCartSelectedShip');
            var totalEl = document.getElementById('sfCartSelectedTotal');
            var shipBanner = document.getElementById('sfCartShipBanner');
            var btn = document.getElementById('sfCartCheckoutBtn');
            var btnCnt = document.getElementById('sfCartCheckoutBtnCnt');

            if (kindsEl) kindsEl.textContent = checkedKinds;
            if (qtyEl) qtyEl.textContent = totalQty;
            if (btnCnt) btnCnt.textContent = totalQty;
            if (subEl) subEl.textContent = subtotal.toLocaleString('vi-VN') + ' đ';

            var ship = (totalQty === 0) ? 0 : (subtotal >= 499000 ? 0 : 30000);
            var finalTotal = subtotal + ship;

            if (shipEl) {
                shipEl.textContent = (totalQty === 0) ? '0 đ' : (ship === 0 ? '0 đ (Freeship)' : '30.000 đ');
            }
            if (totalEl) totalEl.textContent = finalTotal.toLocaleString('vi-VN') + ' đ';
            if (shipBanner) {
                if (totalQty === 0) {
                    shipBanner.style.background = '#fef3c7';
                    shipBanner.style.color = '#92400e';
                    shipBanner.textContent = 'Hãy tích chọn ít nhất 1 sản phẩm bên trái để thanh toán.';
                } else if (subtotal >= 499000) {
                    shipBanner.style.background = '#dcfce7';
                    shipBanner.style.color = '#166534';
                    shipBanner.textContent = 'Các sản phẩm đã chọn đạt mức MIỄN PHÍ VẬN CHUYỂN (từ 499.000 đ)!';
                } else {
                    shipBanner.style.background = '#eff6ff';
                    shipBanner.style.color = '#1e40af';
                    shipBanner.textContent = 'Mua thêm ' + (499000 - subtotal).toLocaleString('vi-VN') + ' đ để được miễn phí vận chuyển.';
                }
            }
            if (btn) btn.disabled = (checkedKinds === 0);
        }

        function submitSelectedCartCheckout() {
            var boxes = document.querySelectorAll('.js-cart-item-check');
            var holder = document.getElementById('cartSelectedHiddenInputs');
            if (!holder) return false;
            holder.innerHTML = '';
            var count = 0;
            for (var i = 0; i < boxes.length; i++) {
                if (boxes[i].checked) {
                    var inp = document.createElement('input');
                    inp.type = 'hidden';
                    inp.name = 'selectedVariantId';
                    inp.value = boxes[i].value;
                    holder.appendChild(inp);
                    count++;
                }
            }
            if (count === 0) {
                if (typeof showShopToast === 'function') {
                    showShopToast('Vui lòng tích chọn ít nhất 1 sản phẩm để thanh toán.', true);
                } else {
                    alert('Vui lòng tích chọn ít nhất 1 sản phẩm để thanh toán.');
                }
                return false;
            }
            return true;
        }

        document.addEventListener('DOMContentLoaded', function() {
            var unchecked = loadUncheckedCartIds();
            var boxes = document.querySelectorAll('.js-cart-item-check');
            if (unchecked.length && boxes.length) {
                for (var i = 0; i < boxes.length; i++) {
                    if (unchecked.indexOf(String(boxes[i].value)) !== -1) {
                        boxes[i].checked = false;
                    }
                }
            }
            saveUncheckedCartIds();
            recalcSelectedCart();
        });
    </script>
</body>
</html>