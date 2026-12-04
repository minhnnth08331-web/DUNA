<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="Quản lý Tài khoản &amp; Bảo mật — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="users" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${param.msg == 'created'}"><div class="alert alert-success">Đã tạo mới tài khoản &amp; hồ sơ khách hàng liên kết 1:1 thành công.</div></c:if>
    <c:if test="${param.msg == 'weak_password'}"><div class="alert alert-danger">Mật khẩu phải tối thiểu 6 ký tự và chứa cả chữ cái lẫn chữ số!</div></c:if>
    <c:if test="${param.msg == 'invalid_phone'}"><div class="alert alert-danger">Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (03, 05, 07, 08, 09).</div></c:if>
    <c:if test="${param.msg == 'duplicate_user'}"><div class="alert alert-danger">Email hoặc số điện thoại đã tồn tại trên hệ thống.</div></c:if>
    <c:if test="${param.msg == 'has_orders'}"><div class="alert alert-warning">Không thể xóa tài khoản đã phát sinh đơn hàng hoặc hồ sơ nhân sự. Hãy dùng nút Khóa TK để giữ toàn vẹn dữ liệu!</div></c:if>
    <c:if test="${param.msg == 'token'}"><div class="alert alert-success">Đã tạo Token đặt lại mật khẩu: <code>${param.token}</code> (hiệu lực 30 phút).</div></c:if>

    <div class="page-header">
        <div>
            <h1 class="page-title">Quản lý Tài khoản &amp; Bảo mật</h1>
            <p class="page-subtitle">Trung tâm quản lý tài khoản đăng nhập, bảo mật mật khẩu, sổ địa chỉ giao hàng &amp; nhật ký kiểm toán hệ thống</p>
        </div>
        <div class="action-buttons">
            <button type="button" class="btn btn-primary btn-sm" onclick="openModal('modalCreateUser')">+ Tạo Tài khoản</button>
            <a href="${pageContext.request.contextPath}/CustomerServlet" class="btn btn-outline btn-sm">Hồ sơ Khách hàng</a>
            <a href="${pageContext.request.contextPath}/EmployeeManagementServlet" class="btn btn-outline btn-sm">Hồ sơ Nhân sự</a>
        </div>
    </div>

    <!-- KPI tổng quan tài khoản -->
    <div class="kpi-grid" style="margin-bottom: 16px;">
        <div class="stat-card">
            <div class="stat-label">Tổng tài khoản đăng nhập</div>
            <div class="stat-value">${not empty userStats.totalUsers ? userStats.totalUsers : 0}</div>
            <div class="stat-sub">Admin, Quản lý, Nhân viên &amp; Khách hàng</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Quản trị &amp; Nhân sự nội bộ</div>
            <div class="stat-value">${(not empty userStats.adminMgrCount ? userStats.adminMgrCount : 0) + (not empty userStats.staffCount ? userStats.staffCount : 0)}</div>
            <div class="stat-sub">${userStats.adminMgrCount} Quản lý/Admin • ${userStats.staffCount} Thu ngân POS</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Tài khoản Khách hàng</div>
            <div class="stat-value">${not empty userStats.customerCount ? userStats.customerCount : 0}</div>
            <div class="stat-sub">Liên kết 1:1 với 600 hồ sơ CRM</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Tài khoản đang khóa</div>
            <div class="stat-value" style="color:var(--negative);">${not empty userStats.lockedCount ? userStats.lockedCount : 0}</div>
            <div class="stat-sub">Tự khóa khi sai mật khẩu 5 lần hoặc khóa thủ công</div>
        </div>
    </div>

    <!-- Thanh chuyển Tab -->
    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/users?uc=UC084"
           class="duna-tab ${activeUc == 'UC010' || activeUc == 'UC011' || activeUc == 'UC012' || activeUc == 'UC071' || activeUc == 'UC076' || activeUc == 'UC077' || activeUc == 'UC084' || activeUc == 'UC085' || activeUc == 'UC086' || activeUc == 'UC087' || activeUc == 'UC088' ? 'active' : ''}">
            Danh sách Tài khoản
        </a>
        <a href="${pageContext.request.contextPath}/users?uc=UC064"
           class="duna-tab ${activeUc == 'UC064' || activeUc == 'UC065' || activeUc == 'UC066' || activeUc == 'UC067' ? 'active' : ''}">
            Xác thực &amp; Phiên đăng nhập
        </a>
        <a href="${pageContext.request.contextPath}/users?uc=UC079"
           class="duna-tab ${activeUc == 'UC021' || activeUc == 'UC079' || activeUc == 'UC080' || activeUc == 'UC081' || activeUc == 'UC082' || activeUc == 'UC083' ? 'active' : ''}">
            Sổ địa chỉ nhận hàng
        </a>
        <a href="${pageContext.request.contextPath}/users?uc=UC014"
           class="duna-tab ${activeUc == 'UC014' ? 'active' : ''}">
            Lịch sử Đăng nhập
        </a>
        <a href="${pageContext.request.contextPath}/users?uc=UC015&onlyFailed=1"
           class="duna-tab ${activeUc == 'UC015' ? 'active' : ''}">
            Cảnh báo Đăng nhập sai
        </a>
        <a href="${pageContext.request.contextPath}/users?uc=UC025"
           class="duna-tab ${activeUc == 'UC025' ? 'active' : ''}">
            Nhật ký Kiểm toán (Audit Logs)
        </a>
    </div>

    <!-- Thanh lọc riêng theo từng Tab -->
    <c:choose>
        <c:when test="${activeUc == 'UC064' || activeUc == 'UC065' || activeUc == 'UC066' || activeUc == 'UC067'}"></c:when>
        <c:when test="${activeUc == 'UC021' || activeUc == 'UC079' || activeUc == 'UC080' || activeUc == 'UC081' || activeUc == 'UC082' || activeUc == 'UC083'}">
            <div class="toolbar-section" style="margin-bottom:14px;">
                <form method="get" action="${pageContext.request.contextPath}/users" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC079">
                    <label style="font-size:12.5px;font-weight:600;color:var(--muted);">Lọc theo Mã TK:</label>
                    <input type="number" name="userId" class="form-control" style="max-width:140px;" value="${selectedUserId > 0 ? selectedUserId : ''}" placeholder="Tất cả TK">
                    <button type="submit" class="btn btn-primary btn-sm">Xem Sổ địa chỉ</button>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="openAddAddress(${selectedUserId > 0 ? selectedUserId : 4})">+ Thêm địa chỉ mới</button>
                </form>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC014' || activeUc == 'UC015'}">
            <div class="toolbar-section" style="margin-bottom:14px;">
                <form method="get" action="${pageContext.request.contextPath}/users" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="${activeUc}">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm theo email đăng nhập hoặc họ tên..." value="${keyword}">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tra cứu lịch sử</button>
                </form>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC025'}">
            <div class="toolbar-section" style="margin-bottom:14px;">
                <form method="get" action="${pageContext.request.contextPath}/users" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC025">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Lọc hành động (HR_LOCK, RESET_PASSWORD...) hoặc tên người thao tác..." value="${keyword}">
                    </div>
                    <input type="date" name="fromDate" class="form-control" style="max-width:155px;" value="${fromDate}">
                    <input type="date" name="toDate" class="form-control" style="max-width:155px;" value="${toDate}">
                    <button type="submit" class="btn btn-primary btn-sm">Lọc Audit Logs</button>
                </form>
            </div>
        </c:when>
        <c:otherwise>
            <div class="toolbar-section" style="margin-bottom:14px;">
                <form method="get" action="${pageContext.request.contextPath}/users" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC012">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm Email, SĐT, Họ tên hoặc Mã KH/NV (VD: admin, QL001, KH000600)..." value="${keyword}">
                    </div>
                    <select name="roleCode" class="form-control" style="width:auto;min-width:170px;">
                        <option value="" ${empty roleCode ? 'selected' : ''}>— Tất cả vai trò —</option>
                        <option value="ADMIN" ${roleCode == 'ADMIN' ? 'selected' : ''}>ADMIN (Quản trị)</option>
                        <option value="MANAGER" ${roleCode == 'MANAGER' ? 'selected' : ''}>MANAGER (Quản lý)</option>
                        <option value="STAFF" ${roleCode == 'STAFF' ? 'selected' : ''}>STAFF (Nhân viên POS)</option>
                        <option value="CUSTOMER" ${roleCode == 'CUSTOMER' ? 'selected' : ''}>CUSTOMER (Khách hàng)</option>
                    </select>
                    <select name="status" class="form-control" style="width:auto;min-width:155px;">
                        <option value="" ${empty statusFilter ? 'selected' : ''}>— Tất cả trạng thái —</option>
                        <option value="ACTIVE" ${statusFilter == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động (ACTIVE)</option>
                        <option value="LOCKED" ${statusFilter == 'LOCKED' ? 'selected' : ''}>Đã khóa (LOCKED)</option>
                    </select>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm &amp; Lọc</button>
                    <a href="${pageContext.request.contextPath}/users?uc=UC010" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>
        </c:otherwise>
    </c:choose>

    <!-- Nội dung chính từng Tab -->
    <c:choose>
        <c:when test="${activeUc == 'UC064' || activeUc == 'UC065' || activeUc == 'UC066' || activeUc == 'UC067'}">
            <c:if test="${not empty authFlashResult}">
                <div class="alert ${fn:startsWith(authFlashResult, 'OK|') ? 'alert-success' : 'alert-danger'}" style="margin-bottom:14px;">
                    <c:out value="${fn:substringAfter(authFlashResult, '|')}"/>
                </div>
            </c:if>
            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title">Kiểm thử Đăng nhập SHA-256</h3>
                    <p class="duna-card-sub">Kiểm tra Email/SĐT + mật khẩu băm SHA-256 trực tiếp trên DB mà không làm mất phiên hiện tại.</p>
                    <form method="post" action="${pageContext.request.contextPath}/users">
                        <input type="hidden" name="action" value="verifyAuthLogin">
                        <div class="duna-field">
                            <label class="form-label">Email hoặc SĐT</label>
                            <input type="text" name="loginId" class="form-control" value="admin@duna.vn" placeholder="Email hoặc SĐT" required>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Mật khẩu kiểm thử</label>
                            <input type="password" name="password" class="form-control" placeholder="VD: Admin123" required>
                        </div>
                        <label class="duna-inline-check"><input type="checkbox" name="rememberMe" value="1"> Ghi nhớ Cookie đăng nhập</label>
                        <div class="duna-form-actions" style="justify-content:flex-start;">
                            <button type="submit" class="btn btn-primary btn-sm">Kiểm tra xác thực</button>
                            <a href="${pageContext.request.contextPath}/login.jsp" class="btn btn-outline btn-sm">Mở trang Đăng nhập</a>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title">Kiểm tra Trạng thái Hoạt động / Khóa</h3>
                    <p class="duna-card-sub">Chọn tài khoản để xem trạng thái khi đăng nhập và khóa hoặc mở khóa tức thì.</p>
                    <form method="get" action="${pageContext.request.contextPath}/users">
                        <input type="hidden" name="uc" value="UC065">
                        <div class="duna-field">
                            <label class="form-label">Chọn tài khoản</label>
                            <select name="checkUserId" class="form-control">
                                <c:forEach items="${authTestUsers}" var="au">
                                    <option value="${au.user_id}" ${param.checkUserId == au.user_id ? 'selected' : ''}>#${au.user_id} — ${au.full_name} (${au.email}) [${au.status}]</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="duna-form-actions" style="justify-content:flex-start;">
                            <button type="submit" class="btn btn-primary btn-sm">Kiểm tra trạng thái</button>
                        </div>
                    </form>
                    <c:if test="${not empty checkedProfile}">
                        <div style="margin-top:12px;padding:10px 12px;border:1px solid var(--border);border-radius:8px;background:var(--raised);font-size:13px;">
                            <div><strong><c:out value="${checkedProfile.full_name}"/></strong> (<c:out value="${checkedProfile.email}"/>)</div>
                            <div style="margin-top:6px;display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
                                <span>Vai trò: <span class="badge badge-neutral">${checkedProfile.role_code}</span></span>
                                <span>Trạng thái:
                                    <span class="badge ${checkedProfile.status == 'ACTIVE' ? 'badge-success' : 'badge-danger'}">
                                        ${checkedProfile.status == 'ACTIVE' ? 'ACTIVE (Cho phép đăng nhập)' : 'LOCKED (Bị chặn đăng nhập)'}
                                    </span>
                                </span>
                                <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;">
                                    <input type="hidden" name="action" value="toggleStatus">
                                    <input type="hidden" name="returnUc" value="UC065&checkUserId=${checkedProfile.user_id}">
                                    <input type="hidden" name="userId" value="${checkedProfile.user_id}">
                                    <button type="submit" class="btn btn-outline btn-xs">${checkedProfile.status == 'ACTIVE' ? 'Khóa tài khoản' : 'Mở khóa'}</button>
                                </form>
                            </div>
                        </div>
                    </c:if>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title">Cookie Ghi nhớ &amp; Đăng xuất Phiên</h3>
                    <div style="font-size:12.5px;color:var(--muted);line-height:1.7;margin-bottom:10px;">
                        <div>Phiên hiện tại: <strong>${sessionScope.tenNV != null ? sessionScope.tenNV : 'Admin'}</strong> (<span class="badge badge-neutral">${sessionScope.role}</span>)</div>
                        <div>Cookie <code>yn_user</code> (HttpOnly): <code>${not empty rememberCookieVal ? rememberCookieVal : 'Chưa lưu'}</code></div>
                    </div>
                    <form method="post" action="${pageContext.request.contextPath}/users">
                        <input type="hidden" name="action" value="setRememberCookie">
                        <div class="duna-field">
                            <label class="form-label">Email ghi nhớ Cookie</label>
                            <input type="text" name="rememberEmail" class="form-control" value="${not empty rememberCookieVal ? rememberCookieVal : 'admin@duna.vn'}" placeholder="Email ghi nhớ Cookie">
                        </div>
                        <div class="duna-form-actions" style="justify-content:flex-start;">
                            <button type="submit" class="btn btn-secondary btn-sm">Lưu Cookie</button>
                            <button type="submit" name="clearCookie" value="1" class="btn btn-outline btn-sm">Xóa Cookie</button>
                            <a href="${pageContext.request.contextPath}/LogoutServlet" class="btn btn-outline btn-sm" style="color:var(--negative);border-color:var(--negative);" onclick="return confirm('Đăng xuất và hủy bỏ Session hiện tại?');">Đăng xuất</a>
                        </div>
                    </form>
                </div>
            </div>
        </c:when>
        <c:when test="${activeUc == 'UC021' || activeUc == 'UC079' || activeUc == 'UC080' || activeUc == 'UC081' || activeUc == 'UC082' || activeUc == 'UC083'}">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Chủ tài khoản</th>
                        <th>Người nhận</th>
                        <th>SĐT nhận</th>
                        <th>Địa chỉ chi tiết</th>
                        <th>Phường/Xã — Tỉnh/TP</th>
                        <th>Loại</th>
                        <th style="text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${resultRows}" var="a">
                        <tr>
                            <td>#${a.address_id}</td>
                            <td><code>#${a.user_id}</code> ${a.full_name}</td>
                            <td style="font-weight:600;">${a.receiver_name}</td>
                            <td>${a.receiver_phone}</td>
                            <td>${a.address_line}</td>
                            <td>${not empty a.ward_name ? a.ward_name : ''} ${not empty a.province_name ? '— '.concat(a.province_name) : ''}</td>
                            <td><span class="badge ${a.is_default == 'Mặc định' ? 'badge-success' : 'badge-neutral'}">${a.is_default}</span></td>
                            <td style="text-align:center;white-space:nowrap;">
                                <button type="button" class="btn btn-outline btn-sm" style="height:26px;padding:0 8px;"
                                        onclick="openEditAddress('${a.address_id}', '${a.user_id}', '${a.receiver_name}', '${a.receiver_phone}', '${a.address_line}')">Sửa</button>
                                <c:if test="${a.is_default != 'Mặc định'}">
                                    <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;">
                                        <input type="hidden" name="action" value="setDefaultAddress">
                                        <input type="hidden" name="userId" value="${a.user_id}">
                                        <input type="hidden" name="addressId" value="${a.address_id}">
                                        <button type="submit" class="btn btn-outline btn-sm" style="height:26px;padding:0 8px;">Đặt mặc định</button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;" onsubmit="return confirm('Xóa địa chỉ này?');">
                                        <input type="hidden" name="action" value="deleteAddress">
                                        <input type="hidden" name="userId" value="${a.user_id}">
                                        <input type="hidden" name="addressId" value="${a.address_id}">
                                        <button type="submit" class="btn btn-ghost btn-sm" style="height:26px;padding:0 8px;color:var(--negative)!important;">Xóa</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty resultRows}">
                        <tr><td colspan="8" style="text-align:center;padding:28px;color:var(--muted);">Chưa có địa chỉ nào được lưu.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:when>

        <c:when test="${activeUc == 'UC014' || activeUc == 'UC015' || activeUc == 'UC025' || activeUc == 'UC064' || activeUc == 'UC065' || activeUc == 'UC066' || activeUc == 'UC067'}">
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>

        <c:otherwise>
            <div class="table-wrap">
                <table id="usersTable" class="data-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width: 52px; text-align: center;">STT</th>
                        <th style="width: 124px;">Mã liên kết</th>
                        <th>Họ tên &amp; Liên hệ</th>
                        <th>Vai trò &amp; Phân hạng</th>
                        <th>Đăng nhập cuối</th>
                        <th style="text-align: center;">Trạng thái</th>
                        <th style="width: 164px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${resultRows}" var="u" varStatus="loop">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted); font-weight:500;">${loop.index + 1}</td>
                            <td style="white-space:nowrap;">
                                <c:choose>
                                    <c:when test="${u.role_code == 'CUSTOMER' && u.linked_code != '-'}">
                                        <a href="${pageContext.request.contextPath}/CustomerServlet?search=${u.linked_code}" class="code-pill" style="text-decoration:none;" title="Mở hồ sơ khách hàng ${u.linked_code}">${u.linked_code}</a>
                                    </c:when>
                                    <c:when test="${u.linked_code != '-' and not empty u.linked_emp_id}">
                                        <a href="${pageContext.request.contextPath}/EmployeeDetailServlet?id=${u.linked_emp_id}&mode=view" class="code-pill" style="text-decoration:none; color:var(--brand-accent); border-color:var(--brand-accent-tint); background:var(--brand-accent-tint);" title="Mở hồ sơ nhân sự ${u.linked_code}">${u.linked_code}</a>
                                    </c:when>
                                    <c:when test="${u.linked_code != '-'}">
                                        <a href="${pageContext.request.contextPath}/EmployeeManagementServlet?searchQuery=${u.linked_code}" class="code-pill" style="text-decoration:none;" title="Mở hồ sơ nhân sự ${u.linked_code}">${u.linked_code}</a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="code-pill">${u.display_code}</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <div style="font-weight:600;color:var(--text-primary);">${u.full_name}</div>
                                <div style="font-size:12px;color:var(--muted);">
                                    ${u.email}${not empty u.phone ? ' • '.concat(u.phone) : ''}
                                    <c:if test="${not empty u.phone}">
                                        <c:set var="_uPhoneVerified">${u.is_phone_verified}</c:set>
                                        <c:choose>
                                            <c:when test="${_uPhoneVerified == 'true' || _uPhoneVerified == '1'}">
                                                <span class="badge badge-success" style="font-size:10px;padding:1px 5px;margin-left:4px;">SĐT đã xác thực</span>
                                            </c:when>
                                            <c:otherwise>
                                                <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;margin-left:4px;">
                                                    <input type="hidden" name="action" value="verifyPhone">
                                                    <input type="hidden" name="userId" value="${u.user_id}">
                                                    <button type="submit" class="btn btn-outline btn-sm" style="height:20px;padding:0 6px;font-size:10.5px;" title="Đánh dấu xác thực SĐT">Xác thực SĐT</button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>
                                </div>
                            </td>
                            <td>
                                <span class="badge ${u.role_code == 'ADMIN' || u.role_code == 'MANAGER' ? 'badge-warning' : 'badge-neutral'}">
                                    <c:choose>
                                        <c:when test="${u.role_code == 'ADMIN'}">Quản trị</c:when>
                                        <c:when test="${u.role_code == 'MANAGER'}">Quản lý</c:when>
                                        <c:when test="${u.role_code == 'STAFF'}">Nhân viên</c:when>
                                        <c:when test="${u.role_code == 'CUSTOMER'}">Khách hàng</c:when>
                                        <c:otherwise>${u.role_code}</c:otherwise>
                                    </c:choose>
                                </span>
                                <div style="font-size:12px;color:var(--muted);margin-top:2px;">${u.linked_info}</div>
                            </td>
                            <td style="font-size:12px;color:var(--muted);white-space:nowrap;">${not empty u.last_login_at ? u.last_login_at : 'Chưa đăng nhập'}</td>
                            <td class="text-center" style="white-space:nowrap;">
                                <span class="badge ${u.status == 'ACTIVE' ? 'badge-success' : 'badge-danger'}">${u.status == 'ACTIVE' ? 'Hoạt động' : 'Đã khóa'}</span>
                            </td>
                            <td style="text-align:center; white-space:nowrap;">
                                <div style="display:inline-flex; gap:4px; flex-wrap:nowrap; align-items:center;">
                                    <button type="button" class="btn-icon-sm" title="Sửa hồ sơ, vai trò, avatar &amp; mật khẩu"
                                            onclick="openEditUser('${u.user_id}','${u.full_name}','${u.phone}','${u.email}','${u.role_id}','${u.avatar_url}')">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <a href="${pageContext.request.contextPath}/users?uc=UC021&userId=${u.user_id}" class="btn-icon-sm" title="Xem sổ địa chỉ">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/></svg>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/users?uc=UC014&keyword=${u.email}" class="btn-icon-sm" title="Lịch sử đăng nhập">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                                    </a>
                                    <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;margin:0;">
                                        <input type="hidden" name="action" value="toggleStatus">
                                        <input type="hidden" name="userId" value="${u.user_id}">
                                        <button type="submit" class="btn-icon-sm ${u.status == 'ACTIVE' ? '' : 'btn-icon-accent'}" title="${u.status == 'ACTIVE' ? 'Khóa tài khoản' : 'Mở khóa tài khoản'}">
                                            <c:choose>
                                                <c:when test="${u.status == 'ACTIVE'}">
                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                                                </c:when>
                                                <c:otherwise>
                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 9.9-1"/></svg>
                                                </c:otherwise>
                                            </c:choose>
                                        </button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/users" style="display:inline;margin:0;" onsubmit="return confirm('Xóa tài khoản ${u.display_code} (chỉ xóa được khi chưa có đơn hàng)?');">
                                        <input type="hidden" name="action" value="deleteUser">
                                        <input type="hidden" name="userId" value="${u.user_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa tài khoản">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty resultRows}">
                        <tr><td colspan="7" style="text-align:center;padding:28px;color:var(--muted);">Chưa có tài khoản phù hợp bộ lọc.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<!-- MODAL TẠO TÀI KHOẢN MỚI -->
