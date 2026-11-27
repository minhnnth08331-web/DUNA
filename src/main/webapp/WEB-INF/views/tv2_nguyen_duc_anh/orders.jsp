<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đơn Đặt Hàng & Hóa Đơn VAT — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="orders-uc" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Đơn Đặt Hàng Đa Kênh &amp; Hóa Đơn VAT</h1>
            <p class="page-subtitle">Quản lý đơn hàng đặt qua web/điện thoại, xử lý trạng thái giao nhận và xuất hóa đơn GTGT</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline btn-sm">Sổ hóa đơn POS chính</a>
            <a href="${pageContext.request.contextPath}/returns" class="btn btn-outline btn-sm">Đổi trả hàng</a>
            <a href="${pageContext.request.contextPath}/order-export" class="btn btn-primary btn-sm">Xuất Excel đơn hàng</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/orders?uc=UC104" class="btn ${activeUc == 'UC104' || activeUc == 'UC105' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách đơn hàng</a>
        <a href="${pageContext.request.contextPath}/orders?uc=UC120" class="btn ${activeUc == 'UC120' ? 'btn-primary' : 'btn-outline'} btn-sm">Hóa đơn GTGT (VAT)</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/orders" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="UC105">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm đơn theo mã đơn, số điện thoại hoặc tên người nhận..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tìm đơn hàng</button>
        </form>
    </div>

    <div class="toolbar-section" style="margin-top:12px;">
        <form method="post" action="${pageContext.request.contextPath}/orders" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createPhoneOrder">
            <input type="text" name="receiverName" class="form-control" style="max-width:200px;" placeholder="Tên người nhận" required>
            <input type="text" name="receiverPhone" class="form-control" style="max-width:140px;" placeholder="SĐT nhận" required>
            <input type="text" name="shippingAddress" class="form-control" style="max-width:240px;" placeholder="Địa chỉ giao hàng" required>
            <input type="number" name="subtotal" class="form-control" style="max-width:130px;" value="390000" placeholder="Tổng tiền hàng">
            <button type="submit" class="btn btn-primary btn-sm">+ Tạo đơn đặt hàng</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
