<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản Lý Tồn Kho — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="inventory" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Tồn Kho Biến Thể</h1>
            <p class="page-subtitle">Theo dõi số lượng tồn kho theo màu/size, cảnh báo sắp hết hàng (${lowStockCount}) và nhật ký xuất nhập</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/warehouses" class="btn btn-outline btn-sm">Danh sách kho hàng</a>
            <a href="${pageContext.request.contextPath}/procurement" class="btn btn-primary btn-sm">Nhà cung cấp &amp; Nhập hàng</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/inventory?uc=UC076" class="btn ${activeUc == 'UC076' || activeUc == 'UC077' ? 'btn-primary' : 'btn-outline'} btn-sm">Tồn kho chi tiết</a>
        <a href="${pageContext.request.contextPath}/inventory?uc=UC078" class="btn ${activeUc == 'UC078' ? 'btn-primary' : 'btn-outline'} btn-sm">Cảnh báo sắp hết (${lowStockCount})</a>
        <a href="${pageContext.request.contextPath}/inventory?uc=UC080" class="btn ${activeUc == 'UC080' ? 'btn-primary' : 'btn-outline'} btn-sm">Nhật ký xuất nhập</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/inventory" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="UC077">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tra cứu tồn kho theo mã SKU hoặc mã vạch..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tra cứu tồn kho</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
