<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Đơn Đặt Hàng &amp; Khởi Tạo Đơn Mới — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="orders-uc" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Khởi Tạo Đơn Hàng Đa Kênh, Thuế VAT 8% &amp; Trừ Kho</h1>
            <p class="page-subtitle">Tính tạm tính + VAT 8%, tạo đơn kèm chi tiết biến thể Size/Màu, trừ tồn kho tự động, áp Voucher &amp; theo dõi nhật ký trạng thái</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/OrderServlet?view=sell" class="btn btn-primary btn-sm">Mở Quầy POS</a>
            <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline btn-sm">Sổ hóa đơn chính</a>
            <a href="${pageContext.request.contextPath}/returns" class="btn btn-outline btn-sm">Đổi trả hàng</a>
            <a href="${pageContext.request.contextPath}/order-export" class="btn btn-outline btn-sm" style="color:var(--positive-ink);border-color:var(--positive-border);">Xuất Excel đơn hàng</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/orders?uc=UC108" class="duna-tab ${activeUc != 'UC113' ? 'active' : ''}">1. Tạo &amp; Danh sách Đơn hàng</a>
        <a href="${pageContext.request.contextPath}/orders?uc=UC113" class="duna-tab ${activeUc == 'UC113' ? 'active' : ''}">2. Log Khởi Tạo Trạng Thái</a>
    </div>

    <c:if test="${activeUc != 'UC113'}">
        <div class="duna-card">
            <h3 class="duna-card-title">Tạo Đơn Hàng Đa Kênh Kèm Biến Thể Size/Màu, VAT 8% &amp; Voucher</h3>
            <form method="post" action="${pageContext.request.contextPath}/orders" class="duna-form-grid">
                <input type="hidden" name="action" value="createFullOrder">
                <div class="duna-field">
                    <label class="form-label">Khách hàng</label>
                    <select name="customerId" class="form-control">
                        <c:forEach items="${customersList}" var="cu"><option value="${cu.customer_id}">${cu.customer_code} - ${cu.full_name}</option></c:forEach>
                    </select>
                </div>
                <div class="duna-field" style="grid-column:span 2;">
                    <label class="form-label">Sản phẩm Biến thể Size / Màu *</label>
                    <select name="variantId" id="ordVarSel" class="form-control" onchange="recalcOrderVatPreview()" required>
                        <c:forEach items="${variantsList}" var="vr">
                            <option value="${vr.variant_id}" data-price="${vr.price}">${vr.product_code} ${vr.product_name} (${vr.color_name}/${vr.size_code}) — Tồn: ${vr.stock_qty} — <fmt:formatNumber value="${vr.price}" type="number" maxFractionDigits="0"/>đ</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="duna-field">
                    <label class="form-label">Số lượng *</label>
                    <input type="number" name="quantity" id="ordQtyInp" class="form-control" value="1" min="1" oninput="recalcOrderVatPreview()" required>
                </div>
                <div class="duna-field">
                    <label class="form-label">Mã Voucher áp dụng</label>
                    <select name="voucherCode" class="form-control">
                        <option value="">-- Không áp dụng --</option>
                        <c:forEach items="${vouchersList}" var="v"><option value="${v.voucher_code}">${v.voucher_code} — ${v.voucher_name}</option></c:forEach>
                    </select>
                </div>
                <div class="duna-field">
                    <label class="form-label">Người nhận *</label>
                    <input type="text" name="receiverName" class="form-control" value="Khách đặt hàng DUNA" required>
                </div>
                <div class="duna-field">
                    <label class="form-label">SĐT nhận *</label>
                    <input type="text" name="receiverPhone" class="form-control" value="0912345678" required>
                </div>
                <div class="duna-field" style="grid-column:span 2;">
                    <label class="form-label">Địa chỉ giao hàng *</label>
                    <input type="text" name="shippingAddress" class="form-control" value="Số 18 Cầu Giấy, Hà Nội" required>
                </div>
                <div class="duna-field duna-field-full" style="display:flex;flex-direction:row;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;border-top:1px solid var(--border);padding-top:10px;">
                    <div id="ordVatPreview" style="font-size:13px;color:var(--positive);font-weight:600;"></div>
                    <button type="submit" class="btn btn-primary btn-sm">+ Tạo đơn &amp; Trừ kho</button>
                </div>
            </form>
        </div>

        <div class="toolbar-section">
            <form method="get" action="${pageContext.request.contextPath}/orders" class="filter-form">
                <input type="hidden" name="uc" value="UC108">
                <div class="search-box-wrap">
                    <input type="text" name="keyword" class="search-box" placeholder="Tìm đơn theo mã đơn, SĐT hoặc tên người nhận..." value="${param.keyword}">
                </div>
                <button type="submit" class="btn btn-primary btn-sm">Tìm đơn hàng</button>
            </form>
        </div>
    </c:if>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<script>
function recalcOrderVatPreview() {
    var sel = document.getElementById('ordVarSel');
    var qtyEl = document.getElementById('ordQtyInp');
    var pv = document.getElementById('ordVatPreview');
    if (!sel || !qtyEl || !pv || sel.selectedIndex < 0) return;
    var price = Number(sel.options[sel.selectedIndex].getAttribute('data-price') || 0);
    var qty = Math.max(1, Number(qtyEl.value || 1));
    var sub = price * qty;
    var vat = Math.round(sub * 0.08);
    pv.textContent = 'Tạm tính: ' + sub.toLocaleString('vi-VN') + 'đ + VAT 8%: ' + vat.toLocaleString('vi-VN') + 'đ = ' + (sub + vat).toLocaleString('vi-VN') + 'đ';
}
document.addEventListener('DOMContentLoaded', recalcOrderVatPreview);
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
