<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm Vai Trò Mới — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
    <style>
        .role-add-grid {
            display: grid;
            grid-template-columns: minmax(460px, 1fr) 380px;
            gap: 20px;
            align-items: start;
        }
        @media (max-width: 1080px) {
            .role-add-grid { grid-template-columns: 1fr; }
        }
        .form-section-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            padding: 18px 22px;
            margin-bottom: 16px;
        }
        .form-section-head {
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.04em;
            color: var(--muted);
            text-transform: uppercase;
            padding-bottom: 10px;
            margin-bottom: 14px;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
        }
        .form-section-head-left {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .form-section-dot {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: var(--brand-accent);
        }
        .field-hint {
            font-size: 11.5px;
            color: var(--muted);
            margin-top: 4px;
        }
        .perm-toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            flex-wrap: wrap;
            margin-bottom: 12px;
        }
        .perm-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(245px, 1fr));
            gap: 10px;
            max-height: 410px;
            overflow-y: auto;
            padding-right: 4px;
        }
        .perm-check-card {
            display: flex;
            align-items: flex-start;
            gap: 10px;
            padding: 10px 12px;
            border: 1.5px solid var(--border);
            border-radius: var(--radius-control);
            background: var(--surface);
            cursor: pointer;
            transition: border-color var(--t-fast) var(--ease), background-color var(--t-fast) var(--ease);
        }
        .perm-check-card:hover {
            border-color: var(--border-strong);
        }
        .perm-check-card.checked {
            border-color: var(--brand-accent);
            background: var(--brand-accent-tint);
        }
        .perm-check-card input[type="checkbox"] {
            margin-top: 2px;
            accent-color: var(--brand-accent);
            width: 15px;
            height: 15px;
            flex-shrink: 0;
            cursor: pointer;
        }
        .perm-module-tag {
            display: inline-block;
            font-size: 10.5px;
            font-weight: 600;
            padding: 1px 6px;
            border-radius: 999px;
            background: var(--raised);
            color: var(--muted);
            margin-bottom: 3px;
        }
        .perm-check-card.checked .perm-module-tag {
            background: var(--brand-accent);
            color: #ffffff;
        }
        .role-ticket-preview {
            display: flex;
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            overflow: hidden;
            background: var(--surface);
            box-shadow: var(--shadow-subtle);
        }
        .role-ticket-left {
            width: 126px;
            flex-shrink: 0;
            background: var(--brand-accent);
            color: #ffffff;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 16px 10px;
            text-align: center;
        }
        .role-ticket-right {
            flex: 1;
            padding: 14px 16px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            gap: 4px;
            min-width: 0;
        }
    </style>
