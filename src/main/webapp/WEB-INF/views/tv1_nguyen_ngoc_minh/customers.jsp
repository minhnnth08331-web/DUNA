<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Hồ Sơ Khách Hàng, VIP &amp; Loyalty — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="customers" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Hồ Sơ Khách Hàng, Hạng VIP &amp; Tích Điểm</h1>
            <p class="page-subtitle">Quản lý danh sách khách hàng, hạng thành viên, nhóm chăm sóc và ví điểm thưởng 10K = 1đ</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/CustomerServlet" class="btn btn-outline btn-sm">Danh sách Classic</a>
            <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                <input type="hidden" name="action" value="autoUpgrade">
                <button type="submit" class="btn btn-secondary btn-sm">Nâng hạng VIP tự động</button>
            </form>
        </div>
    </div>

    <div class="duna-tabs" style="flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/customers?uc=UC026&amp;tab=list" class="duna-tab ${activeTab == 'list' && activeUc != 'UC031' && activeUc != 'UC035' ? 'active' : ''}">1. Khách hàng</a>
        <a href="${pageContext.request.contextPath}/customers?uc=UC031&amp;tab=list" class="duna-tab ${activeUc == 'UC031' ? 'active' : ''}">Hạng VIP</a>
        <a href="${pageContext.request.contextPath}/customers?uc=UC035&amp;tab=list" class="duna-tab ${activeUc == 'UC035' ? 'active' : ''}">Nhóm KH</a>
        <a href="${pageContext.request.contextPath}/customers?tab=loyalty" class="duna-tab ${activeTab == 'loyalty' ? 'active' : ''}">Tích điểm &amp; Đổi Voucher</a>
    </div>

    <c:choose>
        <c:when test="${activeTab == 'loyalty'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="loyalty">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo tên khách hàng, SĐT hoặc mã KH...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm ví điểm</button>
                </form>
            </div>

            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Tích điểm từ đơn hàng</span><span class="badge badge-success">10K = 1đ</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="earnPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Giá trị đơn hàng (VNĐ)</label>
                            <input type="number" name="orderAmount" class="form-control" value="650000" min="10000" step="10000">
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-primary btn-sm">Tích điểm ngay</button>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Đổi điểm lấy Voucher</span><span class="badge badge-info">Ưu đãi VIP</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="redeemPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Số điểm muốn đổi</label>
                            <input type="number" name="points" class="form-control" value="100" min="10">
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-secondary btn-sm">Đổi Voucher</button>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Điều chỉnh điểm thủ công</span><span class="badge badge-warning">Cộng / Trừ</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="adjustPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-form-grid" style="grid-template-columns:100px 1fr;">
                            <div class="duna-field"><label class="form-label">Điểm (+/-)</label><input type="number" name="delta" class="form-control" value="50"></div>
                            <div class="duna-field"><label class="form-label">Lý do điều chỉnh</label><input type="text" name="reason" class="form-control" value="Thưởng VIP"></div>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-outline btn-sm">Lưu điều chỉnh</button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Điểm thưởng &amp; Phân hạng (BRONZE / SILVER / GOLD / VIP)</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã KH</th><th>Khách hàng</th><th>SĐT</th><th>Hạng thẻ</th><th>Chiết khấu</th><th>Tổng chi tiêu</th><th>Điểm hiện có</th><th>Điểm tích lũy</th></tr></thead>
                        <tbody>
                        <c:forEach items="${loyaltyAccounts}" var="la">
                            <tr>
                                <td><code>${la.customer_code}</code></td>
                                <td><strong><c:out value="${la.full_name}"/></strong></td>
                                <td class="font-mono">${la.phone}</td>
                                <td><span class="badge badge-info">${la.tier_name}</span></td>
                                <td class="font-mono">${la.discount_percent}%</td>
                                <td class="font-mono"><fmt:formatNumber value="${la.total_spent}" type="number" maxFractionDigits="0"/> đ</td>
                                <td class="font-mono" style="color:var(--primary); font-weight:700;">${la.points_balance} điểm</td>
                                <td class="font-mono">${la.lifetime_points} điểm</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Lịch sử giao dịch cộng / trừ điểm</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Khách hàng</th><th>Loại</th><th>Số điểm</th><th>Nội dung</th><th>Thời gian</th></tr></thead>
                        <tbody>
                        <c:forEach items="${loyaltyTxns}" var="txn">
                            <tr>
                                <td class="font-mono">#${txn.loyalty_txn_id}</td>
                                <td><c:out value="${txn.full_name}"/></td>
                                <td><span class="badge badge-neutral">${txn.txn_type}</span></td>
                                <td class="font-mono" style="font-weight:700; color:${txn.points >= 0 ? 'var(--positive)' : 'var(--negative)'};">${txn.points >= 0 ? '+' : ''}${txn.points}</td>
                                <td><c:out value="${txn.description}"/></td>
                                <td class="font-mono">${txn.created_at}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC027">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm khách hàng theo mã KH, SĐT hoặc họ tên..." value="<c:out value='${param.keyword}'/>">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm nhanh khách hàng mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="addCustomer">
                    <div class="duna-field">
                        <label class="form-label">Họ tên khách hàng *</label>
                        <input type="text" name="fullName" class="form-control" placeholder="VD: Nguyễn Văn Nam" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số điện thoại (10 số) *</label>
                        <input type="tel" name="phone" class="form-control font-mono" placeholder="0912345678" maxlength="10" pattern="0[35789][0-9]{8}" title="Số điện thoại bắt đầu bằng số 0, gồm đúng 10 chữ số (03, 05, 07, 08, 09)" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Giới tính</label>
                        <select name="gender" class="form-control">
                            <option value="MALE">Nam</option>
                            <option value="FEMALE">Nữ</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm khách hàng</button>
                    </div>
                </form>
            </div>

            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
