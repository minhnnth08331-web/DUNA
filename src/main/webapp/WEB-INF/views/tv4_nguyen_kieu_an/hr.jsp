<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/hr?uc=UC221" class="btn ${activeUc == 'UC221' || activeUc == 'UC222' ? 'btn-primary' : 'btn-outline'} btn-sm">Nhân viên</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC224" class="btn ${activeUc == 'UC224' ? 'btn-primary' : 'btn-outline'} btn-sm">Phòng ban &amp; Chức vụ</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC227" class="btn ${activeUc == 'UC227' ? 'btn-primary' : 'btn-outline'} btn-sm">Lịch phân ca</a>
        <a href="${pageContext.request.contextPath}/hr?uc=UC230" class="btn ${activeUc == 'UC230' ? 'btn-primary' : 'btn-outline'} btn-sm">Bảng chấm công</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/hr" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addEmployee">
            <input type="text" name="employeeCode" class="form-control" style="max-width:115px;" placeholder="Mã NV" required>
            <input type="text" name="fullName" class="form-control" style="max-width:210px;" placeholder="Họ tên nhân viên" required>
            <input type="text" name="phone" class="form-control" style="max-width:140px;" placeholder="Số điện thoại" required>
            <input type="email" name="email" class="form-control" style="max-width:210px;" placeholder="Email nội bộ">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm nhân viên mới</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
