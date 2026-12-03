<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Thanh Toán & Đối Soát COD — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="payments" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${param.msg == 'pay_error' and not empty param.err}">
        <div class="alert alert-danger"><c:out value="${param.err}"/></div>
    </c:if>

    <div class="page-header">
        <div>
            <h1 class="page-title">Thanh Toán &amp; Đối Soát COD</h1>
            <p class="page-subtitle">Thu tiền tại quầy (Tiền mặt, VietQR, Quẹt thẻ), quản lý phương thức thanh toán, lịch sử giao dịch và đối soát ca cuối ngày</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/payments?uc=UC132" class="duna-tab ${activeUc == 'UC132' ? 'active' : ''}">Phương thức thanh toán</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC127" class="duna-tab ${activeUc == 'UC127' ? 'active' : ''}">Thu tiền &amp; Tạo giao dịch (UC127–131)</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC138" class="duna-tab ${activeUc == 'UC138' || activeUc == 'UC133' ? 'active' : ''}">Lịch sử giao dịch</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC139" class="duna-tab ${activeUc == 'UC139' ? 'active' : ''}">Đối soát ca cuối ngày (UC139)</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC130" class="duna-tab ${activeUc == 'UC130' ? 'active' : ''}">Thống kê doanh số đơn</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC127'}">
            <div class="panel" style="padding:18px;margin-bottom:14px;">
                <h3 style="margin:0 0 12px;font-size:15px;font-weight:700;">Thu tiền đơn hàng tại quầy (Chống thanh toán trùng &amp; đối chiếu số tiền)</h3>
                <form method="post" action="${pageContext.request.contextPath}/payments" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:10px;align-items:end;">
                    <input type="hidden" name="action" value="payOrder">
                    <div>
                        <label class="form-label">Chọn Đơn hàng *</label>
                        <select name="orderId" id="payOrderSel" class="form-control" onchange="syncPayOrderAmount()" required>
                            <c:forEach items="${payableOrders}" var="po">
                                <option value="${po.order_id}" data-total="${po.total_amount}" data-code="${po.order_code}" data-paid="${po.payment_status}">
                                    ${po.order_code} — <fmt:formatNumber value="${po.total_amount}" type="number" maxFractionDigits="0"/> đ [${po.payment_status}]
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label class="form-label">Phương thức *</label>
                        <select name="methodCode" id="payMethodSel" class="form-control" onchange="toggleTxRefField()">
                            <option value="CASH">Tiền mặt tại quầy (CASH)</option>
                            <option value="VIETQR">Chuyển khoản VietQR Napas 247</option>
                            <option value="CREDIT_CARD">Quẹt thẻ POS (CREDIT_CARD)</option>
                        </select>
                    </div>
                    <div>
                        <label class="form-label">Số tiền khách đưa (VNĐ) *</label>
                        <input type="number" name="amount" id="payAmtInput" class="form-control font-mono" min="1" step="1000" oninput="calcChangeDuePreview()" required>
                        <div id="payChangePreview" style="font-size:11.5px;color:var(--positive);margin-top:3px;"></div>
                    </div>
                    <div id="payTxRefWrap">
                        <label class="form-label">Mã tham chiếu / Mã chuẩn chi</label>
                        <input type="text" name="txRef" id="payTxRefInput" class="form-control font-mono" placeholder="VD: CARD-9920182 hoặc MB-FT...">
                    </div>
                    <div style="display:flex;gap:8px;">
                        <button type="button" class="btn btn-outline btn-sm" onclick="previewVietQrForOrder()">Xem VietQR</button>
                        <button type="submit" class="btn btn-primary btn-sm">Xác nhận thu tiền</button>
                    </div>
                </form>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC138' || activeUc == 'UC133'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/payments" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC138">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm theo mã đơn hàng, mã tham chiếu hoặc phương thức..." value="${param.keyword}">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm giao dịch</button>
                    <a href="${pageContext.request.contextPath}/payments?uc=UC138" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC132'}">
            <div class="toolbar-section">
                <form method="post" action="${pageContext.request.contextPath}/payments" class="filter-form" style="width:100%;">
                    <input type="hidden" name="action" value="addMethod">
                    <input type="text" name="methodCode" class="form-control" style="max-width:150px;" placeholder="Mã PT (ZALOPAY)" required>
                    <input type="text" name="methodName" class="form-control" style="max-width:230px;" placeholder="Tên phương thức thanh toán" required>
                    <label style="display:flex;align-items:center;gap:6px;font-size:13px;"><input type="checkbox" name="isOnline" value="1"> Cổng trực tuyến</label>
                    <button type="submit" class="btn btn-primary btn-sm">+ Thêm phương thức</button>
                </form>
            </div>
        </c:when>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<script>
function syncPayOrderAmount() {
    var sel = document.getElementById('payOrderSel');
    var amt = document.getElementById('payAmtInput');
    if (!sel || !amt || sel.selectedIndex < 0) return;
    var opt = sel.options[sel.selectedIndex];
    var total = Number(opt.getAttribute('data-total') || 0);
    amt.value = total > 0 ? total : '';
    calcChangeDuePreview();
}
function calcChangeDuePreview() {
    var sel = document.getElementById('payOrderSel');
    var amt = document.getElementById('payAmtInput');
    var pv = document.getElementById('payChangePreview');
    if (!sel || !amt || !pv || sel.selectedIndex < 0) return;
    var total = Number(sel.options[sel.selectedIndex].getAttribute('data-total') || 0);
    var paid = Number(amt.value || 0);
    if (paid <= 0) { pv.textContent = ''; return; }
    var diff = paid - total;
    if (diff < 0) {
        pv.style.color = 'var(--negative)';
        pv.textContent = 'Còn thiếu: ' + Math.abs(diff).toLocaleString('vi-VN') + ' đ';
    } else {
        pv.style.color = 'var(--positive)';
        pv.textContent = 'Tiền thối lại: ' + diff.toLocaleString('vi-VN') + ' đ';
    }
}
function toggleTxRefField() {
    var m = document.getElementById('payMethodSel');
    var inp = document.getElementById('payTxRefInput');
    if (!m || !inp) return;
    inp.required = (m.value === 'CREDIT_CARD');
}
function previewVietQrForOrder() {
    var sel = document.getElementById('payOrderSel');
    if (!sel || sel.selectedIndex < 0) return;
    var opt = sel.options[sel.selectedIndex];
    var code = opt.getAttribute('data-code') || '';
    var total = Math.round(Number(opt.getAttribute('data-total') || 0));
    var url = 'https://img.vietqr.io/image/970422-0901234567-compact2.png?amount=' + total + '&addInfo=' + encodeURIComponent(code);
    if (window.dunaShowQrModal) window.dunaShowQrModal(url, code, total);
}
document.addEventListener('DOMContentLoaded', function() {
    syncPayOrderAmount();
    toggleTxRefField();
});
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
