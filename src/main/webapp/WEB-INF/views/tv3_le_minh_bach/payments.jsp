<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Thanh Toán & Đối Soát COD — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="payments" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Thanh Toán &amp; Đối Soát COD</h1>
            <p class="page-subtitle">Quản lý phương thức thanh toán (Tiền mặt, VietQR, VNPay, MoMo), lịch sử giao dịch và đối soát COD</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/payments?uc=UC132" class="btn ${activeUc == 'UC132' ? 'btn-primary' : 'btn-outline'} btn-sm">Phương thức thanh toán</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC138" class="btn ${activeUc == 'UC138' ? 'btn-primary' : 'btn-outline'} btn-sm">Lịch sử giao dịch</a>
        <a href="${pageContext.request.contextPath}/payments?uc=UC130" class="btn ${activeUc == 'UC130' ? 'btn-primary' : 'btn-outline'} btn-sm">Thống kê doanh số đơn</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/payments" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addMethod">
            <input type="text" name="methodCode" class="form-control" style="max-width:150px;" placeholder="Mã PT (ZALOPAY)" required>
            <input type="text" name="methodName" class="form-control" style="max-width:230px;" placeholder="Tên phương thức thanh toán" required>
            <label style="display:flex;align-items:center;gap:6px;font-size:13px;"><input type="checkbox" name="isOnline" value="1"> Cổng trực tuyến</label>
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm phương thức</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
