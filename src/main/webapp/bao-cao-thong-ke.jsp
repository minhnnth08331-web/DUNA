<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:if test="${stat_totalRevenueToday == null}">
    <c:redirect url="/OrderServlet?view=report" />
</c:if>
<jsp:useBean id="now" class="java.util.Date" />
<fmt:formatDate var="todayStr" value="${now}" pattern="dd/MM/yyyy" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo thống kê — DUNA Men's Wear</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
    .report-page-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-end;
        gap: 16px;
        margin-bottom: 24px;
        padding-bottom: 16px;
        border-bottom: 1px solid var(--border);
        flex-wrap: wrap;
    }
    .report-title-group h1 {
        font-size: 24px;
        font-weight: 500;
        letter-spacing: -0.015em;
        color: var(--text-primary);
        margin: 0 0 4px 0;
    }
    .report-title-group p {
        font-size: 13.5px;
        color: var(--muted);
        margin: 0;
    }
    .report-date-tag {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        height: 32px;
        padding: 0 12px;
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-control);
        font-size: 12.5px;
        font-weight: 500;
        color: var(--muted);
        font-variant-numeric: tabular-nums;
    }

    .report-filter-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 16px 20px;
        margin-bottom: 24px;
        box-shadow: var(--shadow-subtle);
    }
    .report-filter-inner {
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 16px;
        flex-wrap: wrap;
    }
    .year-selector-wrap {
        display: flex;
        align-items: center;
        gap: 12px;
    }
    .year-selector-wrap label {
        font-size: 13px;
        font-weight: 500;
        color: var(--muted);
        margin: 0;
    }
    .year-select {
        height: 36px;
        border: 1px solid var(--control-border);
        border-radius: var(--radius-control);
        padding: 0 12px;
        font-size: 13.5px;
        font-weight: 500;
        color: var(--text-primary);
        background: var(--surface);
        min-width: 140px;
    }

    /* 4 Primary Stat Cards */
    .report-kpi-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 16px;
        margin-bottom: 24px;
    }
    @media (max-width: 1180px) {
        .report-kpi-grid { grid-template-columns: repeat(2, 1fr); }
    }
    @media (max-width: 640px) {
        .report-kpi-grid { grid-template-columns: 1fr; }
    }
    .kpi-card-clean {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 20px;
        box-shadow: var(--shadow-subtle);
        display: flex;
        flex-direction: column;
        gap: 8px;
    }
    .kpi-label {
        font-size: 13px;
        font-weight: 400;
        color: var(--muted);
    }
    .kpi-val {
        font-size: 28px;
        font-weight: 500;
        line-height: 1.1;
        letter-spacing: -0.02em;
        color: var(--text-primary);
        font-variant-numeric: tabular-nums;
    }
    .kpi-val.is-accent {
        color: var(--brand-accent);
    }
    .kpi-desc {
        font-size: 12px;
        color: var(--faint);
        line-height: 1.4;
    }

    /* Asymmetric Analytics Row: 2/3 Chart + 1/3 Category Stock Ranked List */
    .report-analytics-grid {
        display: grid;
        grid-template-columns: 2fr 1fr;
        gap: 20px;
        margin-bottom: 24px;
        align-items: stretch;
    }
    @media (max-width: 1100px) {
        .report-analytics-grid { grid-template-columns: 1fr; }
    }
    .report-chart-card, .report-section-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 20px 24px;
        box-shadow: var(--shadow-subtle);
    }
    .report-chart-card {
        display: flex;
        flex-direction: column;
        justify-content: space-between;
    }
    .chart-highlights-grid {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 12px;
        margin-top: 18px;
        padding-top: 16px;
        border-top: 1px solid var(--border);
    }
    @media (max-width: 860px) {
        .chart-highlights-grid { grid-template-columns: 1fr 1fr; }
    }
    .report-chart-header, .section-card-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        gap: 12px;
        flex-wrap: wrap;
        margin-bottom: 16px;
        padding-bottom: 12px;
        border-bottom: 1px solid var(--border);
    }
    .chart-title-area h3, .section-card-title {
        margin: 0;
        font-size: 16px;
        font-weight: 500;
        color: var(--text-primary);
    }
    .chart-title-area p {
        margin: 4px 0 0;
        font-size: 12.5px;
        color: var(--muted);
    }
    .chart-control-cluster {
        display: flex;
        align-items: center;
        gap: 8px;
    }

    /* Ranked Bar List for Category Stock */
    .stock-rank-list {
        display: flex;
        flex-direction: column;
        gap: 12px;
    }
    .stock-rank-item {
        display: flex;
        flex-direction: column;
        gap: 4px;
    }
    .stock-rank-meta {
        display: flex;
        justify-content: space-between;
        align-items: center;
        font-size: 13px;
    }
    .stock-rank-name {
        color: var(--text-primary);
        font-weight: 500;
    }
    .stock-rank-qty {
        font-family: var(--font-mono);
        font-variant-numeric: tabular-nums;
        font-size: 12.5px;
        color: var(--muted);
    }
    .stock-rank-track {
        width: 100%;
        height: 4px;
        background: var(--raised);
        border-radius: 2px;
        overflow: hidden;
    }
    .stock-rank-fill {
        height: 100%;
        background: var(--brand-accent);
        border-radius: 2px;
    }

    /* Secondary Summary Strip inside right column */
    .secondary-metrics-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 12px;
        margin-top: 20px;
        padding-top: 16px;
        border-top: 1px solid var(--border);
    }
    .secondary-metric-box {
        background: var(--raised);
        border: 1px solid var(--border);
        border-radius: var(--radius-control);
        padding: 12px;
    }
    .secondary-metric-label {
        font-size: 12px;
        color: var(--muted);
        margin-bottom: 4px;
    }
    .secondary-metric-val {
        font-family: var(--font-mono);
        font-variant-numeric: tabular-nums;
        font-size: 15px;
        font-weight: 500;
        color: var(--text-primary);
    }

    .table-filter-select {
        height: 32px;
        border: 1px solid var(--control-border);
        border-radius: var(--radius-control);
        padding: 0 24px 0 8px;
        min-width: 108px;
        font-size: 12.5px;
        font-weight: 500;
        color: var(--text-primary);
        background: var(--surface);
        cursor: pointer;
    }

    .report-table {
        width: 100%;
        border-collapse: collapse;
        font-size: 13.5px;
    }
    .report-table th {
        background: var(--raised);
        color: var(--muted);
        font-size: 12px;
        font-weight: 500;
        padding: 12px 16px;
        border-bottom: 1px solid var(--border);
        text-align: left;
        white-space: nowrap;
    }
    .report-table th.th-money,
    .report-table td.th-money {
        text-align: right;
    }
    .report-table td {
        padding: 12px 16px;
        border-bottom: 1px solid var(--rule);
        vertical-align: middle;
        color: var(--text);
    }
    .report-table tr:last-child td {
        border-bottom: none;
    }
    .report-table tbody tr:hover {
        background-color: var(--surface-hover);
    }

    /* Formula Modal */
    .formula-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 16px;
        margin: 16px 0;
    }
    @media (max-width: 640px) {
        .formula-grid { grid-template-columns: 1fr; }
    }
    .formula-card {
        background: var(--raised);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 16px;
        display: flex;
        flex-direction: column;
        gap: 8px;
    }
    .formula-badge {
        font-size: 12.5px;
        font-weight: 500;
        color: var(--text-primary);
    }
    .formula-math-box {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-control);
        padding: 8px 12px;
        font-family: var(--font-mono);
        font-size: 12.5px;
        font-weight: 500;
        color: var(--brand-accent);
    }
    .formula-desc {
        font-size: 12.5px;
        color: var(--muted);
        line-height: 1.5;
    }
    </style>
