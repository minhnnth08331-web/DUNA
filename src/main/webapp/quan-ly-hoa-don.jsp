<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<% if (request.getAttribute("listDH") == null) {
    response.sendRedirect(request.getContextPath() + "/OrderServlet"); return;
} %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý hóa đơn — DUNA Men's Wear</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
    <style>
    .orders-page-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-end;
        gap: 16px;
        margin-bottom: 24px;
        padding-bottom: 16px;
        border-bottom: 1px solid var(--border);
        flex-wrap: wrap;
    }
    .orders-title-group h1 {
        font-size: 24px;
        font-weight: 500;
        letter-spacing: -0.015em;
        color: var(--text-primary);
        margin: 0 0 4px 0;
    }
    .orders-title-group p {
        font-size: 13.5px;
        color: var(--muted);
        margin: 0;
    }

    .orders-stats-grid {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 16px;
        margin-bottom: 24px;
    }
    @media (max-width: 900px) {
        .orders-stats-grid { grid-template-columns: 1fr; }
    }
    .order-kpi-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 20px;
        box-shadow: var(--shadow-subtle);
        display: flex;
        flex-direction: column;
        gap: 6px;
    }
    .order-kpi-label {
        font-size: 13px;
        font-weight: 400;
        color: var(--muted);
    }
    .order-kpi-val {
        font-size: 28px;
        font-weight: 500;
        line-height: 1.1;
        letter-spacing: -0.02em;
        color: var(--text-primary);
        font-variant-numeric: tabular-nums;
    }
    .order-kpi-card.kpi-completed .order-kpi-val { color: var(--positive); }
    .order-kpi-card.kpi-cancelled .order-kpi-val { color: var(--negative); }
    .order-kpi-desc {
        font-size: 12px;
        color: var(--faint);
    }

    .orders-filter-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        padding: 16px 20px;
        margin-bottom: 24px;
        box-shadow: var(--shadow-subtle);
    }
    .filter-grid-row {
        display: flex;
        align-items: flex-end;
        gap: 12px;
        flex-wrap: wrap;
    }
    .filter-field {
        display: flex;
        flex-direction: column;
        gap: 6px;
    }
    .filter-field label {
        font-size: 12.5px;
        font-weight: 500;
        color: var(--muted);
    }
    .filter-search-wrap {
        flex: 1.4;
        min-width: 240px;
    }
    .filter-input-with-icon {
        position: relative;
        display: flex;
        align-items: center;
    }
    .filter-input-with-icon svg {
        position: absolute;
        left: 12px;
        color: var(--faint);
        pointer-events: none;
    }
    .filter-input-with-icon input {
        width: 100%;
        height: 36px;
        padding-left: 36px;
        padding-right: 12px;
        border: 1px solid var(--control-border);
        border-radius: var(--radius-control);
        font-size: 13.5px;
        color: var(--text);
        background: var(--surface);
    }
    .filter-select {
        height: 36px;
        border: 1px solid var(--control-border);
        border-radius: var(--radius-control);
        padding: 0 12px;
        font-size: 13.5px;
        color: var(--text);
        background: var(--surface);
        min-width: 192px;
    }
    .filter-actions {
        display: flex;
        align-items: center;
        gap: 8px;
    }

    .orders-table-card {
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: var(--radius-card);
        box-shadow: var(--shadow-subtle);
        overflow-x: auto;
        margin-bottom: 24px;
    }
    .orders-table {
        width: 100%;
        border-collapse: collapse;
        font-size: 13.5px;
    }
    .orders-table th {
        background: var(--raised);
        color: var(--muted);
        font-size: 12px;
        font-weight: 500;
        padding: 12px 16px;
        border-bottom: 1px solid var(--border);
        white-space: nowrap;
        text-align: left;
    }
    .orders-table th.th-money,
    .orders-table th.th-actions {
        text-align: right;
    }
    .orders-table td {
        padding: 12px 16px;
        border-bottom: 1px solid var(--rule);
        vertical-align: middle;
        color: var(--text);
    }
    .orders-table tr:last-child td {
        border-bottom: none;
    }
    .orders-table tbody tr {
        transition: background-color var(--t-fast) var(--ease);
    }
    .orders-table tbody tr:hover {
        background-color: var(--surface-hover);
    }

    .order-code-tag {
        font-family: var(--font-mono);
        font-size: 12px;
        font-weight: 500;
        color: var(--text-primary);
        background: var(--raised);
        border: 1px solid var(--border);
        padding: 3px 8px;
        border-radius: var(--radius-sm);
        display: inline-block;
        white-space: nowrap;
        font-variant-numeric: tabular-nums;
    }

    .product-row-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 8px;
        padding: 4px 0;
        border-bottom: 1px dashed var(--border-subtle);
    }
    .product-row-item:last-child {
        border-bottom: none;
    }
    .btn-exchange-size {
        display: inline-flex;
        align-items: center;
        gap: 4px;
        padding: 0 8px;
        font-size: 11.5px;
        font-weight: 500;
        color: var(--text);
        background: var(--surface);
        border: 1px solid var(--control-border);
        border-radius: var(--radius-sm);
        cursor: pointer;
        white-space: nowrap;
        height: 24px;
        transition: background-color var(--t-fast) var(--ease), border-color var(--t-fast) var(--ease);
    }
    .btn-exchange-size:hover {
        background: var(--raised);
        border-color: var(--muted);
    }

    .status-pill {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 4px 8px;
        border-radius: var(--radius-sm);
        font-size: 12px;
        font-weight: 500;
        white-space: nowrap;
    }
    .status-pill::before {
        content: '';
        display: inline-block;
        width: 6px;
        height: 6px;
        border-radius: 50%;
    }
    .status-pill.pill-success {
        background: var(--positive-bg);
        color: var(--positive-ink);
        border: 1px solid var(--positive-border);
    }
    .status-pill.pill-success::before { background: var(--positive); }
    .status-pill.pill-warning {
        background: var(--warning-bg);
        color: var(--warning-ink);
        border: 1px solid var(--warning-border);
    }
    .status-pill.pill-warning::before { background: var(--warning); }
    .status-pill.pill-danger {
        background: var(--negative-bg);
        color: var(--negative-ink);
        border: 1px solid var(--negative-border);
    }
    .status-pill.pill-danger::before { background: var(--negative); }
    .status-pill.pill-neutral {
        background: var(--neutral-pill-bg);
        color: var(--neutral-pill-ink);
        border: 1px solid var(--neutral-pill-border);
    }
    .status-pill.pill-neutral::before { background: var(--faint); }

    .action-cell {
        text-align: right;
    }
    .action-btn-group {
        display: inline-flex;
        align-items: center;
        justify-content: flex-end;
        gap: 8px;
        flex-wrap: nowrap;
    }
    .form-action-cancel {
        display: inline-flex;
        margin: 0;
        padding: 0;
    }
    .btn-action-continue {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        background: var(--primary);
        color: var(--primary-ink) !important;
        border: 1px solid var(--primary);
        border-radius: var(--radius-control);
        height: 32px;
        padding: 0 12px;
        font-size: 12px;
        font-weight: 500;
        text-decoration: none;
        white-space: nowrap;
        transition: background-color var(--t-fast) var(--ease);
    }
    .btn-action-continue:hover {
        background: var(--primary-hover);
        color: var(--primary-ink) !important;
    }
    .btn-action-cancel {
        display: inline-flex;
        align-items: center;
        gap: 4px;
        background: var(--surface);
        color: var(--negative);
        border: 1px solid var(--negative-border);
        border-radius: var(--radius-control);
        height: 32px;
        padding: 0 12px;
        font-size: 12px;
        font-weight: 500;
        cursor: pointer;
        white-space: nowrap;
        transition: background-color var(--t-fast) var(--ease);
    }
    .btn-action-cancel:hover {
        background: var(--negative-bg);
    }
    .btn-action-print,
    .btn-action-print-cancel {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        background: var(--surface);
        color: var(--text);
        border: 1px solid var(--control-border);
        border-radius: var(--radius-control);
        height: 32px;
        padding: 0 12px;
        font-size: 12px;
        font-weight: 500;
        cursor: pointer;
        white-space: nowrap;
        transition: background-color var(--t-fast) var(--ease);
    }
    .btn-action-print:hover,
    .btn-action-print-cancel:hover {
        background: var(--raised);
    }
    @media print {
        body * { visibility: hidden !important; }
        #modalPrint, #modalPrint * { visibility: visible !important; }
        #modalPrint {
            position: fixed !important;
            inset: 0 !important;
            background: #fff !important;
            padding: 0 !important;
            display: block !important;
        }
        #modalPrint .modal-box {
            box-shadow: none !important;
            border: none !important;
            max-width: 100% !important;
            padding: 0 !important;
            margin: 0 auto !important;
        }
    }
    </style>
