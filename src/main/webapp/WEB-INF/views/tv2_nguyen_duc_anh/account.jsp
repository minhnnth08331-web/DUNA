<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Hồ sơ &amp; Bảo mật Tài khoản — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="account" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${param.msg == 'profile_updated'}"><div class="alert alert-success">Đã cập nhật thông tin cá nhân &amp; ảnh đại diện thành công.</div></c:if>
    <c:if test="${param.msg == 'pw_changed'}"><div class="alert alert-success">Đổi mật khẩu thành công.</div></c:if>
    <c:if test="${param.msg == 'pw_mismatch'}"><div class="alert alert-danger">Mật khẩu xác nhận không khớp!</div></c:if>
    <c:if test="${param.msg == 'weak_password'}"><div class="alert alert-danger">Mật khẩu mới phải từ 6 ký tự và gồm cả chữ cái lẫn chữ số!</div></c:if>
    <c:if test="${param.msg == 'wrong_old_pw'}"><div class="alert alert-danger">Mật khẩu hiện tại không đúng!</div></c:if>
    <c:if test="${param.msg == 'otp_sent'}">
        <div class="alert alert-success">Đã tạo &amp; gửi mã OTP xác thực. Mã OTP kiểm thử hiện tại: <code style="font-size:15px;font-weight:700;"><c:out value="${param.otpDemo}"/></code> (hiệu lực 10 phút).</div>
    </c:if>
    <c:if test="${param.msg == 'otp_verified' || param.msg == 'phone_verified'}"><div class="alert alert-success">Xác thực OTP &amp; số điện thoại chính chủ thành công!</div></c:if>
    <c:if test="${param.msg == 'otp_invalid'}"><div class="alert alert-danger">Mã OTP không hợp lệ hoặc đã hết hạn!</div></c:if>
    <c:if test="${param.msg == 'invalid_phone'}"><div class="alert alert-danger">Số điện thoại không hợp lệ (10 chữ số, bắt đầu bằng 03/05/07/08/09).</div></c:if>
    <c:if test="${param.msg == 'addr_added' || param.msg == 'addr_updated'}"><div class="alert alert-success">Đã lưu thông tin địa chỉ nhận hàng.</div></c:if>

    <div class="page-header">
        <div>
            <h1 class="page-title">Hồ sơ &amp; Bảo mật Tài khoản</h1>
            <p class="page-subtitle">Cập nhật thông tin cá nhân, ảnh đại diện, đổi mật khẩu, xác thực OTP &amp; SĐT và sổ địa chỉ nhận hàng</p>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/account?tab=profile" class="duna-tab ${activeTab == 'profile' ? 'active' : ''}">1. Hồ sơ &amp; Avatar</a>
        <a href="${pageContext.request.contextPath}/account?tab=security" class="duna-tab ${activeTab == 'security' ? 'active' : ''}">2. Đổi mật khẩu &amp; OTP / SĐT</a>
        <a href="${pageContext.request.contextPath}/account?tab=addresses" class="duna-tab ${activeTab == 'addresses' ? 'active' : ''}">3. Sổ địa chỉ nhận hàng</a>
    </div>

    <c:choose>
        <c:when test="${activeTab == 'security'}">
            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title">Đổi mật khẩu tài khoản</h3>
                    <form method="post" action="${pageContext.request.contextPath}/account">
                        <input type="hidden" name="action" value="changePassword">
                        <div class="form-group">
                            <label class="form-label">Mật khẩu hiện tại *</label>
                            <input type="password" name="oldPassword" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Mật khẩu mới (>= 6 ký tự gồm chữ và số) *</label>
                            <input type="password" name="newPassword" class="form-control" required minlength="6">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Nhập lại mật khẩu mới *</label>
                            <input type="password" name="confirmPassword" class="form-control" required minlength="6">
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Cập nhật mật khẩu</button>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title">
                        <span>Xác thực OTP &amp; Số điện thoại</span>
                        <c:set var="_profPhoneVerified">${profile.is_phone_verified}</c:set>
                        <c:choose>
                            <c:when test="${_profPhoneVerified == 'true' || _profPhoneVerified == '1'}">
                                <span class="badge badge-success">SĐT đã xác thực</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-warning">SĐT chưa xác thực</span>
                            </c:otherwise>
                        </c:choose>
                    </h3>
                    <p style="font-size:13px;color:var(--muted);margin-bottom:12px;">
                        SĐT hiện tại: <strong class="font-mono"><c:out value="${not empty profile.phone ? profile.phone : 'Chưa cập nhật'}"/></strong>
                        &bull; Email: <strong><c:out value="${profile.email}"/></strong>
                    </p>
                    <form method="post" action="${pageContext.request.contextPath}/account" class="duna-inline-row" style="margin-bottom:16px;">
                        <input type="hidden" name="action" value="sendOtp">
                        <select name="otpChannel" class="form-control" style="min-width:170px;">
                            <option value="PHONE">SMS Số điện thoại</option>
                            <option value="EMAIL">Email tài khoản</option>
                        </select>
                        <button type="submit" class="btn btn-secondary btn-sm">Gửi mã OTP</button>
                    </form>

                    <c:if test="${not empty latestOtp}">
                        <c:set var="_otpVerified">${latestOtp.is_verified}</c:set>
                        <div style="padding:10px 12px;background:var(--raised);border:1px solid var(--border);border-radius:8px;font-size:12.5px;margin-bottom:14px;">
                            OTP gần nhất (${latestOtp.type}): <code style="font-weight:700;">${latestOtp.code}</code>
                            &bull; Trạng thái: <strong>${_otpVerified == 'true' || _otpVerified == '1' ? 'Đã xác minh' : 'Chờ nhập'}</strong>
                            &bull; Hết hạn: ${latestOtp.expires_at}
                        </div>
                    </c:if>

                    <form method="post" action="${pageContext.request.contextPath}/account" style="display:flex;gap:8px;align-items:flex-end;flex-wrap:wrap;">
                        <input type="hidden" name="action" value="verifyOtp">
                        <div style="flex:1;min-width:160px;">
                            <label class="form-label">Nhập mã OTP 6 số</label>
                            <input type="text" name="otpCode" class="form-control font-mono" maxlength="6" placeholder="VD: 482910" required>
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Xác minh OTP &amp; SĐT</button>
                    </form>

                    <c:if test="${_profPhoneVerified != 'true' && _profPhoneVerified != '1'}">
                        <form method="post" action="${pageContext.request.contextPath}/account" style="margin-top:12px;">
                            <input type="hidden" name="action" value="markPhoneVerified">
                            <button type="submit" class="btn btn-outline btn-sm">Đánh dấu đã xác thực SĐT</button>
                        </form>
                    </c:if>
                </div>
            </div>
        </c:when>

        <c:when test="${activeTab == 'addresses'}">
            <div class="duna-card">
                <h3 class="duna-card-title">+ Thêm địa chỉ nhận hàng mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/account" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:10px;align-items:end;">
                    <input type="hidden" name="action" value="addAddress">
                    <div><label class="form-label">Người nhận *</label><input type="text" name="receiverName" class="form-control" value="<c:out value='${profile.full_name}'/>" required></div>
                    <div><label class="form-label">SĐT nhận *</label><input type="text" name="receiverPhone" class="form-control" value="<c:out value='${profile.phone}'/>" required></div>
                    <div>
                        <label class="form-label">Tỉnh / TP</label>
                        <select name="provinceId" class="form-control" onchange="loadAccWards(this.value)">
                            <c:forEach items="${provinces}" var="p"><option value="${p.province_id}">${p.province_name}</option></c:forEach>
                        </select>
                    </div>
                    <div>
                        <label class="form-label">Phường / Xã</label>
                        <select name="wardId" id="accWardSel" class="form-control">
                            <c:forEach items="${wards}" var="w"><option value="${w.ward_id}">${w.ward_name}</option></c:forEach>
                        </select>
                    </div>
                    <div style="grid-column:span 2;"><label class="form-label">Địa chỉ chi tiết *</label><input type="text" name="addressLine" class="form-control" placeholder="Số nhà, đường..." required></div>
                    <div style="display:flex;gap:10px;align-items:center;">
                        <label style="display:flex;gap:6px;align-items:center;font-size:13px;"><input type="checkbox" name="isDefault" value="1"> Mặc định</label>
                        <button type="submit" class="btn btn-primary btn-sm">Lưu địa chỉ</button>
                    </div>
                </form>
            </div>

            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                    <tr>
                        <th>ID</th>
                        <th>Người nhận</th>
                        <th>SĐT nhận</th>
                        <th>Địa chỉ</th>
                        <th>Khu vực</th>
                        <th>Loại</th>
                        <th style="text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${addresses}" var="a">
                        <tr>
                            <td>#${a.address_id}</td>
                            <td style="font-weight:600;"><c:out value="${a.receiver_name}"/></td>
                            <td class="font-mono"><c:out value="${a.receiver_phone}"/></td>
                            <td><c:out value="${a.address_line}"/></td>
                            <td><c:out value="${a.ward_name}"/> <c:if test="${not empty a.province_name}">— <c:out value="${a.province_name}"/></c:if></td>
                            <td><span class="badge ${a.is_default == 'Mặc định' ? 'badge-success' : 'badge-neutral'}">${a.is_default}</span></td>
                            <td style="text-align:center;white-space:nowrap;">
                                <button type="button" class="btn btn-outline btn-sm" style="height:26px;padding:0 8px;"
                                        onclick="openAccEditAddr('${a.address_id}', '${a.receiver_name}', '${a.receiver_phone}', '${a.address_line}')">Sửa</button>
                                <c:if test="${a.is_default != 'Mặc định'}">
                                    <form method="post" action="${pageContext.request.contextPath}/account" style="display:inline;">
                                        <input type="hidden" name="action" value="setDefaultAddress">
                                        <input type="hidden" name="addressId" value="${a.address_id}">
                                        <button type="submit" class="btn btn-outline btn-sm" style="height:26px;padding:0 8px;">Đặt mặc định</button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/account" style="display:inline;" onsubmit="return confirm('Xóa địa chỉ này?');">
                                        <input type="hidden" name="action" value="deleteAddress">
                                        <input type="hidden" name="addressId" value="${a.address_id}">
                                        <button type="submit" class="btn btn-ghost btn-sm" style="height:26px;padding:0 8px;color:var(--negative)!important;">Xóa</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty addresses}">
                        <tr><td colspan="7" style="text-align:center;padding:24px;color:var(--muted);">Chưa có địa chỉ nào được lưu.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:when>

        <c:otherwise>
            <div class="panel" style="padding:22px;max-width:720px;">
                <h3 class="duna-card-title">Thông tin cá nhân &amp; Ảnh đại diện Avatar</h3>
                <form method="post" action="${pageContext.request.contextPath}/account" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="updateProfile">
                    <div style="display:flex;gap:16px;align-items:center;margin-bottom:16px;">
                        <c:set var="avSrc" value="${not empty profile.avatar_url ? profile.avatar_url : '/img/duna-logo.png'}"/>
                        <img src="${avSrc.startsWith('http') ? avSrc : pageContext.request.contextPath.concat(avSrc)}" alt="Avatar"
                             style="width:72px;height:72px;border-radius:50%;object-fit:cover;border:2px solid var(--border);">
                        <div>
                            <div style="font-weight:700;font-size:16px;"><c:out value="${profile.full_name}"/></div>
                            <div style="font-size:12.5px;color:var(--muted);">Vai trò: <span class="badge badge-neutral">${profile.role_code}</span> &bull; <c:out value="${profile.email}"/></div>
                        </div>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Họ và tên *</label>
                        <input type="text" name="fullName" class="form-control" value="<c:out value='${profile.full_name}'/>" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Email *</label>
                        <input type="email" name="email" class="form-control" value="<c:out value='${profile.email}'/>" required>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Số điện thoại</label>
                        <input type="text" name="phone" class="form-control" value="<c:out value='${profile.phone}'/>">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Tải ảnh Avatar mới</label>
                        <input type="file" name="avatarFile" accept="image/*" class="form-control">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Hoặc nhập URL Avatar</label>
                        <input type="text" name="avatarUrl" class="form-control" value="<c:out value='${profile.avatar_url}'/>" placeholder="/uploads/avatars/u4.jpg">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Lưu thông tin &amp; Avatar</button>
                </form>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<div class="modal-bg" id="modalAccEditAddr">
    <div class="modal-box" style="max-width:480px;">
        <button type="button" class="close-btn" onclick="document.getElementById('modalAccEditAddr').classList.remove('open')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật địa chỉ nhận hàng</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/account">
            <input type="hidden" name="action" value="editAddress">
            <input type="hidden" name="addressId" id="accEditAddrId">
            <div class="modal-body">
                <div class="form-group"><label class="form-label">Người nhận *</label><input type="text" name="receiverName" id="accEditAddrName" class="form-control" required></div>
                <div class="form-group"><label class="form-label">Số điện thoại nhận *</label><input type="text" name="receiverPhone" id="accEditAddrPhone" class="form-control" required></div>
                <div class="form-group"><label class="form-label">Địa chỉ chi tiết *</label><input type="text" name="addressLine" id="accEditAddrLine" class="form-control" required></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="document.getElementById('modalAccEditAddr').classList.remove('open')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
            </div>
        </form>
    </div>
</div>

<script>
function openAccEditAddr(id, name, phone, line) {
    document.getElementById('accEditAddrId').value = id;
    document.getElementById('accEditAddrName').value = name || '';
    document.getElementById('accEditAddrPhone').value = phone || '';
    document.getElementById('accEditAddrLine').value = line || '';
    document.getElementById('modalAccEditAddr').classList.add('open');
}
function loadAccWards(pid) {
    var sel = document.getElementById('accWardSel');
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
