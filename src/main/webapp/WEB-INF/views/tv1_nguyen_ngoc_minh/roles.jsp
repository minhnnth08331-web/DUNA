<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Vai Trò & Phân Quyền RBAC — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="roles" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Vai Trò &amp; Phân Quyền Hệ Thống</h1>
            <p class="page-subtitle">Quản lý nhóm vai trò nhân sự, danh mục chức năng và ma trận phân quyền truy cập</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/users" class="btn btn-outline btn-sm">Tài khoản hệ thống</a>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/roles?uc=UC001" class="btn ${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách vai trò</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC004" class="btn ${activeUc == 'UC004' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh mục quyền hạn</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC008&roleId=1" class="btn ${activeUc == 'UC008' ? 'btn-primary' : 'btn-outline'} btn-sm">Ma trận phân quyền</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form" style="width:100%;">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm vai trò hoặc quyền hạn..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
        </form>
    </div>

    <div class="toolbar-section" style="margin-top:12px;">
        <form method="post" action="${pageContext.request.contextPath}/roles" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="createRole">
            <input type="text" name="roleCode" class="form-control" style="max-width:170px;" placeholder="Mã vai trò (VD: WAREHOUSE)" required>
            <input type="text" name="roleName" class="form-control" style="max-width:220px;" placeholder="Tên vai trò" required>
            <input type="text" name="description" class="form-control" style="max-width:280px;" placeholder="Mô tả phạm vi quyền">
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm vai trò</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
