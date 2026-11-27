<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh Mục & Thuộc Tính Sản Phẩm — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="categories" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Danh Mục &amp; Thuộc Tính Thời Trang</h1>
            <p class="page-subtitle">Quản lý danh mục sản phẩm, bộ sưu tập, thương hiệu, bảng màu và bảng kích cỡ DUNA</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/ProductServlet" class="btn btn-primary btn-sm">Quay lại Sản phẩm</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/categories?uc=UC039" class="btn ${activeUc == 'UC039' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh mục sản phẩm</a>
        <a href="${pageContext.request.contextPath}/categories?uc=UC042" class="btn ${activeUc == 'UC042' ? 'btn-primary' : 'btn-outline'} btn-sm">Bộ sưu tập</a>
        <a href="${pageContext.request.contextPath}/categories?uc=UC044" class="btn ${activeUc == 'UC044' ? 'btn-primary' : 'btn-outline'} btn-sm">Thương hiệu</a>
        <a href="${pageContext.request.contextPath}/categories?uc=UC046" class="btn ${activeUc == 'UC046' ? 'btn-primary' : 'btn-outline'} btn-sm">Bảng màu sắc</a>
        <a href="${pageContext.request.contextPath}/categories?uc=UC048" class="btn ${activeUc == 'UC048' ? 'btn-primary' : 'btn-outline'} btn-sm">Bảng kích cỡ (Size)</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/categories" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createCategory">
            <input type="text" name="categoryName" class="form-control" style="max-width:200px;" placeholder="Tên danh mục mới" required>
            <input type="text" name="slug" class="form-control" style="max-width:170px;" placeholder="duong-dan-seo" required>
            <select name="parentId" class="form-control" style="max-width:210px;" title="Chọn danh mục cha nếu tạo danh mục con">
                <option value="0">-- Danh mục gốc (Cấp 1) --</option>
                <c:forEach items="${categories}" var="cat">
                    <option value="${cat.category_id}">${not empty cat.parent_id ? '↳ ' : ''}${cat.category_name}</option>
                </c:forEach>
            </select>
            <input type="text" name="description" class="form-control" style="max-width:230px;" placeholder="Mô tả danh mục">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm danh mục</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