</head>
<body>
    <c:set var="activeNav" value="orders" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="container">
    <c:if test="${param.created == '1'}">
        <div class="alert alert-success" style="margin-bottom: 20px;">Thanh toán thành công. Hóa đơn vừa tạo đã được lưu vào sổ cái DUNA.</div>
    </c:if>
    <c:if test="${param.success == 'exchange'}">
        <div class="alert alert-success" style="margin-bottom: 20px;">Đổi size / màu thành công. Tồn kho và tổng tiền hóa đơn đã được cập nhật.</div>
    </c:if>
    <c:if test="${param.error == 'exchange_out_of_stock'}">
        <div class="alert alert-danger" style="margin-bottom: 20px;">Không thể đổi size / màu: Biến thể mới không đủ tồn kho cho số lượng đã mua.</div>
    </c:if>
    <c:if test="${param.error == 'exchange_failed'}">
        <div class="alert alert-danger" style="margin-bottom: 20px;">Không thể đổi size / màu: Biến thể mới trùng với biến thể hiện tại hoặc không hợp lệ.</div>
    </c:if>
    <c:if test="${param.error == 'status_update_failed'}">
        <div class="alert alert-danger" style="margin-bottom: 20px;">Không thể cập nhật trạng thái: Đơn hàng không ở trạng thái cho phép thao tác này.</div>
    </c:if>

    <div class="orders-page-header">
        <div class="orders-title-group">
            <h1>Quản lý hóa đơn và giao dịch</h1>
            <p>Theo dõi dòng tiền, đối soát giao dịch bán lẻ và trạng thái đơn hàng</p>
        </div>
        <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;">
            <a class="btn btn-outline" href="${pageContext.request.contextPath}/order-export" style="color: var(--positive-ink); border-color: var(--positive-border);" title="Xuất danh sách đơn hàng ra Excel (UC126)">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--positive)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><path d="M8 13l3 4"/><path d="M11 13l-3 4"/></svg>
                <span>Xuất Excel</span>
            </a>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/OrderServlet?view=sell">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
                <span>Lập hóa đơn mới</span>
            </a>
        </div>
    </div>

    <div class="duna-tabs" role="tablist" aria-label="Lọc trạng thái hóa đơn">
        <a href="${pageContext.request.contextPath}/OrderServlet" class="duna-tab ${empty p_status ? 'active' : ''}">Tất cả hóa đơn</a>
        <a href="${pageContext.request.contextPath}/OrderServlet?status=Ch%C6%B0a+thanh+to%C3%A1n" class="duna-tab ${p_status == 'Chưa thanh toán' or p_status == 'Đang chờ' ? 'active' : ''}">Chờ thanh toán</a>
        <a href="${pageContext.request.contextPath}/OrderServlet?status=%C4%90%C3%A3+thanh+to%C3%A1n" class="duna-tab ${p_status == 'Đã thanh toán' ? 'active' : ''}">Đã thanh toán</a>
        <a href="${pageContext.request.contextPath}/OrderServlet?status=%C4%90%C3%A3+h%E1%BB%A7y" class="duna-tab ${p_status == 'Đã hủy' ? 'active' : ''}">Đã hủy</a>
    </div>

    <div class="orders-filter-card">
        <form method="get" action="${pageContext.request.contextPath}/OrderServlet" style="margin: 0;">
            <div class="filter-grid-row">
                <div class="filter-field filter-search-wrap">
                    <label>Tìm giao dịch</label>
                    <div class="filter-input-with-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
                        <input type="text" name="search" placeholder="Mã hóa đơn, tên khách hàng, số điện thoại..." value="${p_search}">
                    </div>
                </div>
                <div class="filter-field" style="width: 190px;">
                    <label>Trạng thái</label>
                    <select name="status" class="filter-select">
                        <option value="">Tất cả trạng thái</option>
                        <option value="Đã thanh toán" <c:if test="${p_status == 'Đã thanh toán'}">selected</c:if>>Đã thanh toán</option>
                        <option value="Chưa thanh toán" <c:if test="${p_status == 'Chưa thanh toán' or p_status == 'Đang chờ'}">selected</c:if>>Chờ thanh toán</option>
                        <option value="CONFIRMED" <c:if test="${p_status == 'CONFIRMED'}">selected</c:if>>Đã xác nhận (CONFIRMED)</option>
                        <option value="PACKING" <c:if test="${p_status == 'PACKING'}">selected</c:if>>Đang đóng gói (PACKING)</option>
                        <option value="SHIPPING" <c:if test="${p_status == 'SHIPPING'}">selected</c:if>>Đang giao (SHIPPING)</option>
                        <option value="DELIVERED" <c:if test="${p_status == 'DELIVERED'}">selected</c:if>>Đã giao (DELIVERED)</option>
                        <option value="COMPLETED" <c:if test="${p_status == 'COMPLETED'}">selected</c:if>>Hoàn tất (COMPLETED)</option>
                        <option value="Đã hủy" <c:if test="${p_status == 'Đã hủy' or p_status == 'CANCELLED'}">selected</c:if>>Đã hủy</option>
                    </select>
                </div>
                <div class="filter-field" style="width: 145px;">
                    <label>Từ ngày</label>
                    <input type="date" name="fromDate" class="filter-select" style="min-width:140px;" value="${p_fromDate}">
                </div>
                <div class="filter-field" style="width: 145px;">
                    <label>Đến ngày</label>
                    <input type="date" name="toDate" class="filter-select" style="min-width:140px;" value="${p_toDate}">
                </div>
                <div class="filter-field" style="width: 175px;">
                    <label>Phân loại khách</label>
                    <select name="custType" class="filter-select" style="min-width: 175px;">
                        <option value="">Tất cả khách</option>
                        <option value="member" <c:if test="${p_custType == 'member'}">selected</c:if>>Khách thành viên</option>
                        <option value="walkin" <c:if test="${p_custType == 'walkin'}">selected</c:if>>Khách vãng lai</option>
                    </select>
                </div>
                <div class="filter-field" style="width: 175px;">
                    <label>Phương thức</label>
                    <select name="pay" class="filter-select" style="min-width: 175px;">
                        <option value="">Tất cả phương thức</option>
                        <option value="Tiền mặt" <c:if test="${p_pay == 'Tiền mặt'}">selected</c:if>>Tiền mặt</option>
                        <option value="Chuyển khoản" <c:if test="${p_pay == 'Chuyển khoản'}">selected</c:if>>Chuyển khoản</option>
                    </select>
                </div>
                <div class="filter-actions">
                    <button type="submit" class="btn btn-primary">Tra cứu</button>
                    <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline">Làm mới</a>
                </div>
            </div>
        </form>
    </div>

    <div id="ajax-content-area" style="transition: opacity var(--t-hover) var(--ease);">
        <div class="orders-table-card">
            <table id="ordersTable" class="orders-table duna-datatable">
                <thead>
                <tr>
                    <th style="width: 52px; text-align: center;">STT</th>
                    <th style="width: 132px;">Mã hóa đơn</th>
                    <th style="width: 168px;">Nhân viên</th>
                    <th>Khách hàng</th>
                    <th style="width: 120px;">Số điện thoại</th>
                    <th class="th-money" style="width: 132px;">Tổng tiền</th>
                    <th style="width: 144px;">Ngày thanh toán</th>
                    <th style="width: 136px;">Trạng thái</th>
                    <th class="th-actions" style="width: 100px; text-align: center;">Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${listDH}" var="dh" varStatus="loop">
                    <c:set var="pillClass" value="pill-neutral"/>
                    <c:if test="${dh.trangThai == 'Đã thanh toán' or dh.trangThai == 'Hoàn thành' or dh.trangThai == 'Thanh toán'}"><c:set var="pillClass" value="pill-success"/></c:if>
                    <c:if test="${dh.trangThai == 'Chưa thanh toán'}"><c:set var="pillClass" value="pill-warning"/></c:if>
                    <c:if test="${dh.trangThai == 'Đã hủy'}"><c:set var="pillClass" value="pill-danger"/></c:if>
                    <tr>
                        <td style="text-align: center; color: var(--muted); font-variant-numeric: tabular-nums;">${loop.index + 1}</td>
                        <td>
                            <a href="${pageContext.request.contextPath}/OrderServlet?view=detail&id=${dh.id}" class="order-code-tag" style="text-decoration: none;" title="Xem chi tiết hóa đơn">
                                ${dh.maDH}
                            </a>
                        </td>
                        <td>
                            <div style="font-weight: 500; color: var(--text-primary);">${not empty dh.tenNV ? dh.tenNV : 'Admin'}</div>
                            <div style="font-size: 11.5px; color: var(--muted); font-family: var(--font-mono);">${dh.maNV}</div>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${dh.customerId > 0}">
                                    <div style="font-weight: 500; color: var(--text-primary);">${dh.tenKH}</div>
                                    <span class="badge badge-success" style="font-size: 10.5px; padding: 1px 6px;">${not empty dh.hangKH ? dh.hangKH : 'Thành Viên'}</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-neutral" style="font-size: 11px;">Khách vãng lai</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="font-mono tabular" style="color: var(--muted);">${dh.sdtKH}</td>
                        <td class="money font-mono th-money" style="font-weight: 600; color: var(--text-primary);"><fmt:formatNumber value="${dh.tongTien}" type="number" groupingUsed="true"/> đ</td>
                        <td class="font-mono tabular" style="font-size: 12.5px; color: var(--muted);">${not empty dh.ngayThanhToan ? dh.ngayThanhToan : dh.ngayTao}</td>
                        <td>
                            <span class="status-pill ${pillClass} status">${dh.trangThai == 'Chưa thanh toán' ? 'Chờ thanh toán' : dh.trangThai}</span>
                        </td>
                        <td class="action-cell" style="text-align: center;">
                            <div class="action-btn-group" style="justify-content: center;">
                                <a href="${pageContext.request.contextPath}/OrderServlet?view=detail&id=${dh.id}" class="btn-icon-sm btn-icon-accent" title="Xem chi tiết hóa đơn">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                                </a>
                                <button type="button" class="btn-icon-sm" onclick="printInvoice('${dh.id}')" title="In hóa đơn">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
                                </button>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty listDH}">
                    <tr><td colspan="9" style="text-align:center; color: var(--muted); padding: 48px 16px;">
                        <div style="font-size: 14.5px; font-weight: 500; margin-bottom: 4px; color: var(--text-primary);">Không tìm thấy hóa đơn nào</div>
                        <div style="font-size: 13px; color: var(--muted);">Thử thay đổi từ khóa hoặc đặt lại bộ lọc</div>
                    </td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />

