<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Giỏ Hàng & Yêu Thích — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="orders-uc" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Theo Dõi Giỏ Hàng &amp; Sản Phẩm Yêu Thích</h1>
            <p class="page-subtitle">Quản lý giỏ hàng trực tuyến, giỏ hàng bỏ quên và danh sách sản phẩm khách quan tâm</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/cart?uc=UC094" class="duna-tab ${activeUc == 'UC094' ? 'active' : ''}">Giỏ hàng đang hoạt động</a>
        <a href="${pageContext.request.contextPath}/cart?uc=UC100" class="duna-tab ${activeUc == 'UC100' ? 'active' : ''}">Giỏ hàng bỏ quên</a>
        <a href="${pageContext.request.contextPath}/cart?uc=UC101" class="duna-tab ${activeUc == 'UC101' ? 'active' : ''}">Sản phẩm yêu thích</a>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
