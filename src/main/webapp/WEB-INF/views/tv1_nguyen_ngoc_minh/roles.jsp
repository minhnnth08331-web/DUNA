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
            <p class="page-subtitle">Quản lý nhóm vai trò nhân sự, danh mục chức năng, ma trận phân quyền và kiểm soát truy cập URL RBAC</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/users" class="btn btn-outline btn-sm">Tài khoản hệ thống</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/roles?uc=UC072" class="duna-tab ${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' || activeUc == 'UC072' || activeUc == 'UC073' || activeUc == 'UC074' ? 'active' : ''}">Danh sách vai trò</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC075" class="duna-tab ${activeUc == 'UC004' || activeUc == 'UC075' ? 'active' : ''}">Danh mục quyền hạn</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC076&roleId=${selectedRoleId > 0 ? selectedRoleId : 1}" class="duna-tab ${activeUc == 'UC008' || activeUc == 'UC076' || activeUc == 'UC077' ? 'active' : ''}">Ma trận &amp; Gán quyền</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC078" class="duna-tab ${activeUc == 'UC078' ? 'active' : ''}">Kiểm soát URL RBAC</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm vai trò, quyền hạn hoặc đường dẫn URL..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-outline btn-sm">Tìm kiếm</button>
        </form>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/roles?view=add" class="btn btn-primary btn-sm">+ Thêm vai trò</a>
        </div>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' || activeUc == 'UC072' || activeUc == 'UC073' || activeUc == 'UC074'}">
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
                                <button type="button" class="btn btn-outline btn-sm"
                                        onclick="openEditRoleModal('${r.role_id}', '${r.role_code}', '${r.role_name}', '${r.description}')">
                                    Sửa vai trò
                                </button>
                                <a href="${pageContext.request.contextPath}/roles?uc=UC076&roleId=${r.role_id}" class="btn btn-ghost btn-sm">Cấu hình quyền</a>
                                <c:if test="${r.role_code != 'ADMIN' && r.role_code != 'MANAGER' && r.role_code != 'STAFF' && r.role_code != 'CUSTOMER'}">
                                    <form method="post" action="${pageContext.request.contextPath}/roles" style="display:inline;" onsubmit="return confirm('Xóa vai trò chưa sử dụng này?');">
                                        <input type="hidden" name="action" value="deleteRole">
                                        <input type="hidden" name="roleId" value="${r.role_id}">
                                        <button type="submit" class="btn btn-ghost btn-sm" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC004' || activeUc == 'UC075'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Thêm quyền hạn chức năng mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/roles" class="duna-form-grid">
                    <input type="hidden" name="action" value="createPermission">
                    <div class="duna-field">
                        <label class="form-label">Mã quyền *</label>
                        <input type="text" name="permissionCode" class="form-control" placeholder="VD: REPORT_EXPORT" required>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tên quyền hạn chi tiết *</label>
                        <input type="text" name="permissionName" class="form-control" placeholder="Mô tả quyền hạn..." required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Module *</label>
                        <input type="text" name="moduleName" class="form-control" value="M16" placeholder="Module (M01..M17)" required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm quyền mới</button>
                    </div>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:when test="${activeUc == 'UC008' || activeUc == 'UC076' || activeUc == 'UC077'}">
            <div class="duna-section-grid">
                <div class="duna-card">
                    <h4 class="duna-card-title">Cấp quyền chức năng cho Vai trò</h4>
                    <form method="post" action="${pageContext.request.contextPath}/roles">
                        <input type="hidden" name="action" value="grant">
                        <div class="duna-field">
                            <label class="form-label">Vai trò</label>
                            <select name="roleId" class="form-control">
                                <c:forEach items="${roles}" var="rl"><option value="${rl.role_id}" ${selectedRoleId == rl.role_id ? 'selected' : ''}>${rl.role_code} — ${rl.role_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Quyền hạn chức năng</label>
                            <select name="permissionId" class="form-control">
                                <c:forEach items="${permissions}" var="pm"><option value="${pm.permission_id}">[${pm.module_name}] ${pm.permission_code} — ${pm.permission_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-primary btn-sm">+ Cấp quyền</button>
                        </div>
                    </form>
                </div>
                <div class="duna-card">
                    <h4 class="duna-card-title">Gán / Đổi Vai trò cho Tài khoản</h4>
                    <form method="post" action="${pageContext.request.contextPath}/roles">
                        <input type="hidden" name="action" value="assignUserRole">
                        <div class="duna-field">
                            <label class="form-label">Tài khoản nhân sự</label>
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
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-secondary btn-sm">Cập nhật vai trò TK</button>
                        </div>
                    </form>
                </div>
            </div>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form">
                    <input type="hidden" name="uc" value="UC076">
                    <label style="font-size:13px;font-weight:600;margin:0;">Xem ma trận quyền của Vai trò:</label>
                    <select name="roleId" class="form-control" style="min-width:240px;" onchange="this.form.submit()">
                        <c:forEach items="${roles}" var="rl"><option value="${rl.role_id}" ${selectedRoleId == rl.role_id ? 'selected' : ''}>${rl.role_code} — ${rl.role_name}</option></c:forEach>
                    </select>
                </form>
            </div>
            <div class="table-wrap">
                <table class="data-table">
                    <thead><tr><th>Vai trò</th><th>Module</th><th>Mã quyền</th><th>Tên quyền</th><th style="text-align:center;">Thu hồi</th></tr></thead>
                    <tbody>
                    <c:forEach items="${resultRows}" var="m">
                        <tr>
                            <td><span class="badge badge-neutral">${m.role_name}</span></td>
                            <td><code>${m.module_name}</code></td>
                            <td class="font-mono">${m.permission_code}</td>
                            <td><c:out value="${m.permission_name}"/></td>
                            <td style="text-align:center;">
                                <form method="post" action="${pageContext.request.contextPath}/roles" style="display:inline;">
                                    <input type="hidden" name="action" value="revoke">
                                    <input type="hidden" name="roleId" value="${m.role_id}">
                                    <input type="hidden" name="permissionId" value="${m.permission_id}">
                                    <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Thu hồi</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty resultRows}">
                        <tr><td colspan="5" style="text-align:center;color:var(--muted);padding:20px;">Vai trò này chưa được cấp quyền nào.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:when>
        <c:otherwise>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<div class="modal-bg" id="modalEditRole">
    <div class="modal-box" style="max-width:480px;">
        <button type="button" class="close-btn" onclick="document.getElementById('modalEditRole').classList.remove('open')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật Vai trò (<span id="erCodeLabel"></span>)</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/roles">
            <input type="hidden" name="action" value="updateRole">
            <input type="hidden" name="roleId" id="erRoleId">
            <div class="modal-body">
                <div class="form-group"><label class="form-label">Tên vai trò mới *</label><input type="text" name="roleName" id="erRoleName" class="form-control" required></div>
                <div class="form-group"><label class="form-label">Mô tả quyền hạn</label><textarea name="description" id="erRoleDesc" class="form-control" rows="3"></textarea></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="document.getElementById('modalEditRole').classList.remove('open')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu cập nhật</button>
            </div>
        </form>
    </div>
</div>
<script>
function openEditRoleModal(id, code, name, desc) {
    document.getElementById('erRoleId').value = id;
    document.getElementById('erCodeLabel').textContent = code || '';
    document.getElementById('erRoleName').value = name || '';
    document.getElementById('erRoleDesc').value = desc || '';
    document.getElementById('modalEditRole').classList.add('open');
}
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
