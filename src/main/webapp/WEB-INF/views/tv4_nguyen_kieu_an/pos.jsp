<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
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

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/pos?uc=UC216" class="duna-tab ${activeUc == 'UC216' ? 'active' : ''}">Tra cứu SKU / Barcode</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC213" class="duna-tab ${activeUc == 'UC213' ? 'active' : ''}">Danh sách cửa hàng</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC219" class="duna-tab ${activeUc == 'UC219' ? 'active' : ''}">Doanh thu ca hiện tại</a>
        <a href="${pageContext.request.contextPath}/pos?uc=UC220" class="duna-tab ${activeUc == 'UC220' ? 'active' : ''}">Lịch sử đóng mở ca</a>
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

    <div class="duna-card">
        <h3 class="duna-card-title">Mở ca bán hàng mới tại cửa hàng</h3>
        <form method="post" action="${pageContext.request.contextPath}/pos" class="duna-form-grid">
            <input type="hidden" name="action" value="openSession">
            <div class="duna-field">
                <label class="form-label">Cửa hàng</label>
                <select name="storeId" class="form-control">
                    <c:forEach items="${stores}" var="st">
                        <option value="${st.store_id}">${st.store_name}</option>
                    </c:forEach>
                </select>
            </div>
            <div class="duna-field">
                <label class="form-label">Tiền đầu ca (VNĐ)</label>
                <input type="number" name="openingCash" class="form-control font-mono" value="2000000" min="0" step="10000" placeholder="Tiền đầu ca">
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-secondary btn-sm">Mở ca bán hàng</button>
            </div>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
