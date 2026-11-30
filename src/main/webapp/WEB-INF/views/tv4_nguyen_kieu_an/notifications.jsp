<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Thông Báo & Email Tự Động — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="notifications" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Thông Báo Hệ Thống &amp; Mẫu Email</h1>
            <p class="page-subtitle">Quản lý mẫu thông báo tự động (Email/SMS), thông báo chưa đọc và nhật ký gửi tin</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/notifications?uc=UC205" class="duna-tab ${activeUc == 'UC205' ? 'active' : ''}">Mẫu thông báo</a>
        <a href="${pageContext.request.contextPath}/notifications?uc=UC208" class="duna-tab ${activeUc == 'UC208' ? 'active' : ''}">Thông báo chưa đọc</a>
        <a href="${pageContext.request.contextPath}/notifications?uc=UC212" class="duna-tab ${activeUc == 'UC212' ? 'active' : ''}">Nhật ký lỗi gửi</a>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
