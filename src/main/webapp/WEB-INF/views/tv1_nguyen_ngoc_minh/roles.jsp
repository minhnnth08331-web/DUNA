<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Vai Trò & Phân Quyền RBAC — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="roles" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Vai Trò &amp; Phân Quyền Hệ Thống</h1>
            <p class="page-subtitle">Quản lý 4 nhóm vai trò chuẩn (ADMIN, MANAGER, STAFF, CUSTOMER), gán vai trò tài khoản và kiểm soát truy cập URL RBAC</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/users" class="btn btn-outline btn-sm">Tài khoản hệ thống</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/roles?uc=UC072" class="duna-tab ${activeUc == 'UC001' || activeUc == 'UC072' ? 'active' : ''}">Danh sách vai trò</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC076" class="duna-tab ${activeUc == 'UC076' ? 'active' : ''}">Gán vai trò tài khoản</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC078" class="duna-tab ${activeUc == 'UC078' ? 'active' : ''}">Kiểm soát URL RBAC</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm vai trò, tài khoản hoặc đường dẫn URL..." value="<c:out value='${param.keyword}'/>">
            </div>
            <button type="submit" class="btn btn-outline btn-sm">Tìm kiếm</button>
        </form>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC001' || activeUc == 'UC072'}">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Mã vai trò</th>
                        <th>Tên vai trò</th>
                        <th>Mô tả quyền hạn</th>
                        <th style="text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${resultRows}" var="r">
                        <tr>
                            <td class="font-mono">#${r.role_id}</td>
                            <td><span class="badge ${r.role_code == 'ADMIN' || r.role_code == 'MANAGER' ? 'badge-warning' : 'badge-neutral'}">${r.role_code}</span></td>
                            <td style="font-weight:600;"><c:out value="${r.role_name}"/></td>
                            <td><c:out value="${r.description}"/></td>
                            <td style="text-align:center;white-space:nowrap;">
                                <a href="${pageContext.request.contextPath}/roles?uc=UC076" class="btn btn-outline btn-sm">Gán vai trò cho TK</a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC076'}">
            <div class="duna-card" style="max-width:560px; margin-bottom:16px;">
                <h4 class="duna-card-title">Gán / Đổi Vai trò cho Tài khoản</h4>
                <form method="post" action="${pageContext.request.contextPath}/roles" class="duna-form-grid">
                    <input type="hidden" name="action" value="assignUserRole">
                    <div class="duna-field">
                        <label class="form-label">Tài khoản nhân sự / người dùng</label>
                        <select name="userId" class="form-control">
                            <c:forEach items="${usersList}" var="ul"><option value="${ul.user_id}">#${ul.user_id} ${ul.full_name} (${ul.role_code})</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Vai trò mới</label>
                        <select name="roleId" class="form-control">
                            <c:forEach items="${roles}" var="rl"><option value="${rl.role_id}">${rl.role_code} — ${rl.role_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">Cập nhật vai trò TK</button>
                    </div>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:otherwise>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
