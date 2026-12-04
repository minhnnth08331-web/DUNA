<%@page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
<% if (request.getAttribute("vouchers") == null) {
    response.sendRedirect(request.getContextPath() + "/VoucherServlet"); return;
} %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Phiếu Giảm Giá (Voucher) DUNA</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
</head>
<body>
    <c:set var="activeNav" value="promotions" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

    <main class="page-container">
        <!-- Thông báo thành công / lỗi -->
        <c:if test="${not empty param.success or param.msg == 'created' or param.msg == 'status_updated'}">
            <div class="alert alert-success">
                <span>
                    <c:choose>
                        <c:when test="${param.success == 'added' or param.msg == 'created'}">Đã khởi tạo mã voucher mới thành công! Mã có thể sử dụng ngay tại quầy bán hàng POS.</c:when>
                        <c:when test="${param.success == 'batch'}">Đã tự động phát hành hàng loạt <c:out value="${not empty param.count ? param.count : ''}"/> mã voucher mới vào hệ thống!</c:when>
                        <c:otherwise>Cập nhật trạng thái voucher thành công và đã đồng bộ với quầy bán hàng!</c:otherwise>
                    </c:choose>
                </span>
                <button type="button" onclick="this.parentElement.style.display='none'" class="close-btn" style="position:static; margin-left:auto;">&times;</button>
            </div>
        </c:if>
        <c:if test="${not empty param.error or not empty error or param.msg == 'exists'}">
            <div class="alert alert-danger">
                <span>Lỗi: <c:out value="${not empty error ? error : ((param.error == 'exist' or param.msg == 'exists') ? 'Mã voucher đã tồn tại trong hệ thống!' : 'Vui lòng điền đầy đủ thông tin.')}"/></span>
                <button type="button" onclick="this.parentElement.style.display='none'" class="close-btn" style="position:static; margin-left:auto;">&times;</button>
            </div>
        </c:if>

        <!-- Header -->
        <div class="page-header">
            <div>
                <h1 class="page-title">Quản Lý Phiếu Giảm Giá (Voucher) DUNA</h1>
                <p class="page-subtitle">Thiết lập chương trình khuyến mãi theo chiết khấu % và trợ giá tiền mặt trực tiếp</p>
            </div>
        </div>

        <!-- Thanh Toolbar: Bộ lọc & Hành động -->
        <div class="toolbar-section">
            <form id="voucherFilterForm" action="${pageContext.request.contextPath}/VoucherServlet" method="get" class="filter-form">
                <div class="search-box-wrap" style="min-width: 180px;">
                    <input type="text" name="search" class="search-box" value="${search}" placeholder="Tìm mã voucher, tên chương trình, đơn hàng...">
                </div>

                <select name="giamGia" class="form-control" style="width:auto; min-width: 145px;" onchange="this.form.submit()">
                    <option value="ALL" ${giamGia == 'ALL' or empty giamGia ? 'selected' : ''}>— Tất cả mệnh giá —</option>
                    <optgroup label="Giảm theo số tiền">
                        <option value="100000" ${giamGia == '100000' ? 'selected' : ''}>Giảm 100.000 VNĐ</option>
                        <option value="200000" ${giamGia == '200000' ? 'selected' : ''}>Giảm 200.000 VNĐ</option>
                        <option value="300000" ${giamGia == '300000' ? 'selected' : ''}>Giảm 300.000 VNĐ</option>
                        <option value="400000" ${giamGia == '400000' ? 'selected' : ''}>Giảm 400.000 VNĐ</option>
                        <option value="500000" ${giamGia == '500000' ? 'selected' : ''}>Giảm 500.000 VNĐ</option>
                        <option value="600000" ${giamGia == '600000' ? 'selected' : ''}>Giảm 600.000 VNĐ</option>
                        <option value="700000" ${giamGia == '700000' ? 'selected' : ''}>Giảm 700.000 VNĐ</option>
                        <option value="800000" ${giamGia == '800000' ? 'selected' : ''}>Giảm 800.000 VNĐ</option>
                        <option value="900000" ${giamGia == '900000' ? 'selected' : ''}>Giảm 900.000 VNĐ</option>
                        <option value="1000000" ${giamGia == '1000000' ? 'selected' : ''}>Giảm 1.000.000 VNĐ</option>
                    </optgroup>
                    <optgroup label="Giảm theo %">
                        <option value="5" ${giamGia == '5' ? 'selected' : ''}>Giảm 5%</option>
                        <option value="10" ${giamGia == '10' ? 'selected' : ''}>Giảm 10%</option>
                        <option value="15" ${giamGia == '15' ? 'selected' : ''}>Giảm 15%</option>
                        <option value="20" ${giamGia == '20' ? 'selected' : ''}>Giảm 20%</option>
                        <option value="25" ${giamGia == '25' ? 'selected' : ''}>Giảm 25%</option>
                        <option value="30" ${giamGia == '30' ? 'selected' : ''}>Giảm 30%</option>
                        <option value="35" ${giamGia == '35' ? 'selected' : ''}>Giảm 35%</option>
                        <option value="40" ${giamGia == '40' ? 'selected' : ''}>Giảm 40%</option>
                        <option value="45" ${giamGia == '45' ? 'selected' : ''}>Giảm 45%</option>
                        <option value="50" ${giamGia == '50' ? 'selected' : ''}>Giảm 50%</option>
                    </optgroup>
                </select>

                <select name="trangThai" class="form-control" style="width:auto; min-width: 145px;" onchange="this.form.submit()">
                    <option value="" ${empty trangThai ? 'selected' : ''}>— Tất cả trạng thái —</option>
                    <option value="available" ${trangThai == 'available' ? 'selected' : ''}>Đang diễn ra (Sẵn sàng)</option>
                    <option value="upcoming" ${trangThai == 'upcoming' ? 'selected' : ''}>Sắp diễn ra</option>
                    <option value="used" ${trangThai == 'used' ? 'selected' : ''}>Đã sử dụng (Hết lượt)</option>
                    <option value="expired" ${trangThai == 'expired' ? 'selected' : ''}>Hết hạn</option>
                    <option value="locked" ${trangThai == 'locked' ? 'selected' : ''}>Bị khóa / Tạm dừng</option>
                </select>

                <div class="action-buttons">
                    <button type="submit" class="btn btn-outline btn-sm">Lọc</button>
                    <c:if test="${not empty search or not empty giamGia or not empty trangThai}">
                        <a href="${pageContext.request.contextPath}/VoucherServlet" class="btn btn-outline btn-sm">Xóa lọc</a>
                    </c:if>
                </div>
            </form>

            <div class="action-buttons" style="display:flex; gap:8px; align-items:center;">
                <button type="button" class="btn btn-outline btn-sm" onclick="exportVouchersExcel()" style="color: var(--positive-ink); border-color: var(--positive-border); background: var(--surface);">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="var(--positive)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><path d="M8 13l3 4"/><path d="M11 13l-3 4"/></svg>
                    <span>Xuất Excel</span>
                </button>
                <a href="${pageContext.request.contextPath}/VoucherServlet?view=add" class="btn btn-primary btn-sm" style="text-decoration: none;">
                    <span>+ Thêm mới</span>
                </a>
            </div>
        </div>

        <!-- Bảng Danh Sách Voucher -->
        <div class="table-wrap">
            <table id="vouchersTable" class="styled-table duna-datatable">
                <thead>
                    <tr>
                        <th style="width: 48px; text-align: center;">STT</th>
                        <th style="width: 13%;">Mã Voucher</th>
                        <th style="width: 22%;">Tên Chương Trình</th>
                        <th style="width: 13%;">Giá Trị Giảm</th>
                        <th style="width: 13%; text-align: right;">Đơn Tối Thiểu</th>
                        <th style="width: 10%; text-align: center;">Số Lượng</th>
                        <th style="width: 10%; text-align: center;">Ngày Bắt Đầu</th>
                        <th style="width: 10%; text-align: center;">Ngày Kết Thúc</th>
                        <th style="width: 9%; text-align: center;">Trạng Thái</th>
                        <th style="width: 80px; text-align: center;">Thao Tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${empty vouchers}">
                            <tr>
                                <td colspan="10" style="text-align: center; padding: 36px; color: var(--muted);">
                                    Không tìm thấy voucher nào phù hợp bộ lọc!
                                </td>
                            </tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="v" items="${vouchers}" varStatus="loop">
                                <tr>
                                    <td class="text-center" style="color:var(--muted); font-weight: 500; font-variant-numeric: tabular-nums;">${loop.index + 1}</td>
                                    <td>
                                        <span class="code-pill">${v.MaVoucher}</span>
                                    </td>
                                    <td style="font-weight: 600;">${v.TenChuongTrinh}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${v.LoaiGiam == 'PERCENT' or (not empty v.GiamGia and v.GiamGia <= 100)}">
                                                <span class="badge badge-warning">Giảm ${v.GiamGia}%</span>
                                                <c:if test="${not empty v.GiamToiDa and v.GiamToiDa > 0}">
                                                    <div style="font-size:11px; color:var(--muted); margin-top:2px;">Tối đa <fmt:formatNumber value="${v.GiamToiDa}" type="number" groupingUsed="true"/> đ</div>
                                                </c:if>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="price tabular" style="font-weight: 600; color: var(--text-primary);">
                                                    <fmt:formatNumber value="${not empty v.GiamGia ? v.GiamGia : 0}" type="number" groupingUsed="true"/> đ
                                                </span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-right tabular" style="font-weight: 500; color: var(--text-primary);">
                                        <fmt:formatNumber value="${not empty v.DonToiThieu ? v.DonToiThieu : 0}" type="number" groupingUsed="true"/> đ
                                    </td>
                                    <td class="text-center tabular" style="font-weight: 500;">
                                        <span style="color: ${v.DaSuDung > 0 ? 'var(--warning)' : 'var(--muted)'};">${v.DaSuDung}</span> / ${v.SoLuong > 0 ? v.SoLuong : '∞'}
                                    </td>
                                    <td class="text-center tabular" style="font-size: 12.5px; color: var(--muted);">${not empty v.NgayBatDau ? v.NgayBatDau : '-'}</td>
                                    <td class="text-center tabular" style="font-size: 12.5px; color: var(--muted);">${not empty v.NgayKetThuc ? v.NgayKetThuc : '-'}</td>
                                    <td class="text-center">
                                        <c:choose>
                                            <c:when test="${v.TrangThaiCode == 'locked' or v.TrangThai == 0}">
                                                <span class="badge badge-danger">Đã khóa</span>
                                            </c:when>
                                            <c:when test="${v.TrangThaiCode == 'upcoming'}">
                                                <span class="badge badge-info">Sắp diễn ra</span>
                                            </c:when>
                                            <c:when test="${v.TrangThaiCode == 'expired'}">
                                                <span class="badge badge-neutral">Hết hạn</span>
                                            </c:when>
                                            <c:when test="${v.TrangThaiCode == 'used'}">
                                                <span class="badge badge-warning">Hết lượt</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-success">Đang diễn ra</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="text-center">
                                        <a href="${pageContext.request.contextPath}/VoucherServlet?action=toggleStatus&id=${v.ID_Voucher}"
                                           onclick="saveScrollPos(); return confirm('Bạn có chắc chắn muốn ${v.TrangThai == 1 ? 'Khóa' : 'Mở khóa'} voucher ${v.MaVoucher}?');"
                                           class="btn-icon-sm ${v.TrangThai == 1 ? '' : 'btn-icon-accent'}"
                                           title="${v.TrangThai == 1 ? 'Khóa voucher' : 'Mở khóa voucher'}">
                                            <c:choose>
                                                <c:when test="${v.TrangThai == 1}">
                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                                                </c:when>
                                                <c:otherwise>
                                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 9.9-1"/></svg>
                                                </c:otherwise>
                                            </c:choose>
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>
    </main>

    <!-- MODAL 1: TẠO MÃ VIP LẺ -->
    <div id="addModal" class="modal-bg">
        <div class="modal-box" style="max-width: 680px;">
            <button type="button" class="close-btn" onclick="closeModal('addModal')">&times;</button>
            <div class="modal-header">
                <h3 class="modal-title">Tạo Mã Voucher VIP Lẻ</h3>
            </div>
            <form action="${pageContext.request.contextPath}/VoucherServlet" method="post" onsubmit="return confirm('Xác nhận tạo mã voucher VIP mới này?');">
                
                <div class="modal-body">
                    <div class="form-group">
                        <label>Cấu trúc mã VIP (Tiền tố VIP + tối đa 5 ký tự chữ/số):</label>
                        <div style="display: flex; gap: 8px; align-items: center;">
                            <input type="text" value="VIP" readonly style="width: 64px; height: var(--control-h); background: var(--raised); color: var(--brand-accent); font-weight: 600; text-align: center; border: 1px solid var(--control-border); border-radius: var(--radius-control); cursor: not-allowed;">
                            <input type="text" name="vipNumber" id="vipNumber" class="form-control" maxlength="5" pattern="[a-zA-Z0-9]{1,5}" placeholder="Tối đa 5 ký tự (VD: ATND, 88888)" title="Vui lòng nhập chữ hoặc số (từ 1 đến 5 ký tự, không dấu)" oninput="this.value = this.value.toUpperCase().replace(/[^A-Z0-9]/g, '')" required style="font-weight: 700; letter-spacing: 1px;">
                            <button type="button" class="btn btn-outline btn-sm" onclick="generateRandomVipNumber()">5 Ký tự ngẫu nhiên</button>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="tenChuongTrinh">Tên chương trình ưu đãi / Mục đích:</label>
                        <input type="text" name="tenChuongTrinh" id="tenChuongTrinh" class="form-control" value="Voucher đặc quyền dành riêng cho Khách Hàng VIP" required>
                    </div>
                    <div class="form-group">
                        <label for="vipGiamGia">Mệnh giá giảm & Điều kiện áp dụng:</label>
                        <input type="hidden" name="donToiThieu" id="vipDonToiThieu" value="3000000">
                        <input type="hidden" name="giamToiDa" id="vipGiamToiDa" value="1500000">
                        <select name="giamGia" id="vipGiamGia" class="form-control" onchange="updateVipDonToiThieu(this)" required>
                            <optgroup label="Giảm theo số tiền (VNĐ)">
                                <option value="600000" data-min="2200000" data-max="600000">Giảm 600.000 VNĐ — Đơn từ 2.200.000 VNĐ</option>
                                <option value="750000" data-min="2400000" data-max="750000">Giảm 750.000 VNĐ — Đơn từ 2.400.000 VNĐ</option>
                                <option value="950000" data-min="2600000" data-max="950000">Giảm 950.000 VNĐ — Đơn từ 2.600.000 VNĐ</option>
                                <option value="1200000" data-min="2800000" data-max="1200000">Giảm 1.200.000 VNĐ — Đơn từ 2.800.000 VNĐ</option>
                                <option value="1500000" data-min="3000000" data-max="1500000" selected>Giảm 1.500.000 VNĐ — Đơn từ 3.000.000 VNĐ</option>
                            </optgroup>
                            <optgroup label="Giảm theo %">
                                <option value="30" data-min="3600000" data-max="1500000">Giảm 30% — Đơn từ 3.6 Triệu (Tối đa 1.5 Triệu)</option>
                                <option value="35" data-min="4000000" data-max="1800000">Giảm 35% — Đơn từ 4 Triệu (Tối đa 1.8 Triệu)</option>
                                <option value="40" data-min="4400000" data-max="2200000">Giảm 40% — Đơn từ 4.4 Triệu (Tối đa 2.2 Triệu)</option>
                                <option value="45" data-min="4700000" data-max="2600000">Giảm 45% — Đơn từ 4.7 Triệu (Tối đa 2.6 Triệu)</option>
                                <option value="50" data-min="5000000" data-max="3200000">Giảm 50% — Đơn từ 5 Triệu (Tối đa 3.2 Triệu)</option>
                            </optgroup>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Số lượt sử dụng (Cố định 1 lượt):</label>
                        <input type="number" name="soLuong" value="1" readonly class="form-control" style="cursor: not-allowed; font-weight:700;">
                    </div>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeModal('addModal')">Hủy bỏ</button>
                    <button type="submit" class="btn btn-primary">Xác Nhận Tạo Mã</button>
                </div>
            </form>
        </div>
    </div>

    <!-- MODAL 2: TẠO LÔ MÃ TỰ ĐỘNG (BATCH GENERATOR) -->
    <div id="batchModal" class="modal-bg">
        <div class="modal-box" style="max-width: 680px;">
            <button type="button" class="close-btn" onclick="closeModal('batchModal')">&times;</button>
            <div class="modal-header">
                <h3 class="modal-title">Phát Hành Lô Voucher Tự Động Hàng Loạt</h3>
            </div>
            <form action="${pageContext.request.contextPath}/VoucherServlet" method="post" onsubmit="return confirm('Xác nhận phát hành hàng loạt mã voucher cho lô này?');">
                
                <div class="modal-body">
                    <div class="alert alert-warning" style="margin-bottom: 16px;">
                        <span>Hệ thống tự động nối 5 ký tự ngẫu nhiên sau tiền tố (ví dụ: YN100X7K9A...) để bảo mật tối đa.</span>
                    </div>

                    <div class="form-group">
                        <label for="batchAmount">Chọn mệnh giá & Điều kiện cho lô mã:</label>
                        <input type="hidden" name="batchMinOrder" id="batchMinOrder" value="500000">
                        <input type="hidden" name="batchMaxDiscount" id="batchMaxDiscount" value="100000">
                        <select name="batchAmount" id="batchAmount" class="form-control" onchange="updateBatchPrefix()" required>
                            <optgroup label="Giảm theo số tiền (VNĐ)">
                                <option value="100000" data-prefix="YN100" data-min="500000" data-max="100000">Giảm 100.000 VNĐ — Đơn từ 500.000 VNĐ (Mã YN100...)</option>
                                <option value="200000" data-prefix="YN200" data-min="1000000" data-max="200000">Giảm 200.000 VNĐ — Đơn từ 1 Triệu (Mã YN200...)</option>
                                <option value="300000" data-prefix="YN300" data-min="1500000" data-max="300000">Giảm 300.000 VNĐ — Đơn từ 1.5 Triệu (Mã YN300...)</option>
                                <option value="400000" data-prefix="YN400" data-min="2000000" data-max="400000">Giảm 400.000 VNĐ — Đơn từ 2 Triệu (Mã YN400...)</option>
                                <option value="500000" data-prefix="YN500" data-min="2500000" data-max="500000">Giảm 500.000 VNĐ — Đơn từ 2.5 Triệu (Mã YN500...)</option>
                            </optgroup>
                            <optgroup label="Giảm theo %">
                                <option value="5" data-prefix="YN5P" data-min="800000" data-max="100000">Giảm 5% — Đơn từ 800.000 VNĐ (Tối đa 100k - Mã YN5P...)</option>
                                <option value="10" data-prefix="YN10P" data-min="1500000" data-max="300000">Giảm 10% — Đơn từ 1.5 Triệu (Tối đa 300k - Mã YN10P...)</option>
                                <option value="15" data-prefix="YN15P" data-min="2200000" data-max="500000">Giảm 15% — Đơn từ 2.2 Triệu (Tối đa 500k - Mã YN15P...)</option>
                                <option value="20" data-prefix="YN20P" data-min="2700000" data-max="750000">Giảm 20% — Đơn từ 2.7 Triệu (Tối đa 750k - Mã YN20P...)</option>
                                <option value="25" data-prefix="YN25P" data-min="3100000" data-max="1000000">Giảm 25% — Đơn từ 3.1 Triệu (Tối đa 1 Triệu - Mã YN25P...)</option>
                            </optgroup>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Tiền tố mã (Prefix nhận diện):</label>
                        <input type="hidden" name="batchPrefix" id="batchPrefix" value="YN100">
                        <input type="text" id="displayPrefix" class="form-control" value="YN100 + [5 Ký tự ngẫu nhiên]" readonly style="cursor: not-allowed; font-weight: 700;">
                    </div>
                    <div class="form-group">
                        <label>Số lượng mã cần tạo trong lô:</label>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                            <div>
                                <select id="batchQtySelect" class="form-control" onchange="onSelectBatchQty(this.value)">
                                    <option value="10">10 mã voucher</option>
                                    <option value="20">20 mã voucher</option>
                                    <option value="50" selected>50 mã voucher</option>
                                    <option value="100">100 mã voucher</option>
                                    <option value="200">200 mã voucher</option>
                                    <option value="500">500 mã voucher</option>
                                    <option value="1000">1.000 mã voucher</option>
                                    <option value="5000">5.000 mã voucher</option>
                                </select>
                            </div>
                            <div>
                                <input type="number" name="batchQty" id="batchQtyInput" class="form-control" min="1" max="1000000" value="50" required placeholder="Nhập số lượng..." oninput="onInputBatchQty(this.value)" style="font-weight: 700;">
                            </div>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="batchTen">Tên chiến dịch / Chương trình cho cả lô:</label>
                        <input type="text" name="batchTen" id="batchTen" class="form-control" value="Lô voucher ưu đãi thời trang nam DUNA" required>
                    </div>
                </div>
                
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline" onclick="closeModal('batchModal')">Hủy bỏ</button>
                    <button type="submit" class="btn btn-primary">Phát Hành Lô Ngay</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function openCreateModal() {
            openModal('addModal');
        }
        function openModal(id) { 
            var el = document.getElementById(id);
            if (el) {
                el.classList.add('open');
            }
            if (id === 'addModal' && (!document.getElementById('vipNumber').value || document.getElementById('vipNumber').value.trim() === '')) {
                generateRandomVipNumber();
            }
        }
        function closeModal(id) { 
            var el = document.getElementById(id);
            if (el) {
                el.classList.remove('open');
            }
        }
        
        function generateRandomVipNumber() {
            const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
            let result = '';
            for (let i = 0; i < 5; i++) {
                result += chars.charAt(Math.floor(Math.random() * chars.length));
            }
            document.getElementById('vipNumber').value = result;
        }
        
        function updateVipDonToiThieu(sel) {
            const opt = sel.options[sel.selectedIndex];
            const min = opt.getAttribute('data-min');
            const max = opt.getAttribute('data-max');
            if (min && document.getElementById('vipDonToiThieu')) {
                document.getElementById('vipDonToiThieu').value = min;
            }
            if (max && document.getElementById('vipGiamToiDa')) {
                document.getElementById('vipGiamToiDa').value = max;
            }
        }
        
        function updateBatchPrefix() {
            const sel = document.getElementById('batchAmount');
            const opt = sel.options[sel.selectedIndex];
            const amount = parseInt(sel.value, 10);
            const customPrefix = opt.getAttribute('data-prefix');
            const minVal = opt.getAttribute('data-min');
            const maxVal = opt.getAttribute('data-max');
            let prefix = '';
            if (customPrefix) {
                prefix = customPrefix;
            } else if (amount <= 100) {
                prefix = 'YN' + amount + 'P';
            } else {
                prefix = 'YN' + (amount / 1000);
            }
            document.getElementById('batchPrefix').value = prefix;
            document.getElementById('displayPrefix').value = prefix + ' + [5 Ký tự ngẫu nhiên]';
            if (minVal && document.getElementById('batchMinOrder')) {
                document.getElementById('batchMinOrder').value = minVal;
            }
            if (maxVal && document.getElementById('batchMaxDiscount')) {
                document.getElementById('batchMaxDiscount').value = maxVal;
            }
        }

        function onSelectBatchQty(val) {
            if (!val) return;
            document.getElementById('batchQtyInput').value = val;
        }
        
        function onInputBatchQty(val) {
            const sel = document.getElementById('batchQtySelect');
            const opts = Array.from(sel.options).map(o => o.value);
            if (opts.includes(val)) {
                sel.value = val;
            } else {
                sel.selectedIndex = -1;
            }
        }

        function exportVouchersExcel() {
            const form = document.getElementById('voucherFilterForm');
            const params = new URLSearchParams(new FormData(form));
            params.set('export', 'excel');
            window.location.href = '${pageContext.request.contextPath}/VoucherServlet?' + params.toString();
        }

        function saveScrollPos() {
            sessionStorage.setItem('voucherScrollPos', window.scrollY || document.documentElement.scrollTop);
        }

        document.addEventListener("DOMContentLoaded", function() {
            const savedScrollPos = sessionStorage.getItem('voucherScrollPos');
            if (savedScrollPos !== null) {
                const pos = parseInt(savedScrollPos, 10);
                if (!isNaN(pos)) {
                    window.scrollTo(0, pos);
                    setTimeout(() => window.scrollTo(0, pos), 20);
                    setTimeout(() => window.scrollTo(0, pos), 100);
                }
                sessionStorage.removeItem('voucherScrollPos');
            }
        });

        document.querySelectorAll('.modal-bg').forEach(function(el){
            el.addEventListener('click',function(e){if(e.target===el) el.classList.remove('open');});
        });
    </script>
    <jsp:include page="footer.jsp" />
</body>
</html>
