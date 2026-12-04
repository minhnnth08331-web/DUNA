<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Báo Cáo Tài Chính & Chi Phí Vận Hành — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="finance-uc" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${param.error == 'invalid_expense'}">
        <div class="alert alert-danger">Số tiền hoặc danh mục chi phí không hợp lệ. Vui lòng nhập số tiền lớn hơn 0.</div>
    </c:if>

    <div class="page-header">
        <div>
            <h1 class="page-title">Báo Cáo Tài Chính &amp; Chi Phí Vận Hành</h1>
            <p class="page-subtitle">Theo dõi doanh thu, giá vốn hàng bán (COGS), chi phí cửa hàng, giá trị tồn kho và khách hàng VIP</p>
        </div>
    </div>

    <c:if test="${not empty dashboard}">
        <div class="kpi-grid" style="margin-bottom: 16px;">
            <div class="stat-card">
                <div class="stat-label">Tổng doanh thu (${not empty dashboard.total_orders_all ? dashboard.total_orders_all : 0} đơn)</div>
                <div class="stat-value"><fmt:formatNumber value="${not empty dashboard.total_revenue_all ? dashboard.total_revenue_all : 0}" type="number" maxFractionDigits="0"/> đ</div>
                <div class="stat-sub">Hôm nay: ${not empty dashboard.orders_today ? dashboard.orders_today : 0} đơn &bull; <fmt:formatNumber value="${not empty dashboard.revenue_today ? dashboard.revenue_today : 0}" type="number" maxFractionDigits="0"/> đ</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Giá vốn hàng bán (COGS)</div>
                <div class="stat-value"><fmt:formatNumber value="${not empty dashboard.total_cogs_all ? dashboard.total_cogs_all : 0}" type="number" maxFractionDigits="0"/> đ</div>
                <div class="stat-sub">Lợi nhuận gộp: <fmt:formatNumber value="${not empty dashboard.gross_profit_all ? dashboard.gross_profit_all : 0}" type="number" maxFractionDigits="0"/> đ</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Chi phí vận hành (${not empty dashboard.expense_count ? dashboard.expense_count : 0} khoản)</div>
                <div class="stat-value"><fmt:formatNumber value="${not empty dashboard.total_expenses_all ? dashboard.total_expenses_all : 0}" type="number" maxFractionDigits="0"/> đ</div>
                <div class="stat-sub">Mặt bằng, nhân sự POS, điện nước &amp; bao bì</div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Lợi nhuận ròng ước tính</div>
                <div class="stat-value" style="color:${(not empty dashboard.net_profit_all ? dashboard.net_profit_all : 0) >= 0 ? 'var(--positive)' : 'var(--negative)'};">
                    <fmt:formatNumber value="${not empty dashboard.net_profit_all ? dashboard.net_profit_all : 0}" type="number" maxFractionDigits="0"/> đ
                </div>
                <div class="stat-sub">Cảnh báo tồn thấp: ${not empty dashboard.low_stock_items ? dashboard.low_stock_items : 0} SKU</div>
            </div>
        </div>
    </c:if>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/finance?uc=UC242" class="duna-tab ${activeUc == 'UC242' || activeUc == 'UC246' || activeUc == 'UC250' ? 'active' : ''}">Top khách hàng VIP</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC231" class="duna-tab ${activeUc == 'UC231' ? 'active' : ''}">Chi phí vận hành</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC236" class="duna-tab ${activeUc == 'UC236' ? 'active' : ''}">Doanh thu theo tháng</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC247" class="duna-tab ${activeUc == 'UC247' || activeUc == 'UC243' ? 'active' : ''}">Tỷ lệ hủy đơn &amp; Đổi trả</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC248" class="duna-tab ${activeUc == 'UC248' ? 'active' : ''}">Hiệu quả Gợi ý Outfit</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC249" class="duna-tab ${activeUc == 'UC249' ? 'active' : ''}">Top Outfit bán chạy</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC240" class="duna-tab ${activeUc == 'UC240' ? 'active' : ''}">Lợi nhuận gộp sản phẩm</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC241" class="duna-tab ${activeUc == 'UC241' ? 'active' : ''}">Định giá tồn kho</a>
        <a href="${pageContext.request.contextPath}/finance?uc=UC245" class="duna-tab ${activeUc == 'UC244' || activeUc == 'UC245' ? 'active' : ''}">Nhật ký kiểm toán NV</a>
    </div>

    <div class="toolbar-section">
        <c:choose>
            <c:when test="${activeUc == 'UC231'}">
                <form method="get" action="${pageContext.request.contextPath}/finance" class="filter-form">
                    <input type="hidden" name="uc" value="UC231">
                    <div class="search-box-wrap" style="min-width:190px;">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm danh mục hoặc nội dung chi..." value="${keyword}">
                    </div>
                    <input type="date" name="fromDate" class="form-control" style="width:auto;" value="${fromDate}">
                    <input type="date" name="toDate" class="form-control" style="width:auto;" value="${toDate}">
                    <button type="submit" class="btn btn-outline btn-sm">Lọc</button>
                </form>
            </c:when>
            <c:when test="${activeUc == 'UC236' || activeUc == 'UC247' || activeUc == 'UC243'}">
                <form method="get" action="${pageContext.request.contextPath}/finance" class="filter-form">
                    <input type="hidden" name="uc" value="${activeUc}">
                    <span style="font-size:13px; color:var(--muted);">Thống kê 12 tháng trong năm:</span>
                    <select name="year" class="form-control" style="width:auto; min-width:120px;" onchange="this.form.submit()">
                        <option value="2026" ${year == 2026 ? 'selected' : ''}>Năm 2026</option>
                        <option value="2025" ${year == 2025 ? 'selected' : ''}>Năm 2025</option>
                    </select>
                </form>
            </c:when>
            <c:when test="${activeUc == 'UC240'}">
                <form method="get" action="${pageContext.request.contextPath}/finance" class="filter-form">
                    <input type="hidden" name="uc" value="UC240">
                    <div class="search-box-wrap" style="min-width:200px;">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm mã SP hoặc tên sản phẩm..." value="${keyword}">
                    </div>
                    <select name="sort" class="form-control" style="width:auto; min-width:210px;" onchange="this.form.submit()">
                        <option value="code_asc" ${sort == 'code_asc' || empty sort ? 'selected' : ''}>Sắp xếp: Mã SP (SP001 &rarr; SP100)</option>
                        <option value="profit_desc" ${sort == 'profit_desc' ? 'selected' : ''}>Sắp xếp: Lợi nhuận gộp cao &rarr; thấp</option>
                        <option value="revenue_desc" ${sort == 'revenue_desc' ? 'selected' : ''}>Sắp xếp: Doanh thu cao &rarr; thấp</option>
                        <option value="name_asc" ${sort == 'name_asc' ? 'selected' : ''}>Sắp xếp: Tên sản phẩm A &rarr; Z</option>
                    </select>
                    <button type="submit" class="btn btn-outline btn-sm">Lọc</button>
                </form>
            </c:when>
            <c:when test="${activeUc == 'UC244' || activeUc == 'UC245'}">
                <form method="get" action="${pageContext.request.contextPath}/finance" class="filter-form">
                    <input type="hidden" name="uc" value="UC245">
                    <div class="search-box-wrap" style="min-width:220px;">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm mã NV, tên NV, hành động (PAYMENT, PRICE)..." value="<c:out value='${keyword}'/>">
                    </div>
                    <input type="date" name="fromDate" class="form-control" style="width:auto;" value="${fromDate}">
                    <input type="date" name="toDate" class="form-control" style="width:auto;" value="${toDate}">
                    <button type="submit" class="btn btn-outline btn-sm">Tra cứu nhật ký</button>
                </form>
            </c:when>
            <c:otherwise>
                <div style="font-size:13px; color:var(--muted);">
                    Dữ liệu tài chính tổng hợp trực tiếp từ hệ thống đơn hàng, kho &amp; vận hành DUNA Men's Wear.
                </div>
            </c:otherwise>
        </c:choose>

        <div class="action-buttons">
            <c:if test="${activeUc == 'UC231'}">
                <button type="button" class="btn btn-primary btn-sm" onclick="toggleExpenseForm()">+ Ghi nhận chi phí</button>
            </c:if>
            <a href="${pageContext.request.contextPath}/OrderServlet?view=report" class="btn btn-outline btn-sm">Biểu đồ Doanh thu</a>
            <a href="${pageContext.request.contextPath}/finance?action=export&uc=${activeUc}&year=${year}&sort=${sort}&keyword=${keyword}" class="btn btn-outline btn-sm" style="color: var(--positive-ink); border-color: var(--positive-border); background: var(--surface);">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--positive)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><path d="M8 13l3 4"/><path d="M11 13l-3 4"/></svg>
                <span>Xuất Excel</span>
            </a>
        </div>
    </div>

    <c:if test="${activeUc == 'UC244' || activeUc == 'UC245'}">
        <div class="duna-card">
            <h3 class="duna-card-title">Ghi nhận Audit Log kiểm toán thủ công</h3>
            <form method="post" action="${pageContext.request.contextPath}/finance" class="duna-form-grid">
                <input type="hidden" name="action" value="recordAudit">
                <div class="duna-field">
                    <label class="form-label">Mã hành động *</label>
                    <input type="text" name="auditAction" class="form-control" value="PAYMENT_AUDIT" placeholder="VD: PAYMENT_AUDIT" required>
                </div>
                <div class="duna-field">
                    <label class="form-label">Bảng dữ liệu *</label>
                    <input type="text" name="entityName" class="form-control" value="payments" placeholder="VD: payments" required>
                </div>
                <div class="duna-field">
                    <label class="form-label">ID bản ghi</label>
                    <input type="text" name="entityId" class="form-control" value="1" placeholder="ID">
                </div>
                <div class="duna-field" style="grid-column:span 2;">
                    <label class="form-label">Nội dung ghi nhận kiểm toán *</label>
                    <input type="text" name="newValue" class="form-control" placeholder="Mô tả chi tiết thay đổi / kiểm toán..." required>
                </div>
                <div class="duna-field">
                    <button type="submit" class="btn btn-primary btn-sm">+ Ghi Audit Log</button>
                </div>
            </form>
        </div>
    </c:if>

    <c:if test="${activeUc == 'UC231'}">
        <div id="expenseCreateBox" class="panel" style="display:none; padding:16px 20px; margin-bottom:14px;">
            <div style="font-size:13.5px; font-weight:600; color:var(--text-primary); margin-bottom:12px;">Ghi nhận khoản chi phí vận hành mới</div>
            <form method="post" action="${pageContext.request.contextPath}/finance" style="display:flex; flex-wrap:wrap; gap:10px; align-items:flex-end;">
                <input type="hidden" name="action" value="addExpense">
                <input type="hidden" name="uc" value="UC231">
                <div style="min-width:200px; flex:1;">
                    <label class="form-label">Danh mục chi phí</label>
                    <select name="categoryId" class="form-control" required>
                        <c:forEach items="${expenseCategories}" var="cat">
                            <option value="${cat.expense_category_id}"><c:out value="${cat.category_name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div style="min-width:160px;">
                    <label class="form-label">Số tiền (VNĐ)</label>
                    <input type="number" name="amount" class="form-control font-mono" min="1000" step="1000" placeholder="VD: 1500000" required>
                </div>
                <div style="min-width:155px;">
                    <label class="form-label">Ngày chi</label>
                    <input type="date" id="expDateInp" name="expenseDate" class="form-control" required>
                </div>
                <div style="min-width:240px; flex:1.5;">
                    <label class="form-label">Mô tả nội dung chi</label>
                    <input type="text" name="description" class="form-control" maxlength="250" placeholder="VD: Thanh toán tiền điện cửa hàng tháng 11" required>
                </div>
                <div style="display:flex; gap:6px;">
                    <button type="submit" class="btn btn-primary btn-sm">Lưu khoản chi</button>
                    <button type="button" class="btn btn-outline btn-sm" onclick="toggleExpenseForm()">Đóng</button>
                </div>
            </form>
        </div>
    </c:if>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
<script>
    function toggleExpenseForm() {
        var box = document.getElementById('expenseCreateBox');
        if (!box) return;
        var isHidden = box.style.display === 'none' || !box.style.display;
        box.style.display = isHidden ? 'block' : 'none';
        var dInp = document.getElementById('expDateInp');
        if (isHidden && dInp && !dInp.value) {
            var now = new Date();
            dInp.value = now.getFullYear() + '-' + String(now.getMonth() + 1).padStart(2, '0') + '-' + String(now.getDate()).padStart(2, '0');
        }
    }
</script>
</body>
</html>
