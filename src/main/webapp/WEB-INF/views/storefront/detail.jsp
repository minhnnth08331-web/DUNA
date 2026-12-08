<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${product.product_name}"/> — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_6">
</head>
<body class="has-mobile-buybar">
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container sf-page-main">
        <div style="font-size:12.5px; color:var(--sf-muted); margin-bottom:20px;">
            <a href="${ctx}/shop" style="text-decoration:none;">Trang chủ</a> &rsaquo;
            <a href="${ctx}/san-pham?cat=${product.category_id}" style="text-decoration:none;"><c:out value="${product.category_name}"/></a> &rsaquo;
            <span style="color:var(--sf-ink); font-weight:600;"><c:out value="${product.product_name}"/></span>
        </div>

        <div class="sf-detail-grid">
            <!-- COT TRAI: ANH SAN PHAM & THONG SO -->
            <div>
                <c:set var="initHex" value="${not empty product.colors ? product.colors[0].hex_code : '#0F1E36'}" />
                <div class="sf-card-stage" style="aspect-ratio: 4/4.5; border-radius:18px; padding:36px;">
                    <span class="sf-card-badge">${product.product_code}</span>
                    <div id="detailGarmentStage" class="js-garment-art" data-cat="${product.category_id}" data-hex="${initHex}" style="width:82%; height:82%; display:flex; align-items:center; justify-content:center;"></div>
                </div>
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px; margin-top:14px;">
                    <div style="padding:12px 14px; border:1px solid var(--sf-border); border-radius:12px;">
                        <div style="font-size:11.5px; color:var(--sf-muted);">Chất liệu vải</div>
                        <div style="font-weight:600; font-size:13px; margin-top:2px;"><c:out value="${product.material_info}"/></div>
                    </div>
                    <div style="padding:12px 14px; border:1px solid var(--sf-border); border-radius:12px;">
                        <div style="font-size:11.5px; color:var(--sf-muted);">Form dáng</div>
                        <div style="font-weight:600; font-size:13px; margin-top:2px;">
                            <c:choose>
                                <c:when test="${product.form_fit == 'SLIM_FIT'}">Dáng ôm (Slim Fit)</c:when>
                                <c:when test="${product.form_fit == 'OVERSIZE'}">Form rộng (Oversize)</c:when>
                                <c:otherwise>Dáng suông (Regular Fit)</c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>

            <!-- COT PHAI: CHON MAU / SIZE & MUA HANG -->
            <div>
                <div style="font-size:12px; font-weight:700; color:var(--sf-accent); letter-spacing:0.06em; text-transform:uppercase;">
                    <c:out value="${product.brand_name}"/> &bull; <c:out value="${product.category_name}"/>
                </div>
                <h1 style="font-size:28px; font-weight:800; margin:6px 0 8px; line-height:1.2;"><c:out value="${product.product_name}"/></h1>
                <div style="font-size:13px; color:var(--sf-muted); margin-bottom:16px;">
                    Mã sản phẩm: <strong class="font-mono" style="color:var(--sf-ink);">${product.product_code}</strong> &bull; Đã bán <strong>${product.sold_count}</strong>
                </div>

                <div id="detailPriceDisplay" style="font-family:var(--sf-mono); font-size:28px; font-weight:800; color:var(--sf-navy); margin-bottom:20px;">
                    <fmt:formatNumber value="${product.base_price}" type="number" maxFractionDigits="0"/> đ
                </div>

                <!-- Chon Mau -->
                <div style="margin-bottom:18px;">
                    <div style="font-size:13px; font-weight:700; margin-bottom:8px;">
                        Màu sắc: <span id="selectedColorName" style="color:var(--sf-accent);">${not empty product.colors ? product.colors[0].color_name : 'Mặc định'}</span>
                    </div>
                    <div style="display:flex; gap:10px; flex-wrap:wrap;">
                        <c:forEach items="${product.colors}" var="cl" varStatus="st">
                            <button type="button"
                                    class="sf-swatch ${st.first ? 'active' : ''}"
                                    style="background-color:${cl.hex_code}; width:30px; height:30px;"
                                    onclick="selectDetailColor(${cl.color_id}, '${cl.color_name}', '${cl.hex_code}', this)"></button>
                        </c:forEach>
                    </div>
                </div>

                <!-- Chon Size -->
                <div style="margin-bottom:18px;">
                    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px; margin-bottom:8px;">
                        <span style="font-size:13px; font-weight:700;">Kích thước: <span id="selectedSizeName" style="color:var(--sf-accent);">—</span></span>
                        <button type="button" onclick="toggleSizeAdvisor()" style="border:none; background:none; color:var(--sf-accent); font-size:12.5px; font-weight:600; cursor:pointer; text-decoration:underline;">
                            Tư vấn chọn size theo Chiều cao &amp; Cân nặng
                        </button>
                    </div>
                    <div id="detailSizeGrid" style="display:flex; flex-wrap:wrap; gap:8px;"></div>
                    <div id="detailStockHint" style="font-size:12px; color:var(--sf-muted); margin-top:8px;">Vui lòng chọn kích thước để xem tồn kho.</div>
                </div>

                <!-- Cong cu Tu van Size DUNA -->
                <div id="sizeAdvisorBox" style="display:none; background:var(--sf-muted-bg); border-radius:12px; padding:14px 16px; margin-bottom:18px;">
                    <div style="font-size:12.5px; font-weight:700; margin-bottom:10px;">Nhập thông số cơ thể để nhận gợi ý size DUNA:</div>
                    <div style="display:flex; gap:10px; align-items:flex-end; flex-wrap:wrap;">
                        <div>
                            <label style="font-size:11.5px; display:block; color:var(--sf-muted);">Chiều cao (cm)</label>
                            <input type="number" id="advHeight" value="172" min="145" max="205" style="height:34px; width:100px; border:1px solid var(--sf-border); border-radius:8px; padding:0 8px;">
                        </div>
                        <div>
                            <label style="font-size:11.5px; display:block; color:var(--sf-muted);">Cân nặng (kg)</label>
                            <input type="number" id="advWeight" value="66" min="40" max="125" style="height:34px; width:100px; border:1px solid var(--sf-border); border-radius:8px; padding:0 8px;">
                        </div>
                        <button type="button" class="sf-btn sf-btn-primary" style="height:34px; padding:0 14px;" onclick="runSizeAdvice()">Xem size gợi ý</button>
                    </div>
                    <div id="advResult" style="margin-top:8px; font-size:12.5px; font-weight:600; color:var(--sf-positive);"></div>
                    <div style="margin-top:10px; padding-top:10px; border-top:1px dashed var(--sf-border); font-size:11.5px; color:var(--sf-muted); display:grid; grid-template-columns:repeat(auto-fit, minmax(110px, 1fr)); gap:6px;">
                        <div><strong>S:</strong> 160-167cm &bull; 50-58kg</div>
                        <div><strong>M:</strong> 166-172cm &bull; 58-65kg</div>
                        <div><strong>L:</strong> 171-177cm &bull; 65-73kg</div>
                        <div><strong>XL:</strong> 176-182cm &bull; 73-82kg</div>
                        <div><strong>2XL:</strong> 180-188cm &bull; 82-92kg</div>
                    </div>
                </div>

                <!-- So luong & Nut mua -->
                <form id="detailOrderForm" action="${ctx}/shop" method="post" style="display:flex; flex-direction:column; gap:12px;">
                    <input type="hidden" name="action" id="detailActionInput" value="addToCart">
                    <input type="hidden" name="variantId" id="selectedVariantId" value="0">
                    <div style="display:flex; gap:10px; align-items:center; flex-wrap:wrap;">
                        <div style="display:inline-flex; align-items:center; border:1px solid var(--sf-border); border-radius:999px; height:44px; padding:0 6px;">
                            <button type="button" onclick="stepDetailQty(-1)" style="width:32px; height:32px; border:none; background:none; font-size:18px; cursor:pointer;">-</button>
                            <input type="number" name="qty" id="detailQty" value="1" min="1" max="50" style="width:42px; text-align:center; border:none; font-weight:700; font-size:14px; outline:none;">
                            <button type="button" onclick="stepDetailQty(1)" style="width:32px; height:32px; border:none; background:none; font-size:18px; cursor:pointer;">+</button>
                        </div>
                        <button type="button" class="sf-btn sf-btn-outline" style="flex:1 1 140px; height:44px;" onclick="submitDetailCart(false)">Thêm vào giỏ hàng</button>
                        <button type="button" class="sf-btn sf-btn-primary" style="flex:1 1 120px; height:44px;" onclick="submitDetailCart(true)">Mua ngay</button>
                    </div>
                </form>

                <div class="sf-trust-strip">
                    <div class="sf-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--sf-positive)" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                        <span>Freeship đơn từ 499K</span>
                    </div>
                    <div class="sf-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--sf-positive)" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                        <span>Đổi size miễn phí 30 ngày</span>
                    </div>
                    <div class="sf-trust-item">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--sf-positive)" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg>
                        <span>Kiểm tra hàng trước thanh toán</span>
                    </div>
                </div>

                <div style="margin-top:24px; border-top:1px solid var(--sf-border); padding-top:16px;">
                    <div style="font-size:13px; font-weight:700; margin-bottom:6px;">Mô tả &amp; Hướng dẫn bảo quản</div>
                    <p style="font-size:13px; color:var(--sf-muted); margin:0 0 8px;"><c:out value="${product.description}"/></p>
                    <p style="font-size:12.5px; color:var(--sf-muted); margin:0;">Bảo quản: <c:out value="${product.care_instructions}"/></p>
                </div>
            </div>
        </div>

        <c:if test="${not empty relatedProducts}">
            <section style="margin-bottom:32px;">
                <div class="sf-section-head">
                    <h2 class="sf-section-title">Sản phẩm cùng danh mục</h2>
                </div>
                <div class="sf-product-grid">
                    <c:forEach items="${relatedProducts}" var="rp">
                        <article class="sf-card">
                            <div class="sf-card-stage">
                                <a href="${ctx}/chi-tiet-san-pham?id=${rp.product_id}" style="width:100%; height:100%; display:flex; align-items:center; justify-content:center;">
                                    <div class="js-garment-art" data-cat="${rp.category_id}" data-hex="${not empty rp.colors ? rp.colors[0].hex_code : '#0F1E36'}" style="width:100%; height:100%;"></div>
                                </a>
                            </div>
                            <a href="${ctx}/chi-tiet-san-pham?id=${rp.product_id}" class="sf-card-title"><c:out value="${rp.product_name}"/></a>
                            <div class="sf-card-price"><fmt:formatNumber value="${rp.base_price}" type="number" maxFractionDigits="0"/> đ</div>
                        </article>
                    </c:forEach>
                </div>
            </section>
        </c:if>
    </main>

    <div class="sf-mobile-buybar">
        <div style="min-width:92px;">
            <div style="font-size:10.5px; color:var(--sf-muted);">Giá bán</div>
            <div id="mobileBarPrice" style="font-family:var(--sf-mono); font-size:15px; font-weight:800; color:var(--sf-navy);">
                <fmt:formatNumber value="${product.base_price}" type="number" maxFractionDigits="0"/> đ
            </div>
        </div>
        <button type="button" class="sf-btn sf-btn-outline" style="flex:1; height:40px; padding:0 10px; font-size:12.5px;" onclick="submitDetailCart(false)">Thêm giỏ</button>
        <button type="button" class="sf-btn sf-btn-primary" style="flex:1.15; height:40px; padding:0 10px; font-size:12.5px;" onclick="submitDetailCart(true)">Mua ngay</button>
    </div>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        var DETAIL_VARIANTS = [
            <c:forEach items="${product.variants}" var="v" varStatus="st">
            { id: ${v.variant_id}, colorId: ${v.color_id}, size: '${v.size_code}', price: ${v.price}, avail: ${v.available_qty} }<c:if test="${!st.last}">,</c:if>
            </c:forEach>
        ];
        var activeColorId = ${not empty product.colors ? product.colors[0].color_id : 0};
        var activeVariantId = 0;
        var activeVariantAvail = 1;

        function selectDetailColor(colorId, colorName, hex, btnEl) {
            activeColorId = colorId;
            document.getElementById('selectedColorName').textContent = colorName;
            var swatches = document.querySelectorAll('.sf-swatch');
            for (var i = 0; i < swatches.length; i++) swatches[i].classList.remove('active');
            if (btnEl) btnEl.classList.add('active');
            var stage = document.getElementById('detailGarmentStage');
            stage.setAttribute('data-hex', hex);
            stage.innerHTML = dunaGarmentSvg(${product.category_id}, hex);
            renderDetailSizes();
        }

        function renderDetailSizes() {
            var grid = document.getElementById('detailSizeGrid');
            var html = '';
            var firstAvail = null;
            for (var i = 0; i < DETAIL_VARIANTS.length; i++) {
                var v = DETAIL_VARIANTS[i];
                if (v.colorId !== activeColorId) continue;
                var disabled = v.avail <= 0 ? 'disabled' : '';
                if (!firstAvail && v.avail > 0) firstAvail = v;
                html += '<button type="button" class="sf-chip" id="szBtn-' + v.id + '" ' + disabled
                    + ' onclick="selectDetailVariant(' + v.id + ')" style="min-width:52px; height:38px; cursor:pointer;">'
                    + v.size + '</button>';
            }
            grid.innerHTML = html;
            if (firstAvail) {
                selectDetailVariant(firstAvail.id);
            } else {
                activeVariantId = 0;
                document.getElementById('selectedVariantId').value = '0';
                document.getElementById('selectedSizeName').textContent = 'Hết hàng';
                document.getElementById('detailStockHint').textContent = 'Màu sắc này hiện tạm hết hàng.';
            }
        }

        function selectDetailVariant(vid) {
            var chosen = null;
            for (var i = 0; i < DETAIL_VARIANTS.length; i++) {
                var el = document.getElementById('szBtn-' + DETAIL_VARIANTS[i].id);
                if (el) el.classList.remove('active');
                if (DETAIL_VARIANTS[i].id === vid) chosen = DETAIL_VARIANTS[i];
            }
            if (!chosen) return;
            activeVariantId = chosen.id;
            activeVariantAvail = Math.max(1, Number(chosen.avail || 0));
            document.getElementById('selectedVariantId').value = String(chosen.id);
            var activeBtn = document.getElementById('szBtn-' + chosen.id);
            if (activeBtn) activeBtn.classList.add('active');
            document.getElementById('selectedSizeName').textContent = chosen.size;
            var priceStr = Number(chosen.price).toLocaleString('vi-VN') + ' đ';
            document.getElementById('detailPriceDisplay').textContent = priceStr;
            var mbPrice = document.getElementById('mobileBarPrice');
            if (mbPrice) mbPrice.textContent = priceStr;
            document.getElementById('detailStockHint').textContent = 'Còn ' + chosen.avail + ' sản phẩm sẵn sàng giao.';
            var qtyEl = document.getElementById('detailQty');
            if (qtyEl) {
                qtyEl.max = activeVariantAvail;
                var curQ = Number(qtyEl.value || 1);
                if (curQ > activeVariantAvail) qtyEl.value = activeVariantAvail;
                if (curQ < 1) qtyEl.value = 1;
            }
        }

        function stepDetailQty(delta) {
            var q = document.getElementById('detailQty');
            var maxQ = Math.max(1, activeVariantAvail);
            var next = Math.max(1, Math.min(maxQ, Number(q.value || 1) + delta));
            q.value = next;
        }

        function submitDetailCart(isBuyNow) {
            if (!activeVariantId || activeVariantId <= 0) {
                alert('Vui lòng chọn kích thước còn hàng trước khi mua.');
                return;
            }
            var qtyEl = document.getElementById('detailQty');
            var qty = Math.max(1, Number(qtyEl.value || 1));
            if (qty > activeVariantAvail) {
                alert('Kho chỉ còn ' + activeVariantAvail + ' sản phẩm sẵn sàng giao.');
                qtyEl.value = activeVariantAvail;
                return;
            }
            if (isBuyNow) {
                document.getElementById('detailActionInput').value = 'buyNow';
                document.getElementById('detailOrderForm').submit();
            } else {
                addToCartQuick(activeVariantId, qty);
            }
        }

        function toggleSizeAdvisor() {
            var box = document.getElementById('sizeAdvisorBox');
            box.style.display = box.style.display === 'none' ? 'block' : 'none';
        }

        function runSizeAdvice() {
            var h = document.getElementById('advHeight').value || 170;
            var w = document.getElementById('advWeight').value || 65;
            fetch('${ctx}/shop?action=sizeAdvice&categoryId=${product.category_id}&formFit=${product.form_fit}&height=' + h + '&weight=' + w)
                .then(function(r) { return r.json(); })
                .then(function(d) {
                    var msg = d.message || ('Size gợi ý: ' + d.size);
                    var recSize = (d.size || '').toUpperCase();
                    if (recSize) {
                        for (var i = 0; i < DETAIL_VARIANTS.length; i++) {
                            var v = DETAIL_VARIANTS[i];
                            if (v.colorId === activeColorId && String(v.size).toUpperCase() === recSize && v.avail > 0) {
                                selectDetailVariant(v.id);
                                msg += ' — Đã tự động chọn size ' + v.size + ' cho bạn!';
                                break;
                            }
                        }
                    }
                    document.getElementById('advResult').textContent = msg;
                });
        }

        document.addEventListener('DOMContentLoaded', renderDetailSizes);
    </script>
</body>
</html>