<div class="modal-bg" id="modalCreateUser">
    <div class="modal-box" style="max-width:520px;">
        <button type="button" class="close-btn" onclick="closeModal('modalCreateUser')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Tạo Tài Khoản Khách Hàng Mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/users">
            <input type="hidden" name="action" value="register">
            <div class="modal-body">
                <div class="form-group"><label>Họ và tên *</label><input type="text" name="fullName" class="form-control" required placeholder="Nguyễn Văn A"></div>
                <div class="form-group"><label>Email đăng nhập *</label><input type="email" name="email" class="form-control" required placeholder="email@duna-member.vn"></div>
                <div class="form-group"><label>Số điện thoại *</label><input type="text" name="phone" class="form-control" required placeholder="09xxxxxxxx"></div>
                <div class="form-group"><label>Mật khẩu (>= 6 ký tự, có chữ &amp; số) *</label><input type="password" name="password" class="form-control" required placeholder="VD: Duna123"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalCreateUser')">Hủy</button>
                <button type="submit" class="btn btn-primary">Tạo Tài Khoản</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL SỬA HỒ SƠ & ĐẶT LẠI MẬT KHẨU -->
<div class="modal-bg" id="modalEditUser">
    <div class="modal-box" style="max-width:540px;">
        <button type="button" class="close-btn" onclick="closeModal('modalEditUser')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật Tài khoản &amp; Mật khẩu</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/users">
            <input type="hidden" name="action" value="updateProfile">
            <input type="hidden" name="userId" id="euId">
            <div class="modal-body">
                <div class="form-group"><label>Họ và tên *</label><input type="text" name="fullName" id="euName" class="form-control" required></div>
                <div class="form-group"><label>Email *</label><input type="email" name="email" id="euEmail" class="form-control" required></div>
                <div class="form-group"><label>Số điện thoại</label><input type="text" name="phone" id="euPhone" class="form-control"></div>
                <div class="form-group">
                    <label>Vai trò phân quyền (Gán / Thu hồi vai trò)</label>
                    <select name="roleId" id="euRoleId" class="form-control">
                        <c:forEach items="${rolesList}" var="rl">
                            <option value="${rl.role_id}">${rl.role_code} — ${rl.role_name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group"><label>URL Ảnh đại diện Avatar</label><input type="text" name="avatarUrl" id="euAvatarUrl" class="form-control" placeholder="/uploads/avatars/u4.jpg"></div>
                <div class="form-group"><label>Đặt lại mật khẩu mới (bỏ trống nếu giữ nguyên)</label><input type="password" name="newPassword" class="form-control" placeholder=">= 6 ký tự gồm chữ và số"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalEditUser')">Đóng</button>
                <button type="submit" class="btn btn-primary">Lưu &amp; Đồng bộ</button>
            </div>
        </form>
        <form method="post" action="${pageContext.request.contextPath}/users" style="padding:0 20px 16px;">
            <input type="hidden" name="action" value="createResetToken">
            <input type="hidden" name="email" id="euTokenEmail">
            <button type="submit" class="btn btn-outline btn-sm" style="width:100%;">Sinh Token Quên mật khẩu</button>
        </form>
    </div>
</div>

<!-- MODAL THÊM ĐỊA CHỈ -->
<div class="modal-bg" id="modalAddAddress">
    <div class="modal-box" style="max-width:540px;">
        <button type="button" class="close-btn" onclick="closeModal('modalAddAddress')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Thêm Địa Chỉ Nhận Hàng Mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/users">
            <input type="hidden" name="action" value="addAddress">
            <div class="modal-body">
                <div class="form-group"><label>Mã Tài khoản (userId) *</label><input type="number" name="userId" id="addrUserId" class="form-control" required></div>
                <div class="form-group"><label>Tên người nhận *</label><input type="text" name="receiverName" class="form-control" required></div>
                <div class="form-group"><label>Số điện thoại nhận *</label><input type="text" name="receiverPhone" class="form-control" required></div>
                <div class="form-group">
                    <label>Tỉnh / Thành phố *</label>
                    <select name="provinceId" id="addrProv" class="form-control" onchange="loadWardsForProv(this.value)">
                        <c:forEach items="${provinces}" var="p"><option value="${p.province_id}">${p.province_name}</option></c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Phường / Xã</label>
                    <select name="wardId" id="addrWard" class="form-control">
                        <c:forEach items="${wards}" var="w"><option value="${w.ward_id}">${w.ward_name}</option></c:forEach>
                    </select>
                </div>
                <div class="form-group"><label>Số nhà / Đường / Thôn *</label><input type="text" name="addressLine" class="form-control" required placeholder="Số 12 Nguyễn Trãi..."></div>
                <label style="display:flex;align-items:center;gap:8px;cursor:pointer;"><input type="checkbox" name="isDefault" value="1" checked> Đặt làm địa chỉ mặc định</label>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalAddAddress')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu Địa Chỉ</button>
            </div>
        </form>
    </div>
</div>

<div class="modal-bg" id="modalEditAddress">
    <div class="modal-box" style="max-width:480px;">
        <button type="button" class="close-btn" onclick="closeModal('modalEditAddress')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật Địa chỉ nhận hàng</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/users">
            <input type="hidden" name="action" value="editAddress">
            <input type="hidden" name="addressId" id="eaAddrId">
            <input type="hidden" name="userId" id="eaUserId">
            <div class="modal-body">
                <div class="form-group"><label>Người nhận *</label><input type="text" name="receiverName" id="eaName" class="form-control" required></div>
                <div class="form-group"><label>Số điện thoại nhận *</label><input type="text" name="receiverPhone" id="eaPhone" class="form-control" required></div>
                <div class="form-group"><label>Địa chỉ chi tiết *</label><input type="text" name="addressLine" id="eaLine" class="form-control" required></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalEditAddress')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
            </div>
        </form>
    </div>
</div>

<script>
function openModal(id) { var el = document.getElementById(id); if (el) el.classList.add('open'); }
function closeModal(id) { var el = document.getElementById(id); if (el) el.classList.remove('open'); }
function openEditUser(id, name, phone, email, roleId, avatarUrl) {
    document.getElementById('euId').value = id;
    document.getElementById('euName').value = name || '';
    document.getElementById('euPhone').value = phone || '';
    document.getElementById('euEmail').value = email || '';
    document.getElementById('euTokenEmail').value = email || '';
    var roleSel = document.getElementById('euRoleId');
    if (roleSel && roleId) { roleSel.value = roleId; if (window.dunaSyncSelect2) window.dunaSyncSelect2(roleSel); }
    var avInp = document.getElementById('euAvatarUrl');
    if (avInp) avInp.value = avatarUrl || '';
    openModal('modalEditUser');
}
function openEditAddress(addrId, uid, name, phone, line) {
    document.getElementById('eaAddrId').value = addrId;
    document.getElementById('eaUserId').value = uid || '';
    document.getElementById('eaName').value = name || '';
    document.getElementById('eaPhone').value = phone || '';
    document.getElementById('eaLine').value = line || '';
    openModal('modalEditAddress');
}
function openAddAddress(uid) {
    document.getElementById('addrUserId').value = uid || 4;
    openModal('modalAddAddress');
}
function loadWardsForProv(pid) {
    var sel = document.getElementById('addrWard');
    if (!sel) return;
    fetch('${pageContext.request.contextPath}/users?ajax=wards&provinceId=' + encodeURIComponent(pid))
        .then(function(r){ return r.json(); })
        .then(function(list){
            sel.innerHTML = (list || []).map(function(w){ return '<option value="' + w.ward_id + '">' + w.ward_name + '</option>'; }).join('');
            if (window.dunaSyncSelect2) window.dunaSyncSelect2(sel);
        });
}
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
