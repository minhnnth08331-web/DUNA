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
            <p class="page-subtitle">Quản lý nhóm vai trò nhân sự, danh mục chức năng (UC075), ma trận phân quyền và kiểm soát URL RBAC (UC078)</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/users" class="btn btn-outline btn-sm">Tài khoản hệ thống</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/roles?uc=UC072" class="duna-tab ${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' || activeUc == 'UC072' || activeUc == 'UC073' || activeUc == 'UC074' ? 'active' : ''}">Danh sách vai trò</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC075" class="duna-tab ${activeUc == 'UC004' || activeUc == 'UC075' ? 'active' : ''}">Danh mục quyền hạn (UC075)</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC008&roleId=1" class="duna-tab ${activeUc == 'UC008' ? 'active' : ''}">Ma trận phân quyền</a>
        <a href="${pageContext.request.contextPath}/roles?uc=UC078" class="duna-tab ${activeUc == 'UC078' ? 'active' : ''}">Kiểm soát URL (RBAC - UC078)</a>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/roles" class="filter-form">
            <input type="hidden" name="uc" value="${activeUc}">
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm vai trò, quyền hạn hoặc đường dẫn URL..." value="${param.keyword}">
            </div>
            <button type="submit" class="btn btn-outline btn-sm">Tìm kiếm</button>
        </form>
        <div class="action-buttons" style="display:flex; gap:8px; align-items:center;">
            <a href="${pageContext.request.contextPath}/roles?view=add" class="btn btn-primary btn-sm">+ Thêm vai trò</a>
        </div>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC001' || activeUc == 'UC002' || activeUc == 'UC003' || activeUc == 'UC072' || activeUc == 'UC073' || activeUc == 'UC074'}">
            <div class="table-wrap" style="margin-top:12px;">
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
                                    Sửa vai trò (UC074)
                                </button>
                                <a href="${pageContext.request.contextPath}/roles?uc=UC008&roleId=${r.role_id}" class="btn btn-ghost btn-sm">Xem ma trận</a>
                            </td>
                        </tr>
                    </c:forEach>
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
        <div class="modal-header"><h3 class="modal-title">Cập nhật Vai trò (<span id="erCodeLabel"></span>) — UC074</h3></div>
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
