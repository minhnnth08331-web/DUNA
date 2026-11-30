<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán đơn hàng — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_1">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcode-generator/1.4.4/qrcode.min.js"></script>
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container" style="padding: 28px 24px 56px;">
        <h1 style="font-size:26px; font-weight:800; margin:0 0 6px;">Thông tin giao hàng &amp; Thanh toán</h1>
        <p style="font-size:13.5px; color:var(--sf-muted); margin:0 0 18px;">Đặt hàng nhanh không cần đăng nhập &bull; Đồng bộ trực tiếp về hệ thống DUNA POS để xác nhận và giao nhanh.</p>

        <c:if test="${empty sessionScope.shopUserId}">
            <div style="padding:12px 16px; border-radius:12px; background:#eff6ff; color:#1e40af; font-size:13px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <span>Bạn đang đặt hàng trực tiếp với tư cách <strong>Khách mua nhanh</strong> (không bắt buộc đăng nhập).</span>
                <a href="${ctx}/shop?view=auth&next=/thanh-toan" style="font-weight:700; color:#1e3a8a; text-decoration:underline;">Đăng nhập thành viên để hưởng chiết khấu VIP &rarr;</a>
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; font-weight:600; margin-bottom:20px;">
                <c:out value="${param.error}"/>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty cartItems}">
                <div style="background:var(--sf-muted-bg); border-radius:16px; padding:48px 24px; text-align:center;">
                    <h3 style="margin:0 0 8px;">Chưa có sản phẩm trong giỏ hàng</h3>
                    <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary">Quay lại mua sắm</a>
                </div>
            </c:when>
            <c:otherwise>
                <form action="${ctx}/shop" method="post" id="checkoutForm" onsubmit="return validateCheckout()">
                    <input type="hidden" name="action" value="placeOrder">
                    <div style="display:grid; grid-template-columns: 1.35fr 1fr; gap:28px; align-items:start;">
                        <!-- COT TRAI: THONG TIN NHAN HANG & PTTT -->
                        <div style="display:flex; flex-direction:column; gap:20px;">
                            <section style="border:1px solid var(--sf-border); border-radius:16px; padding:24px; background:#fff;">
                                <h2 style="margin:0 0 16px; font-size:17px; font-weight:800;">1. Thông tin người nhận</h2>
                                <div style="display:grid; grid-template-columns: 1fr 1fr; gap:14px; margin-bottom:14px;">
                                    <div>
                                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Họ tên người nhận <span style="color:var(--sf-danger);">*</span></label>
                                        <input type="text" name="receiverName" required value="<c:out value='${customerProfile.full_name}'/>"
                                               style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                    </div>
                                    <div>
                                        <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Số điện thoại (10 số) <span style="color:var(--sf-danger);">*</span></label>
                                        <input type="tel" name="receiverPhone" id="ckPhone" required maxlength="10" pattern="0[35789][0-9]{8}"
                                               value="<c:out value='${customerProfile.phone}'/>"
                                               oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)"
                                               style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                    </div>
                                </div>
                                <div style="margin-bottom:14px;">
                                    <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Địa chỉ giao hàng chi tiết <span style="color:var(--sf-danger);">*</span></label>
                                    <input type="text" name="shippingAddress" required
                                           value="<c:out value='${customerProfile.default_address}'/>"
                                           placeholder="Số nhà, tên đường, Phường/Xã, Quận/Huyện, Tỉnh/TP..."
                                           style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                </div>
                                <div>
                                    <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Ghi chú giao hàng (tùy chọn)</label>
                                    <input type="text" name="note" placeholder="VD: Giao giờ hành chính, gọi trước 15 phút..."
                                           style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                </div>
                            </section>

                            <section style="border:1px solid var(--sf-border); border-radius:16px; padding:24px; background:#fff;">
                                <h2 style="margin:0 0 16px; font-size:17px; font-weight:800;">2. Hình thức thanh toán</h2>
                                <div style="display:flex; flex-direction:column; gap:12px;">
                                    <label style="display:flex; align-items:center; gap:12px; padding:14px; border:1.5px solid var(--sf-border); border-radius:12px; cursor:pointer;">
                                        <input type="radio" name="payMethod" value="COD" checked onchange="toggleQrPanel(false)">
                                        <div>
                                            <div style="font-weight:700; font-size:14px;">Thanh toán khi nhận hàng (COD)</div>
                                            <div style="font-size:12px; color:var(--sf-muted);">Kiểm tra hàng rồi thanh toán tiền mặt hoặc quét mã cho shipper.</div>
                                        </div>
                                    </label>
                                    <label style="display:flex; align-items:center; gap:12px; padding:14px; border:1.5px solid var(--sf-border); border-radius:12px; cursor:pointer;">
                                        <input type="radio" name="payMethod" value="QR" onchange="toggleQrPanel(true)">
                                        <div>
                                            <div style="font-weight:700; font-size:14px;">Chuyển khoản VietQR Napas 24/7</div>
                                            <div style="font-size:12px; color:var(--sf-muted);">Quét mã QR ngân hàng tự động điền đúng số tiền &amp; nội dung đơn hàng.</div>
                                        </div>
                                    </label>
                                </div>

                                <div id="qrBoxPanel" style="display:none; margin-top:16px; padding:16px; border-radius:12px; background:var(--sf-muted-bg); text-align:center;">
                                    <div style="font-size:13px; font-weight:700; margin-bottom:10px;">Quét mã QR chuyển khoản DUNA Men's Wear</div>
                                    <div id="ckQrCanvas" style="display:inline-block; background:#fff; padding:10px; border-radius:10px; border:1px solid var(--sf-border);"></div>
                                    <div id="ckQrText" style="font-size:12.5px; color:var(--sf-muted); margin-top:8px; font-family:var(--sf-mono);"></div>
                                    <label style="display:inline-flex; align-items:center; gap:8px; margin-top:12px; font-size:13px; font-weight:600; cursor:pointer;">
                                        <input type="checkbox" name="qrConfirmed" value="1">
                                        Tôi đã chuyển khoản xong (đánh dấu đơn Đã thanh toán)
                                    </label>
                                </div>
                            </section>
                        </div>

                        <!-- COT PHAI: GIO HANG, VIP, VOUCHER & CHOT DON -->
                        <aside style="border:1px solid var(--sf-border); border-radius:16px; padding:24px; background:var(--sf-muted-bg); position:sticky; top:86px;">
                            <h2 style="margin:0 0 14px; font-size:17px; font-weight:800;">Sản phẩm (${cartCount})</h2>
                            <div style="max-height:240px; overflow-y:auto; margin-bottom:16px;">
                                <c:forEach items="${cartItems}" var="it">
                                    <div style="display:flex; justify-content:space-between; gap:10px; padding:8px 0; border-bottom:1px solid var(--sf-border); font-size:13px;">
                                        <div>
                                            <div style="font-weight:600;"><c:out value="${it.product_name}"/></div>
                                            <div style="font-size:11.5px; color:var(--sf-muted);">${it.color_name} / ${it.size_code} &times; ${it.quantity}</div>
                                        </div>
                                        <div style="font-family:var(--sf-mono); font-weight:700; white-space:nowrap;">
                                            <fmt:formatNumber value="${it.line_total}" type="number" maxFractionDigits="0"/> đ
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>

                            <!-- VOUCHER -->
                            <div style="margin-bottom:16px;">
                                <label style="font-size:12.5px; font-weight:700; display:block; margin-bottom:6px;">Mã giảm giá (Voucher)</label>
                                <div style="display:flex; gap:8px;">
                                    <input type="text" name="voucherCode" id="ckVoucherCode" placeholder="Nhập mã (VD: WELCOME10)"
                                           style="flex:1; height:38px; border:1px solid var(--sf-border); border-radius:10px; padding:0 10px; text-transform:uppercase; background:#fff;">
                                    <button type="button" class="sf-btn sf-btn-outline" style="height:38px; border-radius:10px; padding:0 14px;" onclick="applyCheckoutVoucher()">Áp dụng</button>
                                </div>
                                <div id="ckVoucherMsg" style="font-size:12px; margin-top:6px;"></div>
                                <c:if test="${not empty availableVouchers}">
                                    <div style="display:flex; flex-wrap:wrap; gap:6px; margin-top:8px;">
                                        <c:forEach items="${availableVouchers}" var="v">
                                            <button type="button" class="sf-chip" style="font-size:11px; padding:3px 8px; cursor:pointer;"
                                                    onclick="pickVoucher('${v.voucher_code}')">
                                                ${v.voucher_code} (${v.discount_type == 'PERCENT' ? v.discount_value.toString().concat('%') : v.discount_value.toString().concat('đ')})
                                            </button>
                                        </c:forEach>
                                    </div>
                                </c:if>
                            </div>

                            <!-- TONG TIEN -->
                            <c:set var="vipPct" value="${not empty customerProfile.discount_percent ? customerProfile.discount_percent : 0}" />
                            <div style="display:flex; flex-direction:column; gap:8px; font-size:13.5px; border-top:1px solid var(--sf-border); padding-top:14px;">
                                <div style="display:flex; justify-content:space-between;">
                                    <span style="color:var(--sf-muted);">Tạm tính</span>
                                    <span class="font-mono" id="ckSubtotalEl"><fmt:formatNumber value="${cartSubtotal}" type="number" maxFractionDigits="0"/> đ</span>
                                </div>
                                <div style="display:flex; justify-content:space-between;">
                                    <span style="color:var(--sf-muted);">Ưu đãi hạng ${not empty customerProfile.tier_name ? customerProfile.tier_name : 'Thành Viên'} (${vipPct}%)</span>
                                    <span class="font-mono" style="color:var(--sf-positive);" id="ckVipDiscEl">-0 đ</span>
                                </div>
                                <div style="display:flex; justify-content:space-between;">
                                    <span style="color:var(--sf-muted);">Giảm giá Voucher</span>
                                    <span class="font-mono" style="color:var(--sf-positive);" id="ckVoucherDiscEl">-0 đ</span>
                                </div>
                                <div style="display:flex; justify-content:space-between;">
                                    <span style="color:var(--sf-muted);">Phí vận chuyển</span>
                                    <span class="font-mono" id="ckShipEl">0 đ</span>
                                </div>
                                <div style="border-top:1px solid var(--sf-border); padding-top:12px; margin-top:4px; display:flex; justify-content:space-between; align-items:center;">
                                    <span style="font-size:15px; font-weight:800;">Tổng thanh toán</span>
                                    <span id="ckFinalTotalEl" style="font-family:var(--sf-mono); font-size:22px; font-weight:800; color:var(--sf-navy);">0 đ</span>
                                </div>
                            </div>

                            <button type="submit" class="sf-btn sf-btn-primary" style="width:100%; height:46px; font-size:15px; margin-top:18px;">
                                Đặt hàng ngay
                            </button>
                        </aside>
                    </div>
                </form>
            </c:otherwise>
        </c:choose>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        var CK_SUBTOTAL = ${not empty cartSubtotal ? cartSubtotal : 0};
        var CK_VIP_PCT = ${not empty customerProfile.discount_percent ? customerProfile.discount_percent : 0};
        var CK_VOUCHER_DISC = 0;

        function recalcCheckoutTotals() {
            var vipDisc = Math.round(CK_SUBTOTAL * (CK_VIP_PCT / 100));
            var totalDisc = Math.min(CK_SUBTOTAL, vipDisc + CK_VOUCHER_DISC);
            var net = CK_SUBTOTAL - totalDisc;
            var ship = net >= 499000 ? 0 : 30000;
            var finalTotal = net + ship;

            document.getElementById('ckVipDiscEl').textContent = '-' + vipDisc.toLocaleString('vi-VN') + ' đ';
            document.getElementById('ckVoucherDiscEl').textContent = '-' + CK_VOUCHER_DISC.toLocaleString('vi-VN') + ' đ';
            document.getElementById('ckShipEl').textContent = ship === 0 ? '0 đ (Freeship)' : ship.toLocaleString('vi-VN') + ' đ';
            document.getElementById('ckFinalTotalEl').textContent = finalTotal.toLocaleString('vi-VN') + ' đ';
            renderQrCode(finalTotal);
            return finalTotal;
        }

        function pickVoucher(code) {
            document.getElementById('ckVoucherCode').value = code;
            applyCheckoutVoucher();
        }

        function applyCheckoutVoucher() {
            var code = (document.getElementById('ckVoucherCode').value || '').trim().toUpperCase();
            var msgEl = document.getElementById('ckVoucherMsg');
            if (!code) {
                CK_VOUCHER_DISC = 0;
                msgEl.textContent = '';
                recalcCheckoutTotals();
                return;
            }
            fetch('${ctx}/shop?action=checkVoucher&code=' + encodeURIComponent(code))
                .then(function(r) { return r.json(); })
                .then(function(res) {
                    if (res.valid) {
                        CK_VOUCHER_DISC = Number(res.discountAmount || 0);
                        msgEl.style.color = '#15803d';
                        msgEl.textContent = 'Áp dụng ' + code + ' thành công (-' + CK_VOUCHER_DISC.toLocaleString('vi-VN') + ' đ)';
                    } else {
                        CK_VOUCHER_DISC = 0;
                        msgEl.style.color = '#dc2626';
                        msgEl.textContent = res.message || 'Mã voucher không hợp lệ.';
                    }
                    recalcCheckoutTotals();
                });
        }

        function toggleQrPanel(show) {
            document.getElementById('qrBoxPanel').style.display = show ? 'block' : 'none';
            if (show) recalcCheckoutTotals();
        }

        function renderQrCode(amount) {
            var box = document.getElementById('ckQrCanvas');
            var txt = document.getElementById('ckQrText');
            if (!box || !window.qrcode) return;
            var payload = 'DUNA MENS WEAR | VIETQR | SO TIEN: ' + amount + ' VND';
            var qr = qrcode(0, 'M');
            qr.addData(payload);
            qr.make();
            box.innerHTML = qr.createImgTag(4, 6);
            if (txt) txt.textContent = 'Số tiền: ' + Number(amount).toLocaleString('vi-VN') + ' đ • DUNA MB Bank 0378885173';
        }

        function validateCheckout() {
            var ph = (document.getElementById('ckPhone').value || '').trim();
            if (!/^0[35789][0-9]{8}$/.test(ph)) {
                alert('Số điện thoại phải bắt đầu bằng 0 (03, 05, 07, 08, 09) và gồm đúng 10 chữ số.');
                return false;
            }
            return true;
        }

        document.addEventListener('DOMContentLoaded', recalcCheckoutTotals);
    </script>
</body>
</html>
