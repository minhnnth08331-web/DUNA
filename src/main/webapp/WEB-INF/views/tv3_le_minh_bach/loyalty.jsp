<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Hạng VIP & Tích Điểm Thưởng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="loyalty" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Tích Điểm Thành Viên &amp; Đổi Quà</h1>
            <p class="page-subtitle">Quản lý tài khoản điểm thưởng, lịch sử cộng/trừ điểm và danh mục quà đổi ưu đãi</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC175" class="btn ${activeUc == 'UC175' || activeUc == 'UC176' ? 'btn-primary' : 'btn-outline'} btn-sm">Ví điểm khách hàng</a>
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC180" class="btn ${activeUc == 'UC180' ? 'btn-primary' : 'btn-outline'} btn-sm">Lịch sử giao dịch điểm</a>
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC181" class="btn ${activeUc == 'UC181' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh mục quà đổi điểm</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/loyalty" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addReward">
            <input type="text" name="rewardName" class="form-control" style="max-width:250px;" placeholder="Tên quà tặng / Voucher đổi điểm" required>
            <input type="number" name="pointsRequired" class="form-control" style="max-width:140px;" value="200" placeholder="Số điểm cần">
            <input type="number" name="stockQuantity" class="form-control" style="max-width:120px;" value="100" placeholder="Số lượng">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm quà đổi điểm</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
