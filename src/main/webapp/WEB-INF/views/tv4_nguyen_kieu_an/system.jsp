<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Cấu Hình Hệ Thống — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="system" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Cấu Hình Tham Số Hệ Thống</h1>
            <p class="page-subtitle">Quản lý tham số vận hành (Thuế VAT, ngưỡng miễn phí vận chuyển) và lịch tác vụ tự động</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/system?uc=UC247" class="btn ${activeUc == 'UC247' ? 'btn-primary' : 'btn-outline'} btn-sm">Tham số hệ thống</a>
        <a href="${pageContext.request.contextPath}/system?uc=UC249" class="btn ${activeUc == 'UC249' ? 'btn-primary' : 'btn-outline'} btn-sm">Tác vụ tự động (Jobs)</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/system" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="updateSetting">
            <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Khóa cấu hình:</label>
            <input type="text" name="settingKey" class="form-control" style="max-width:220px;" value="VAT_RATE" placeholder="VD: VAT_RATE" required>
            <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Giá trị:</label>
            <input type="text" name="settingValue" class="form-control" style="max-width:200px;" value="8" placeholder="Giá trị mới" required>
            <button type="submit" class="btn btn-primary btn-sm">Lưu cấu hình</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
