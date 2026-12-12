<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thanh toán đơn hàng — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_7">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcode-generator/1.4.4/qrcode.min.js"></script>
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container sf-page-main">
        <h1 style="font-size:26px; font-weight:800; margin:0 0 6px;">Thông tin giao hàng &amp; Thanh toán</h1>
        <p style="font-size:13.5px; color:var(--sf-muted); margin:0 0 18px;">Đặt hàng nhanh không cần đăng nhập &bull; Đồng bộ trực tiếp về hệ thống DUNA POS để xác nhận và giao nhanh.</p>

        <c:if test="${empty sessionScope.shopUserId}">
            <div style="padding:12px 16px; border-radius:12px; background:#eff6ff; color:#1e40af; font-size:13px; margin-bottom:14px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <span>Bạn đang đặt hàng trực tiếp với tư cách <strong>Khách mua nhanh</strong> (không bắt buộc đăng nhập).</span>
                <a href="${ctx}/shop?view=auth&next=%2Fthanh-toan%3Fmode%3D${checkoutMode}" style="font-weight:700; color:#1e3a8a; text-decoration:underline;">Đăng nhập thành viên để hưởng chiết khấu VIP &rarr;</a>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${checkoutMode == 'buynow'}">
                <div style="padding:10px 16px; border-radius:12px; background:#f8fafc; border:1px solid var(--sf-border); color:var(--sf-ink); font-size:13px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                    <span><strong>Đơn Mua ngay:</strong> Chỉ thanh toán sản phẩm bạn vừa chọn. Các sản phẩm đang có trong giỏ hàng vẫn được giữ nguyên.</span>
                    <a href="${ctx}/gio-hang" style="font-weight:600; color:var(--sf-navy); text-decoration:underline;">Xem giỏ hàng (${cartCount})</a>
                </div>
            </c:when>
            <c:otherwise>
                <div style="padding:10px 16px; border-radius:12px; background:#f8fafc; border:1px solid var(--sf-border); color:var(--sf-ink); font-size:13px; margin-bottom:20px; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                    <span><strong>Thanh toán từ giỏ hàng:</strong> Chỉ thanh toán các sản phẩm bạn đã tích chọn trong giỏ.</span>
                    <a href="${ctx}/gio-hang" style="font-weight:600; color:var(--sf-navy); text-decoration:underline;">&larr; Quay lại giỏ hàng thay đổi sản phẩm</a>
                </div>
            </c:otherwise>
        </c:choose>

        <c:if test="${not empty param.error}">
            <div style="padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; font-weight:600; margin-bottom:20px;">
                <c:out value="${param.error}"/>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty cartItems}">
                <div style="background:var(--sf-muted-bg); border-radius:16px; padding:48px 24px; text-align:center;">
                    <h3 style="margin:0 0 8px;">Chưa có sản phẩm nào được chọn để thanh toán</h3>
                    <p style="color:var(--sf-muted); margin:0 0 18px;">Hãy vào giỏ hàng tích chọn sản phẩm muốn mua hoặc chọn sản phẩm mới trên cửa hàng.</p>
                    <div style="display:flex; justify-content:center; gap:10px; flex-wrap:wrap;">
                        <a href="${ctx}/gio-hang" class="sf-btn sf-btn-outline">Về giỏ hàng</a>
                        <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary">Quay lại mua sắm</a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <form action="${ctx}/shop" method="post" id="checkoutForm" onsubmit="return validateCheckout(event)">
                    <input type="hidden" name="action" value="placeOrder">
                    <input type="hidden" name="checkoutMode" value="${checkoutMode}">
                    <input type="hidden" name="qrConfirmed" id="ckQrConfirmed" value="0">
                    <input type="hidden" name="qrToken" id="ckQrToken" value="">
                    <div class="sf-checkout-grid">
                        <!-- COT TRAI: THONG TIN NHAN HANG & PTTT -->
                        <div style="display:flex; flex-direction:column; gap:20px;">
                            <section class="sf-section-pad" style="border:1px solid var(--sf-border); border-radius:16px; background:#fff;">
                                <h2 style="margin:0 0 16px; font-size:17px; font-weight:800;">1. Thông tin người nhận</h2>
                                <div class="sf-form-row-2">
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
                                           placeholder="Số nhà, tên đường, Phường/Xã, Tỉnh/Thành phố..."
                                           style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                </div>
                                <div>
                                    <label style="font-size:12.5px; font-weight:600; display:block; margin-bottom:6px;">Ghi chú giao hàng (tùy chọn)</label>
                                    <input type="text" name="note" placeholder="VD: Giao giờ hành chính, gọi trước 15 phút..."
                                           style="width:100%; height:40px; border:1px solid var(--sf-border); border-radius:10px; padding:0 12px;">
                                </div>
                            </section>

                            <section class="sf-section-pad" style="border:1px solid var(--sf-border); border-radius:16px; background:#fff;">
                                <h2 style="margin:0 0 16px; font-size:17px; font-weight:800;">2. Hình thức thanh toán</h2>
                                <div style="display:flex; flex-direction:column; gap:12px;">
                                    <label class="sf-pay-option selected" id="payOptCod">
                                        <input type="radio" name="payMethod" value="COD" checked onchange="toggleQrPanel(false)">
                                        <div>
                                            <div style="font-weight:700; font-size:14px;">Thanh toán khi nhận hàng (COD)</div>
                                            <div style="font-size:12px; color:var(--sf-muted);">Kiểm tra hàng rồi thanh toán tiền mặt hoặc quét mã cho shipper.</div>
                                        </div>
                                    </label>
                                    <label class="sf-pay-option" id="payOptQr">
                                        <input type="radio" name="payMethod" value="QR" onchange="toggleQrPanel(true)">
                                        <div>
                                            <div style="font-weight:700; font-size:14px;">Chuyển khoản VietQR Napas 24/7</div>
                                            <div style="font-size:12px; color:var(--sf-muted);">Quét mã QR ngân hàng tự động điền đúng số tiền &amp; nội dung đơn hàng.</div>
                                        </div>
                                    </label>
                                </div>

                                <div id="qrBoxPanel" style="display:none; margin-top:16px; padding:16px; border-radius:12px; background:var(--sf-muted-bg); text-align:center;">
                                    <div style="font-size:13px; font-weight:700; margin-bottom:10px;">Thanh toán chuyển khoản tự động VietQR (SePay)</div>
                                    <div id="ckQrCanvas" style="display:inline-block; background:#fff; padding:10px; border-radius:10px; border:1px solid var(--sf-border); max-width:220px;"></div>
                                    <div id="ckQrText" style="font-size:12.5px; color:var(--sf-ink); margin-top:10px; font-family:var(--sf-mono); font-weight:600;"></div>
                                    <div style="margin-top:8px; display:flex; justify-content:center; gap:8px; flex-wrap:wrap; align-items:center;">
                                        <span style="font-size:12px; color:var(--sf-muted);">${not empty sepayBankName ? sepayBankName : 'MB Bank'} &bull; STK: <strong>${not empty sepayAccountNumber ? sepayAccountNumber : '0865006150'}</strong> &bull; ${not empty sepayAccountName ? sepayAccountName : 'NGUYEN NGOC MINH'}</span>
                                        <button type="button" class="sf-chip" style="cursor:pointer;" onclick="copyBankAccount()">Sao chép STK</button>
                                    </div>
                                    <div style="margin-top:10px; font-size:12.5px; color:#1e40af; font-weight:600;">
                                        Nhấn <strong>Thanh toán chuyển khoản VietQR</strong> để tạo mã QR kèm mã giao dịch riêng &amp; tự động nhận tiền.
                                    </div>
                                </div>
                            </section>
                        </div>

                        <!-- COT PHAI: GIO HANG, VIP, VOUCHER & CHOT DON -->
                        <aside class="sf-section-pad" style="border:1px solid var(--sf-border); border-radius:16px; background:var(--sf-muted-bg); position:sticky; top:86px;">
                            <h2 style="margin:0 0 14px; font-size:17px; font-weight:800;">Sản phẩm (${checkoutCount})</h2>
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
                                    <input type="text" name="voucherCode" id="ckVoucherCode" placeholder="Nhập mã voucher..."
                                           style="flex:1; min-width:0; height:38px; border:1px solid var(--sf-border); border-radius:10px; padding:0 10px; text-transform:uppercase; background:#fff;">
                                    <button type="button" class="sf-btn sf-btn-outline" style="height:38px; border-radius:10px; padding:0 14px; white-space:nowrap; flex-shrink:0;" onclick="applyCheckoutVoucher()">Áp dụng</button>
                                </div>
                                <div id="ckVoucherMsg" style="font-size:12px; margin-top:6px;"></div>
                                <c:if test="${not empty availableVouchers}">
                                    <div style="display:flex; flex-wrap:wrap; gap:6px; margin-top:8px;">
                                        <c:forEach items="${availableVouchers}" var="v">
                                            <button type="button" class="sf-chip" style="font-size:11.5px; padding:4px 10px; cursor:pointer;"
                                                    onclick="pickVoucher('${v.voucher_code}')">
                                                ${v.voucher_code} (<fmt:formatNumber value="${v.discount_value}" type="number" maxFractionDigits="0"/>${v.discount_type == 'PERCENT' ? '%' : 'đ'})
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

                            <button type="submit" id="ckSubmitBtn" class="sf-btn sf-btn-primary" style="width:100%; height:46px; font-size:15px; margin-top:18px;">
                                Đặt hàng ngay
                            </button>
                        </aside>
                    </div>
                </form>
            </c:otherwise>
        </c:choose>
    </main>

    <!-- MODAL THANH TOAN VIETQR ONLINE -->
    <div id="sfQrPayModal" class="sf-modal-backdrop" aria-hidden="true">
        <div class="sf-modal-card" style="max-width:440px;">
            <div style="display:flex; justify-content:space-between; align-items:center; padding-bottom:12px; border-bottom:1px solid var(--sf-border); margin-bottom:14px;">
                <h3 style="margin:0; font-size:17px; font-weight:800; color:var(--sf-navy);">Thanh toán chuyển khoản VietQR</h3>
                <button type="button" class="sf-drawer-close" aria-label="Đóng" onclick="closeQrPayModal()">&times;</button>
            </div>
            <div id="sfQrWaitingBody" style="text-align:center;">
                <div style="display:inline-block; padding:10px; background:#fff; border:1px solid var(--sf-border); border-radius:12px; margin-bottom:10px; min-width:225px; min-height:225px;" id="sfModalQrImgWrap"></div>
                <div style="font-size:12px; color:var(--sf-muted); margin-bottom:6px;">
                    Ngân hàng: <strong>${not empty sepayBankName ? sepayBankName : 'MB Bank'}</strong> &bull; STK: <strong class="font-mono">${not empty sepayAccountNumber ? sepayAccountNumber : '0865006150'}</strong> &bull; <strong>${not empty sepayAccountName ? sepayAccountName : 'NGUYEN NGOC MINH'}</strong>
                </div>
                <div style="display:flex; justify-content:center; gap:8px; align-items:center; margin-bottom:10px; flex-wrap:wrap;">
                    <span class="font-mono" id="sfModalQrAmount" style="font-size:20px; font-weight:800; color:var(--sf-navy);">0 đ</span>
                    <button type="button" class="sf-chip" style="cursor:pointer;" onclick="copyBankAccount()">Sao chép STK</button>
                </div>
                <div style="padding:8px 12px; border-radius:10px; background:var(--sf-muted-bg); font-size:12.5px; margin-bottom:10px;">
                    Nội dung CK: <strong class="font-mono" id="sfModalQrRef">Đang tạo...</strong> &bull;
                    Hiệu lực: <strong class="font-mono" id="sfModalQrTimer">05:00</strong>
                </div>
                <div id="sfQrAutoStatus" style="padding:10px 12px; border-radius:10px; background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; font-size:12.5px; font-weight:600; margin-bottom:12px;">
                    Đang chờ tiền về tài khoản (tự động nhận diện mỗi 1,5 giây)...
                </div>
                <button type="button" id="sfModalConfirmBtn" class="sf-btn sf-btn-primary" style="width:100%; height:44px; font-size:14.5px; margin-bottom:8px;" onclick="checkQrPaymentNow()">
                    Kiểm tra giao dịch ngay
                </button>
                <button type="button" class="sf-btn sf-btn-outline" style="width:100%; height:38px; font-size:13px;" onclick="closeQrPayModal()">
                    Hủy / Quay lại chọn hình thức khác
                </button>
            </div>
            <div id="sfQrVerifiedBody" style="display:none; text-align:center; padding:18px 8px;">
                <div style="width:56px; height:56px; border-radius:50%; background:#dcfce7; color:#15803d; display:inline-flex; align-items:center; justify-content:center; margin-bottom:12px;">
                    <svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg>
                </div>
                <h3 style="margin:0 0 6px; font-size:19px; font-weight:800; color:#15803d;">Đã nhận thanh toán thành công!</h3>
                <p id="sfQrVerifiedMsg" style="margin:0; font-size:13.5px; color:var(--sf-muted); line-height:1.5;">
                    Hệ thống đã ghi nhận chuyển khoản. Đang xuất hóa đơn điện tử...
                </p>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        var CK_MODE = '${checkoutMode}';
        var CK_SUBTOTAL = ${not empty checkoutSubtotal ? checkoutSubtotal : 0};
        var CK_VIP_PCT = ${not empty customerProfile.discount_percent ? customerProfile.discount_percent : 0};
        var CK_VOUCHER_DISC = 0;
        var CK_FINAL_TOTAL = 0;
        var _sfQrToken = '';
        var _sfQrPollTimer = null;
        var _sfQrCountdownTimer = null;
        var _sfQrRemaining = 180;
        var _sfQrSubmitting = false;

        function recalcCheckoutTotals() {
            if (!document.getElementById('ckFinalTotalEl')) return 0;
            var vipDisc = Math.round(CK_SUBTOTAL * (CK_VIP_PCT / 100));
            var totalDisc = Math.min(CK_SUBTOTAL, vipDisc + CK_VOUCHER_DISC);
            var net = CK_SUBTOTAL - totalDisc;
            var ship = net >= 499000 ? 0 : 30000;
            var finalTotal = net + ship;
            CK_FINAL_TOTAL = finalTotal;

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
            fetch('${ctx}/shop?action=checkVoucher&mode=' + encodeURIComponent(CK_MODE) + '&code=' + encodeURIComponent(code))
                .then(function(r) { return r.json(); })
                .then(function(res) {
                    if (res.valid) {
                        var disc = res.discountAmount != null ? res.discountAmount : (res.discountVoucher != null ? res.discountVoucher : res.amount);
                        CK_VOUCHER_DISC = Number(disc || 0);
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
            var codOpt = document.getElementById('payOptCod');
            var qrOpt = document.getElementById('payOptQr');
            var btn = document.getElementById('ckSubmitBtn');
            if (codOpt) codOpt.classList.toggle('selected', !show);
            if (qrOpt) qrOpt.classList.toggle('selected', show);
            if (btn) btn.textContent = show ? 'Thanh toán chuyển khoản VietQR' : 'Đặt hàng ngay';
            if (!show) {
                var hid = document.getElementById('ckQrConfirmed');
                if (hid) hid.value = '0';
            }
            if (show) recalcCheckoutTotals();
        }

        var SEPAY_BANK_BIN = '${not empty sepayBankBin ? sepayBankBin : "970422"}';
        var SEPAY_BANK_NAME = '${not empty sepayBankName ? sepayBankName : "MB Bank"}';
        var SEPAY_ACCOUNT_NO = '${not empty sepayAccountNumber ? sepayAccountNumber : "0865006150"}';
        var SEPAY_ACCOUNT_NAME = '${not empty sepayAccountName ? sepayAccountName : "NGUYEN NGOC MINH"}';

        function renderQrCode(amount) {
            var box = document.getElementById('ckQrCanvas');
            var txt = document.getElementById('ckQrText');
            if (!box) return;
            var amt = Math.max(0, Math.round(Number(amount || 0)));
            var qrUrl = 'https://img.vietqr.io/image/' + SEPAY_BANK_BIN + '-' + SEPAY_ACCOUNT_NO + '-compact2.png?amount=' + amt + '&addInfo=DUNA%20DON%20HANG&accountName=' + encodeURIComponent(SEPAY_ACCOUNT_NAME);
            box.innerHTML = '<img src="' + qrUrl + '" alt="VietQR DUNA" style="width:190px; height:auto; display:block; border-radius:8px;" onerror="renderFallbackQr(' + amt + ')">';
            if (txt) txt.textContent = 'Số tiền: ' + amt.toLocaleString('vi-VN') + ' đ';
        }

        function renderFallbackQr(amount) {
            var box = document.getElementById('ckQrCanvas');
            if (!box || !window.qrcode) return;
            var payload = 'DUNA MENS WEAR | VIETQR | ' + SEPAY_BANK_NAME + ' ' + SEPAY_ACCOUNT_NO + ' | SO TIEN: ' + amount + ' VND';
            var qr = qrcode(0, 'M');
            qr.addData(payload);
            qr.make();
            box.innerHTML = qr.createImgTag(4, 6);
        }

        function copyBankAccount() {
            if (navigator.clipboard) {
                navigator.clipboard.writeText(SEPAY_ACCOUNT_NO);
            }
            if (typeof showShopToast === 'function') {
                showShopToast('Đã sao chép số tài khoản ' + SEPAY_ACCOUNT_NO + ' (' + SEPAY_BANK_NAME + ')');
            }
        }

        function stopQrModalTimers() {
            if (_sfQrPollTimer) { clearInterval(_sfQrPollTimer); _sfQrPollTimer = null; }
            if (_sfQrCountdownTimer) { clearInterval(_sfQrCountdownTimer); _sfQrCountdownTimer = null; }
        }

        function closeQrPayModal() {
            stopQrModalTimers();
            _sfQrToken = '';
            var modal = document.getElementById('sfQrPayModal');
            if (modal) {
                modal.classList.remove('open');
                modal.setAttribute('aria-hidden', 'true');
            }
        }

        function openQrPayModal(amt) {
            stopQrModalTimers();
            _sfQrSubmitting = false;
            var modal = document.getElementById('sfQrPayModal');
            var waitBody = document.getElementById('sfQrWaitingBody');
            var okBody = document.getElementById('sfQrVerifiedBody');
            var amtEl = document.getElementById('sfModalQrAmount');
            var refEl = document.getElementById('sfModalQrRef');
            var timerEl = document.getElementById('sfModalQrTimer');
            var imgWrap = document.getElementById('sfModalQrImgWrap');
            var statusEl = document.getElementById('sfQrAutoStatus');
            var confirmBtn = document.getElementById('sfModalConfirmBtn');
            var tokenHid = document.getElementById('ckQrToken');
            if (tokenHid) tokenHid.value = '';
            if (waitBody) waitBody.style.display = 'block';
            if (okBody) okBody.style.display = 'none';
            if (statusEl) {
                statusEl.style.background = '#eff6ff';
                statusEl.style.borderColor = '#bfdbfe';
                statusEl.style.color = '#1e40af';
                statusEl.textContent = 'Đang tạo mã VietQR kèm mã giao dịch riêng...';
            }
            if (confirmBtn) {
                confirmBtn.disabled = false;
                confirmBtn.textContent = 'Kiểm tra giao dịch ngay';
            }
            if (amtEl) amtEl.textContent = amt.toLocaleString('vi-VN') + ' đ';
            if (refEl) refEl.textContent = 'Đang tạo...';
            if (imgWrap) {
                imgWrap.innerHTML = '<div style="width:205px;height:205px;display:flex;align-items:center;justify-content:center;color:var(--sf-muted);font-size:12.5px;">Đang tạo mã QR...</div>';
            }
            if (modal) {
                modal.classList.add('open');
                modal.setAttribute('aria-hidden', 'false');
            }

            var form = document.getElementById('checkoutForm');
            var recvName = form && form.receiverName ? form.receiverName.value.trim() : 'Khach hang DUNA';
            fetch('${ctx}/QRConfirmServlet?action=init&amount=' + amt + '&bank=' + encodeURIComponent(SEPAY_BANK_NAME) + '&customer=' + encodeURIComponent(recvName || 'Khach hang DUNA'))
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    if (!data || !data.token) return;
                    _sfQrToken = data.token;
                    if (tokenHid) tokenHid.value = data.token;
                    if (refEl && data.orderRef) refEl.textContent = data.orderRef;
                    if (imgWrap && data.vietQrUrl) {
                        imgWrap.innerHTML = '<img src="' + data.vietQrUrl + '" alt="VietQR DUNA" style="width:205px; height:auto; display:block; border-radius:8px;">';
                    }
                    if (statusEl) {
                        statusEl.textContent = 'Quét mã QR chuyển đúng số tiền & nội dung ' + (data.orderRef || '') + '. Hệ thống tự xác nhận sau khi chuyển...';
                    }
                    _sfQrRemaining = Number(data.ttlSeconds || 300);
                    _sfQrCountdownTimer = setInterval(function() {
                        _sfQrRemaining = Math.max(0, _sfQrRemaining - 1);
                        var m = String(Math.floor(_sfQrRemaining / 60)).padStart(2, '0');
                        var s = String(_sfQrRemaining % 60).padStart(2, '0');
                        if (timerEl) timerEl.textContent = m + ':' + s;
                        if (_sfQrRemaining <= 0) {
                            clearInterval(_sfQrCountdownTimer);
                            if (statusEl) {
                                statusEl.style.background = '#fef2f2';
                                statusEl.style.borderColor = '#fecaca';
                                statusEl.style.color = '#b91c1c';
                                statusEl.textContent = 'Mã QR đã hết hiệu lực. Đang tạo lại mã QR mới...';
                            }
                            openQrPayModal(amt);
                        }
                    }, 1000);
                    _sfQrPollTimer = setInterval(function() {
                        if (!_sfQrToken || _sfQrSubmitting) return;
                        fetch('${ctx}/QRConfirmServlet?action=check&token=' + encodeURIComponent(_sfQrToken))
                            .then(function(r) { return r.json(); })
                            .then(function(st) {
                                if (st && st.status === 'CONFIRMED') {
                                    completeQrPaymentAndSubmit();
                                }
                            }).catch(function() {});
                    }, 1500);
                }).catch(function() {
                    if (statusEl) {
                        statusEl.style.background = '#fef2f2';
                        statusEl.style.borderColor = '#fecaca';
                        statusEl.style.color = '#b91c1c';
                        statusEl.textContent = 'Không thể khởi tạo mã QR. Vui lòng đóng và thử lại.';
                    }
                });
        }

        function checkQrPaymentNow() {
            if (!_sfQrToken || _sfQrSubmitting) return;
            var btn = document.getElementById('sfModalConfirmBtn');
            var statusEl = document.getElementById('sfQrAutoStatus');
            if (btn) {
                btn.disabled = true;
                btn.textContent = 'Đang kiểm tra giao dịch trên SePay...';
            }
            fetch('${ctx}/QRConfirmServlet?action=check&force=1&token=' + encodeURIComponent(_sfQrToken))
                .then(function(r) { return r.json(); })
                .then(function(st) {
                    if (st && st.status === 'CONFIRMED') {
                        completeQrPaymentAndSubmit();
                    } else {
                        if (statusEl) {
                            statusEl.textContent = 'Chưa thấy giao dịch mới về tài khoản. Nếu bạn vừa chuyển xong, vui lòng đợi vài giây — hệ thống vẫn đang tự động theo dõi.';
                        }
                        if (btn) {
                            btn.disabled = false;
                            btn.textContent = 'Kiểm tra giao dịch ngay';
                        }
                    }
                })
                .catch(function() {
                    if (btn) {
                        btn.disabled = false;
                        btn.textContent = 'Kiểm tra giao dịch ngay';
                    }
                });
        }

        function completeQrPaymentAndSubmit() {
            if (_sfQrSubmitting) return;
            _sfQrSubmitting = true;
            stopQrModalTimers();
            var waitBody = document.getElementById('sfQrWaitingBody');
            var okBody = document.getElementById('sfQrVerifiedBody');
            var okMsg = document.getElementById('sfQrVerifiedMsg');
            if (waitBody) waitBody.style.display = 'none';
            if (okBody) okBody.style.display = 'block';
            if (okMsg) okMsg.textContent = 'Hệ thống đã ghi nhận chuyển khoản ' + CK_FINAL_TOTAL.toLocaleString('vi-VN') + ' đ. Đang xuất hóa đơn điện tử...';
            var hid = document.getElementById('ckQrConfirmed');
            if (hid) hid.value = '1';
            setTimeout(function() {
                document.getElementById('checkoutForm').submit();
            }, 700);
        }

        function validateCheckout(ev) {
            var form = document.getElementById('checkoutForm');
            var name = form && form.receiverName ? form.receiverName.value.trim() : '';
            var ph = (document.getElementById('ckPhone').value || '').trim();
            var addr = form && form.shippingAddress ? form.shippingAddress.value.trim() : '';
            if (!name || !addr) {
                alert('Vui lòng nhập đầy đủ họ tên và địa chỉ giao hàng.');
                return false;
            }
            if (!/^0[35789][0-9]{8}$/.test(ph)) {
                alert('Số điện thoại phải bắt đầu bằng 0 (03, 05, 07, 08, 09) và gồm đúng 10 chữ số.');
                return false;
            }
            var payRadio = document.querySelector('input[name="payMethod"]:checked');
            var isQr = payRadio && payRadio.value === 'QR';
            var confirmed = document.getElementById('ckQrConfirmed');
            if (isQr && (!confirmed || confirmed.value !== '1')) {
                if (ev && ev.preventDefault) ev.preventDefault();
                var amt = recalcCheckoutTotals();
                openQrPayModal(amt);
                return false;
            }
            return true;
        }

        document.addEventListener('DOMContentLoaded', recalcCheckoutTotals);
    </script>
</body>
</html>
