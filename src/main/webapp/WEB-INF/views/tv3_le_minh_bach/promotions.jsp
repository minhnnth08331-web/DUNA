<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Đợt Giảm Giá &amp; Khuyến Mãi — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="campaigns" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Đợt Giảm Giá, Voucher &amp; Khuyến Mãi DUNA</h1>
            <p class="page-subtitle">Quản lý phát hành Voucher VIP lẻ, sinh lô mã hàng loạt, cấu hình điều kiện áp dụng, theo dõi lịch sử sử dụng &amp; chương trình khuyến mãi</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/promotions?uc=UC228" class="btn btn-outline btn-sm" style="color:var(--positive-ink);border-color:var(--positive-border);">Xuất Excel Khách VIP</a>
            <a href="${pageContext.request.contextPath}/VoucherServlet" class="btn btn-primary btn-sm">Quản lý Voucher chính</a>
        </div>
    </div>

    <div class="kpi-grid">
        <div class="stat-card">
            <div class="stat-label">Tổng số mã Voucher</div>
            <div class="stat-value">${not empty stat_total ? stat_total : 0}</div>
            <div class="stat-sub">Toàn bộ mã phát hành trên hệ thống</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Đang sẵn sàng sử dụng</div>
            <div class="stat-value" style="color:var(--positive);">${not empty stat_available ? stat_available : 0}</div>
            <div class="stat-sub">Còn hạn &amp; còn lượt áp dụng tại quầy</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Số lượt đã sử dụng</div>
            <div class="stat-value">${not empty stat_used ? stat_used : 0}</div>
            <div class="stat-sub">Ghi nhận tự động qua hóa đơn bán lẻ</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Tổng giá trị ưu đãi đã giảm</div>
            <div class="stat-value"><fmt:formatNumber value="${not empty stat_discount ? stat_discount : 0}" type="number" maxFractionDigits="0"/> đ</div>
            <div class="stat-sub">Tích lũy từ các đơn đã thanh toán</div>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/promotions?uc=UC222" class="duna-tab ${activeUc != 'UC225' && activeUc != 'UC227' && activeUc != 'UC164' && activeUc != 'UC165' && activeUc != 'UC169' ? 'active' : ''}">1. Danh sách &amp; Cấu hình Voucher</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC225" class="duna-tab ${activeUc == 'UC225' ? 'active' : ''}">2. Lịch sử sử dụng Voucher</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC227" class="duna-tab ${activeUc == 'UC227' || activeUc == 'UC164' ? 'active' : ''}">3. Thống kê tiền giảm giá</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC165" class="duna-tab ${activeUc == 'UC165' ? 'active' : ''}">4. Chương trình khuyến mãi</a>
        <a href="${pageContext.request.contextPath}/promotions?uc=UC169" class="duna-tab ${activeUc == 'UC169' ? 'active' : ''}">5. Đợt Flash Sale</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC225' || activeUc == 'UC227' || activeUc == 'UC164' || activeUc == 'UC165' || activeUc == 'UC169'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/promotions" class="filter-form">
                    <input type="hidden" name="uc" value="${activeUc}">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo mã voucher, mã đơn hàng hoặc tên chương trình...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Lọc dữ liệu</button>
                </form>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/promotions" class="filter-form">
                    <input type="hidden" name="uc" value="UC223">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm nhanh theo mã Voucher hoặc tên chương trình...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm Voucher</button>
                </form>
            </div>

            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title">Tạo Voucher VIP lẻ</h3>
                    <form method="post" action="${pageContext.request.contextPath}/promotions">
                        <input type="hidden" name="action" value="createVoucher">
                        <div class="duna-form-grid">
                            <div class="duna-field">
                                <label class="form-label">Mã Voucher</label>
                                <input type="text" name="voucherCode" class="form-control" placeholder="VD: VIP-15" required>
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Tên chương trình VIP</label>
                                <input type="text" name="voucherName" class="form-control" placeholder="Ưu đãi khách VIP" required>
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Hình thức giảm</label>
                                <select name="discountType" class="form-control">
                                    <option value="PERCENT">Theo phần trăm (%)</option>
                                    <option value="FIXED">Số tiền cố định (VNĐ)</option>
                                </select>
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Giá trị giảm</label>
                                <input type="number" name="discountValue" class="form-control" value="15" min="1">
                            </div>
                            <div class="duna-field duna-field-full">
                                <label class="form-label">Giá trị đơn hàng tối thiểu (VNĐ)</label>
                                <input type="number" name="minOrderValue" class="form-control" value="500000" min="0" step="10000">
                            </div>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-primary btn-sm">+ Tạo VIP lẻ</button>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title">Phát hành lô Voucher hàng loạt</h3>
                    <form method="post" action="${pageContext.request.contextPath}/promotions">
                        <input type="hidden" name="action" value="createPromoBatch">
                        <div class="duna-form-grid">
                            <div class="duna-field">
                                <label class="form-label">Tiền tố mã lô</label>
                                <input type="text" name="batchPrefix" class="form-control" value="DUNA26" placeholder="VD: DUNA26" required>
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Tên chiến dịch</label>
                                <input type="text" name="batchTen" class="form-control" value="Lô ưu đãi sự kiện" placeholder="Tên đợt phát hành">
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Mức giảm (VNĐ)</label>
                                <input type="number" name="batchAmount" class="form-control" value="100000" min="1000" step="10000">
                            </div>
                            <div class="duna-field">
                                <label class="form-label">Số lượng mã</label>
                                <input type="number" name="batchQty" class="form-control" value="5" min="1" max="50">
                            </div>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-secondary btn-sm">+ Sinh lô hàng loạt</button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Voucher &amp; Cấu hình Điều kiện / Gia hạn</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã</th><th>Tên chương trình</th><th>Giảm giá</th><th>Đơn tối thiểu</th><th>Giảm tối đa</th><th>Lượt tối đa (đã dùng)</th><th>Gia hạn (ngày)</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="v">
                            <tr>
                                <td>
                                    <form id="vf_${v.id}" method="post" action="${pageContext.request.contextPath}/promotions" style="display:none;">
                                        <input type="hidden" name="action" value="updateVoucherConfig">
                                        <input type="hidden" name="voucherId" value="${v.id}">
                                    </form>
                                    <code><c:out value="${v.maVoucher}"/></code>
                                </td>
                                <td><strong><c:out value="${v.tenChuongTrinh}"/></strong><br><small style="color:var(--muted);">${v.ngayBatDau} &rarr; ${v.ngayKetThuc}</small></td>
                                <td class="font-mono"><c:choose><c:when test="${v.loaiGiam == 'PERCENT'}">${v.giamGia}%</c:when><c:otherwise><fmt:formatNumber value="${v.giamGia}" type="number" maxFractionDigits="0"/> đ</c:otherwise></c:choose></td>
                                <td><input type="number" form="vf_${v.id}" name="minOrderValue" value="${v.donToiThieu}" class="form-control" style="width:105px;"></td>
                                <td><input type="number" form="vf_${v.id}" name="maxDiscountAmount" value="${v.giamToiDa != null ? v.giamToiDa : 0}" class="form-control" style="width:105px;"></td>
                                <td style="white-space:nowrap;">
                                    <input type="number" form="vf_${v.id}" name="usageLimit" value="${v.soLuong}" class="form-control" style="width:72px;display:inline-block;">
                                    <small style="color:var(--muted);">(${v.daDung})</small>
                                </td>
                                <td><input type="number" form="vf_${v.id}" name="addDays" value="0" class="form-control" style="width:68px;" title="Số ngày gia hạn thêm"></td>
                                <td style="white-space:nowrap;">
                                    <button type="submit" form="vf_${v.id}" class="btn btn-outline btn-xs">Lưu</button>
                                    <form method="post" action="${pageContext.request.contextPath}/promotions" style="display:inline;" onsubmit="return confirm('Vô hiệu hóa Voucher này trước hạn?');">
                                        <input type="hidden" name="action" value="disableVoucherEarly">
                                        <input type="hidden" name="voucherId" value="${v.id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Khóa</button>
                                    </form>
                                </td>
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
