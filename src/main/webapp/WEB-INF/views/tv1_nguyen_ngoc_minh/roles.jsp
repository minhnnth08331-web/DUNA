<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Vai Trò & Phân Quyền RBAC — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="roles" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${param.msg == 'role_created'}">
        <div class="alert alert-success">Đã tạo vai trò mới và cấu hình phân quyền thành công vào CSDL <b>DUNA_MensWear</b>.</div>
    </c:if>
    <div class="page-header">
        <div>
            <h1 class="page-title">Vai Trò &amp; Phân Quyền Hệ Thống</h1>
            <p class="page-subtitle">Quản lý nhóm vai trò nhân sự, danh mục chức năng và ma trận phân quyền truy cập</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/users" class="btn btn-outline btn-sm">Tài khoản hệ thống</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/roles?uc=UC001" class="duna-tab ${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' ? 'active' : ''}">Danh sách vai trò</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC004" class="duna-tab ${activeUc == 'UC004' ? 'active' : ''}">Danh mục quyền hạn</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC008&roleId=1" class="duna-tab ${activeUc == 'UC008' ? 'active' : ''}">Ma trận phân quyền</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm vai trò hoặc quyền hạn..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-outline btn-sm">Tìm kiếm</button>
        </form>
        <div class="action-buttons" style="display:flex; gap:8px; align-items:center;">
            <a href="${pageContext.request.contextPath}/roles?view=add" class="btn btn-primary btn-sm">+ Thêm vai trò</a>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
