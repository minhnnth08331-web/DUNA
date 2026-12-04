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
        <a href="${pageContext.request.contextPath}/payments?uc=UC127" class="duna-tab ${activeUc == 'UC127' || activeUc == 'UC128' || activeUc == 'UC129' || activeUc == 'UC131' ? 'active' : ''}">1. Thu tiền &amp; VietQR</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC133" class="duna-tab ${activeUc == 'UC133' || activeUc == 'UC134' || activeUc == 'UC135' || activeUc == 'UC136' || activeUc == 'UC138' || activeUc == 'UC140' ? 'active' : ''}">2. Lịch sử &amp; Tra soát giao dịch</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC139" class="duna-tab ${activeUc == 'UC139' || activeUc == 'UC137' ? 'active' : ''}">3. Doanh thu ngày &amp; Đối soát ca</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC141" class="duna-tab ${activeUc == 'UC141' ? 'active' : ''}">4. Giao dịch Hoàn tiền</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC132" class="duna-tab ${activeUc == 'UC132' ? 'active' : ''}">5. Phương thức thanh toán</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC127' || activeUc == 'UC128' || activeUc == 'UC129' || activeUc == 'UC131'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Thu tiền đơn hàng tại quầy (Chống thanh toán trùng &amp; đối chiếu số tiền)</h3>
                <form method="post" action="${pageContext.request.contextPath}/payments" class="duna-form-grid">
                    <input type="hidden" name="action" value="payOrder">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Chọn Đơn hàng *</label>
                        <select name="orderId" id="payOrderSel" class="form-control" onchange="syncPayOrderAmount()" required>
                            <c:forEach items="${payableOrders}" var="po">
                                <option value="${po.order_id}" data-total="${po.total_amount}" data-code="${po.order_code}" data-paid="${po.payment_status}">
                                    ${po.order_code} — <fmt:formatNumber value="${po.total_amount}" type="number" maxFractionDigits="0"/> đ [${po.payment_status}]
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Phương thức *</label>
                        <select name="methodCode" id="payMethodSel" class="form-control" onchange="toggleTxRefField()">
                            <option value="CASH">Tiền mặt tại quầy (CASH)</option>
                            <option value="VIETQR">Chuyển khoản VietQR Napas 247</option>
                            <option value="CREDIT_CARD">Quẹt thẻ POS (CREDIT_CARD)</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số tiền khách đưa (VNĐ) *</label>
                        <input type="number" name="amount" id="payAmtInput" class="form-control font-mono" min="1" step="1000" oninput="calcChangeDuePreview()" required>
                    </div>
                    <div id="payTxRefWrap" class="duna-field">
                        <label class="form-label">Mã tham chiếu / Mã chuẩn chi</label>
                        <input type="text" name="txRef" id="payTxRefInput" class="form-control font-mono" placeholder="VD: CARD-9920182 hoặc MB-FT...">
                    </div>
                    <div class="duna-field duna-field-full" style="display:flex;flex-direction:row;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;border-top:1px solid var(--border);padding-top:10px;">
                        <div id="payChangePreview" style="font-size:12.5px;color:var(--positive);font-weight:600;"></div>
                        <div class="duna-inline-row" style="gap:8px;">
                            <button type="button" class="btn btn-outline btn-sm" onclick="previewVietQrForOrder()">Xem VietQR</button>
                            <button type="submit" class="btn btn-primary btn-sm">Xác nhận thu tiền</button>
                        </div>
                    </div>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:when test="${activeUc == 'UC133' || activeUc == 'UC134' || activeUc == 'UC135' || activeUc == 'UC136' || activeUc == 'UC138' || activeUc == 'UC140'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/payments" class="filter-form">
                    <input type="hidden" name="uc" value="UC133">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm mã đơn, mã tham chiếu..." value="${param.keyword}">
                    </div>
                    <select name="methodCode" class="form-control" style="min-width:170px;">
                        <option value="">-- Mọi phương thức --</option>
                        <option value="CASH" ${methodCode == 'CASH' ? 'selected' : ''}>Tiền mặt (CASH)</option>
                        <option value="VIETQR" ${methodCode == 'VIETQR' ? 'selected' : ''}>VietQR Napas 247</option>
                        <option value="VNPAY" ${methodCode == 'VNPAY' ? 'selected' : ''}>VNPay</option>
                        <option value="CREDIT_CARD" ${methodCode == 'CREDIT_CARD' ? 'selected' : ''}>Thẻ POS</option>
                    </select>
                    <select name="payStatus" class="form-control" style="min-width:170px;">
                        <option value="">-- Mọi trạng thái --</option>
                        <option value="SUCCESS" ${payStatus == 'SUCCESS' ? 'selected' : ''}>Thành công (SUCCESS)</option>
                        <option value="PENDING" ${payStatus == 'PENDING' ? 'selected' : ''}>Chờ TT (PENDING)</option>
                        <option value="FAILED" ${payStatus == 'FAILED' ? 'selected' : ''}>Thất bại (FAILED)</option>
                        <option value="REFUNDED" ${payStatus == 'REFUNDED' ? 'selected' : ''}>Đã hoàn (REFUNDED)</option>
                    </select>
                    <button type="submit" class="btn btn-primary btn-sm">Lọc giao dịch</button>
                </form>
                <div class="action-buttons">
                    <a href="${pageContext.request.contextPath}/payments?action=export&amp;methodCode=${methodCode}&amp;payStatus=${payStatus}&amp;keyword=${param.keyword}" class="btn btn-outline btn-sm" style="color:var(--positive-ink);border-color:var(--positive-border);">Xuất Excel</a>
                </div>
            </div>
            <div class="duna-card">
                <h3 class="duna-card-title">Lịch sử Giao dịch &amp; Tra soát thanh toán</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Đơn hàng</th><th>Phương thức</th><th>Mã tham chiếu</th><th>Số tiền</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="tx">
                            <tr>
                                <td class="font-mono">#${tx.payment_id}</td>
                                <td><strong><c:out value="${tx.order_code}"/></strong></td>
                                <td><c:out value="${tx.method_name}"/></td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/payments" class="duna-inline-row" style="gap:6px;align-items:center;">
                                        <input type="hidden" name="action" value="updateTxRef">
                                        <input type="hidden" name="paymentId" value="${tx.payment_id}">
                                        <input type="text" name="txRef" value="<c:out value='${tx.transaction_ref}'/>" class="form-control font-mono" style="width:145px;">
                                        <button type="submit" class="btn btn-outline btn-xs">Lưu mã</button>
                                    </form>
                                </td>
                                <td class="font-mono"><fmt:formatNumber value="${tx.amount}" type="number" maxFractionDigits="0"/> đ</td>
                                <td><span class="badge ${tx.status == 'SUCCESS' ? 'badge-success' : (tx.status == 'PENDING' ? 'badge-warning' : 'badge-danger')}">${tx.status}</span></td>
                                <td style="white-space:nowrap;">
                                    <c:if test="${tx.status == 'PENDING'}">
                                        <form method="post" action="${pageContext.request.contextPath}/payments" style="display:inline;">
                                            <input type="hidden" name="action" value="confirmQr">
                                            <input type="hidden" name="paymentId" value="${tx.payment_id}">
                                            <button type="submit" class="btn btn-primary btn-xs">Xác nhận QR</button>
                                        </form>
                                        <form method="post" action="${pageContext.request.contextPath}/payments" style="display:inline;">
                                            <input type="hidden" name="action" value="updatePayStatus">
                                            <input type="hidden" name="paymentId" value="${tx.payment_id}">
                                            <input type="hidden" name="status" value="FAILED">
                                            <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Hủy GD</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${tx.status != 'PENDING'}">
                                        <form method="post" action="${pageContext.request.contextPath}/payments" class="duna-inline-row" style="gap:6px;align-items:center;display:inline-flex;">
                                            <input type="hidden" name="action" value="updatePayStatus">
                                            <input type="hidden" name="paymentId" value="${tx.payment_id}">
                                            <select name="status" class="form-control" style="min-width:110px;">
                                                <option value="SUCCESS" ${tx.status == 'SUCCESS' ? 'selected' : ''}>SUCCESS</option>
                                                <option value="FAILED" ${tx.status == 'FAILED' ? 'selected' : ''}>FAILED</option>
                                                <option value="REFUNDED" ${tx.status == 'REFUNDED' ? 'selected' : ''}>REFUNDED</option>
                                            </select>
                                            <button type="submit" class="btn btn-outline btn-xs">Tra soát</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC139' || activeUc == 'UC137'}">
            <div class="kpi-grid">
                <c:forEach items="${dailySummary}" var="ds">
                    <div class="stat-card">
                        <div class="stat-label">${ds.method_name} (${ds.trans_count} GD)</div>
                        <div class="stat-value"><fmt:formatNumber value="${ds.revenue_today}" type="number" maxFractionDigits="0"/> đ</div>
                        <div class="stat-sub">Lũy kế tổng: <fmt:formatNumber value="${ds.total_collected}" type="number" maxFractionDigits="0"/> đ</div>
                    </div>
                </c:forEach>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:when test="${activeUc == 'UC141'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Tạo phiếu hoàn tiền đơn hàng</h3>
                <form method="post" action="${pageContext.request.contextPath}/payments" class="duna-form-grid">
                    <input type="hidden" name="action" value="createRefund">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Chọn Đơn hàng</label>
                        <select name="orderId" class="form-control">
                            <c:forEach items="${payableOrders}" var="po"><option value="${po.order_id}">${po.order_code} - <fmt:formatNumber value="${po.total_amount}" type="number" maxFractionDigits="0"/> đ</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số tiền hoàn (VNĐ)</label>
                        <input type="number" name="amount" class="form-control font-mono" value="150000" min="1000" placeholder="Số tiền hoàn">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Hình thức hoàn tiền</label>
                        <select name="refundMethod" class="form-control">
                            <option value="CASH">Hoàn tiền mặt</option>
                            <option value="BANK_TRANSFER">Chuyển khoản NH</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Tạo phiếu hoàn tiền</button>
                    </div>
                </form>
            </div>
            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Giao dịch Hoàn tiền</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã hoàn</th><th>Đơn hàng</th><th>Số tiền</th><th>Phương thức</th><th>Trạng thái</th><th>Xử lý</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="rf">
                            <tr>
                                <td class="font-mono">#${rf.refund_id}</td>
                                <td><strong><c:out value="${rf.order_code}"/></strong></td>
                                <td class="font-mono"><fmt:formatNumber value="${rf.amount}" type="number" maxFractionDigits="0"/> đ</td>
                                <td>${rf.refund_method}</td>
                                <td><span class="badge ${rf.status == 'COMPLETED' ? 'badge-success' : 'badge-warning'}">${rf.status}</span></td>
                                <td>
                                    <c:if test="${rf.status != 'COMPLETED'}">
                                        <form method="post" action="${pageContext.request.contextPath}/payments" style="display:inline;">
                                            <input type="hidden" name="action" value="completeRefund">
                                            <input type="hidden" name="refundId" value="${rf.refund_id}">
                                            <button type="submit" class="btn btn-primary btn-xs">Xác nhận đã hoàn tiền</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC132'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Thêm phương thức thanh toán mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/payments" class="duna-form-grid">
                    <input type="hidden" name="action" value="addMethod">
                    <div class="duna-field">
                        <label class="form-label">Mã phương thức *</label>
                        <input type="text" name="methodCode" class="form-control" placeholder="VD: ZALOPAY" required>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tên phương thức thanh toán *</label>
                        <input type="text" name="methodName" class="form-control" placeholder="VD: Ví ZaloPay" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Loại cổng</label>
                        <label class="duna-inline-check"><input type="checkbox" name="isOnline" value="1"> Cổng trực tuyến</label>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm phương thức</button>
                    </div>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
    </c:choose>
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
