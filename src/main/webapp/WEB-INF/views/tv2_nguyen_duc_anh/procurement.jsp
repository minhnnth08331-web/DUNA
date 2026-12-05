<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Nhà Cung Cấp & Nhập Hàng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="procurement" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Nhà Cung Cấp &amp; Nhập Hàng</h1>
            <p class="page-subtitle">Quản lý danh sách xưởng may đối tác, đơn đặt hàng nhập (PO), phiếu nhập kho &amp; kiểm kê</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline btn-sm">Quay lại Tồn kho</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/procurement?uc=UC082" class="duna-tab ${activeUc == 'UC082' ? 'active' : ''}">Danh sách Nhà cung cấp</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC086" class="duna-tab ${activeUc == 'UC086' ? 'active' : ''}">Đơn đặt hàng nhập (PO)</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC091" class="duna-tab ${activeUc == 'UC091' ? 'active' : ''}">Lịch sử kiểm kê kho</a>
    </div>

    <div class="duna-card">
        <h3 class="duna-card-title">Thêm xưởng may / Nhà cung cấp mới</h3>
        <form method="post" action="${pageContext.request.contextPath}/procurement" class="duna-form-grid">
            <input type="hidden" name="action" value="createSupplier">
            <div class="duna-field">
                <label class="form-label">Mã NCC *</label>
                <input type="text" name="supplierCode" class="form-control" placeholder="VD: NCC-01" required>
            </div>
            <div class="duna-field" style="grid-column:span 2;">
                <label class="form-label">Tên xưởng may / Nhà cung cấp *</label>
                <input type="text" name="supplierName" class="form-control" placeholder="Tên đối tác cung ứng..." required>
            </div>
            <div class="duna-field">
                <label class="form-label">Người liên hệ</label>
                <input type="text" name="contactPerson" class="form-control" placeholder="Họ tên đại diện">
            </div>
            <div class="duna-field">
                <label class="form-label">Số điện thoại</label>
                <input type="text" name="phone" class="form-control" placeholder="09xxxxxxxx">
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-primary btn-sm">+ Thêm nhà cung cấp</button>
            </div>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