</head>
<body>
    <c:set var="activeNav" value="roles" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

    <main class="page-container">
        <c:if test="${param.error == 'duplicate'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Lỗi: Mã vai trò vừa nhập đã tồn tại trong hệ thống. Vui lòng chọn mã khác.</div>
        </c:if>
        <c:if test="${param.error == 'invalid'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Lỗi: Mã vai trò phải gồm 2-50 ký tự chữ/số/gạch dưới viết hoa không dấu và Tên vai trò không được để trống.</div>
        </c:if>

        <div class="page-header" style="margin-bottom: 18px;">
            <div>
                <h1 class="page-title" style="display:flex; align-items:center; gap:10px;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                    <span>Thêm vai trò hệ thống mới</span>
                </h1>
                <p class="page-subtitle">Thiết lập nhóm vai trò nhân sự, mô tả phạm vi và cấu hình quyền hạn truy cập ban đầu</p>
            </div>
            <div>
                <a href="${pageContext.request.contextPath}/roles" class="btn btn-outline btn-sm">&larr; Quay lại</a>
            </div>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/roles" id="addRoleForm" onsubmit="return validateAddRoleForm()">
            <input type="hidden" name="action" value="createRoleFull">

            <div class="role-add-grid">
                <!-- CỘT TRÁI: THÔNG TIN VAI TRÒ & CHỌN QUYỀN -->
                <div>
                    <section class="form-section-card">
                        <div class="form-section-head">
                            <div class="form-section-head-left">
                                <span class="form-section-dot"></span>
                                <span>Thông tin vai trò</span>
                            </div>
                        </div>
                        <div style="display:flex; flex-direction:column; gap:14px;">
                            <div style="display:grid; grid-template-columns: 1fr 1.35fr; gap:14px;">
                                <div>
                                    <label class="form-label" for="rCodeInput">Mã vai trò <span style="color:var(--negative)">*</span></label>
                                    <input type="text" id="rCodeInput" name="roleCode" class="form-control font-mono"
                                           style="text-transform:uppercase;" maxlength="50" required
                                           placeholder="VD: WAREHOUSE" oninput="normalizeRoleCode(this); updateRolePreview();">
                                    <div class="field-hint">Chữ in hoa không dấu, số hoặc dấu _ (VD: KHO, KE_TOAN).</div>
                                </div>
                                <div>
                                    <label class="form-label" for="rNameInput">Tên vai trò hiển thị <span style="color:var(--negative)">*</span></label>
                                    <input type="text" id="rNameInput" name="roleName" class="form-control" maxlength="100" required
                                           placeholder="VD: Nhân viên Kho &amp; Kiểm kê" oninput="updateRolePreview()">
                                    <div class="field-hint">Hiển thị trong danh sách nhân viên và ma trận phân quyền.</div>
                                </div>
                            </div>
                            <div>
                                <label class="form-label" for="rDescInput">Mô tả phạm vi quyền</label>
                                <textarea id="rDescInput" name="description" class="form-control" rows="2" maxlength="255"
                                          placeholder="Ghi chú trách nhiệm, chức năng được phép thao tác của vai trò này..." oninput="updateRolePreview()"></textarea>
                            </div>
                        </div>
                    </section>

                    <section class="form-section-card" style="margin-bottom: 0;">
                        <div class="form-section-head">
                            <div class="form-section-head-left">
                                <span class="form-section-dot"></span>
                                <span>Phân quyền truy cập chức năng (tùy chọn)</span>
                            </div>
                            <span class="font-mono" style="font-size:11.5px; color:var(--text-primary); text-transform:none;">
                                Đã chọn: <strong id="permSelectedCount">0</strong> / ${fn:length(permissions)} quyền
                            </span>
                        </div>
                        <div class="perm-toolbar">
                            <input type="text" id="permFilterInput" class="form-control" style="max-width:290px;"
                                   placeholder="Lọc theo tên quyền, mã quyền hoặc module..." oninput="filterPermissionCards()">
                            <div style="display:flex; gap:8px;">
                                <button type="button" class="btn btn-outline btn-sm" onclick="toggleAllVisiblePermissions(true)">Chọn tất cả</button>
                                <button type="button" class="btn btn-outline btn-sm" onclick="toggleAllVisiblePermissions(false)">Bỏ chọn</button>
                            </div>
                        </div>
                        <c:choose>
                            <c:when test="${not empty permissions}">
                                <div class="perm-grid" id="permGrid">
                                    <c:forEach items="${permissions}" var="p">
                                        <label class="perm-check-card"
                                               data-search="${fn:toLowerCase(p.permission_name)} ${fn:toLowerCase(p.permission_code)} ${fn:toLowerCase(p.module_name)}">
                                            <input type="checkbox" name="permissionIds" value="${p.permission_id}" class="perm-checkbox" onchange="onPermCheckChange(this)">
                                            <div style="min-width:0; flex:1;">
                                                <div class="perm-module-tag"><c:out value="${p.module_name}"/></div>
                                                <div style="font-size:12.5px; font-weight:600; color:var(--text-primary); line-height:1.35;"><c:out value="${p.permission_name}"/></div>
                                                <div class="font-mono" style="font-size:11px; color:var(--muted); margin-top:2px;"><c:out value="${p.permission_code}"/></div>
                                            </div>
                                        </label>
                                    </c:forEach>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="empty-state" style="padding:20px; text-align:center; color:var(--muted); font-size:13px;">
                                    Chưa có danh mục quyền hạn nào trong hệ thống. Bạn có thể tạo quyền hạn sau tại tab Danh mục quyền hạn.
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </section>
                </div>

                <!-- CỘT PHẢI: XEM TRƯỚC THẺ VAI TRÒ & LƯU -->
                <aside style="position: sticky; top: 76px; display:flex; flex-direction:column; gap:14px;">
                    <div class="panel" style="padding: 16px;">
                        <div style="display:flex; align-items:center; gap:6px; font-size:12.5px; font-weight:600; color:var(--text-primary); margin-bottom:10px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.8"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                            <span>Xem trước thẻ Vai trò</span>
                        </div>
                        <div class="role-ticket-preview">
                            <div class="role-ticket-left">
                                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" style="margin-bottom:6px;"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                                <div id="pvPermBadge" class="font-mono" style="font-size:14px; font-weight:700; line-height:1.2;">0 QUYỀN</div>
                                <div style="font-size:10.5px; opacity:0.9; margin-top:3px; letter-spacing:0.05em;">RBAC</div>
                            </div>
                            <div class="role-ticket-right">
                                <div id="pvCode" class="font-mono" style="font-size:11px; font-weight:700; color:var(--brand-accent);">DUNA - NEW ROLE</div>
                                <div id="pvName" style="font-size:13.5px; font-weight:600; color:var(--text-primary); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">Tên vai trò hiển thị</div>
                                <div id="pvDesc" style="font-size:11.5px; color:var(--muted); display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden;">Chưa có mô tả phạm vi quyền</div>
                                <div class="font-mono" style="font-size:11px; color:var(--faint); margin-top:2px;">Trạng thái: Kích hoạt ngay</div>
                            </div>
                        </div>
                    </div>

                    <div class="panel" style="padding: 16px;">
                        <div style="font-size:12.5px; font-weight:600; color:var(--text-primary); margin-bottom:8px;">Lưu ý khi tạo vai trò</div>
                        <ul style="margin:0; padding-left:16px; font-size:12px; color:var(--muted); line-height:1.75;">
                            <li>Mã vai trò phải là duy nhất, viết HOA không dấu.</li>
                            <li>Không trùng với nhóm hệ thống: <code>ADMIN</code>, <code>MANAGER</code>, <code>STAFF</code>, <code>CUSTOMER</code>.</li>
                            <li>Có thể tích chọn quyền hạn ngay hoặc cập nhật sau tại tab Ma trận phân quyền.</li>
                            <li>Vai trò mới sau khi lưu có thể gán ngay cho tài khoản nhân sự.</li>
                        </ul>
                    </div>

                    <button type="submit" class="btn btn-primary" style="width:100%; height:42px; font-size:14px; font-weight:600;">
                        Lưu Vai Trò Mới
                    </button>
                    <a href="${pageContext.request.contextPath}/roles" class="btn btn-outline" style="width:100%; height:38px; justify-content:center; text-decoration:none;">
                        Hủy bỏ
                    </a>
                </aside>
            </div>
        </form>
    </main>

    <jsp:include page="/footer.jsp" />

    <script>
        function normalizeRoleCode(inp) {
            if (!inp) return;
            var cleaned = inp.value.toUpperCase().replace(/[^A-Z0-9_]/g, '');
            if (inp.value !== cleaned) {
                inp.value = cleaned;
            }
        }

        function onPermCheckChange(cb) {
            var card = cb.closest('.perm-check-card');
            if (card) {
                card.classList.toggle('checked', cb.checked);
            }
            updateRolePreview();
        }

        function toggleAllVisiblePermissions(checked) {
            var cards = document.querySelectorAll('#permGrid .perm-check-card');
            for (var i = 0; i < cards.length; i++) {
                if (cards[i].style.display === 'none') continue;
                var cb = cards[i].querySelector('.perm-checkbox');
                if (cb) {
                    cb.checked = checked;
                    cards[i].classList.toggle('checked', checked);
                }
            }
            updateRolePreview();
        }

        function filterPermissionCards() {
            var q = (document.getElementById('permFilterInput').value || '').trim().toLowerCase();
            var cards = document.querySelectorAll('#permGrid .perm-check-card');
            for (var i = 0; i < cards.length; i++) {
                var hay = cards[i].getAttribute('data-search') || '';
                cards[i].style.display = (!q || hay.indexOf(q) !== -1) ? '' : 'none';
            }
        }

        function updateRolePreview() {
            var code = (document.getElementById('rCodeInput').value || '').trim().toUpperCase();
            var name = (document.getElementById('rNameInput').value || '').trim();
            var desc = (document.getElementById('rDescInput').value || '').trim();
            var checkedCount = document.querySelectorAll('.perm-checkbox:checked').length;

            document.getElementById('permSelectedCount').textContent = checkedCount;
            document.getElementById('pvPermBadge').textContent = checkedCount + ' QUYỀN';
            document.getElementById('pvCode').textContent = code ? ('DUNA - ' + code) : 'DUNA - NEW ROLE';
            document.getElementById('pvName').textContent = name || 'Tên vai trò hiển thị';
            document.getElementById('pvDesc').textContent = desc || 'Chưa có mô tả phạm vi quyền';
        }

        function validateAddRoleForm() {
            var codeEl = document.getElementById('rCodeInput');
            normalizeRoleCode(codeEl);
            var code = (codeEl.value || '').trim();
            var name = (document.getElementById('rNameInput').value || '').trim();
            if (!/^[A-Z0-9_]{2,50}$/.test(code)) {
                alert('Mã vai trò phải dài 2-50 ký tự, chỉ gồm chữ IN HOA không dấu, số hoặc dấu gạch dưới (_).');
                codeEl.focus();
                return false;
            }
            if (!name) {
                alert('Vui lòng nhập Tên vai trò hiển thị.');
                document.getElementById('rNameInput').focus();
                return false;
            }
            return true;
        }

        updateRolePreview();
    </script>
</body>
</html>
