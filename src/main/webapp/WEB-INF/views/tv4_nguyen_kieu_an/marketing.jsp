<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Banner & Nội Dung Marketing — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="marketing" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Banner Quảng Cáo &amp; Blog Thời Trang</h1>
            <p class="page-subtitle">Quản lý banner hiển thị, bài viết cẩm nang phối đồ nam và danh sách đăng ký nhận tin</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/marketing?uc=UC197" class="btn ${activeUc == 'UC197' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách Banner</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC199" class="btn ${activeUc == 'UC199' ? 'btn-primary' : 'btn-outline'} btn-sm">Bài viết Blog</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/marketing" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addBanner">
            <input type="text" name="title" class="form-control" style="max-width:280px;" placeholder="Tiêu đề banner mới" required>
            <select name="bannerPosition" class="form-control" style="max-width:170px;">
                <option value="HOME_HERO">Banner chính trang chủ</option>
                <option value="HOME_SUB">Banner phụ trang chủ</option>
                <option value="CATEGORY_TOP">Banner đầu danh mục</option>
            </select>
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm Banner</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
