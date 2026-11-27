<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Danh Mục Sản Phẩm Chi Tiết — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="products" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Danh Mục Sản Phẩm Thời Trang DUNA</h1>
            <p class="page-subtitle">Quản lý sản phẩm, thống kê bán chạy, thẻ tag bộ sưu tập và giá vốn niêm yết</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/ProductServlet" class="btn btn-primary btn-sm">Quản lý sản phẩm chính</a>
            <a href="${pageContext.request.contextPath}/categories" class="btn btn-outline btn-sm">Danh mục &amp; Thuộc tính</a>
            <a href="${pageContext.request.contextPath}/variants?productId=${selectedProductId}" class="btn btn-secondary btn-sm">Biến thể &amp; SKU</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/products?uc=UC053" class="btn ${activeUc == 'UC053' || activeUc == 'UC054' ? 'btn-primary' : 'btn-outline'} btn-sm">Tất cả sản phẩm</a>
        <a href="${pageContext.request.contextPath}/products?uc=UC061" class="btn ${activeUc == 'UC061' ? 'btn-primary' : 'btn-outline'} btn-sm">Top sản phẩm bán chạy</a>
        <a href="${pageContext.request.contextPath}/products?uc=UC069" class="btn ${activeUc == 'UC069' ? 'btn-primary' : 'btn-outline'} btn-sm">Thẻ Tag sản phẩm</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/products" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="UC054">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm sản phẩm theo mã (SP001...) hoặc tên sản phẩm..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
            <a href="${pageContext.request.contextPath}/products" class="btn btn-outline btn-sm">Làm mới</a>
        </form>
    </div>

    <div class="toolbar-section" style="margin-top:12px;">
        <form method="post" action="${pageContext.request.contextPath}/products" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createProduct">
            <input type="text" name="productCode" class="form-control" style="max-width:115px;" placeholder="Mã SP" required>
            <input type="text" name="productName" class="form-control" style="max-width:240px;" placeholder="Tên sản phẩm nam mới" required>
            <select name="categoryId" class="form-control" style="max-width:190px;">
                <c:forEach items="${categories}" var="cat">
                    <option value="${cat.category_id}">${not empty cat.parent_id ? '↳ ' : ''}${cat.category_name}</option>
                </c:forEach>
            </select>
            <input type="number" name="basePrice" class="form-control" style="max-width:130px;" placeholder="Giá bán" value="390000" required>
            <input type="number" name="costPrice" class="form-control" style="max-width:130px;" placeholder="Giá vốn" value="185000" required>
            <select name="formFit" class="form-control" style="max-width:140px;">
                <option value="REGULAR_FIT">Dáng suông</option>
                <option value="SLIM_FIT">Dáng ôm</option>
                <option value="OVERSIZE">Form rộng</option>
            </select>
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm sản phẩm</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <c:if test="${totalPages > 1}">
        <c:set var="ucPageParams" value="${not empty p_keyword ? '&keyword='.concat(p_keyword) : ''}" />
        <div class="pagination-bar">
            <c:choose>
                <c:when test="${currentPage > 1}">
                    <a href="?page=${currentPage - 1}${ucPageParams}" title="Trang trước">&#10094;</a>
                </c:when>
                <c:otherwise>
                    <span class="page-arrow disabled">&#10094;</span>
                </c:otherwise>
            </c:choose>
            <c:forEach begin="1" end="${totalPages}" var="i">
                <a href="?page=${i}${ucPageParams}" class="${currentPage == i ? 'active' : ''}">${i}</a>
            </c:forEach>
            <c:choose>
                <c:when test="${currentPage < totalPages}">
                    <a href="?page=${currentPage + 1}${ucPageParams}" title="Trang sau">&#10095;</a>
                </c:when>
                <c:otherwise>
                    <span class="page-arrow disabled">&#10095;</span>
                </c:otherwise>
            </c:choose>
            <div class="page-jump-box">
                <span>Đến trang:</span>
                <input type="number" min="1" max="${totalPages}" placeholder="Số" onkeydown="if(event.key==='Enter') jumpToUcProductPage(this, '${ucPageParams}', ${totalPages})">
                <button type="button" onclick="jumpToUcProductPage(this.previousElementSibling, '${ucPageParams}', ${totalPages})">Đi &#10140;</button>
            </div>
        </div>
        <script>
            function jumpToUcProductPage(inputEl, extraParams, maxPage) {
                var p = parseInt(inputEl.value, 10);
                if (!p || p < 1) p = 1;
                if (p > maxPage) p = maxPage;
                window.location.href = '?page=' + p + (extraParams || '');
            }
        </script>
    </c:if>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
