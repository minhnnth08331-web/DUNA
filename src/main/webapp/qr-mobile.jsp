<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>Xác nhận thanh toán chuyển khoản — DUNA Men's Wear</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
</head>
<body class="qr-mobile-canvas">

<div class="qr-mobile-card">
    <c:choose>
        <c:when test="${empty qrData}">
            <div style="padding: 24px 8px;">
                <div style="display: inline-flex; align-items: center; justify-content: center; width: 48px; height: 48px; border-radius: var(--radius-card); background: var(--negative-bg); color: var(--negative); margin-bottom: 16px;">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/><path d="M12 9v4"/><path d="M12 17h.01"/></svg>
                </div>
                <h2 style="font-size: 18px; font-weight: 500; margin-bottom: 8px; color: var(--negative);">Phiên xác nhận không hợp lệ</h2>
                <p style="font-size: 13.5px; color: var(--muted); line-height: 1.55;">Mã QR đã hết hạn hoặc không tồn tại trong hệ thống. Vui lòng quét lại mã QR tại quầy thu ngân DUNA Men's Wear.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div id="confirmSection" style="${qrData.status == 'CONFIRMED' ? 'display:none;' : ''}">
                <div class="qr-mobile-badge">DUNA &bull; Xác nhận chuyển khoản</div>
                <div style="font-size: 20px; font-weight: 500; color: var(--text-primary); margin-bottom: 4px;">
                    ${qrData.bank}
                </div>
                <p style="font-size: 13px; color: var(--muted); margin-bottom: 16px;">Kiểm tra thông tin thanh toán đơn hàng</p>

                <div class="qr-mobile-amount-box">
                    <div style="font-size: 12px; font-weight: 500; color: var(--muted); margin-bottom: 4px;">Số tiền thanh toán</div>
                    <div class="qr-mobile-amount-val font-mono" id="dispAmount">${qrData.amount} đ</div>
                </div>

                <div class="qr-mobile-info-list">
                    <div class="qr-mobile-info-row">
                        <span style="color: var(--muted);">Khách hàng</span>
                        <span style="font-weight: 500; color: var(--text-primary);">${qrData.customer}</span>
                    </div>
                    <div class="qr-mobile-info-row">
                        <span style="color: var(--muted);">Nội dung chuyển khoản</span>
                        <span class="font-mono" style="font-weight: 500; color: var(--brand-accent);">Thanh toan don hang</span>
                    </div>
                    <div class="qr-mobile-info-row">
                        <span style="color: var(--muted);">Trạng thái</span>
                        <span class="badge badge-warning">Chờ xác nhận</span>
                    </div>
                </div>

                <button type="button" class="btn btn-primary" id="btnConfirm" onclick="doConfirm()" style="width: 100%; height: 44px; font-size: 14px;">
                    Xác nhận đã chuyển khoản
                </button>
                <div style="font-size: 12px; color: var(--faint); margin-top: 12px;">
                    Hệ thống thu ngân sẽ tự động in hóa đơn ngay sau khi xác nhận
                </div>
            </div>

            <div id="successSection" style="${qrData.status == 'CONFIRMED' ? 'display:block;' : 'display:none;'} padding: 16px 0;">
                <div style="display: inline-flex; align-items: center; justify-content: center; width: 48px; height: 48px; border-radius: var(--radius-card); background: var(--positive-bg); color: var(--positive); margin-bottom: 16px;">
                    <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><path d="m9 12 2 2 4-4"/></svg>
                </div>
                <h2 style="font-size: 20px; font-weight: 500; color: var(--positive); margin-bottom: 8px;">Thanh toán thành công</h2>
                <p style="font-size: 14px; color: var(--muted); line-height: 1.6; margin-bottom: 20px;">
                    Quầy thu ngân đã tiếp nhận xác nhận và đang in hóa đơn cho quý khách. Cảm ơn quý khách đã mua sắm tại <strong style="font-weight: 500; color: var(--text-primary);">DUNA Men's Wear</strong>.
                </p>
                <div style="padding-top: 16px; border-top: 1px solid var(--border); color: var(--faint); font-size: 12px;">
                    Quý khách có thể đóng cửa sổ trình duyệt này
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    document.addEventListener("DOMContentLoaded", function() {
        var el = document.getElementById("dispAmount");
        if (el) {
            var raw = "${qrData.amount}";
            var num = parseInt(raw, 10);
            if (!isNaN(num)) {
                el.textContent = num.toLocaleString("vi-VN") + " đ";
            }
        }
    });

    function doConfirm() {
        var btn = document.getElementById("btnConfirm");
        btn.disabled = true;
        btn.textContent = "Đang gửi xác nhận...";

        fetch("${pageContext.request.contextPath}/QRConfirmServlet?action=confirm&token=${token}")
            .then(function(res) { return res.json(); })
            .then(function(data) {
                if (data && data.status === "CONFIRMED") {
                    document.getElementById("confirmSection").style.display = "none";
                    document.getElementById("successSection").style.display = "block";
                } else {
                    alert("Không thể xác nhận giao dịch. Vui lòng thử lại.");
                    btn.disabled = false;
                    btn.textContent = "Xác nhận đã chuyển khoản";
                }
            })
            .catch(function(err) {
                alert("Lỗi kết nối mạng: " + err);
                btn.disabled = false;
                btn.textContent = "Xác nhận đã chuyển khoản";
            });
    }
</script>

</body>
</html>