<!-- MODAL XEM TRƯỚC HÓA ĐƠN (IN NHIỆT K80) -->
<div class="modal-bg" id="modalPrint">
    <div class="modal-box" id="printContent" style="max-width: 440px;">
        <button class="close-btn no-print" type="button" onclick="closeModal('modalPrint')">&times;</button>
        <div class="modal-header no-print">
            <h3 class="modal-title" style="display:flex; align-items:center; gap:8px;">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
                <span>Xem trước hóa đơn (in nhiệt)</span>
            </h3>
        </div>
        <div class="modal-body" id="thermalPrintArea"></div>
        <div class="modal-footer no-print">
            <button type="button" class="btn btn-outline" onclick="closeModal('modalPrint')">Đóng</button>
            <button type="button" class="btn btn-primary" id="btnDoPrintModal" onclick="window.print()">In / Lưu PDF</button>
        </div>
    </div>
</div>

<!-- MODAL ĐỔI SIZE / MÀU SẮC DUNA -->
<div class="modal-bg" id="modalExchange">
    <div class="modal-box" style="max-width: 560px;">
        <button class="close-btn" type="button" onclick="closeModal('modalExchange')">×</button>
        <div class="modal-header">
            <div>
                <h3 class="modal-title">Đổi size và màu sản phẩm</h3>
                <div style="font-size: 12.5px; color: var(--muted); margin-top: 4px;">Hoàn 1 sản phẩm cũ về kho và xuất 1 biến thể mới</div>
            </div>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/OrderServlet" id="frmExchange" onsubmit="return validateExchange();">
            <input type="hidden" name="action" value="exchangeItem">
            <input type="hidden" name="idDH" id="exIdDH">
            <input type="hidden" name="idCT" id="exIdCT">

            <div style="background: var(--raised); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 12px 16px; margin-bottom: 16px; font-size: 13.5px; line-height: 1.6;">
                <div>Sản phẩm hiện tại: <strong id="exCurrentName" style="color: var(--text-primary); font-weight: 500;">--</strong></div>
                <div>Đơn giá đã thanh toán: <strong id="exCurrentPrice" class="font-mono tabular" style="color: var(--text-primary); font-weight: 500;">-- đ</strong></div>
            </div>

            <div class="form-group" style="margin-bottom: 16px;">
                <label class="form-label">Chọn size / màu mới</label>
                <select name="idBienTheMoi" id="exSelectNewVariant" class="form-select" onchange="calcExchangeDiff()">
                    <option value="">Đang tải danh sách biến thể...</option>
                </select>
            </div>

            <div id="exDiffBox" style="background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 12px 16px; margin-bottom: 20px; font-size: 13.5px; display: flex; justify-content: space-between; align-items: center;">
                <span style="font-weight: 500; color: var(--text);">Chênh lệch thanh toán</span>
                <span id="exDiffAmount" class="font-mono tabular" style="font-weight: 500; font-size: 15px; color: var(--text-primary);">0 đ (Đổi ngang)</span>
            </div>

            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalExchange')">Hủy</button>
                <button type="submit" class="btn btn-primary">Xác nhận đổi hàng</button>
            </div>
        </form>
    </div>
