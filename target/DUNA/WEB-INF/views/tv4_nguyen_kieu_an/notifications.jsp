<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Thông báo & Email — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="uchub" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">${resultTitle}</h1>
            <p class="page-subtitle">M13 • Mẫu thông báo Email/SMS, Thông báo in-app &amp; Nhật ký gửi (TV4 • UC205–UC212)</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/notifications?uc=UC205" class="btn btn-outline btn-sm">UC205 Mẫu thông báo</a>
            <a href="${pageContext.request.contextPath}/notifications?uc=UC208" class="btn btn-outline btn-sm">UC208 Chưa đọc</a>
            <a href="${pageContext.request.contextPath}/notifications?uc=UC212" class="btn btn-secondary btn-sm">UC212 Log lỗi</a>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
