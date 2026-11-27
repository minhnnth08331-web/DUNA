<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Biến Thể SKU & Barcode — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="variants" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Biến Thể Màu, Size &amp; Mã Barcode</h1>
            <p class="page-subtitle">Quản lý chi tiết biến thể màu sắc, kích cỡ, mã SKU, Barcode và giá bán từng phiên bản</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/ProductServlet" class="btn btn-outline btn-sm">Quay lại Sản phẩm</a>
        </div>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/variants" class="filter-form" style="width:100%;">
            <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Mã SP:</label>
            <input type="number" name="productId" class="form-control" style="max-width:120px;" value="${selectedProductId}" placeholder="ID sản phẩm">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Lọc theo mã SKU hoặc Barcode..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Xem biến thể</button>
        </form>
    </div>

    <div class="toolbar-section" style="margin-top:12px;">
        <form method="post" action="${pageContext.request.contextPath}/products" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addVariant">
            <input type="number" name="productId" class="form-control" style="max-width:100px;" value="${selectedProductId}" title="ID Sản phẩm" required>
            <select name="colorId" class="form-control" style="max-width:150px;">
                <c:forEach items="${colors}" var="cl">
                    <option value="${cl.color_id}">${cl.color_name}</option>
                </c:forEach>
            </select>
            <select name="sizeId" class="form-control" style="max-width:140px;">
                <c:forEach items="${sizes}" var="sz">
                    <option value="${sz.size_id}">${sz.size_code} (${sz.category_type})</option>
                </c:forEach>
            </select>
            <input type="text" name="sku" class="form-control" style="max-width:160px;" placeholder="SKU (tự sinh nếu trống)">
            <input type="number" name="price" class="form-control" style="max-width:130px;" value="390000" placeholder="Giá bán">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm biến thể</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
