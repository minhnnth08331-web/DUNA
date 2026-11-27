<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Đợt Giảm Giá & Khuyến Mãi — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="campaigns" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Đợt Giảm Giá &amp; Khuyến Mãi</h1>
            <p class="page-subtitle">Quản lý phiếu giảm giá, thống kê hiệu quả ưu đãi, chương trình khuyến mãi &amp; Flash Sale DUNA</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/VoucherServlet" class="btn btn-outline btn-sm">Quản lý Voucher chính</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/promotions?uc=UC158" class="btn ${activeUc == 'UC158' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách Voucher</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC164" class="btn ${activeUc == 'UC164' ? 'btn-primary' : 'btn-outline'} btn-sm">Thống kê hiệu quả</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC165" class="btn ${activeUc == 'UC165' ? 'btn-primary' : 'btn-outline'} btn-sm">Chương trình khuyến mãi</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC169" class="btn ${activeUc == 'UC169' ? 'btn-primary' : 'btn-outline'} btn-sm">Đợt Flash Sale</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/promotions" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createVoucher">
            <input type="text" name="voucherCode" class="form-control" style="max-width:145px;" placeholder="Mã Voucher (DUNA20)" required>
            <input type="text" name="voucherName" class="form-control" style="max-width:230px;" placeholder="Tên chương trình ưu đãi" required>
            <select name="discountType" class="form-control" style="max-width:140px;">
                <option value="PERCENT">Phần trăm (%)</option>
                <option value="FIXED">Số tiền (đ)</option>
            </select>
            <input type="number" name="discountValue" class="form-control" style="max-width:110px;" value="10" placeholder="Giá trị">
            <input type="number" name="minOrderValue" class="form-control" style="max-width:140px;" value="400000" placeholder="Đơn tối thiểu">
            <button type="submit" class="btn btn-primary btn-sm">+ Tạo Voucher mới</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
