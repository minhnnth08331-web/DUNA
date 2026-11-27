<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/warehouses" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createWarehouse">
            <input type="text" name="warehouseCode" class="form-control" style="max-width:155px;" placeholder="Mã kho (KHO-HCM01)" required>
            <input type="text" name="warehouseName" class="form-control" style="max-width:220px;" placeholder="Tên kho hàng" required>
            <input type="text" name="address" class="form-control" style="max-width:240px;" placeholder="Địa chỉ kho">
            <input type="text" name="phone" class="form-control" style="max-width:140px;" placeholder="Số điện thoại">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm kho mới</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