</head>
<body>
    <c:set var="activeNav" value="finance" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<main class="container">
    <div class="report-page-header">
        <div class="report-title-group">
            <h1>Báo cáo thống kê và tài chính</h1>
            <p>Doanh thu thuần, giá vốn hàng bán (COGS), lợi nhuận gộp và tồn kho theo kỳ</p>
        </div>
        <div class="report-date-tag">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
            <span>Ngày lập: ${todayStr}</span>
        </div>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger" style="margin-bottom: 24px;">${error}</div>
    </c:if>

    <div class="report-filter-card">
        <form action="${pageContext.request.contextPath}/OrderServlet" method="get" id="filterReportForm" style="margin: 0; width: 100%;">
            <input type="hidden" name="view" value="report">
            <div class="report-filter-inner">
                <div class="year-selector-wrap">
                    <label for="nam">Kỳ thống kê</label>
                    <select name="nam" id="nam" class="year-select" onchange="submitReportFilter()">
                        <c:forEach var="y" begin="2020" end="2120">
                            <option value="${y}" ${filterYear == y ? 'selected' : ''}>Năm ${y}</option>
                        </c:forEach>
                    </select>
                </div>

                <div style="display: flex; gap: 8px; align-items: center;">
                    <button type="button" class="btn btn-outline" onclick="openModal('modalExplainFormula')">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                        <span>Công thức tính</span>
                    </button>
                    <button type="button" class="btn btn-primary" onclick="exportReportExcel()">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                        <span>Xuất Excel</span>
                    </button>
                </div>
            </div>
        </form>
    </div>

    <!-- 4 COMPACT PRIMARY STATS -->
    <div class="report-kpi-grid">
        <div class="kpi-card-clean">
            <div class="kpi-label">Doanh thu hôm nay</div>
            <div class="kpi-val font-mono">
                <fmt:formatNumber value="${not empty stat_totalRevenueToday ? stat_totalRevenueToday : 0}" type="number" groupingUsed="true"/> đ
            </div>
            <div class="kpi-desc">Ghi nhận trong ngày ${todayStr}</div>
        </div>

        <div class="kpi-card-clean">
            <div class="kpi-label">Lợi nhuận gộp hôm nay</div>
            <div class="kpi-val font-mono">
                <fmt:formatNumber value="${not empty stat_grossProfitToday ? stat_grossProfitToday : 0}" type="number" groupingUsed="true"/> đ
            </div>
            <div class="kpi-desc">Doanh thu thuần trừ giá vốn</div>
        </div>

        <div class="kpi-card-clean">
            <div class="kpi-label">Doanh thu năm ${filterYear}</div>
            <div class="kpi-val font-mono">
                <fmt:formatNumber value="${not empty stat_totalRevenueYear ? stat_totalRevenueYear : 0}" type="number" groupingUsed="true"/> đ
            </div>
            <div class="kpi-desc">Lũy kế đơn đã thanh toán năm ${filterYear}</div>
        </div>

        <div class="kpi-card-clean">
            <div class="kpi-label">Lợi nhuận năm ${filterYear}</div>
            <div class="kpi-val is-accent font-mono">
                <fmt:formatNumber value="${not empty stat_grossProfitYear ? stat_grossProfitYear : 0}" type="number" groupingUsed="true"/> đ
            </div>
            <div class="kpi-desc tabular">Biên lợi nhuận gộp: ${stat_profitMarginYear}%</div>
        </div>
    </div>

    <!-- MAIN CHART (2/3) + INVENTORY RANKED LIST & ALL-TIME TOTALS (1/3) -->
    <div class="report-analytics-grid">
        <div class="report-chart-card">
            <div class="report-chart-header">
                <div class="chart-title-area">
                    <h3>Doanh thu và lợi nhuận gộp năm ${filterYear}</h3>
                    <p>Cột trung tính: Doanh thu thuần &middot; Đường nhấn: Lợi nhuận gộp</p>
                </div>
                <span class="code-pill">Đơn vị: đ</span>
            </div>
            <div style="flex: 1; min-height: 360px; position: relative;">
                <canvas id="revenueChart"></canvas>
            </div>
            <div class="chart-highlights-grid">
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Tháng đỉnh doanh thu</div>
                    <div class="secondary-metric-val" id="hlPeakRevMonth">—</div>
                    <div class="kpi-desc font-mono" id="hlPeakRevVal" style="margin-top:2px;">0 đ</div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Tháng đỉnh lợi nhuận</div>
                    <div class="secondary-metric-val" id="hlPeakProfitMonth" style="color:var(--brand-accent);">—</div>
                    <div class="kpi-desc font-mono" id="hlPeakProfitVal" style="margin-top:2px;">0 đ</div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">TB / tháng có đơn</div>
                    <div class="secondary-metric-val" id="hlAvgMonthRev">0 đ</div>
                    <div class="kpi-desc" id="hlActiveMonths" style="margin-top:2px;">0/12 tháng hoạt động</div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Tỷ lệ hoàn tất đơn</div>
                    <div class="secondary-metric-val" style="color:var(--positive);">
                        ${not empty stat_completedOrders ? stat_completedOrders : 0} đơn
                    </div>
                    <div class="kpi-desc" style="margin-top:2px;">Đã hủy: ${not empty stat_cancelledOrders ? stat_cancelledOrders : 0} đơn</div>
                </div>
            </div>
        </div>

        <div class="report-section-card" style="display: flex; flex-direction: column; justify-content: space-between;">
            <div>
                <div class="section-card-header">
                    <h3 class="section-card-title">Tồn kho theo danh mục</h3>
                    <span class="code-pill">${not empty stat_totalInventory ? stat_totalInventory : 0} SP</span>
                </div>
                <div class="stock-rank-list" style="gap: 10px;">
                    <c:choose>
                        <c:when test="${not empty categoryStock}">
                            <c:set var="invDenominator" value="${not empty stat_totalInventory and stat_totalInventory > 0 ? stat_totalInventory : 1}" />
                            <c:forEach var="item" items="${categoryStock}">
                                <c:if test="${item.soLuongTon > 0}">
                                    <c:set var="barPct" value="${(item.soLuongTon * 100) / invDenominator}" />
                                    <div class="stock-rank-item">
                                        <div class="stock-rank-meta">
                                            <span class="stock-rank-name">${item.danhMuc}</span>
                                            <span class="stock-rank-qty"><fmt:formatNumber value="${item.soLuongTon}" type="number" groupingUsed="true"/> SP</span>
                                        </div>
                                        <div class="stock-rank-track">
                                            <div class="stock-rank-fill" style="width: ${barPct > 100 ? 100 : (barPct < 2 ? 2 : barPct)}%;"></div>
                                        </div>
                                    </div>
                                </c:if>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <div style="text-align: center; color: var(--muted); padding: 24px 12px; font-size: 13px;">Không có dữ liệu tồn kho</div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="secondary-metrics-grid">
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Doanh thu toàn bộ</div>
                    <div class="secondary-metric-val">
                        <fmt:formatNumber value="${not empty stat_totalRevenueAllTime ? stat_totalRevenueAllTime : 0}" type="number" groupingUsed="true"/> đ
                    </div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Bán ra năm ${filterYear}</div>
                    <div class="secondary-metric-val">
                        <fmt:formatNumber value="${not empty stat_totalSoldYear ? stat_totalSoldYear : 0}" type="number" groupingUsed="true"/> SP
                    </div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Bán ra toàn bộ</div>
                    <div class="secondary-metric-val">
                        <fmt:formatNumber value="${not empty stat_totalSold ? stat_totalSold : 0}" type="number" groupingUsed="true"/> SP
                    </div>
                </div>
                <div class="secondary-metric-box">
                    <div class="secondary-metric-label">Tổng tồn kho</div>
                    <div class="secondary-metric-val">
                        <fmt:formatNumber value="${not empty stat_totalInventory ? stat_totalInventory : 0}" type="number" groupingUsed="true"/> SP
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- TOP 10 BEST SELLERS -->
    <div class="report-section-card" style="margin-bottom: 24px;">
        <div class="section-card-header">
            <div style="display: flex; align-items: center; gap: 8px;">
                <h3 class="section-card-title">Top 10 sản phẩm bán chạy</h3>
                <span class="code-pill">Tháng ${thangTop5}/${filterYearTop5}</span>
            </div>
            <div style="display: flex; align-items: center; gap: 8px;">
                <select name="thangTop5" id="thangTop5" form="filterReportForm" class="table-filter-select" onchange="submitReportFilter()">
                    <c:forEach var="m" begin="1" end="12">
                        <option value="${m}" ${thangTop5 == m ? 'selected' : ''}>Tháng ${m}</option>
                    </c:forEach>
                </select>
                <select name="namTop5" id="namTop5" form="filterReportForm" class="table-filter-select" onchange="submitReportFilter()">
                    <c:forEach var="y" begin="2020" end="2120">
                        <option value="${y}" ${filterYearTop5 == y ? 'selected' : ''}>Năm ${y}</option>
                    </c:forEach>
                </select>
            </div>
        </div>
        <div class="table-wrap">
            <table class="report-table">
                <thead>
                    <tr>
                        <th style="width: 56px; text-align: center;">STT</th>
                        <th>Tên sản phẩm</th>
                        <th style="width: 88px; text-align: center;">Kỳ</th>
                        <th style="width: 96px; text-align: right;">Đã bán</th>
                        <th class="th-money" style="width: 160px;">Doanh thu</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty topProducts}">
                            <c:forEach var="item" items="${topProducts}">
                                <tr>
                                    <td style="text-align: center;" class="font-mono">${item.stt}</td>
                                    <td style="font-weight: 500; color: var(--text-primary);">${item.tenSP}</td>
                                    <td style="text-align: center; color: var(--muted); font-size: 12.5px;" class="font-mono">${item.thang}/${item.nam}</td>
                                    <td style="text-align: right; font-weight: 500;" class="font-mono">${item.daBan}</td>
                                    <td class="money font-mono th-money" style="font-weight: 500; color: var(--text-primary);">
                                        <fmt:formatNumber value="${item.doanhThu}" type="number" groupingUsed="true"/> đ
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="5" style="text-align: center; color: var(--muted); padding: 32px 16px;">Không có dữ liệu trong khoảng thời gian này</td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>

    <!-- SOLD PRODUCTS LEDGER -->
    <div class="report-section-card" style="margin-bottom: 24px;">
        <div class="section-card-header">
            <div style="display: flex; align-items: center; gap: 8px;">
                <h3 class="section-card-title">Sổ kê chi tiết sản phẩm đã bán</h3>
                <span class="code-pill">Tháng ${thangDaBan}/${filterYearDaBan}</span>
            </div>
            <div style="display: flex; align-items: center; gap: 8px;">
                <label for="thangDaBan" style="font-size: 12.5px; color: var(--muted); font-weight: 500; margin: 0;">Lọc theo</label>
                <select name="thangDaBan" id="thangDaBan" form="filterReportForm" class="table-filter-select" onchange="submitReportFilter()">
                    <c:forEach var="m" begin="1" end="12">
                        <option value="${m}" ${thangDaBan == m ? 'selected' : ''}>Tháng ${m}</option>
                    </c:forEach>
                </select>
                <select name="namDaBan" id="namDaBan" form="filterReportForm" class="table-filter-select" onchange="submitReportFilter()">
                    <c:forEach var="y" begin="2020" end="2120">
                        <option value="${y}" ${filterYearDaBan == y ? 'selected' : ''}>Năm ${y}</option>
                    </c:forEach>
                </select>
            </div>
        </div>
        <div class="table-wrap">
            <table id="soldProductsTable" class="report-table duna-datatable">
                <thead>
                    <tr>
                        <th style="width: 56px; text-align: center;">STT</th>
                        <th style="width: 136px; text-align: center;">Mã sản phẩm</th>
                        <th>Tên sản phẩm</th>
                        <th style="width: 176px; text-align: center;">Phân loại</th>
                        <th style="width: 156px; text-align: center;">Thời gian bán</th>
                        <th style="width: 88px; text-align: right;">Số lượng</th>
                        <th class="th-money" style="width: 156px;">Thành tiền</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty soldProducts}">
                            <c:forEach var="item" items="${soldProducts}">
                                <tr>
                                    <td style="text-align: center;" class="font-mono">${item.stt}</td>
                                    <td style="text-align: center;"><span class="code-pill">${item.maSP}</span></td>
                                    <td style="font-weight: 500; color: var(--text-primary);">${item.tenSP}</td>
                                    <td style="text-align: center;">
                                        <span class="badge badge-neutral">${not empty item.phanLoai ? item.phanLoai : 'Thời trang nam'}</span>
                                    </td>
                                    <td style="text-align: center; color: var(--muted); font-size: 12.5px;" class="font-mono">${item.thoiGian}</td>
                                    <td style="text-align: right; font-weight: 500;" class="font-mono">${item.soLuong}</td>
                                    <td class="money font-mono th-money" style="font-weight: 500; color: var(--text-primary);">
                                        <fmt:formatNumber value="${item.thanhTien}" type="number" groupingUsed="true"/> đ
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td colspan="7" style="text-align: center; color: var(--muted); padding: 40px 16px;">Không có dữ liệu bán hàng trong khoảng thời gian này</td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </div>
</main>

