<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Cấu Hình Hệ Thống — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="system" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Cấu Hình Tham Số Hệ Thống</h1>
            <p class="page-subtitle">Quản lý tham số vận hành (ngưỡng miễn phí vận chuyển, tỷ lệ tích điểm) và lịch tác vụ tự động</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/system?uc=UC247" class="duna-tab ${activeUc == 'UC247' ? 'active' : ''}">Tham số hệ thống</a>
        <a href="${pageContext.request.contextPath}/system?uc=UC249" class="duna-tab ${activeUc == 'UC249' ? 'active' : ''}">Tác vụ tự động (Jobs)</a>
    </div>

    <div class="duna-card">
        <h3 class="duna-card-title">Cập nhật tham số cấu hình hệ thống</h3>
        <form method="post" action="${pageContext.request.contextPath}/system" class="duna-form-grid">
            <input type="hidden" name="action" value="updateSetting">
            <div class="duna-field">
                <label class="form-label">Khóa cấu hình *</label>
                <input type="text" name="settingKey" class="form-control font-mono" value="FREE_SHIP_THRESHOLD" placeholder="VD: FREE_SHIP_THRESHOLD" required>
            </div>
            <div class="duna-field">
                <label class="form-label">Giá trị mới *</label>
                <input type="text" name="settingValue" class="form-control font-mono" value="499000" placeholder="Giá trị mới" required>
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-primary btn-sm">Lưu cấu hình</button>
            </div>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
