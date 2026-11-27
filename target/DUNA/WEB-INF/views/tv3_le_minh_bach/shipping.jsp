<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Vận chuyển & Địa lý — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="uchub" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">${resultTitle}</h1>
            <p class="page-subtitle">M08 • Tỉnh/Thành, Xã/Phường, Vùng giao hàng, Đơn vị vận chuyển &amp; Vận đơn (TV3 • UC142–UC157)</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/shipping?uc=UC142" class="btn btn-outline btn-sm">UC142 Tỉnh/Thành</a>
            <a href="${pageContext.request.contextPath}/shipping?uc=UC144" class="btn btn-outline btn-sm">UC144 Xã/Phường</a>
            <a href="${pageContext.request.contextPath}/shipping?uc=UC147" class="btn btn-outline btn-sm">UC147 Vùng giao</a>
            <a href="${pageContext.request.contextPath}/shipping?uc=UC148" class="btn btn-outline btn-sm">UC148 ĐVVC</a>
            <a href="${pageContext.request.contextPath}/shipping?uc=UC151" class="btn btn-secondary btn-sm">UC151 Bảng phí</a>
        </div>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/shipping" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm tỉnh thành, xã phường hoặc mã vận đơn..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
