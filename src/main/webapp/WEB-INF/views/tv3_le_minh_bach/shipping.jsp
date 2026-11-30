<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Vận Chuyển & Địa Lý — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="shipping" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Vận Chuyển &amp; Khu Vực Giao Hàng</h1>
            <p class="page-subtitle">Quản lý danh mục Tỉnh/Thành, Xã/Phường, vùng cước vận chuyển và đối tác giao hàng</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/shipping?uc=UC142" class="duna-tab ${activeUc == 'UC142' ? 'active' : ''}">Tỉnh / Thành phố</a>
        <a href="${pageContext.request.contextPath}/shipping?uc=UC144" class="duna-tab ${activeUc == 'UC144' ? 'active' : ''}">Xã / Phường</a>
        <a href="${pageContext.request.contextPath}/shipping?uc=UC147" class="duna-tab ${activeUc == 'UC147' ? 'active' : ''}">Vùng giao hàng</a>
        <a href="${pageContext.request.contextPath}/shipping?uc=UC148" class="duna-tab ${activeUc == 'UC148' ? 'active' : ''}">Đơn vị vận chuyển</a>
        <a href="${pageContext.request.contextPath}/shipping?uc=UC151" class="duna-tab ${activeUc == 'UC151' ? 'active' : ''}">Bảng phí ship</a>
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
