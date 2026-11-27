<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/procurement?uc=UC082" class="btn ${activeUc == 'UC082' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách Nhà cung cấp</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC086" class="btn ${activeUc == 'UC086' ? 'btn-primary' : 'btn-outline'} btn-sm">Đơn đặt hàng nhập (PO)</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC091" class="btn ${activeUc == 'UC091' ? 'btn-primary' : 'btn-outline'} btn-sm">Lịch sử kiểm kê kho</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/procurement" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createSupplier">
            <input type="text" name="supplierCode" class="form-control" style="max-width:120px;" placeholder="Mã NCC" required>
            <input type="text" name="supplierName" class="form-control" style="max-width:220px;" placeholder="Tên xưởng may / Nhà cung cấp" required>
            <input type="text" name="contactPerson" class="form-control" style="max-width:160px;" placeholder="Người liên hệ">
            <input type="text" name="phone" class="form-control" style="max-width:140px;" placeholder="Số điện thoại">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm nhà cung cấp</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
