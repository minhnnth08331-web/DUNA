<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:if test="${empty order}">
    <c:redirect url="/OrderServlet?error=not_found" />
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết Hóa đơn #${order.maDH} — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
    <style>
        .detail-grid-3 {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 18px;
        }
        @media (max-width: 1120px) {
            .detail-grid-3 { grid-template-columns: 1fr; }
        }
        .detail-card-head {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
            padding-bottom: 10px;
            margin-bottom: 10px;
            border-bottom: 1px solid var(--border);
        }
        .detail-card-title {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-primary);
            margin: 0;
        }
        .detail-kv-row {
            display: flex;
            justify-content: space-between;
            align-items: baseline;
            gap: 12px;
            padding: 6px 0;
            font-size: 13px;
        }
        .detail-kv-label { color: var(--muted); white-space: nowrap; }
        .detail-kv-val { color: var(--text-primary); font-weight: 500; text-align: right; }

        /* Horizontal Progress Track Stepper */
        .progress-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            padding: 16px 20px 20px;
            margin-bottom: 18px;
        }
        .progress-track {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            position: relative;
            max-width: 820px;
            margin: 18px auto 4px;
        }
        .progress-node {
            position: relative;
            z-index: 2;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            flex: 1;
            text-align: center;
        }
        .progress-node:not(:last-child)::after {
            content: '';
            position: absolute;
            top: 13px;
            left: calc(50% + 14px);
            width: calc(100% - 28px);
            height: 2px;
            background: var(--border);
            z-index: 1;
        }
        .progress-node.is-done:not(:last-child)::after {
            background: var(--positive);
        }
        .progress-dot {
            width: 28px;
            height: 28px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 700;
            background: var(--raised);
            color: var(--muted);
            border: 2px solid var(--border);
            position: relative;
            z-index: 2;
        }
        .progress-node.is-done .progress-dot {
            background: var(--positive);
            border-color: var(--positive);
            color: #ffffff;
        }
        .progress-node.is-active .progress-dot {
            background: var(--brand-accent);
            border-color: var(--brand-accent);
            color: #ffffff;
        }
        .progress-node.is-cancelled .progress-dot {
            background: var(--negative);
            border-color: var(--negative);
            color: #ffffff;
        }
        .progress-label {
            font-size: 12.5px;
            font-weight: 500;
            color: var(--muted);
        }
        .progress-node.is-done .progress-label { color: var(--positive-ink); font-weight: 600; }
        .progress-node.is-active .progress-label { color: var(--text-primary); font-weight: 600; }
        .progress-node.is-cancelled .progress-label { color: var(--negative); font-weight: 600; }

        /* Dark contrast filter & table headers */
        .detail-filter-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            overflow: hidden;
            margin-bottom: 18px;
        }
        .detail-filter-head {
            background: var(--primary);
            color: var(--primary-ink);
            padding: 10px 18px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
        }
        .detail-filter-body {
            padding: 14px 18px;
            display: grid;
            grid-template-columns: 1.6fr 1fr 1fr auto;
            gap: 12px;
            align-items: end;
        }
        @media (max-width: 900px) {
            .detail-filter-body { grid-template-columns: 1fr; }
        }
        .detail-items-table thead th {
            background: var(--primary) !important;
            color: var(--primary-ink) !important;
            border-bottom-color: var(--primary) !important;
        }
        .thermal-paper {
            width: 100%;
            max-width: 340px;
            margin: 0 auto;
            background: #ffffff;
            color: #111111;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            padding: 18px 16px;
            font-family: 'JetBrains Mono', ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
            font-size: 12px;
            line-height: 1.45;
        }
        @media print {
            body * { visibility: hidden !important; }
            #modalPrintDetail, #modalPrintDetail * { visibility: visible !important; }
            #modalPrintDetail {
                position: fixed !important;
                inset: 0 !important;
                background: #fff !important;
                padding: 0 !important;
                display: block !important;
            }
            #modalPrintDetail .modal-box {
                box-shadow: none !important;
                border: none !important;
                max-width: 100% !important;
                padding: 0 !important;
                margin: 0 auto !important;
            }
            #modalPrintDetail .thermal-paper { border: none !important; }
        }
    </style>
