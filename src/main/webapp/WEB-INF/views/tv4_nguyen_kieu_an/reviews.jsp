<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đánh Giá Sản Phẩm — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="reviews" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Đánh Giá Sản Phẩm &amp; Phản Hồi Size</h1>
            <p class="page-subtitle">Kiểm duyệt bình luận khách hàng và thống kê mức độ vừa vặn theo từng dòng sản phẩm</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/reviews?uc=UC186" class="btn ${activeUc == 'UC186' ? 'btn-primary' : 'btn-outline'} btn-sm">Đánh giá chờ duyệt</a>
        <a href="${pageContext.request.contextPath}/reviews?uc=UC184" class="btn ${activeUc == 'UC184' ? 'btn-primary' : 'btn-outline'} btn-sm">Đánh giá đã duyệt</a>
        <a href="${pageContext.request.contextPath}/reviews?uc=UC189" class="btn ${activeUc == 'UC189' ? 'btn-primary' : 'btn-outline'} btn-sm">Thống kê Form &amp; Size</a>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
