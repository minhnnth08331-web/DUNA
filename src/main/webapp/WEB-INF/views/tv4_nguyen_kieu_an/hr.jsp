<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Quản Lý Ca Làm Việc & Chấm Công — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="hr-shift" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Ca Làm Việc &amp; Chấm Công</h1>
            <p class="page-subtitle">Quản lý danh sách nhân viên, phòng ban, chức vụ, lịch phân ca và chấm công hàng ngày</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/EmployeeManagementServlet" class="btn btn-outline btn-sm">Hồ sơ Nhân sự chính</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/hr?uc=UC221" class="duna-tab ${activeUc == 'UC221' || activeUc == 'UC222' ? 'active' : ''}">Nhân viên</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC224" class="duna-tab ${activeUc == 'UC224' ? 'active' : ''}">Phòng ban &amp; Chức vụ</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC227" class="duna-tab ${activeUc == 'UC227' ? 'active' : ''}">Lịch phân ca</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC230" class="duna-tab ${activeUc == 'UC230' ? 'active' : ''}">Bảng chấm công</a>
    </div>

    <div class="duna-card">
        <h3 class="duna-card-title">Thêm nhân viên mới</h3>
        <form method="post" action="${pageContext.request.contextPath}/hr" class="duna-form-grid">
            <input type="hidden" name="action" value="addEmployee">
            <div class="duna-field">
                <label class="form-label">Mã NV *</label>
                <input type="text" name="employeeCode" class="form-control" placeholder="VD: NV050" required>
            </div>
            <div class="duna-field">
                <label class="form-label">Họ tên nhân viên *</label>
                <input type="text" name="fullName" class="form-control" placeholder="Nguyễn Văn A" required>
            </div>
            <div class="duna-field">
                <label class="form-label">Số điện thoại *</label>
                <input type="text" name="phone" class="form-control" placeholder="09xxxxxxxx" required>
            </div>
            <div class="duna-field">
                <label class="form-label">Email nội bộ</label>
                <input type="email" name="email" class="form-control" placeholder="nv@duna.vn">
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-primary btn-sm">+ Thêm nhân viên mới</button>
            </div>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