</div>

<script>
function money(value) {
    return Number(value || 0).toLocaleString('vi-VN') + ' đ';
}

function printInvoice(id) {
    fetch('${pageContext.request.contextPath}/OrderServlet?ajaxDetail=1&id=' + id)
        .then(function(response) { return response.json(); })
        .then(function(d) {
            if (!d || d.error) { alert('Không lấy được dữ liệu hóa đơn.'); return; }
            if (d.trangThai === 'Chưa thanh toán') {
                alert('Hóa đơn đang ở trạng thái "Chờ thanh toán" nên chưa được phép in. Vui lòng hoàn tất thanh toán trước khi in.');
                return;
            }
            var rows = '';
            (d.chiTiet || []).forEach(function(item) {
                var subInfo = (item.mauSac || 'Tiêu chuẩn') + ' / Size ' + (item.size || 'L') + (item.sku ? (' — ' + item.sku) : '');
                rows += '<tr>'
                    + '<td style="padding:6px 0; border-bottom:1px dashed #d1d5db;">'
                    + '<div style="font-weight:700;">' + item.tenSP + '</div>'
                    + '<div style="font-size:10.5px; color:#555;">' + subInfo + '<br>ĐG: ' + Number(item.donGia).toLocaleString('vi-VN') + ' đ</div>'
                    + '</td>'
                    + '<td style="text-align:center; padding:6px 6px; border-bottom:1px dashed #d1d5db; vertical-align:top;">' + item.soLuong + '</td>'
                    + '<td style="text-align:right; padding:6px 0; border-bottom:1px dashed #d1d5db; font-weight:700; vertical-align:top;">' + Number(item.thanhTien).toLocaleString('vi-VN') + ' đ</td>'
                    + '</tr>';
            });
            var subtotalVal = d.subtotal !== undefined ? Number(d.subtotal) : (Number(d.tongTien || 0) + Number(d.tongGiamGia || 0) - Number(d.tienVAT || 0));
            var discVal = Number(d.tongGiamGia || 0);
            var vatVal = Number(d.tienVAT || 0);
            var qrHtml = '';
            if (window.qrcode) {
                try {
                    var qr = qrcode(0, 'M');
                    qr.addData(String(d.maDH || ('HD' + id)));
                    qr.make();
                    qrHtml = qr.createSvgTag(2, 0);
                } catch (e) {}
            }
            document.getElementById('thermalPrintArea').innerHTML =
                '<div style="width:100%; max-width:340px; margin:0 auto; background:#fff; color:#111; border:1px solid #e5e7eb; border-radius:6px; padding:18px 16px; font-family:\'JetBrains Mono\',monospace; font-size:12px; line-height:1.45;">'
                + '<div style="display:flex; justify-content:space-between; align-items:flex-start; gap:10px; border-bottom:1px dashed #9ca3af; padding-bottom:10px; margin-bottom:10px;">'
                + '<div>'
                + '<div style="font-weight:700; font-size:15px;">DUNA Men\'s Wear</div>'
                + '<div style="font-size:10.5px; color:#4b5563;">Địa chỉ: 120 Phố Huế, Hà Nội</div>'
                + '<div style="font-size:10.5px; color:#4b5563;">Hotline: 037 888 5173</div>'
                + '</div>'
                + '<div style="text-align:center; flex-shrink:0;">'
                + '<div>' + qrHtml + '</div>'
                + '<div style="font-size:9px; margin-top:2px;">' + (d.maDH || '') + '</div>'
                + '</div></div>'
                + '<div style="text-align:center; font-weight:700; font-size:13.5px; letter-spacing:0.05em; margin-bottom:10px;">HÓA ĐƠN BÁN HÀNG</div>'
                + '<div style="font-size:11px; border-bottom:1px dashed #9ca3af; padding-bottom:8px; margin-bottom:8px; line-height:1.55;">'
                + '<div style="display:flex; justify-content:space-between;"><span>Ngày tạo: ' + (d.ngayTao || '') + '</span><span>Số: ' + (d.maDH || '') + '</span></div>'
                + '<div>Thanh toán: ' + (d.trangThai || '') + ' (' + (d.thanhToan || 'Tiền mặt') + ')</div>'
                + '<div>Khách hàng: ' + ((d.customerId && Number(d.customerId) > 0) ? ((d.tenKH || '') + (d.hangKH ? ' (' + d.hangKH + ')' : '')) : 'Khách vãng lai') + '</div>'
                + ((d.sdtKH && String(d.sdtKH).trim() !== '') ? ('<div>SĐT: ' + d.sdtKH + '</div>') : '')
                + '<div>Đ/C: ' + (d.diaChiKH || 'Tại cửa hàng DUNA') + '</div>'
                + '</div>'
                + '<table style="width:100%; border-collapse:collapse; font-size:11px;">'
                + '<thead><tr style="border-bottom:1px solid #9ca3af;"><th style="text-align:left; padding-bottom:4px;">Tên hàng</th><th style="text-align:center; padding-bottom:4px;">SL</th><th style="text-align:right; padding-bottom:4px;">Tiền</th></tr></thead>'
                + '<tbody>' + rows + '</tbody>'
                + '</table>'
                + '<div style="margin-top:8px; padding-top:6px; font-size:11.5px; line-height:1.6;">'
                + '<div style="display:flex; justify-content:space-between;"><span>Cộng tiền hàng:</span><span>' + subtotalVal.toLocaleString('vi-VN') + ' đ</span></div>'
                + (discVal > 0 ? '<div style="display:flex; justify-content:space-between;"><span>Giảm giá' + (d.voucherCode ? ' (' + d.voucherCode + ')' : '') + ':</span><span>-' + discVal.toLocaleString('vi-VN') + ' đ</span></div>' : '')
                + (vatVal > 0 ? '<div style="display:flex; justify-content:space-between;"><span>Thuế VAT:</span><span>+' + vatVal.toLocaleString('vi-VN') + ' đ</span></div>' : '')
                + '</div>'
                + '<div style="margin-top:8px; border-top:1.5px dashed #111; border-bottom:1.5px dashed #111; padding:8px 0; display:flex; justify-content:space-between; font-size:13.5px; font-weight:700;">'
                + '<span>TỔNG THANH TOÁN:</span><span>' + Number(d.tongTien || 0).toLocaleString('vi-VN') + ' đ</span>'
                + '</div>'
                + '<div style="text-align:center; margin-top:10px; font-size:11px; color:#374151;">Cảm ơn quý khách &amp; Hẹn gặp lại!</div>'
                + '</div>';
            openModal('modalPrint');
        })
        .catch(function() { alert('Không lấy được dữ liệu hóa đơn.'); });
}