<!-- MODAL GIẢI THÍCH CÔNG THỨC -->
<div class="modal-bg" id="modalExplainFormula">
    <div class="modal-box" style="max-width: 720px; width: 95%;">
        <button class="close-btn" type="button" onclick="closeModal('modalExplainFormula')">&times;</button>
        <div class="modal-header">
            <div>
                <h3 class="modal-title">Quy tắc tính doanh thu và lợi nhuận</h3>
                <div style="font-size: 13px; color: var(--muted); margin-top: 4px;">Phương pháp hạch toán sổ cái của hệ thống bán lẻ DUNA</div>
            </div>
        </div>

        <div class="formula-grid">
            <div class="formula-card">
                <span class="formula-badge">1. Doanh thu thuần</span>
                <div class="formula-math-box">Doanh thu = &Sigma; Tiền thực thu đơn đã thanh toán</div>
                <div class="formula-desc">
                    Tổng tiền thực nhận sau khi trừ ưu đãi VIP và voucher. Đơn hủy hoặc đơn chờ chưa thanh toán không được ghi nhận vào doanh thu.
                </div>
            </div>

            <div class="formula-card">
                <span class="formula-badge">2. Giá vốn hàng bán (COGS)</span>
                <div class="formula-math-box">Giá vốn = &Sigma; (Giá nhập lúc bán &times; Số lượng)</div>
                <div class="formula-desc">
                    Lưu vết theo giá nhập kho của từng biến thể màu và size tại thời điểm xuất kho bán lẻ.
                </div>
            </div>

            <div class="formula-card">
                <span class="formula-badge">3. Lợi nhuận gộp</span>
                <div class="formula-math-box">Lợi nhuận gộp = Doanh thu thuần &minus; Giá vốn</div>
                <div class="formula-desc">
                    Phần thặng dư giữ lại sau khi trừ chi phí nhập hàng, dùng để chi trả vận hành cửa hàng và lợi nhuận ròng.
                </div>
            </div>

            <div class="formula-card">
                <span class="formula-badge">4. Tỷ suất biên lợi nhuận</span>
                <div class="formula-math-box">Biên = (Lợi nhuận gộp / Doanh thu) &times; 100%</div>
                <div class="formula-desc">
                    Biên năm ${filterYear} đạt <strong style="color: var(--text-primary);">${stat_profitMarginYear}%</strong>, tương đương <strong style="color: var(--text-primary);"><fmt:formatNumber value="${not empty stat_totalRevenueYear and stat_totalRevenueYear > 0 ? (stat_grossProfitYear * 100000 / stat_totalRevenueYear) : 53400}" maxFractionDigits="0"/> đ</strong> lãi gộp trên mỗi 100.000 đ doanh thu.
                </div>
            </div>
        </div>

        <div style="background: var(--raised); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 12px 16px; margin-top: 12px; font-size: 13px;">
            <div style="font-weight: 500; color: var(--text-primary); margin-bottom: 8px;">Số liệu thực tế năm ${filterYear}</div>
            <div style="color: var(--muted); display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; font-family: var(--font-mono); font-size: 12.5px;" class="tabular">
                <div>Doanh thu: <strong style="color: var(--text-primary);"><fmt:formatNumber value="${not empty stat_totalRevenueYear ? stat_totalRevenueYear : 0}" type="number" groupingUsed="true"/> đ</strong></div>
                <div>Lợi nhuận: <strong style="color: var(--positive);"><fmt:formatNumber value="${not empty stat_grossProfitYear ? stat_grossProfitYear : 0}" type="number" groupingUsed="true"/> đ</strong></div>
                <div>Biên: <strong style="color: var(--brand-accent);">${stat_profitMarginYear}%</strong></div>
            </div>
        </div>

        <div class="modal-footer">
            <button type="button" class="btn btn-primary" onclick="closeModal('modalExplainFormula')">Đóng</button>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />

<script>
    function openModal(id) {
        var m = document.getElementById(id);
        if (m) m.classList.add('open');
    }
    function closeModal(id) {
        var m = document.getElementById(id);
        if (m) m.classList.remove('open');
    }

    if ('scrollRestoration' in history) {
        history.scrollRestoration = 'manual';
    }

    function submitReportFilter() {
        sessionStorage.setItem('reportScrollPos', window.scrollY || document.documentElement.scrollTop);
        document.getElementById('filterReportForm').submit();
    }

    function exportReportExcel() {
        const form = document.getElementById('filterReportForm');
        const params = new URLSearchParams(new FormData(form));
        params.set('export', 'excel');

        const thangTop5 = document.getElementById('thangTop5');
        const namTop5 = document.getElementById('namTop5');
        const thangDaBan = document.getElementById('thangDaBan');
        const namDaBan = document.getElementById('namDaBan');
        if (thangTop5) params.set('thangTop5', thangTop5.value);
        if (namTop5) params.set('namTop5', namTop5.value);
        if (thangDaBan) params.set('thangDaBan', thangDaBan.value);
        if (namDaBan) params.set('namDaBan', namDaBan.value);

        window.location.href = '${pageContext.request.contextPath}/OrderServlet?' + params.toString();
    }

    (function restoreScrollEarly() {
        const savedScrollPos = sessionStorage.getItem('reportScrollPos');
        if (savedScrollPos !== null) {
            const pos = parseInt(savedScrollPos, 10);
            if (!isNaN(pos)) {
                document.documentElement.style.scrollBehavior = 'auto';
                window.scrollTo(0, pos);
            }
        }
    })();

    var revenueChartInstance = null;

    function getChartPalette() {
        var isDark = document.documentElement.classList.contains('dark-mode');
        return {
            gridColor: isDark ? 'rgba(237, 237, 237, 0.08)' : 'rgba(28, 27, 24, 0.08)',
            labelColor: isDark ? '#85858b' : '#757168',
            barColor: isDark ? 'rgba(237, 237, 237, 0.16)' : 'rgba(28, 27, 24, 0.14)',
            barHover: isDark ? 'rgba(237, 237, 237, 0.28)' : 'rgba(28, 27, 24, 0.26)',
            lineColor: isDark ? '#6aa4d8' : '#1f4e79',
            lineFill: isDark ? 'rgba(106, 164, 216, 0.10)' : 'rgba(31, 78, 121, 0.08)',
            pointBg: isDark ? '#19191b' : '#ffffff',
            tooltipBg: isDark ? '#232325' : '#1c1b18'
        };
    }

    document.addEventListener("DOMContentLoaded", function() {
        const savedScrollPos = sessionStorage.getItem('reportScrollPos');
        if (savedScrollPos !== null) {
            const pos = parseInt(savedScrollPos, 10);
            if (!isNaN(pos)) {
                document.documentElement.style.scrollBehavior = 'auto';
                window.scrollTo(0, pos);
                let attempts = 0;
                const scrollInterval = setInterval(() => {
                    window.scrollTo(0, pos);
                    attempts++;
                    if (attempts >= 10) {
                        clearInterval(scrollInterval);
                        sessionStorage.removeItem('reportScrollPos');
                        document.documentElement.style.scrollBehavior = '';
                    }
                }, 40);
            } else {
                sessionStorage.removeItem('reportScrollPos');
            }
        }

        const ctx = document.getElementById('revenueChart').getContext('2d');
        const revenueData = ${not empty stat_monthlyRevenue ? stat_monthlyRevenue : '[]'};
        const profitData = ${not empty stat_monthlyProfit ? stat_monthlyProfit : '[]'};
        const soldData = ${not empty stat_monthlySold ? stat_monthlySold : '[]'};
        const pal = getChartPalette();

        (function fillChartHighlights() {
            var peakRev = -1, peakRevIdx = -1, peakProf = -1, peakProfIdx = -1;
            var sumRev = 0, activeCount = 0;
            for (var i = 0; i < revenueData.length; i++) {
                var r = Number(revenueData[i] || 0);
                var p = Number(profitData[i] || 0);
                if (r > 0) { sumRev += r; activeCount++; }
                if (r > peakRev) { peakRev = r; peakRevIdx = i; }
                if (p > peakProf) { peakProf = p; peakProfIdx = i; }
            }
            var mEl = document.getElementById('hlPeakRevMonth');
            var vEl = document.getElementById('hlPeakRevVal');
            var pmEl = document.getElementById('hlPeakProfitMonth');
            var pvEl = document.getElementById('hlPeakProfitVal');
            var avgEl = document.getElementById('hlAvgMonthRev');
            var actEl = document.getElementById('hlActiveMonths');
            if (mEl && peakRevIdx >= 0 && peakRev > 0) {
                mEl.textContent = 'Tháng ' + (peakRevIdx + 1);
                vEl.textContent = peakRev.toLocaleString('vi-VN') + ' đ';
            }
            if (pmEl && peakProfIdx >= 0 && peakProf > 0) {
                pmEl.textContent = 'Tháng ' + (peakProfIdx + 1);
                pvEl.textContent = peakProf.toLocaleString('vi-VN') + ' đ';
            }
            if (avgEl && activeCount > 0) {
                avgEl.textContent = Math.round(sumRev / activeCount).toLocaleString('vi-VN') + ' đ';
                actEl.textContent = activeCount + '/12 tháng có phát sinh';
            }
        })();

        revenueChartInstance = new Chart(ctx, {
            data: {
                labels: ['T1', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'T8', 'T9', 'T10', 'T11', 'T12'],
                datasets: [
                    {
                        type: 'bar',
                        label: 'Doanh thu thuần',
                        data: revenueData,
                        backgroundColor: pal.barColor,
                        hoverBackgroundColor: pal.barHover,
                        borderWidth: 0,
                        borderRadius: 4,
                        barPercentage: 0.52,
                        categoryPercentage: 0.8,
                        order: 2
                    },
                    {
                        type: 'line',
                        label: 'Lợi nhuận gộp',
                        data: profitData,
                        borderColor: pal.lineColor,
                        backgroundColor: pal.lineFill,
                        borderWidth: 2,
                        pointBackgroundColor: pal.pointBg,
                        pointBorderColor: pal.lineColor,
                        pointBorderWidth: 1.5,
                        pointRadius: 3.5,
                        pointHoverRadius: 5,
                        tension: 0.25,
                        fill: true,
                        order: 1
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: true,
                        position: 'top',
                        align: 'end',
                        labels: {
                            font: { family: "'Plus Jakarta Sans', sans-serif", size: 12, weight: '500' },
                            color: pal.labelColor,
                            boxWidth: 12,
                            padding: 16
                        }
                    },
                    tooltip: {
                        backgroundColor: pal.tooltipBg,
                        titleFont: { size: 12.5, family: "'Plus Jakarta Sans', sans-serif", weight: '500' },
                        bodyFont: { size: 12.5, family: "'JetBrains Mono', monospace" },
                        padding: 12,
                        cornerRadius: 8,
                        displayColors: false,
                        callbacks: {
                            label: function(context) {
                                const idx = context.dataIndex;
                                const soldQty = soldData[idx] || 0;
                                return [
                                    context.dataset.label + ': ' + Number(context.raw || 0).toLocaleString('vi-VN') + ' đ',
                                    'Số lượng bán: ' + Number(soldQty).toLocaleString('vi-VN') + ' SP'
                                ];
                            }
                        }
                    }
                },
                scales: {
                    x: {
                        grid: { display: false },
                        border: { display: false },
                        ticks: {
                            font: { family: "'JetBrains Mono', monospace", size: 11.5 },
                            color: pal.labelColor
                        }
                    },
                    y: {
                        grid: { color: pal.gridColor },
                        border: { display: false },
                        ticks: {
                            font: { family: "'JetBrains Mono', monospace", size: 11.5 },
                            color: pal.labelColor,
                            callback: function(value) {
                                if (value >= 1000000) return (value / 1000000) + 'M';
                                return value.toLocaleString('vi-VN');
                            }
                        }
                    }
                }
            }
        });

        window.addEventListener('duna:themechange', function() {
            if (!revenueChartInstance) return;
            var p = getChartPalette();
            revenueChartInstance.data.datasets[0].backgroundColor = p.barColor;
            revenueChartInstance.data.datasets[0].hoverBackgroundColor = p.barHover;
            revenueChartInstance.data.datasets[1].borderColor = p.lineColor;
            revenueChartInstance.data.datasets[1].backgroundColor = p.lineFill;
            revenueChartInstance.data.datasets[1].pointBackgroundColor = p.pointBg;
            revenueChartInstance.data.datasets[1].pointBorderColor = p.lineColor;
            revenueChartInstance.options.plugins.legend.labels.color = p.labelColor;
            revenueChartInstance.options.plugins.tooltip.backgroundColor = p.tooltipBg;
            revenueChartInstance.options.scales.x.ticks.color = p.labelColor;
            revenueChartInstance.options.scales.y.grid.color = p.gridColor;
            revenueChartInstance.options.scales.y.ticks.color = p.labelColor;
            revenueChartInstance.update();
        });

        document.querySelectorAll('.modal-bg').forEach(function(modal) {
            modal.addEventListener('click', function(event) {
                if (event.target === modal) modal.classList.remove('open');
            });
        });
    });
</script>
</body>
</html>
