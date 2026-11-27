<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Báo Cáo Tài Chính & Công Nợ — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="finance-uc" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Báo Cáo Tài Chính &amp; Chi Phí Vận Hành</h1>
            <p class="page-subtitle">Theo dõi doanh thu, giá vốn, chi phí cửa hàng, giá trị tồn kho và khách hàng chi tiêu cao</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/OrderServlet?view=report" class="btn btn-outline btn-sm">Biểu đồ Doanh thu</a>
            <a href="${pageContext.request.contextPath}/finance?action=export" class="btn btn-primary btn-sm">Xuất Excel Tài chính</a>
        </div>
    </div>

    <c:if test="${not empty dashboard}">
        <div class="kpi-grid" style="margin-bottom: 16px;">
            <div class="stat-card"><div class="stat-label">Đơn hàng hôm nay</div><div class="stat-value">${dashboard.orders_today}</div></div>
            <div class="stat-card"><div class="stat-label">Doanh thu hôm nay</div><div class="stat-value"><fmt:formatNumber value="${dashboard.revenue_today}" type="number" maxFractionDigits="0"/> đ</div></div>
            <div class="stat-card"><div class="stat-label">SKU sắp hết hàng</div><div class="stat-value">${dashboard.low_stock_items}</div></div>
            <div class="stat-card"><div class="stat-label">Ticket mở / Đổi trả chờ</div><div class="stat-value">${dashboard.open_tickets} / ${dashboard.pending_returns}</div></div>
        </div>
    </c:if>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/finance?uc=UC246" class="btn ${activeUc == 'UC246' ? 'btn-primary' : 'btn-outline'} btn-sm">Top khách hàng VIP</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC231" class="btn ${activeUc == 'UC231' ? 'btn-primary' : 'btn-outline'} btn-sm">Chi phí vận hành</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC236" class="btn ${activeUc == 'UC236' ? 'btn-primary' : 'btn-outline'} btn-sm">Doanh thu theo tháng</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC241" class="btn ${activeUc == 'UC241' ? 'btn-primary' : 'btn-outline'} btn-sm">Định giá tồn kho</a>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
