<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Giỏ hàng & Yêu thích — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="orders" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">${resultTitle}</h1>
            <p class="page-subtitle">M05 • Giỏ hàng trực tuyến, giỏ hàng bỏ quên &amp; sản phẩm yêu thích (TV2 • UC094–UC103)</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/cart?uc=UC094" class="btn btn-outline btn-sm">UC094 Giỏ hàng</a>
            <a href="${pageContext.request.contextPath}/cart?uc=UC100" class="btn btn-outline btn-sm">UC100 Giỏ bỏ quên</a>
            <a href="${pageContext.request.contextPath}/cart?uc=UC101" class="btn btn-secondary btn-sm">UC101 Yêu thích</a>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
