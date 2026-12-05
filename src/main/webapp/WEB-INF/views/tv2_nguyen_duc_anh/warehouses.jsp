<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Quản Lý Kho Hàng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="warehouses" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Danh Sách Kho Hàng DUNA</h1>
            <p class="page-subtitle">Quản lý hệ thống kho tổng, kho cửa hàng và tổng hợp giá trị tồn kho từng cơ sở</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/inventory" class="btn btn-outline btn-sm">Tồn kho chi tiết</a>
            <a href="${pageContext.request.contextPath}/procurement" class="btn btn-secondary btn-sm">Nhà cung cấp &amp; Nhập hàng</a>
        </div>
    </div>

    <div class="duna-card">
        <h3 class="duna-card-title">Thêm kho hàng mới</h3>
        <form method="post" action="${pageContext.request.contextPath}/warehouses" class="duna-form-grid">
            <input type="hidden" name="action" value="createWarehouse">
            <div class="duna-field">
                <label class="form-label">Mã kho *</label>
                <input type="text" name="warehouseCode" class="form-control" placeholder="VD: KHO-HCM01" required>
            </div>
            <div class="duna-field">
                <label class="form-label">Tên kho hàng *</label>
                <input type="text" name="warehouseName" class="form-control" placeholder="Kho chi nhánh..." required>
            </div>
            <div class="duna-field" style="grid-column:span 2;">
                <label class="form-label">Địa chỉ kho</label>
                <input type="text" name="address" class="form-control" placeholder="Số nhà, đường, quận/huyện...">
            </div>
            <div class="duna-field">
                <label class="form-label">Số điện thoại</label>
                <input type="text" name="phone" class="form-control" placeholder="09xxxxxxxx">
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-primary btn-sm">+ Thêm kho mới</button>
            </div>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