</head>
<body>
    <c:set var="activeNav" value="orders" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

    <div class="page-container">
        <c:if test="${param.success == 'completed'}">
            <div class="alert alert-success" style="margin-bottom: 14px;">Hóa đơn đã được xác nhận thanh toán và hoàn thành thành công.</div>
        </c:if>
        <c:if test="${param.success == 'updated'}">
            <div class="alert alert-success" style="margin-bottom: 14px;">Đã lưu cập nhật thông tin hóa đơn.</div>
        </c:if>
        <c:if test="${param.error == 'status_update_failed'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Không thể cập nhật trạng thái: hóa đơn không còn ở trạng thái Đang chờ hoặc chưa có sản phẩm.</div>
        </c:if>

        <!-- HEADER CHI TIẾT HÓA ĐƠN -->
        <div class="page-header" style="margin-bottom: 16px;">
            <div>
                <h1 class="page-title" style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                    <span>Chi tiết hóa đơn:</span>
                    <span class="font-mono" style="color: var(--brand-accent);">${order.maDH}</span>
                </h1>
                <p class="page-subtitle">Quản lý trạng thái đơn hàng, kiểm tra thông tin thanh toán và lịch sử thao tác</p>
            </div>
            <div class="action-buttons" style="display:flex; gap:8px; flex-wrap:wrap;">
                <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline btn-sm">&larr; Quay lại danh sách</a>
                <button type="button" class="btn btn-secondary btn-sm" onclick="printDetailInvoice('${order.id}')">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
                    <span>In Hóa Đơn</span>
                </button>
                <c:if test="${order.status == 'PENDING'}">
                    <c:choose>
                        <c:when test="${order.channel == 'POS'}">
                            <a href="${pageContext.request.contextPath}/OrderServlet?view=sell&holdId=${order.id}" class="btn btn-outline btn-sm">Mở tại quầy POS</a>
                            <form method="post" action="${pageContext.request.contextPath}/OrderServlet" style="display:inline; margin:0;" onsubmit="return confirm('Xác nhận đã thu đủ tiền và hoàn thành hóa đơn ${order.maDH}?');">
                                <input type="hidden" name="action" value="finalizeDetail">
                                <input type="hidden" name="id" value="${order.id}">
                                <input type="hidden" name="payMethod" value="${not empty order.thanhToan ? order.thanhToan : 'Tiền mặt'}">
                                <button type="submit" class="btn btn-primary btn-sm">Hoàn thành &amp; Thanh toán</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <form method="post" action="${pageContext.request.contextPath}/OrderServlet" style="display:inline; margin:0;" onsubmit="return confirm('Xác nhận đơn hàng ${order.maDH} để chuẩn bị giao hàng?');">
                                <input type="hidden" name="action" value="confirmOrder">
                                <input type="hidden" name="id" value="${order.id}">
                                <button type="submit" class="btn btn-primary btn-sm">Xác nhận đơn hàng</button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                    <form method="post" action="${pageContext.request.contextPath}/OrderServlet" style="display:inline; margin:0;" onsubmit="return confirm('Hủy hóa đơn ${order.maDH}? Toàn bộ sản phẩm sẽ được hoàn trả tồn kho.');">
                        <input type="hidden" name="action" value="changeStatus">
                        <input type="hidden" name="id" value="${order.id}">
                        <input type="hidden" name="status" value="Đã hủy">
                        <input type="hidden" name="returnTo" value="detail">
                        <button type="submit" class="btn btn-outline btn-sm" style="color:var(--negative); border-color:var(--negative-border);">Hủy hóa đơn</button>
                    </form>
                </c:if>
                <c:if test="${order.status == 'CONFIRMED' or order.status == 'PACKING'}">
                    <form method="post" action="${pageContext.request.contextPath}/OrderServlet" style="display:inline-flex; gap:6px; align-items:center; margin:0;">
                        <input type="hidden" name="action" value="shipOrder">
                        <input type="hidden" name="id" value="${order.id}">
                        <input type="text" name="trackingCode" class="form-control font-mono" style="height:30px;width:170px;font-size:12px;" placeholder="Mã vận đơn (VD: VNPOST-123)" required>
                        <button type="submit" class="btn btn-primary btn-sm">Chuyển Đang giao (SHIPPING)</button>
                    </form>
                </c:if>
                <c:if test="${order.status == 'SHIPPING' or order.status == 'DELIVERED'}">
                    <form method="post" action="${pageContext.request.contextPath}/OrderServlet" style="display:inline; margin:0;" onsubmit="return confirm('Xác nhận đơn ${order.maDH} đã giao thành công &amp; hoàn tất?');">
                        <input type="hidden" name="action" value="completeShippingOrder">
                        <input type="hidden" name="id" value="${order.id}">
                        <button type="submit" class="btn btn-primary btn-sm">Xác nhận hoàn tất (COMPLETED)</button>
                    </form>
                </c:if>
            </div>
        </div>

        <!-- CARD TRẠNG THÁI HIỆN TẠI & THANH TIẾN TRÌNH 3 BƯỚC -->
        <div class="progress-card">
            <div style="display:flex; justify-content:space-between; align-items:center; gap:12px; flex-wrap:wrap;">
                <div style="display:flex; align-items:center; gap:10px; font-size:13px;">
                    <span style="color:var(--muted); font-weight:500;">Trạng thái hiện tại:</span>
                    <c:choose>
                        <c:when test="${order.status == 'CANCELLED'}"><span class="badge badge-danger">Đã hủy</span></c:when>
                        <c:when test="${order.status == 'PENDING'}"><span class="badge badge-warning">Chờ xác nhận</span></c:when>
                        <c:when test="${order.status == 'CONFIRMED' or order.status == 'PACKING'}"><span class="badge badge-info">Đã xác nhận</span></c:when>
                        <c:when test="${order.status == 'SHIPPING'}"><span class="badge badge-info">Đang giao hàng</span></c:when>
                        <c:when test="${order.status == 'DELIVERED'}"><span class="badge badge-info">Đã giao hàng</span></c:when>
                        <c:otherwise><span class="badge badge-success">Đã hoàn thành</span></c:otherwise>
                    </c:choose>
                </div>
                <button type="button" class="btn btn-outline btn-sm" style="height:28px; font-size:12px;" onclick="document.getElementById('modalOrderNote').classList.add('open')">
                    Ghi chú
                </button>
            </div>

            <div class="progress-track">
                <c:choose>
                    <c:when test="${order.status == 'CANCELLED'}">
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="progress-node is-cancelled">
                            <span class="progress-dot">&times;</span>
                            <span class="progress-label">2. Đã hủy &amp; Hoàn kho</span>
                        </div>
                    </c:when>
                    <c:when test="${order.status == 'PENDING'}">
                        <div class="progress-node is-active">
                            <span class="progress-dot">1</span>
                            <span class="progress-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">2</span>
                            <span class="progress-label">2. Đã xác nhận</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">3</span>
                            <span class="progress-label">3. Đang giao hàng</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">4</span>
                            <span class="progress-label">4. Đã hoàn thành</span>
                        </div>
                    </c:when>
                    <c:when test="${order.status == 'CONFIRMED' or order.status == 'PACKING'}">
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="progress-node is-active">
                            <span class="progress-dot">2</span>
                            <span class="progress-label">2. Đã xác nhận</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">3</span>
                            <span class="progress-label">3. Đang giao hàng</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">4</span>
                            <span class="progress-label">4. Đã hoàn thành</span>
                        </div>
                    </c:when>
                    <c:when test="${order.status == 'SHIPPING' or order.status == 'DELIVERED'}">
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">2. Đã xác nhận</span>
                        </div>
                        <div class="progress-node is-active">
                            <span class="progress-dot">3</span>
                            <span class="progress-label">3. Đang giao hàng</span>
                        </div>
                        <div class="progress-node">
                            <span class="progress-dot">4</span>
                            <span class="progress-label">4. Đã hoàn thành</span>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">1. Chờ xác nhận</span>
                        </div>
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">2. Đã xác nhận</span>
                        </div>
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">3. Đang giao hàng</span>
                        </div>
                        <div class="progress-node is-done">
                            <span class="progress-dot">&#10003;</span>
                            <span class="progress-label">4. Đã hoàn thành</span>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- 3 THẺ THÔNG TIN NGANG NHAU -->
        <div class="detail-grid-3">
            <!-- Thẻ 1: Thông tin đơn hàng -->
            <div class="panel" style="padding: 16px 18px;">
                <div class="detail-card-head">
                    <h3 class="detail-card-title">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>
                        <span>Thông tin đơn hàng</span>
                    </h3>
                    <span class="code-pill">${order.maDH}</span>
                </div>
                <div class="detail-kv-row"><span class="detail-kv-label">Mã hóa đơn:</span><span class="detail-kv-val font-mono" style="color:var(--brand-accent);">${order.maDH}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Ngày tạo đơn:</span><span class="detail-kv-val font-mono">${order.ngayTao}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Ngày thanh toán:</span><span class="detail-kv-val font-mono">${not empty order.ngayThanhToan ? order.ngayThanhToan : '--'}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Nhân viên phụ trách:</span><span class="detail-kv-val">${order.tenNV}</span></div>
                <div style="border-top: 1px dashed var(--border); margin-top: 8px; padding-top: 8px; font-size: 12.5px;">
                    <div style="color: var(--muted); margin-bottom: 4px;">Ghi chú đơn hàng:</div>
                    <div style="color: var(--text); font-style: italic;">${not empty order.ghiChu ? order.ghiChu : 'Không có ghi chú nào.'}</div>
                </div>
            </div>

            <!-- Thẻ 2: Thông tin khách hàng -->
            <div class="panel" style="padding: 16px 18px;">
                <div class="detail-card-head">
                    <h3 class="detail-card-title">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                        <span>Thông tin khách hàng</span>
                    </h3>
                    <c:choose>
                        <c:when test="${order.customerId > 0}">
                            <span class="badge badge-success">${not empty order.hangKH ? order.hangKH : 'Thành Viên'}</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge badge-neutral">Khách vãng lai</span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="detail-kv-row"><span class="detail-kv-label">Loại khách:</span><span class="detail-kv-val">${order.customerId > 0 ? 'Khách thành viên' : 'Khách vãng lai'}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Họ và tên:</span><span class="detail-kv-val">${order.tenKH}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Số điện thoại:</span><span class="detail-kv-val font-mono">${order.sdtKH}</span></div>
                <div class="detail-kv-row"><span class="detail-kv-label">Email:</span><span class="detail-kv-val">${order.emailKH}</span></div>
                <c:if test="${order.channel != 'POS' and not empty order.diaChiKH and order.diaChiKH != 'Tại cửa hàng DUNA'}">
                <div style="border-top: 1px dashed var(--border); margin-top: 8px; padding-top: 8px; font-size: 12.5px;">
                    <div style="color: var(--muted); margin-bottom: 4px;">Địa chỉ nhận hàng:</div>
                    <div style="color: var(--text);">${order.diaChiKH}</div>
                </div>
                </c:if>
            </div>

            <!-- Thẻ 3: Thanh toán & Tổng kết -->
            <div class="panel" style="padding: 16px 18px;">
                <div class="detail-card-head">
                    <h3 class="detail-card-title">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7"><rect width="20" height="14" x="2" y="5" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>
                        <span>Thanh toán &amp; Tổng kết</span>
                    </h3>
                    <c:choose>
                        <c:when test="${order.status == 'CANCELLED'}"><span class="badge badge-danger">Đã hủy</span></c:when>
                        <c:when test="${order.paymentStatus == 'UNPAID' and order.status != 'COMPLETED'}"><span class="badge badge-warning">Chưa thanh toán</span></c:when>
                        <c:otherwise><span class="badge badge-success">Đã thanh toán</span></c:otherwise>
                    </c:choose>
                </div>
                <div class="detail-kv-row"><span class="detail-kv-label">Tổng tiền hàng:</span><span class="detail-kv-val font-mono tabular"><fmt:formatNumber value="${order.subtotal}" type="number" groupingUsed="true"/> đ</span></div>
                <c:if test="${order.tongGiamGia > 0}">
                    <div class="detail-kv-row"><span class="detail-kv-label">Giảm giá / Voucher:</span><span class="detail-kv-val font-mono tabular" style="color:var(--positive);">-<fmt:formatNumber value="${order.tongGiamGia}" type="number" groupingUsed="true"/> đ</span></div>
                </c:if>

                <c:if test="${not empty order.voucherCode}">
                    <div style="background: var(--positive-bg); border: 1px solid var(--positive-border); border-radius: var(--radius-sm); padding: 8px 10px; margin: 6px 0; display:flex; justify-content:space-between; align-items:center; gap:8px; font-size:12px;">
                        <div>
                            <div style="font-weight:600; color:var(--positive-ink);">${not empty order.voucherName ? order.voucherName : 'Mã ưu đãi áp dụng'}</div>
                            <div class="font-mono" style="color:var(--muted);">Mã voucher: ${order.voucherCode}</div>
                        </div>
                        <span class="badge badge-success font-mono">Giảm <fmt:formatNumber value="${order.voucherDiscount > 0 ? order.voucherDiscount : order.tongGiamGia}" type="number" groupingUsed="true"/> đ</span>
                    </div>
                </c:if>

                <div style="border-top: 1px solid var(--border); margin-top: 8px; padding-top: 8px; display:flex; justify-content:space-between; align-items:baseline;">
                    <span style="font-size:12.5px; font-weight:700; color:var(--text-primary); text-transform:uppercase;">Tổng thanh toán:</span>
                    <span class="font-mono tabular" style="font-size:18px; font-weight:700; color:var(--brand-accent);"><fmt:formatNumber value="${order.tongTien}" type="number" groupingUsed="true"/> đ</span>
                </div>

                <div style="margin-top: 10px; border-top: 1px dashed var(--border); padding-top: 8px;">
                    <div style="font-size: 12px; color: var(--muted); margin-bottom: 6px;">Lịch sử thanh toán:</div>
                    <c:forEach items="${order.payments}" var="pay">
                        <div style="display:flex; justify-content:space-between; align-items:center; padding:6px 8px; background:var(--raised); border:1px solid var(--border); border-radius:var(--radius-sm); margin-bottom:4px; font-size:12px;">
                            <div>
                                <div style="font-weight:600; color:var(--text-primary);">${pay.methodName} <span class="badge badge-neutral" style="font-size:10px; padding:1px 5px;">${pay.payStatus == 'SUCCESS' ? 'Đã thu' : pay.payStatus}</span></div>
                                <div class="font-mono" style="font-size:11px; color:var(--muted);">${pay.paidAt}</div>
                            </div>
                            <span class="font-mono tabular" style="font-weight:600; color:var(--positive);">+ <fmt:formatNumber value="${pay.amount}" type="number" groupingUsed="true"/> đ</span>
                        </div>
                    </c:forEach>
                    <c:if test="${empty order.payments}">
                        <div style="font-size:12px; color:var(--muted);">${order.thanhToan} &mdash; ${order.trangThai}</div>
                    </c:if>
                </div>
            </div>
        </div>

        <!-- BỘ LỌC TÌM KIẾM SẢN PHẨM TRONG HÓA ĐƠN -->
        <div class="detail-filter-card">
            <div class="detail-filter-head" onclick="var b=document.getElementById('detailFilterBody'); b.style.display = b.style.display==='none' ? 'grid' : 'none';">
                <span>Bộ lọc tìm kiếm Sản phẩm trong hóa đơn</span>
                <span style="font-size:11.5px; opacity:0.85; font-weight:400;">Nhấn để thu gọn / mở rộng &#9662;</span>
            </div>
            <div class="detail-filter-body" id="detailFilterBody">
                <div>
                    <label class="form-label" style="font-size:12px; margin-bottom:4px;">Từ khóa tìm kiếm</label>
                    <input type="text" id="detailItemSearch" class="form-control" placeholder="Tìm theo tên sản phẩm, mã SKU..." oninput="filterDetailItems()">
                </div>
                <div>
                    <label class="form-label" style="font-size:12px; margin-bottom:4px;">Màu sắc</label>
                    <select id="detailItemColor" class="form-select" onchange="filterDetailItems()">
                        <option value="">-- Tất cả màu sắc --</option>
                    </select>
                </div>
                <div>
                    <label class="form-label" style="font-size:12px; margin-bottom:4px;">Kích cỡ (Size)</label>
                    <select id="detailItemSize" class="form-select" onchange="filterDetailItems()">
                        <option value="">-- Tất cả size --</option>
                    </select>
                </div>
                <div>
                    <button type="button" class="btn btn-outline" onclick="resetDetailItemFilter()">Đặt lại</button>
                </div>
            </div>
        </div>

        <!-- DANH SÁCH SẢN PHẨM TRONG HÓA ĐƠN -->
        <div class="panel" style="padding: 0; overflow: hidden; margin-bottom: 18px;">
            <div style="padding: 12px 18px; border-bottom: 1px solid var(--border); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                <h3 style="margin: 0; font-size: 14px; font-weight: 600; color: var(--text-primary); display:flex; align-items:center; gap:8px;">
                    <span>Danh sách Sản phẩm trong hóa đơn</span>
                    <span class="badge badge-neutral font-mono">${fn:length(order.items)}</span>
                </h3>
            </div>
            <div class="table-wrap" style="border: none; border-radius: 0;">
                <table id="detailItemsTable" class="styled-table detail-items-table">
                    <thead>
                        <tr>
                            <th style="width: 52px; text-align: center;">STT</th>
                            <th>Sản phẩm &amp; Biến thể (SKU)</th>
                            <th style="width: 140px; text-align: center;">Màu sắc</th>
                            <th style="width: 100px; text-align: center;">Kích cỡ</th>
                            <th style="width: 130px; text-align: right;">Đơn giá bán</th>
                            <th style="width: 120px; text-align: center;">Số lượng</th>
                            <th style="width: 140px; text-align: right;">Thành tiền</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${order.items}" var="it" varStatus="loop">
                            <tr class="detail-item-row"
                                data-search="${fn:toLowerCase(fn:escapeXml(it.tenSP))} ${fn:toLowerCase(fn:escapeXml(it.sku))}"
                                data-color="${fn:escapeXml(it.mauSac)}"
                                data-size="${fn:escapeXml(it.size)}">
                                <td class="text-center" style="color:var(--muted);">${loop.index + 1}</td>
                                <td>
                                    <div style="font-weight: 600; color: var(--text-primary);">${it.tenSP}</div>
                                    <div class="font-mono" style="font-size:11.5px; color:var(--muted);">
                                        Mã SKU: ${it.sku}
                                    </div>
                                </td>
                                <td class="text-center"><span class="badge badge-neutral">${it.mauSac}</span></td>
                                <td class="text-center"><span class="badge badge-warning font-mono">${it.size}</span></td>
                                <td class="text-right font-mono tabular"><fmt:formatNumber value="${it.donGia}" type="number" groupingUsed="true"/> đ</td>
                                <td class="text-center font-mono tabular">
                                    <span class="badge badge-neutral font-mono" style="background:var(--primary); color:var(--primary-ink); padding:3px 10px;">${it.soLuong}</span>
                                </td>
                                <td class="text-right font-mono tabular" style="font-weight: 700; color: var(--brand-accent);"><fmt:formatNumber value="${it.thanhTien}" type="number" groupingUsed="true"/> đ</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty order.items}">
                            <tr><td colspan="7" style="text-align:center; padding:32px; color:var(--muted);">Hóa đơn chưa có sản phẩm nào.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- LỊCH SỬ HOẠT ĐỘNG ĐƠN HÀNG -->
        <div class="panel" style="padding: 16px 18px;">
            <h3 style="margin: 0 0 10px 0; font-size: 13.5px; font-weight: 600; color: var(--text-primary); display:flex; align-items:center; gap:8px;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--muted)" stroke-width="1.7"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                <span>Lịch sử hoạt động đơn hàng</span>
            </h3>
            <c:choose>
                <c:when test="${not empty order.histories}">
                    <div style="display:flex; flex-direction:column; gap:8px;">
                        <c:forEach items="${order.histories}" var="h">
                            <div style="display:flex; justify-content:space-between; align-items:center; gap:12px; padding:8px 12px; background:var(--raised); border:1px solid var(--border); border-radius:var(--radius-sm); font-size:12.5px; flex-wrap:wrap;">
                                <div>
                                    <span class="font-mono" style="font-weight:600; color:var(--text-primary);">${h.oldStatus} &rarr; ${h.newStatus}</span>
                                    <span style="color:var(--muted); margin-left:8px;">${h.note}</span>
                                </div>
                                <div class="font-mono" style="font-size:11.5px; color:var(--muted);">
                                    ${h.actorName} &bull; ${h.changedAt}
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div style="font-size: 12.5px; color: var(--muted); font-style: italic;">Chưa ghi nhận lịch sử thao tác cho đơn hàng này.</div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- MODAL GHI CHÚ ĐƠN HÀNG -->
    <div id="modalOrderNote" class="modal-bg">
        <div class="modal-box" style="max-width: 440px;">
            <button type="button" class="close-btn" onclick="document.getElementById('modalOrderNote').classList.remove('open')">&times;</button>
            <div class="modal-header">
                <h3 class="modal-title">Cập nhật ghi chú hóa đơn</h3>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/OrderServlet">
                <input type="hidden" name="action" value="addNote">
                <input type="hidden" name="id" value="${order.id}">
                <div class="modal-body">
                    <label class="form-label">Nội dung ghi chú</label>
                    <textarea name="note" rows="3" class="form-control" placeholder="Nhập ghi chú nội bộ hoặc yêu cầu của khách...">${fn:escapeXml(order.ghiChu)}</textarea>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="document.getElementById('modalOrderNote').classList.remove('open')">Đóng</button>
                    <button type="submit" class="btn btn-primary">Lưu ghi chú</button>
                </div>
            </form>
        </div>
    </div>

    <!-- MODAL XEM TRƯỚC HÓA ĐƠN (IN NHIỆT K80) -->
    <div id="modalPrintDetail" class="modal-bg">
        <div class="modal-box" style="max-width: 440px;">
            <button type="button" class="close-btn no-print" onclick="document.getElementById('modalPrintDetail').classList.remove('open')">&times;</button>
            <div class="modal-header no-print">
                <h3 class="modal-title" style="display:flex; align-items:center; gap:8px;">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
                    <span>Xem trước hóa đơn (in nhiệt)</span>
                </h3>
            </div>
            <div class="modal-body" id="printDetailContent"></div>
            <div class="modal-footer no-print">
                <button type="button" class="btn btn-outline" onclick="document.getElementById('modalPrintDetail').classList.remove('open')">Đóng</button>
                <button type="button" class="btn btn-primary" onclick="window.print()">In / Lưu PDF</button>
            </div>
        </div>
    </div>

    <jsp:include page="footer.jsp" />

    <script>
        var ctxPath = '${pageContext.request.contextPath}';

        (function initDetailControls() {
            // Nạp dropdown màu & size cho bộ lọc chi tiết
            var colors = {};
            var sizes = {};
            document.querySelectorAll('.detail-item-row').forEach(function(r) {
                var c = r.getAttribute('data-color');
                var s = r.getAttribute('data-size');
                if (c) colors[c] = true;
                if (s) sizes[s] = true;
            });
            var colSel = document.getElementById('detailItemColor');
            var szSel = document.getElementById('detailItemSize');
            if (colSel) Object.keys(colors).forEach(function(k) { colSel.innerHTML += '<option value="' + k + '">' + k + '</option>'; });
            if (szSel) Object.keys(sizes).forEach(function(k) { szSel.innerHTML += '<option value="' + k + '">' + k + '</option>'; });
        })();

        function filterDetailItems() {
            var kw = (document.getElementById('detailItemSearch').value || '').trim().toLowerCase();
            var col = document.getElementById('detailItemColor').value || '';
            var sz = document.getElementById('detailItemSize').value || '';
            document.querySelectorAll('.detail-item-row').forEach(function(r) {
                var sTxt = r.getAttribute('data-search') || '';
                var rCol = r.getAttribute('data-color') || '';
                var rSz = r.getAttribute('data-size') || '';
                var show = (!kw || sTxt.indexOf(kw) >= 0) && (!col || rCol === col) && (!sz || rSz === sz);
                r.style.display = show ? '' : 'none';
            });
        }

        function resetDetailItemFilter() {
            document.getElementById('detailItemSearch').value = '';
            document.getElementById('detailItemColor').value = '';
            document.getElementById('detailItemSize').value = '';
            filterDetailItems();
        }

        function printDetailInvoice(id) {
            fetch(ctxPath + '/OrderServlet?ajaxDetail=1&id=' + encodeURIComponent(id))
                .then(function(r) { return r.json(); })
                .then(function(d) {
                    if (!d || d.error) { alert('Không tải được dữ liệu in.'); return; }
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
                    document.getElementById('printDetailContent').innerHTML =
                        '<div class="thermal-paper">'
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
                        + '</div>'
                        + '<div style="margin-top:8px; border-top:1.5px dashed #111; border-bottom:1.5px dashed #111; padding:8px 0; display:flex; justify-content:space-between; font-size:13.5px; font-weight:700;">'
                        + '<span>TỔNG THANH TOÁN:</span><span>' + Number(d.tongTien || 0).toLocaleString('vi-VN') + ' đ</span>'
                        + '</div>'
                        + '<div style="text-align:center; margin-top:10px; font-size:11px; color:#374151;">Cảm ơn quý khách &amp; Hẹn gặp lại!</div>'
                        + '</div>';
                    document.getElementById('modalPrintDetail').classList.add('open');
                });
        }
    </script>
</body>
</html>
