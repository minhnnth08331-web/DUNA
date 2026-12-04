<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Hạng VIP &amp; Tích Điểm Thưởng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="loyalty" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Hạng Thành Viên VIP &amp; Tích Điểm Loyalty</h1>
            <p class="page-subtitle">Quản lý ví điểm thưởng (10.000đ = 1 điểm), phân hạng Đồng / Bạc / Vàng / VIP, đổi điểm lấy Voucher và chu kỳ xét hạng 3 tháng</p>
        </div>
        <div class="action-buttons">
            <form method="post" action="${pageContext.request.contextPath}/loyalty" style="display:inline;">
                <input type="hidden" name="action" value="autoUpgrade">
                <button type="submit" class="btn btn-secondary btn-sm">Phân hạng VIP tự động</button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/loyalty" style="display:inline;" onsubmit="return confirm('Chạy kiểm tra hạ hạng cho khách quá 3 tháng không đạt ngưỡng chi tiêu?');">
                <input type="hidden" name="action" value="resetRolling3Months">
                <button type="submit" class="btn btn-outline btn-sm">Xét lại hạng chu kỳ 3 tháng</button>
            </form>
            <a href="${pageContext.request.contextPath}/customers?tab=loyalty" class="btn btn-outline btn-sm">Xem trong CRM</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC209" class="duna-tab ${activeUc != 'UC213' && activeUc != 'UC180' && activeUc != 'UC181' ? 'active' : ''}">1. Ví điểm &amp; Hạng VIP</a>
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC213" class="duna-tab ${activeUc == 'UC213' || activeUc == 'UC180' ? 'active' : ''}">2. Lịch sử giao dịch điểm</a>
        <a href="${pageContext.request.contextPath}/loyalty?uc=UC181" class="duna-tab ${activeUc == 'UC181' ? 'active' : ''}">3. Danh mục quà đổi điểm</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC181'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Thêm quà tặng / Voucher đổi điểm</h3>
                <form method="post" action="${pageContext.request.contextPath}/loyalty" class="duna-form-grid">
                    <input type="hidden" name="action" value="addReward">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tên quà tặng / Voucher</label>
                        <input type="text" name="rewardName" class="form-control" placeholder="VD: Voucher giảm 100K áo Polo DUNA" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số điểm cần đổi</label>
                        <input type="number" name="pointsRequired" class="form-control" value="200" min="1" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số lượng tồn</label>
                        <input type="number" name="stockQuantity" class="form-control" value="100" min="0" required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm quà đổi điểm</button>
                    </div>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>

        <c:when test="${activeUc == 'UC213' || activeUc == 'UC180'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Lịch sử Giao dịch Cộng / Trừ / Điều chỉnh Điểm</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Khách hàng</th><th>Loại</th><th>Số điểm</th><th>Nội dung</th><th>Thời gian</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="txn">
                            <tr>
                                <td class="font-mono">#${txn.loyalty_txn_id}</td>
                                <td><strong><c:out value="${txn.full_name}"/></strong></td>
                                <td><span class="badge badge-neutral">${txn.txn_type}</span></td>
                                <td class="font-mono" style="font-weight:700;color:${txn.points >= 0 ? 'var(--positive)' : 'var(--negative)'};">${txn.points >= 0 ? '+' : ''}${txn.points}</td>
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
                <form method="get" action="${pageContext.request.contextPath}/loyalty" class="filter-form">
                    <input type="hidden" name="uc" value="UC209">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo tên khách hàng, SĐT hoặc mã KH...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm khách hàng</button>
                </form>
            </div>

            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title">
                        <span>Tích điểm từ đơn hàng</span>
                        <span class="badge badge-success">10K = 1 điểm</span>
                    </h3>
                    <form method="post" action="${pageContext.request.contextPath}/loyalty">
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
                    <h3 class="duna-card-title">
                        <span>Đổi điểm lấy Voucher</span>
                        <span class="badge badge-info">Ưu đãi thành viên</span>
                    </h3>
                    <form method="post" action="${pageContext.request.contextPath}/loyalty">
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
                    <h3 class="duna-card-title">
                        <span>Điều chỉnh điểm thủ công</span>
                        <span class="badge badge-warning">Cộng / Trừ</span>
                    </h3>
                    <form method="post" action="${pageContext.request.contextPath}/loyalty">
                        <input type="hidden" name="action" value="adjustPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-form-grid" style="grid-template-columns:100px 1fr;">
                            <div class="duna-field">
                                <label class="form-label">Điểm (+/-)</label>
                                <input type="number" name="delta" class="form-control" value="50">
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Lý do điều chỉnh</label>
                                <input type="text" name="reason" class="form-control" value="Thưởng VIP">
                            </div>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-outline btn-sm">Lưu điều chỉnh</button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Ví Điểm Thưởng &amp; Phân Hạng</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã KH</th><th>Khách hàng</th><th>SĐT</th><th>Hạng thẻ</th><th>Chiết khấu</th><th>Tổng chi tiêu</th><th>Điểm hiện có</th><th>Điểm tích lũy</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="la">
                            <tr>
                                <td><code>${la.customer_code}</code></td>
                                <td><strong><c:out value="${la.full_name}"/></strong></td>
                                <td class="font-mono">${la.phone}</td>
                                <td><span class="badge badge-info">${la.tier_name}</span></td>
                                <td class="font-mono">${la.discount_percent}%</td>
                                <td class="font-mono"><fmt:formatNumber value="${la.total_spent}" type="number" maxFractionDigits="0"/> đ</td>
                                <td class="font-mono" style="color:var(--primary);font-weight:700;">${la.points_balance} điểm</td>
                                <td class="font-mono">${la.lifetime_points} điểm</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
