<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Cửa Hàng & Ca POS — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="store-pos" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Cửa Hàng &amp; Ca Thu Ngân POS</h1>
            <p class="page-subtitle">Quản lý danh sách chi nhánh bán lẻ, mở/đóng ca thu ngân, tra cứu barcode và đối soát doanh thu ca</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/OrderServlet?view=sell" class="btn btn-primary btn-sm">Mở Quầy Bán Hàng POS</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/pos?uc=UC216" class="btn ${activeUc == 'UC216' ? 'btn-primary' : 'btn-outline'} btn-sm">Tra cứu SKU / Barcode</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC213" class="btn ${activeUc == 'UC213' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách cửa hàng</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC219" class="btn ${activeUc == 'UC219' ? 'btn-primary' : 'btn-outline'} btn-sm">Doanh thu ca hiện tại</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC220" class="btn ${activeUc == 'UC220' ? 'btn-primary' : 'btn-outline'} btn-sm">Lịch sử đóng mở ca</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/pos" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="UC216">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Quét barcode (8936...), SKU (SP001...) hoặc gõ tên sản phẩm..." value="${param.keyword}" autofocus>
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tra cứu nhanh</button>
        </form>
    </div>

    <div class="toolbar-section" style="margin-top:12px;">
        <form method="post" action="${pageContext.request.contextPath}/pos" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="openSession">
            <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Cửa hàng:</label>
            <select name="storeId" class="form-control" style="max-width:220px;">
                <c:forEach items="${stores}" var="st">
                    <option value="${st.store_id}">${st.store_name}</option>
                </c:forEach>
            </select>
            <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Tiền đầu ca (đ):</label>
            <input type="number" name="openingCash" class="form-control" style="max-width:170px;" value="2000000" placeholder="Tiền đầu ca">
            <button type="submit" class="btn btn-secondary btn-sm">Mở ca bán hàng</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