function openModal(id) { document.getElementById(id).classList.add('open'); }
function closeModal(id) { document.getElementById(id).classList.remove('open'); }
document.querySelectorAll('.modal-bg').forEach(function(modal) {
    modal.addEventListener('click', function(event) {
        if (event.target === modal) modal.classList.remove('open');
    });
});

function cancelOrder(form, orderId) {
    if (!confirm('Bạn có chắc chắn muốn hủy hóa đơn này?')) return false;

    var btn = form.querySelector('button');
    if (btn) {
        btn.disabled = true;
        btn.innerHTML = '<span>Đang xử lý...</span>';
    }

    var formData = new URLSearchParams();
    formData.append('action', 'changeStatus');
    formData.append('id', orderId);
    formData.append('status', 'Đã hủy');
    formData.append('trangThai', 'Đã hủy');
    formData.append('ajax', '1');

    fetch('${pageContext.request.contextPath}/OrderServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'Accept': 'application/json' },
        body: formData.toString()
    }).then(function(response) {
        return response.json().then(function(data) { return { ok: response.ok && data && data.ok, data: data }; })
            .catch(function() { return { ok: false, data: null }; });
    }).then(function(res) {
        if (res.ok) {
            var row = form.closest('tr');
            if (row) {
                var statusSpan = row.querySelector('.status');
                if (statusSpan) {
                    statusSpan.className = 'status-pill pill-danger status';
                    statusSpan.textContent = 'Đã hủy';
                    statusSpan.style.whiteSpace = 'nowrap';
                }
                var actionCell = row.querySelector('.action-cell');
                if (actionCell) {
                    actionCell.innerHTML = '<div class="action-btn-group"><button type="button" class="btn-action-print-cancel" onclick="printInvoice(\'' + orderId + '\')" title="In hồ sơ đã hủy"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg><span>In biên bản</span></button></div>';
                }
                var cells = row.querySelectorAll('td');
                if (cells.length >= 8) {
                    cells[5].innerHTML = '<span class="badge badge-neutral">Không có</span>';
                    cells[6].textContent = 'Hóa đơn chờ bị hủy do khách hàng hủy đơn hàng';
                }
            }
            var cancelStatEl = document.querySelector('.orders-stats-grid .kpi-cancelled .order-kpi-val');
            if (cancelStatEl && !isNaN(parseInt(cancelStatEl.textContent))) {
                cancelStatEl.textContent = parseInt(cancelStatEl.textContent) + 1;
            }
        } else {
            alert((res.data && res.data.message) ? res.data.message : 'Có lỗi xảy ra khi hủy hóa đơn.');
            if (btn) { btn.disabled = false; btn.innerHTML = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg><span>Hủy</span>'; }
        }
    }).catch(function(e) {
        console.error(e);
        alert('Có lỗi kết nối khi hủy hóa đơn.');
        if (btn) { btn.disabled = false; btn.innerHTML = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg><span>Hủy</span>'; }
    });
    return false;
}
</script>

<script>
var currentExOldPrice = 0;
var exVariantList = [];

function openExchangeModal(idDH, idCT, idSP, tenSP, donGia) {
    document.getElementById('exIdDH').value = idDH;
    document.getElementById('exIdCT').value = idCT;
    document.getElementById('exCurrentName').textContent = tenSP;
    currentExOldPrice = Number(donGia || 0);
    document.getElementById('exCurrentPrice').textContent = currentExOldPrice.toLocaleString('vi-VN') + ' đ';

    var sel = document.getElementById('exSelectNewVariant');
    sel.innerHTML = '<option value="">Đang tải danh sách biến thể còn hàng...</option>';

    fetch('${pageContext.request.contextPath}/ProductServlet?action=uc12&id=' + (idSP && idSP != '0' ? idSP : 2))
        .then(function(r){ return r.json(); })
        .then(function(data){
            exVariantList = data || [];
            var inStock = (data || []).filter(function(v) { return Number(v.soLuong || 0) > 0; });
            if (!data || data.length === 0 || inStock.length === 0) {
                sel.innerHTML = '<option value="">Không có biến thể nào còn tồn kho để đổi</option>';
            } else {
                var firstInStockAssigned = false;
                sel.innerHTML = data.map(function(v, idx){
                    var idBT = v.id || v.idBienThe || (idx + 1);
                    var sz = v.size || v.trongLuong || '-';
                    var qty = Number(v.soLuong || 0);
                    var isOut = qty <= 0;
                    var selAttr = '';
                    if (!isOut && !firstInStockAssigned) {
                        selAttr = 'selected';
                        firstInStockAssigned = true;
                    }
                    return '<option value="' + idBT + '" data-price="' + v.giaBan + '" ' + selAttr + (isOut ? ' disabled' : '') + '>'
                        + tenSP + ' — Màu: ' + v.mauSac + ' | Size: ' + sz + ' (Giá: ' + Number(v.giaBan).toLocaleString('vi-VN') + ' đ | ' + (isOut ? 'Hết hàng' : ('Còn: ' + qty)) + ')'
                        + '</option>';
                }).join('');
                calcExchangeDiff();
            }
        });

    openModal('modalExchange');
}

function calcExchangeDiff() {
    var sel = document.getElementById('exSelectNewVariant');
    var opt = sel.options[sel.selectedIndex];
    if (!opt) return;
    var newPrice = Number(opt.getAttribute('data-price') || 0);
    var diff = newPrice - currentExOldPrice;
    var diffEl = document.getElementById('exDiffAmount');

    if (diff > 0) {
        diffEl.textContent = '+ ' + diff.toLocaleString('vi-VN') + ' đ (Khách bù thêm)';
        diffEl.style.color = 'var(--negative)';
    } else if (diff < 0) {
        diffEl.textContent = '- ' + Math.abs(diff).toLocaleString('vi-VN') + ' đ (Hoàn lại khách)';
        diffEl.style.color = 'var(--positive)';
    } else {
        diffEl.textContent = '0 đ (Đổi ngang cùng giá)';
        diffEl.style.color = 'var(--text-primary)';
    }
}

function validateExchange() {
    var sel = document.getElementById('exSelectNewVariant');
    if (!sel.value) {
        alert('Vui lòng chọn một biến thể mới còn hàng để đổi.');
        return false;
    }
    return confirm('Xác nhận đổi hàng? Hệ thống sẽ cập nhật kho và hóa đơn.');
}
</script>
</body>
</html>
