<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<% if (request.getAttribute("listKH") == null) {
    response.sendRedirect(request.getContextPath() + "/OrderServlet?view=sell"); return;
} %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bán hàng POS — DUNA Men's Wear</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
</head>
<body>
    <c:set var="activeNav" value="pos" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="container" style="max-width: 1720px;">
    <div class="messages" style="margin-bottom: 16px;">
        <c:if test="${param.error == 'voucher_denied'}">
            <div class="alert alert-danger">Quyền truy cập bị từ chối: Tài khoản nhân viên không có quyền truy cập quản lý voucher.</div>
        </c:if>
        <c:if test="${param.success == '1'}">
            <div class="alert alert-success" style="display: flex; justify-content: space-between; align-items: center;">
                <span>Tạo hóa đơn thành công và ghi sổ giao dịch.</span>
                <c:if test="${not empty param.id}">
                    <button type="button" class="btn btn-secondary" style="padding: 4px 12px; font-size: 12px;" onclick="printInvoice('${param.id}')">In hóa đơn</button>
                </c:if>
            </div>
        </c:if>
        <c:if test="${param.success == 'hold'}">
            <div class="alert alert-warning" style="display: flex; justify-content: space-between; align-items: center;">
                <span>Đã lưu hóa đơn chờ thành công.</span>
                <c:if test="${not empty param.id}">
                    <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline" style="padding: 4px 12px; font-size: 12px;">Xem danh sách hóa đơn</a>
                </c:if>
            </div>
        </c:if>
        <c:if test="${param.error == 'emptyCart'}"><div class="alert alert-warning">Giỏ hàng đang trống. Vui lòng thêm sản phẩm vào đơn.</div></c:if>
        <c:if test="${param.error == 'pendingLimit'}"><div class="alert alert-warning">Đã đạt giới hạn tối đa 20 hóa đơn chờ tại quầy. Vui lòng thanh toán hoặc hủy bớt hóa đơn chờ trước khi tạo mới.</div></c:if>
        <c:if test="${param.error == 'outOfStock'}"><div class="alert alert-danger">Sản phẩm không đủ số lượng tồn kho để xuất.</div></c:if>
        <c:if test="${param.error == 'notEnough'}"><div class="alert alert-danger">Số tiền khách đưa không đủ để thanh toán hóa đơn.</div></c:if>
        
        <c:if test="${not empty holdInfo}">
            <div class="alert alert-warning" style="display: flex; align-items: center; justify-content: space-between; gap: 16px;">
                <div>
                    <div style="font-weight: 700; font-size: 14.5px;">Đang tiếp tục thanh toán hóa đơn chờ: <span class="font-mono" style="color: var(--color-primary);">${holdInfo.maDH}</span></div>
                    <div style="font-size: 13px; margin-top: 2px;">Khách hàng: <b>${holdInfo.tenKH}</b>${not empty holdInfo.sdtKH ? ' | SĐT: '.concat(holdInfo.sdtKH) : ''} — Bổ sung thêm sản phẩm nếu có và bấm hoàn tất.</div>
                </div>
                <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline" style="white-space: nowrap; font-size: 12px; padding: 6px 14px;">Quay lại sổ hóa đơn</a>
            </div>
        </c:if>
    </div>

    <form method="post" action="${pageContext.request.contextPath}/OrderServlet" id="invoiceForm" onsubmit="return false">
        <input type="hidden" name="action" value="create">
        <input type="hidden" name="invoiceType" id="invoiceTypePost" value="paid">
        <input type="hidden" name="idKH" id="idKHPost" value="0">
        <input type="hidden" name="holdId" id="holdIdPost" value="${not empty holdId ? holdId : '0'}">
        <input type="hidden" name="discountAmount" id="discountAmountPost" value="0">
        <input type="hidden" name="vatAmount" id="vatAmountPost" value="0">
        <input type="hidden" name="vatPct" id="vatPctPost" value="${not empty currentVat ? currentVat : 8}">
        <input type="hidden" name="customerPaid" id="customerPaidPost" value="0">
        <input type="hidden" name="thanhToan" id="thanhToanPost" value="Tiền mặt">
        <input type="hidden" name="ghiChu" id="orderNotePost" value="Bán hàng tại quầy">
        <input type="hidden" name="voucherCode" id="voucherCodePost" value="">
        <input type="hidden" name="voucherAmount" id="voucherAmountPost" value="0">

        <div class="sell-layout">
            <!-- CỘT BÊN TRÁI (2/3): ĐƠN HÀNG ĐANG CHỜ & CHI TIẾT SẢN PHẨM TRONG ĐƠN -->
            <div class="main-col">
                <!-- BANNER CHẾ ĐỘ BÁN HÀNG NGOẠI TUYẾN -->
                <div id="networkStatusBanner" style="display: none; padding: 12px 16px; border-radius: var(--radius-control); font-size: 13px; font-weight: 500; justify-content: space-between; align-items: center;">
                    <div id="networkStatusText" style="display: flex; align-items: center; gap: 8px;"></div>
                    <div id="networkStatusActions" style="display: flex; gap: 8px;"></div>
                </div>

                <!-- 1. ĐƠN HÀNG ĐANG GIAO DỊCH TẠI QUẦY -->
                <section class="panel card" style="padding: 16px 20px;">
                    <div style="display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; padding-bottom: 12px; border-bottom: 1px solid var(--border); margin-bottom: 12px;">
                        <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                            <span style="font-size: 13px; font-weight: 700; letter-spacing: 0.02em; color: var(--text-primary); text-transform: uppercase;">Đơn hàng đang giao dịch tại quầy</span>
                            <span class="badge badge-warning" style="font-size: 11px;">Tất cả nhân viên</span>
                            <c:set var="initPendingCount" value="${not empty pendingCount ? pendingCount : fn:length(pendingOrders)}"/>
                            <span id="pendingCountBadge" class="badge ${initPendingCount >= 20 ? 'badge-danger' : 'badge-neutral'} font-mono" style="font-size: 11px;">Đang chờ: ${initPendingCount}/20</span>
                        </div>
                        <div style="display:flex;gap:8px;align-items:center;">
                            <button type="button" class="btn btn-outline btn-sm" onclick="cancelExpiredPosOrders()" title="Hủy các hóa đơn chờ quá 2 giờ" style="white-space: nowrap;">
                                Hủy đơn quá hạn
                            </button>
                            <button type="button" id="btnCreatePosOrder" class="btn btn-primary btn-sm" onclick="createNewPosInvoice()"
                                    ${initPendingCount >= 20 ? 'disabled title="Đã đạt tối đa 20 hóa đơn chờ tại quầy"' : ''}
                                    style="white-space: nowrap;">
                                + Tạo hóa đơn mới
                            </button>
                        </div>
                    </div>
                    <div id="posPendingTabs" style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                        <c:forEach items="${pendingOrders}" var="po">
                            <div class="pos-tab-pill ${holdId == po.id ? 'active' : ''}" data-oid="${po.id}" style="display:inline-flex;align-items:center;gap:6px;padding:6px 12px;border-radius:var(--radius-control);border:1px solid ${holdId == po.id ? 'var(--brand-accent)' : 'var(--border)'};background:${holdId == po.id ? 'var(--brand-accent-tint)' : 'var(--raised)'};font-size:12.5px;">
                                <a href="javascript:void(0)" onclick="switchPosOrder(${po.id})" style="text-decoration:none;color:var(--text-primary);font-weight:500;">
                                    <span class="font-mono">${po.maDH}</span>
                                    <span style="color:var(--muted);font-size:11.5px;">(${po.itemCount} SP)</span>
                                </a>
                                <button type="button" onclick="cancelPosOrderById(${po.id}, '${fn:escapeXml(po.maDH)}')" title="Hủy hóa đơn chờ &amp; hoàn kho" style="border:none;background:transparent;color:var(--negative);cursor:pointer;font-size:15px;line-height:1;padding:0 2px;">&times;</button>
                            </div>
                        </c:forEach>
                        <c:if test="${empty pendingOrders}">
                            <span id="noPendingHint" style="font-size: 13px; color: var(--muted);">Chưa có hóa đơn nào đang chờ. Nhấn "<strong>Tạo hóa đơn mới</strong>" để bắt đầu.</span>
                        </c:if>
                    </div>
                </section>

                <!-- 2. CHI TIẾT SẢN PHẨM TRONG ĐƠN -->
                <section class="card cart-panel" style="min-height: 480px;">
                    <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border); padding-bottom: 12px; margin-bottom: 16px; flex-shrink: 0;">
                        <div style="display: flex; align-items: center; gap: 8px; flex-wrap: wrap;">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>
                            <span style="font-size: 13px; font-weight: 700; letter-spacing: 0.02em; color: var(--text-primary); text-transform: uppercase;">Chi tiết sản phẩm trong đơn:</span>
                            <span id="activeOrderCodeLabel" class="font-mono" style="font-size: 13.5px; font-weight: 700; color: ${not empty holdInfo ? 'var(--brand-accent)' : 'var(--negative)'};">${not empty holdInfo ? holdInfo.maDH : 'Chưa chọn'}</span>
                        </div>
                        <span id="cartCountBadge" class="badge badge-primary font-mono" style="${not empty holdInfo ? '' : 'display:none;'}">0 sản phẩm</span>
                    </div>

                    <!-- MÀN HÌNH CHỜ KHI CHƯA CHỌN / CHƯA TẠO HÓA ĐƠN -->
                    <div id="posEmptyInvoiceGate" style="${not empty holdInfo ? 'display:none;' : 'display:flex;'} flex-direction: column; align-items: center; justify-content: center; text-align: center; padding: 72px 24px; margin: auto;">
                        <div style="width: 56px; height: 56px; border-radius: 12px; background: var(--raised); border: 1px solid var(--border); display: flex; align-items: center; justify-content: center; margin-bottom: 14px; color: var(--faint);">
                            <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
                        </div>
                        <div style="font-size: 16px; font-weight: 700; color: var(--text-primary); margin-bottom: 6px;">Chưa chọn Hóa Đơn</div>
                        <div style="font-size: 13px; color: var(--muted); max-width: 440px; line-height: 1.5;">
                            Vui lòng chọn 1 hóa đơn đang chờ ở phía trên, hoặc nhấn <button type="button" onclick="createNewPosInvoice()" style="border:none;background:transparent;padding:0;color:var(--brand-accent);font-weight:700;cursor:pointer;text-decoration:underline;">Tạo hóa đơn mới</button> để bắt đầu bán hàng.
                        </div>
                    </div>

                    <!-- KHU VỰC CHỌN SẢN PHẨM & GIỎ HÀNG (CHỈ HIỆN SAU KHI TẠO / CHỌN HÓA ĐƠN) -->
                    <div id="posActiveWorkspaceLeft" style="${not empty holdInfo ? 'display:flex;' : 'display:none;'} flex-direction: column; flex: 1; gap: 14px;">
                        <div style="background: var(--raised); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 12px;">
                            <div style="display: flex; gap: 8px; align-items: center; flex-wrap: wrap;">
                                <div style="flex: 1; min-width: 220px; position: relative;">
                                    <input type="text" id="posBarcodeInput" class="form-control font-mono" placeholder="Quét mã vạch, nhập SKU hoặc gõ tên sản phẩm (Auto-complete)..." autocomplete="off" oninput="handlePosAutocomplete(this.value)" onkeydown="handlePosBarcodeInput(event)" style="height: 38px; font-size: 13.5px; font-weight: 500; background: var(--surface);">
                                    <div id="posAutocompleteDropdown" style="display:none;position:absolute;top:100%;left:0;right:0;z-index:120;background:var(--surface);border:1px solid var(--border);border-radius:8px;box-shadow:0 10px 25px rgba(0,0,0,.15);max-height:280px;overflow-y:auto;margin-top:4px;"></div>
                                </div>
                                <button type="button" class="btn btn-secondary no-print" onclick="openBarcodeScanner()" style="height: 38px;" title="Mở camera quét mã trực tiếp">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"/><circle cx="12" cy="13" r="3"/></svg>
                                    <span>Quét camera</span>
                                </button>
                                <button type="button" class="btn btn-outline no-print" onclick="openSizeConsultModal()" style="height: 38px;" title="Tư vấn chọn size chuẩn DUNA cho khách hàng">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M21.3 15.3a2.4 2.4 0 0 1 0 3.4l-2.6 2.6a2.4 2.4 0 0 1-3.4 0L2.7 8.7a2.41 2.41 0 0 1 0-3.4l2.6-2.6a2.41 2.41 0 0 1 3.4 0Z"/></svg>
                                    <span>Tư vấn size</span>
                                </button>
                                <button type="button" class="btn btn-primary no-print" onclick="openManualProductModal()" style="height: 38px;" title="Tra cứu và chọn sản phẩm từ danh mục">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect width="7" height="7" x="3" y="3" rx="1"/><rect width="7" height="7" x="14" y="3" rx="1"/><rect width="7" height="7" x="14" y="14" rx="1"/><rect width="7" height="7" x="3" y="14" rx="1"/></svg>
                                    <span>Chọn sản phẩm</span>
                                </button>
                                <button type="button" id="btnClearPosCart" class="btn btn-outline no-print" onclick="clearAllPosCart()" style="height: 38px; color: var(--negative); border-color: var(--negative-border);" title="Xóa toàn bộ sản phẩm trong giỏ hàng hiện tại (giữ lại hóa đơn)">
                                    <span>Xóa toàn bộ giỏ</span>
                                </button>
                            </div>
                            <div id="posInputStatus" style="display: none; margin-top: 8px; font-size: 13px; font-weight: 500; padding: 8px 12px; border-radius: var(--radius-control);"></div>
                        </div>
                        <div id="cartContainer"></div>
                        <div id="cartDisplay" style="flex: 1; overflow-y: auto;">
                            <div class="cart-empty">
                                <div style="font-size: 15px; font-weight: 500; color: var(--text-primary);">Hóa đơn chưa có sản phẩm</div>
                                <div style="font-size: 13px; margin-top: 4px; color: var(--muted);">Quét mã vạch hoặc bấm "Chọn sản phẩm" để thêm vào đơn và trừ kho tức thì</div>
                            </div>
                        </div>
                    </div>
                </section>
            </div>

            <!-- CỘT BÊN PHẢI (1/3): THANH TOÁN ĐƠN HÀNG -->
            <aside class="side-col">
                <section class="panel summary card" style="position: sticky; top: 76px; padding: 20px;">
                    <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border); padding-bottom: 12px; margin-bottom: 16px;">
                        <div style="display: flex; align-items: center; gap: 8px;">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><rect width="20" height="14" x="2" y="5" rx="2"/><line x1="2" y1="10" x2="22" y2="10"/></svg>
                            <h2 style="margin: 0; font-size: 13px; font-weight: 700; letter-spacing: 0.02em; color: var(--text-primary); text-transform: uppercase;">Thanh toán đơn hàng</h2>
                        </div>
                        <span class="badge badge-neutral" style="font-size: 11px;">${not empty sessionScope.tenNV ? sessionScope.tenNV : 'Admin'}</span>
                    </div>

                    <!-- MÀN HÌNH CHỜ KHI CHƯA CHỌN HÓA ĐƠN -->
                    <div id="posEmptyCheckoutGate" style="${not empty holdInfo ? 'display:none;' : 'display:block;'} text-align: center; padding: 36px 12px; color: var(--muted); font-size: 13.5px;">
                        Chưa có hóa đơn nào được chọn.
                    </div>

                    <!-- NỘI DUNG THANH TOÁN (CHỈ HIỆN KHI ĐÃ TẠO / CHỌN HÓA ĐƠN) -->
                    <div id="posActiveCheckoutBody" style="${not empty holdInfo ? 'display:block;' : 'display:none;'}">

                    <!-- 1. KHÁCH HÀNG & THÀNH VIÊN -->
                    <div style="margin-bottom: 16px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; gap: 8px;">
                            <label class="form-label" style="margin: 0;">Loại khách hàng</label>
                            <div style="display: inline-flex; gap: 4px; background: var(--raised); padding: 3px; border: 1px solid var(--border); border-radius: var(--radius-sm);">
                                <button type="button" id="btnModeWalkin" class="btn btn-primary btn-sm" style="height: 24px; padding: 0 10px; font-size: 11.5px;" onclick="setPosCustomerMode('walkin')">Khách vãng lai</button>
                                <button type="button" id="btnModeMember" class="btn btn-outline btn-sm" style="height: 24px; padding: 0 10px; font-size: 11.5px; border: none;" onclick="setPosCustomerMode('member')">Khách thành viên</button>
                            </div>
                        </div>
                        <div id="posWalkinBox" style="padding: 8px 12px; background: var(--raised); border: 1px solid var(--border); border-radius: var(--radius-control); font-size: 12.5px; color: var(--muted);">
                            Khách vãng lai (tính giá niêm yết, không ghi SĐT).
                        </div>
                        <div id="posMemberBox" style="display: none;">
                            <div style="display: flex; gap: 8px; margin-bottom: 8px;">
                                <div class="kh-search-wrap" style="flex: 1; position: relative;">
                                    <input type="text" class="form-control" id="khSearchInput"
                                           placeholder="Tìm SĐT, tên, mã khách"
                                           autocomplete="off"
                                           oninput="searchCustomer(this.value);filterSelectBox(this.value)"
                                           onfocus="if(document.getElementById('khResults').childElementCount)document.getElementById('khDropdown').classList.add('open')">
                                    <div class="kh-dropdown" id="khDropdown">
                                        <div id="khResults"></div>
                                    </div>
                                </div>
                                <button type="button" class="btn btn-secondary" style="white-space: nowrap; padding: 0 12px;" onclick="openModal('modalAddKH')">+ Thêm khách</button>
                            </div>
                            <select id="customerSelectBox" class="form-select" onchange="onSelectBoxChange(this)">
                                <option value="">Chọn khách hàng thành viên</option>
                                <c:forEach items="${listKH}" var="kh">
                                    <option value="${kh.id}"
                                            data-ten="${fn:escapeXml(kh.ten)}"
                                            data-sdt="${fn:escapeXml(kh.sdt)}"
                                            data-hang="${fn:escapeXml(kh.hang)}"
                                            data-discount="${kh.discountPct}">
                                        ${kh.ten} (${kh.sdt})${not empty kh.hang && kh.hang != 'Thường' && kh.hang != 'Thành Viên' ? ' — '.concat(kh.hang) : ''}
                                    </option>
                                </c:forEach>
                            </select>
                            <div id="khSelectedInfo" class="kh-selected-info" style="display: none;"></div>
                        </div>
                    </div>

                    <!-- 2. VOUCHER & KHUYẾN MÃI -->
                    <div style="margin-bottom: 16px; padding-top: 16px; border-top: 1px dashed var(--border);">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                            <label class="form-label" style="margin: 0;">Mã giảm giá</label>
                            <button type="button" class="btn btn-outline btn-sm" style="height: 24px; padding: 0 8px; font-size: 12px;" onclick="openVoucherLookupModal()" title="Tra cứu danh sách voucher khả dụng">Tra cứu mã</button>
                        </div>
                        <div style="display: flex; gap: 8px;">
                            <input type="text" id="voucherInput" class="form-control font-mono" placeholder="Nhập mã voucher" autocomplete="off" style="text-transform: uppercase;">
                            <button type="button" class="btn btn-secondary" onclick="applyVoucher()" style="white-space: nowrap; padding: 0 16px;">Áp dụng</button>
                            <button type="button" id="btnCancelVoucher" onclick="cancelVoucher()" class="btn btn-outline" style="color: var(--negative); border-color: var(--negative-border); display: none;" title="Hủy mã voucher">Hủy</button>
                        </div>
                        <div id="bestVoucherBadge" class="badge badge-success" style="display: none; margin-top: 6px; font-size: 11.5px;">Voucher tốt nhất dành cho khách hàng</div>
                        <div id="voucherResult" class="voucher-result" style="margin-top: 8px;"></div>
                    </div>

                    <!-- 3. TÍNH TOÁN & HÓA ĐƠN -->
                    <div style="display: flex; flex-direction: column; gap: 8px; padding-top: 16px; border-top: 1px dashed var(--border);">
                        <div style="display: flex; justify-content: space-between; align-items: center; font-size: 13.5px;">
                            <span style="color: var(--muted);">Tổng tiền hàng</span>
                            <span id="subtotalText" class="font-mono tabular" style="font-weight: 500; color: var(--text-primary);">0 đ</span>
                        </div>
                        <div style="display: flex; justify-content: space-between; align-items: center; font-size: 13.5px;">
                            <span style="color: var(--muted);">Ưu đãi VIP (<span id="discountPctLabel">0</span>%)</span>
                            <span id="discountAmountText" class="font-mono tabular" style="font-weight: 500; color: var(--negative);">- 0 đ</span>
                        </div>
                        <div id="voucherSummaryRow" style="display: none; justify-content: space-between; align-items: center; font-size: 13.5px;">
                            <span id="voucherSummaryLabel" style="color: var(--muted);">Mã voucher</span>
                            <span id="voucherAmountText" class="font-mono tabular" style="font-weight: 500; color: var(--brand-accent);">- 0 đ</span>
                        </div>
                    </div>

                    <!-- TỔNG THANH TOÁN (GRAND TOTAL) -->
                    <div style="background: var(--raised); border: 1px solid var(--border); border-left: 2px solid var(--brand-accent); border-radius: var(--radius-control); padding: 12px 16px; margin: 16px 0; display: flex; justify-content: space-between; align-items: center;">
                        <span style="font-size: 14px; font-weight: 500; color: var(--text-primary);">Tổng thanh toán</span>
                        <strong class="grand-total font-mono tabular" id="grandTotalText">0 đ</strong>
                    </div>

                    <!-- 4. PHƯƠNG THỨC THANH TOÁN -->
                    <div style="margin-bottom: 12px;">
                        <label class="form-label">Phương thức thanh toán</label>
                        <div class="pay-method-row">
                            <button type="button" class="pay-method-btn active" id="btnCash" onclick="selectPayMethod('cash')">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect width="20" height="12" x="2" y="6" rx="2"/><circle cx="12" cy="12" r="2"/><path d="M6 12h.01M18 12h.01"/></svg>
                                <span>Tiền mặt</span>
                            </button>
                            <button type="button" class="pay-method-btn" id="btnBank" onclick="selectPayMethod('bank')">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect width="5" height="5" x="3" y="3" rx="1"/><rect width="5" height="5" x="16" y="3" rx="1"/><rect width="5" height="5" x="3" y="16" rx="1"/><path d="M21 16h-3a2 2 0 0 0-2 2v3"/><path d="M21 21v.01"/><path d="M12 7v3a2 2 0 0 1-2 2H7"/><path d="M3 12h.01"/><path d="M12 3h.01"/><path d="M12 16v.01"/><path d="M16 12h1"/><path d="M21 12v.01"/><path d="M12 21v-1"/></svg>
                                <span>Chuyển khoản QR</span>
                            </button>
                        </div>
                    </div>

                    <!-- Tiền mặt Section -->
                    <div id="cashSection" style="background: var(--raised); border: 1px solid var(--border); padding: 12px 16px; border-radius: var(--radius-control); margin-bottom: 16px;">
                        <div style="display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 8px;">
                            <label class="form-label" style="margin: 0; white-space: nowrap;">Khách đưa</label>
                            <input class="form-control font-mono money-input" id="customerPaidInput" type="text" value="0" placeholder="0" oninput="handlePaidInput(this)" onfocus="if(this.value === '0') this.value = '';" onblur="if(this.value.trim() === '') { this.value = '0'; calculateTotals(); }" style="width: 160px; height: 36px; text-align: right; font-weight: 500; font-size: 15px;">
                        </div>
                        <div class="paid-warn" id="paidWarn" style="margin-bottom: 8px;">Chưa đủ số tiền thanh toán</div>
                        <div style="display: flex; align-items: center; justify-content: space-between; border-top: 1px dashed var(--border); padding-top: 8px;">
                            <span style="font-size: 13px; color: var(--muted);">Tiền thừa hoàn lại</span>
                            <span class="change-money font-mono tabular" id="changeText">0 đ</span>
                        </div>
                    </div>

                    <!-- Chuyển khoản Section (QR Code) -->
                    <div id="bankSection" class="qr-section" style="margin-bottom: 16px;">
                        <div style="font-weight: 500; font-size: 12px; color: var(--muted); margin-bottom: 8px; display: flex; justify-content: space-between;">
                            <span>Ngân hàng thụ hưởng</span>
                            <span>Quét QR DUNA</span>
                        </div>
                        <div class="qr-bank-list">
                            <button type="button" class="qr-bank-btn active" onclick="selectBank(this,'VCB','Vietcombank')" data-bank="VCB">VCB</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'TCB','Techcombank')" data-bank="TCB">TCB</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'MB','MB Bank')" data-bank="MB">MB</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'BIDV','BIDV')" data-bank="BIDV">BIDV</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'VTB','VietinBank')" data-bank="VTB">Vietin</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'ACB','ACB')" data-bank="ACB">ACB</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'MOMO','MoMo')" data-bank="MOMO">MoMo</button>
                            <button type="button" class="qr-bank-btn" onclick="selectBank(this,'ZALOPAY','ZaloPay')" data-bank="ZALOPAY">ZaloPay</button>
                        </div>
                        <div style="display: flex; gap: 12px; align-items: stretch;">
                            <div class="qr-img-wrap" id="qrImgWrap">
                                <img id="qrCodeImg" src="" alt="QR Code" style="display: none; width: 100%; height: 100%; object-fit: contain;">
                                <div id="qrPlaceholder" style="color: var(--muted); font-size: 12px; padding: 12px; text-align: center; line-height: 1.4;">
                                    Mã QR sẽ hiển thị khi có sản phẩm
                                </div>
                            </div>
                            <div style="flex: 1; display: flex; flex-direction: column; justify-content: space-between; gap: 8px;">
                                <div id="qrStatusContainer" style="padding: 8px 12px; background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-control); font-size: 12px; font-weight: 500;">
                                    <span id="qrStatusText">Chờ khách quét và xác nhận</span>
                                    <div id="qrCountdownWrap" style="display:none; margin-top:4px; font-size:11.5px; color:var(--warning);">
                                        Hiệu lực QR: <strong id="qrCountdownText" class="font-mono">03:00</strong>
                                        &bull; <button type="button" class="btn btn-outline btn-sm" style="height:20px;padding:0 6px;font-size:11px;" onclick="calculateTotals()">Tạo lại QR</button>
                                    </div>
                                </div>
                                <div style="flex: 1; background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 8px 12px; font-size: 12px; line-height: 1.5; overflow-y: auto; max-height: 104px;">
                                    <div style="font-weight: 500; color: var(--text-primary); margin-bottom: 2px;">Thông tin chuyển khoản</div>
                                    <div id="bankGuide" style="color: var(--muted);">Chọn ngân hàng để xem thông tin</div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- BUTTONS CHỐT ĐƠN -->
                    <div class="pay-btn-group">
                        <button type="button" id="btnCancelActivePos" class="btn btn-outline pay-btn-hold" onclick="cancelCurrentPosOrder()" title="Hủy hóa đơn đang mở và hoàn trả tồn kho" style="color: var(--negative); border-color: var(--negative-border);">
                            Hủy hóa đơn
                        </button>
                        <button type="button" class="btn btn-primary pay-btn-main" onclick="submitInvoice('paid')">
                            Thanh toán
                        </button>
                    </div>
                    </div> <!-- end #posActiveCheckoutBody -->
                </section>
            </aside>
        </div>
    </form>
</div>

<jsp:include page="footer.jsp" />

<!-- MODAL TRA CỨU & CHỌN HÀNG THỦ CÔNG (BẢNG GỌN) -->
<div class="modal-bg" id="modalManualProducts">
    <div class="modal-box wide" style="max-width: 1120px;">
        <button class="close-btn" type="button" onclick="closeModal('modalManualProducts')">&times;</button>
        <div style="border-bottom: 1px solid var(--border); padding-bottom: 12px; margin-bottom: 14px;">
            <div class="page-title-eyebrow">Chọn sản phẩm bán tại quầy</div>
            <h3 style="margin: 0; font-size: 17px; font-weight: 600; color: var(--text-primary);">Danh Mục Sản Phẩm DUNA</h3>
        </div>
        <div class="search-bar" style="margin-bottom: 12px; display: flex; gap: 8px;">
            <input type="text" id="productSearch" class="form-control" placeholder="Tìm nhanh theo mã SP hoặc tên sản phẩm..." oninput="filterProducts(this.value)">
            <button type="button" class="btn btn-outline btn-sm" onclick="filterProducts('');document.getElementById('productSearch').value=''">Làm mới</button>
        </div>
        <div class="table-wrap" style="overflow-y: auto; max-height: 520px;">
            <table id="manualProductTable" class="styled-table">
                <thead>
                    <tr>
                        <th style="width: 44px; text-align: center;">STT</th>
                        <th style="width: 88px;">Mã SP</th>
                        <th>Tên sản phẩm</th>
                        <th style="width: 124px;">Màu sắc</th>
                        <th style="width: 96px;">Size</th>
                        <th style="width: 112px; text-align: right;">Đơn giá</th>
                        <th style="width: 82px; text-align: right;">Tồn kho</th>
                        <th style="width: 156px; text-align: center;">Thêm vào đơn</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${listSP}" var="sp" varStatus="loop">
                        <c:if test="${sp.soLuong > 0}">
                        <tr class="pos-manual-row"
                            data-masp="${fn:toLowerCase(fn:escapeXml(sp.maSP))}"
                            data-name="${fn:toLowerCase(fn:escapeXml(sp.tenSP))}">
                            <td class="text-center pos-manual-stt" style="color:var(--muted);">${loop.index + 1}</td>
                            <td class="font-mono" style="font-weight:600; color:var(--text-primary);">${not empty sp.maSP ? sp.maSP : 'SP'}</td>
                            <td>
                                <div style="font-weight:600; color:var(--text-primary);">${sp.tenSP}</div>
                                <div style="font-size:11.5px; color:var(--muted);">${not empty sp.thuongHieu ? sp.thuongHieu : 'DUNA'}</div>
                                <script id="vjson_${sp.id}" type="application/json">${sp.variantsJson}</script>
                            </td>
                            <td>
                                <select id="mau_${sp.id}" class="form-select no-select2" onchange="onColorChange('${sp.id}')" style="height: 30px; font-size: 12px; padding: 2px 6px;">
                                    <c:choose>
                                        <c:when test="${not empty sp.mauSacList}">
                                            <c:forEach items="${sp.mauSacList}" var="m"><option value="${m}">${m}</option></c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <option>Đen</option><option>Trắng</option><option>Xanh navy</option><option>Xám</option>
                                        </c:otherwise>
                                    </c:choose>
                                </select>
                            </td>
                            <td>
                                <select id="tl_${sp.id}" class="form-select no-select2" onchange="onWeightChange('${sp.id}')" style="height: 30px; font-size: 12px; padding: 2px 6px;">
                                    <c:choose>
                                        <c:when test="${not empty sp.trongLuongList}">
                                            <c:forEach items="${sp.trongLuongList}" var="tl"><option value="${tl}">${tl}</option></c:forEach>
                                        </c:when>
                                        <c:otherwise>
                                            <option>S</option><option>M</option><option>L</option><option>XL</option>
                                        </c:otherwise>
                                    </c:choose>
                                </select>
                            </td>
                            <td id="price_display_${sp.id}" class="text-right font-mono tabular" style="font-weight:600; color:var(--text-primary);">
                                <fmt:formatNumber value="${sp.giaBan}" type="number" groupingUsed="true"/> đ
                            </td>
                            <td id="stock_display_${sp.id}" class="text-right font-mono tabular" style="font-weight:600; color:var(--positive);">
                                ${sp.soLuong}
                            </td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:6px; align-items:center;">
                                    <input id="qty_${sp.id}" type="number" min="1" max="${sp.soLuong}" value="1" class="form-control font-mono" style="width:52px; height:30px; text-align:center; padding:0 4px; font-size:12.5px;">
                                    <button type="button" class="btn btn-primary btn-sm" style="height:30px; padding:0 10px; font-size:12.5px;"
                                            data-id="${sp.id}"
                                            data-masp="${fn:escapeXml(sp.maSP)}"
                                            data-name="${fn:escapeXml(sp.tenSP)}"
                                            data-price="${sp.giaBan}"
                                            data-stock="${sp.soLuong}"
                                            onclick="addProductFromButton(this)">+ Thêm</button>
                                </div>
                            </td>
                        </tr>
                        </c:if>
                    </c:forEach>
                </tbody>
            </table>
            <div id="noProductMsg" style="display: none; color: var(--muted); text-align: center; padding: 32px; font-size: 14px;">Không tìm thấy sản phẩm phù hợp.</div>
        </div>
        <div id="manualPaginationBar" style="display:flex; justify-content:space-between; align-items:center; margin-top:10px; font-size:12.5px; color:var(--muted);">
            <span id="manualPageInfo">Hiển thị 0 sản phẩm</span>
            <div style="display:flex; gap:6px; align-items:center;">
                <button type="button" class="btn btn-outline btn-sm" id="manualPrevBtn" onclick="changeManualPage(-1)">Trước</button>
                <span id="manualPageLabel" class="font-mono">Trang 1</span>
                <button type="button" class="btn btn-outline btn-sm" id="manualNextBtn" onclick="changeManualPage(1)">Sau</button>
            </div>
        </div>
        <div class="modal-footer" style="margin-top: 10px;">
            <button type="button" onclick="closeModal('modalManualProducts'); setTimeout(function(){ document.getElementById('posBarcodeInput').focus(); }, 200);" class="btn btn-outline">Đóng</button>
        </div>
    </div>
</div>

<!-- MODAL CHI TIẾT SẢN PHẨM / BIẾN THỂ -->
<div class="modal-bg" id="modalProductInfo">
    <div class="modal-box wide">
        <button class="close-btn" type="button" onclick="closeModal('modalProductInfo')">×</button>
        <div style="border-bottom: 1px solid var(--color-border-subtle); padding-bottom: 12px; margin-bottom: 16px;">
            <div class="page-title-eyebrow">Thông số mặt hàng</div>
            <h3 style="margin: 0; font-size: 18px; font-weight: 700; color: var(--color-text);"><span id="pInfoTitle">Thông số & Biến thể DUNA</span></h3>
        </div>
        <div style="display: flex; gap: 8px; margin-bottom: 16px; border-bottom: 1px solid var(--color-border-subtle); padding-bottom: 8px;">
            <button type="button" class="btn btn-outline active" id="btn-tab-p-var" onclick="switchInfoTab('var')">Biến thể đang có</button>
            <button type="button" class="btn btn-outline" id="btn-tab-p-spec" onclick="switchInfoTab('spec')">Đặc tính kỹ thuật</button>
        </div>
        <div style="overflow-y: auto; max-height: 480px;">
            <div id="tab-p-var" class="info-tab-content" style="display: block;">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th style="width: 40px; text-align: center;">STT</th>
                            <th>Màu sắc</th>
                            <th>Size</th>
                            <th class="th-money">Giá bán</th>
                            <th style="text-align: center;">Tồn kho</th>
                            <th>Mã vạch Barcode</th>
                        </tr>
                    </thead>
                    <tbody id="pInfoVariantsBody">
                        <tr><td colspan="6" style="text-align: center; padding: 24px; color: var(--color-text-muted);">Đang tải dữ liệu biến thể...</td></tr>
                    </tbody>
                </table>
            </div>
            <div id="tab-p-spec" class="info-tab-content" style="display: none;">
                <table class="data-table">
                    <tbody id="pInfoSpecsBody">
                        <tr><td colspan="2" style="text-align: center; padding: 24px; color: var(--color-text-muted);">Đang tải đặc tính kỹ thuật...</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" onclick="closeModal('modalProductInfo')" class="btn btn-outline">Đóng</button>
        </div>
    </div>
</div>

<!-- MODAL THÊM NHANH KHÁCH HÀNG -->
<div class="modal-bg" id="modalAddKH">
    <div class="modal-box">
        <button class="close-btn" type="button" onclick="closeModal('modalAddKH')">×</button>
        <div style="border-bottom: 1px solid var(--color-border-subtle); padding-bottom: 12px; margin-bottom: 16px;">
            <div class="page-title-eyebrow">Hồ sơ khách hàng</div>
            <h3 style="margin: 0; font-size: 18px; font-weight: 700; color: var(--color-text);">Thêm Nhanh Khách Hàng Mới</h3>
        </div>
        <form id="formAddKH" onsubmit="return submitAddKH(event)">
            <div id="khAddError" class="alert alert-danger" style="display:none; margin-bottom:12px; font-size:13px;"></div>
            <div class="form-group">
                <label class="form-label">Họ và tên *</label>
                <input type="text" id="khName" class="form-control" required placeholder="Ví dụ: Nguyễn Văn A">
            </div>
            <div class="form-group">
                <label class="form-label">Số điện thoại *</label>
                <input type="tel" id="khSdt" class="form-control font-mono" required placeholder="0912345678" maxlength="10"
                       pattern="0[35789][0-9]{8}"
                       title="Số điện thoại Việt Nam phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (03, 05, 07, 08, 09)"
                       oninput="this.value = this.value.replace(/[^0-9]/g, '').slice(0, 10); var e = document.getElementById('khAddError'); if (e) e.style.display='none';">
                <small style="display:block; margin-top:4px; font-size:11.5px; color:var(--color-text-muted);">Bắt đầu bằng số 0, đủ 10 chữ số (đầu số 03, 05, 07, 08, 09)</small>
            </div>
            <div class="form-group">
                <label class="form-label">Email</label>
                <input type="email" id="khEmail" class="form-control" placeholder="khachhang@duna.vn">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeModal('modalAddKH')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu & Chọn ngay</button>
            </div>
        </form>
    </div>
</div>

<!-- MODAL IN HÓA ĐƠN -->
<div class="modal-bg" id="modalPrint">
    <div class="modal-box wide" id="printContent" style="max-width: 680px;">
        <button class="close-btn no-print" type="button" onclick="closeModal('modalPrint')">×</button>
        <div class="invoice-header" style="text-align: center; border-bottom: 1px dashed var(--border); padding-bottom: 16px; margin-bottom: 16px;">
            <div style="font-size: 18px; font-weight: 600; letter-spacing: 0.04em; color: var(--text-primary);">DUNA Men's Wear</div>
            <div style="font-size: 12px; color: var(--muted); margin-top: 4px;">Thời trang nam tầm trung | Hotline: 037 888 5173 | duna.vn</div>
            <div style="font-size: 16px; font-weight: 500; margin: 12px 0 4px; color: var(--text-primary);">Phiếu thanh toán bán lẻ</div>
            <div class="font-mono tabular" style="font-size: 13px; font-weight: 500; color: var(--text-primary);" id="prMaDH">Mã đơn: ...</div>
            <div class="font-mono tabular" style="font-size: 12px; color: var(--muted);" id="prNgayTao">Ngày: ...</div>
            <div id="prOrderQr" style="margin: 8px auto 0; display: inline-block;"></div>
        </div>
        <div style="font-size: 13.5px; line-height: 1.7; margin-bottom: 16px; background: var(--color-bg-subtle); padding: 12px 16px; border-radius: var(--radius-sm);">
            <div><span style="color: var(--color-text-muted);">Khách hàng:</span> <b id="prTenKH" style="color: var(--color-text);">...</b></div>
            <div><span style="color: var(--color-text-muted);">Số điện thoại:</span> <span class="font-mono" id="prSdtKH">...</span></div>
            <div><span style="color: var(--color-text-muted);">Địa chỉ:</span> <span id="prDiaChiKH">...</span></div>
        </div>
        <table class="data-table invoice-tbl" style="margin-bottom: 16px;">
            <thead>
                <tr>
                    <th style="width: 40px; text-align: center;">STT</th>
                    <th>Tên sản phẩm</th>
                    <th style="white-space: nowrap;">Biến thể</th>
                    <th style="width: 50px; text-align: center;">SL</th>
                    <th class="th-money" style="white-space: nowrap;">Đơn giá</th>
                    <th class="th-money" style="white-space: nowrap;">Thành tiền</th>
                </tr>
            </thead>
            <tbody id="prBody"></tbody>
        </table>
        <div style="display: flex; justify-content: flex-end; margin: 16px 0; font-size: 13.5px; line-height: 1.8;">
            <div style="min-width: 320px; text-align: right;">
                <div><span style="color: var(--color-text-muted);">Ưu đãi VIP:</span> <span class="font-mono" id="prGiamGia" style="font-weight: 600; display: inline-block; min-width: 130px;">0 VNĐ</span></div>
                <div><span style="color: var(--color-text-muted);">Voucher / Khuyến mãi:</span> <span class="font-mono" id="prVoucher" style="font-weight: 600; display: inline-block; min-width: 130px;">0 VNĐ</span></div>
                <div style="font-size: 17px; font-weight: 600; border-top: 1px dashed var(--border); border-bottom: 1px dashed var(--border); padding: 8px 0; margin: 8px 0; color: var(--text-primary);">
                    Tổng thanh toán: <span class="font-mono" id="prTongTien" style="color: var(--color-accent); display: inline-block; min-width: 130px;">0 đ</span>
                </div>
                <div><span style="color: var(--color-text-muted);">Tiền khách đưa:</span> <span class="font-mono" id="prKhachDua" style="font-weight: 600; display: inline-block; min-width: 130px;">0 VNĐ</span></div>
                <div><span style="color: var(--color-text-muted);">Tiền hoàn lại:</span> <span class="font-mono" id="prTienThua" style="font-weight: 600; display: inline-block; min-width: 130px;">0 VNĐ</span></div>
            </div>
        </div>
        <div style="font-size: 12.5px; margin-bottom: 24px; line-height: 1.6; border-top: 1px solid var(--color-border-subtle); padding-top: 12px;">
            <div><b>Phương thức thanh toán:</b> <span id="prThanhToan">...</span></div>
            <div><b>Trạng thái:</b> <span id="prTrangThai">...</span></div>
            <div><b>Thu ngân phục vụ:</b> <span id="prTenNV">...</span></div>
            <div><b>Ghi chú:</b> <span id="prGhiChu">...</span></div>
        </div>
        <div class="modal-footer no-print">
            <button type="button" class="btn btn-outline" onclick="closeModal('modalPrint')">Đóng</button>
            <button type="button" class="btn btn-primary" onclick="window.print()">In ngay</button>
        </div>
    </div>
</div>

<!-- MODAL TRA CỨU VOUCHER -->
<div class="modal-bg" id="modalVoucherLookup">
    <div class="modal-box wide" style="max-width: 900px;">
        <button class="close-btn" type="button" onclick="closeModal('modalVoucherLookup')">×</button>
        <div style="border-bottom: 1px solid var(--color-border-subtle); padding-bottom: 12px; margin-bottom: 14px;">
            <div class="page-title-eyebrow">Tra cứu khuyến mãi</div>
            <h3 style="margin: 0; font-size: 18px; font-weight: 700; color: var(--color-text);">Danh Sách Voucher Trong Hệ Thống</h3>
        </div>
        <div style="display: flex; gap: 8px; margin-bottom: 12px;">
            <input type="text" id="lookupSearchInput" class="form-control" placeholder="Tìm theo mã voucher hoặc tên chương trình..." oninput="filterVoucherLookup()" style="flex: 1;">
            <select id="lookupStatusFilter" class="form-select" onchange="filterVoucherLookup()" style="width: 190px;">
                <option value="ALL">— Tất cả trạng thái —</option>
                <option value="available">Sẵn sàng</option>
                <option value="used">Hết lượt</option>
                <option value="expired">Hết hạn</option>
                <option value="locked">Đã khóa</option>
            </select>
            <button type="button" class="btn btn-outline" onclick="loadLookupVouchersFromServer()" title="Tải lại từ Quản lý Voucher">Làm mới</button>
        </div>
        <div id="voucherLookupContainer" style="overflow-y: auto; max-height: 400px; border: 1px solid var(--color-border); border-radius: var(--radius-sm);">
            <div style="text-align: center; padding: 32px; color: var(--color-text-muted);">Đang tải danh sách voucher...</div>
        </div>
        <div style="display: flex; justify-content: space-between; align-items: center; margin-top: 14px;">
            <span id="lookupCountLabel" class="font-mono" style="font-size: 12.5px; color: var(--color-text-muted);">Đang hiển thị: 0 / 0 mã</span>
            <button type="button" onclick="closeModal('modalVoucherLookup')" class="btn btn-outline">Đóng lại</button>
        </div>
    </div>
</div>

<!-- MODAL TƯ VẤN SIZE DUNA -->
<div class="modal-bg" id="modalSizeConsult">
    <div class="modal-box" style="max-width: 620px;">
        <button class="close-btn" type="button" onclick="closeModal('modalSizeConsult')">×</button>
        <div style="border-bottom: 1px solid var(--border); padding-bottom: 12px; margin-bottom: 16px;">
            <div class="page-title-eyebrow">Bảng cỡ DUNA</div>
            <h3 style="margin: 0; font-size: 16px; font-weight: 500; color: var(--text-primary);">Tư vấn chọn size chuẩn</h3>
        </div>
        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 16px;">
            <div class="form-group" style="margin: 0;">
                <label class="form-label">Chiều cao (cm)</label>
                <input type="number" id="scHeight" class="form-control font-mono" placeholder="175" oninput="calcSizeConsult()">
            </div>
            <div class="form-group" style="margin: 0;">
                <label class="form-label">Cân nặng (kg)</label>
                <input type="number" id="scWeight" class="form-control font-mono" placeholder="68" oninput="calcSizeConsult()">
            </div>
        </div>
        <div id="scResultBox" style="background: var(--raised); color: var(--text-primary); border: 1px solid var(--border); border-radius: var(--radius-control); padding: 16px 24px; margin-bottom: 16px; display: flex; justify-content: space-around; align-items: center; text-align: center;">
            <div>
                <div style="font-size: 12px; color: var(--muted); margin-bottom: 4px;">Size áo (Sơ mi / Polo / Blazer)</div>
                <div id="scShirtSize" class="font-mono tabular" style="font-size: 28px; font-weight: 600; color: var(--text-primary);">--</div>
            </div>
            <div style="width: 1px; height: 48px; background: var(--border);"></div>
            <div>
                <div style="font-size: 12px; color: var(--muted); margin-bottom: 4px;">Size quần (Âu / Khaki)</div>
                <div id="scPantsSize" class="font-mono tabular" style="font-size: 28px; font-weight: 600; color: var(--brand-accent);">--</div>
            </div>
        </div>
        <div style="font-size: 12.5px; color: var(--color-text-muted); background: var(--color-bg-subtle); border: 1px solid var(--color-border-subtle); border-radius: var(--radius-sm); padding: 12px 14px; line-height: 1.6;">
            <b style="color: var(--color-text); display: block; margin-bottom: 4px;">Bảng Kích Cỡ Tham Chiếu DUNA:</b>
            • <b>Size S:</b> Dưới 58kg | 1m58 - 1m64 (Quần: 28-29)<br>
            • <b>Size M:</b> 59 - 65kg | 1m65 - 1m70 (Quần: 30)<br>
            • <b>Size L:</b> 66 - 72kg | 1m70 - 1m75 (Quần: 31-32)<br>
            • <b>Size XL:</b> 73 - 80kg | 1m75 - 1m80 (Quần: 33)<br>
            • <b>Size XXL:</b> Trên 80kg | Trên 1m80 (Quần: 34-36)
        </div>
        <div id="scSaveStatus" style="font-size: 12.5px; margin-bottom: 8px; min-height: 18px;"></div>
        <div class="modal-footer" style="margin-top: 12px; display: flex; justify-content: flex-end; gap: 8px;">
            <button type="button" class="btn btn-outline" onclick="savePosSizeConsultLog()">Lưu nhật ký tư vấn</button>
            <button type="button" class="btn btn-primary" onclick="closeModal('modalSizeConsult')">Đã hiểu</button>
        </div>
    </div>
</div>

<!-- MODAL CAMERA SCANNER -->
<div class="scanner-modal-bg no-print" id="scannerModal">
    <div class="scanner-box card" style="max-width: 620px; padding: 24px;">
        <div class="scanner-title" style="font-size: 16px; font-weight: 700; margin-bottom: 12px; text-align: center;">Quét Mã Vạch Bằng Camera</div>
        <div class="scanner-viewport" style="position: relative; width: 100%; aspect-ratio: 4/3; border-radius: var(--radius-sm); overflow: hidden; background: #000; margin-bottom: 12px;">
            <div id="reader" style="width: 100%; height: 100%;"></div>
        </div>
        <div class="scan-status" id="scanStatus" style="font-size: 13px; font-weight: 600; text-align: center; margin-bottom: 12px;">Đang khởi động camera...</div>
        <div class="scan-result-card" id="scanResultCard" style="display: none; background: var(--color-bg-subtle); border: 1px solid var(--color-border); border-radius: var(--radius-sm); padding: 12px 14px; margin-bottom: 14px;">
            <div class="scan-result-name" id="scanResultName" style="font-weight: 700; color: var(--color-text);"></div>
            <div class="scan-result-meta" style="display: flex; gap: 8px; margin-top: 6px; font-size: 12px;">
                <span class="badge badge-primary font-mono" id="scanResultPrice"></span>
                <span class="badge badge-neutral" id="scanResultColor"></span>
                <span class="badge badge-neutral" id="scanResultWeight"></span>
                <span class="badge badge-success font-mono" id="scanResultStock"></span>
            </div>
        </div>
        <button type="button" class="btn btn-outline" style="width: 100%;" onclick="closeBarcodeScanner()">Đóng Camera</button>
    </div>
</div>

<div class="scan-beep-feedback no-print" id="scanFeedback"></div>

<!-- JS SCRIPTS & CLIENT LOGIC -->
<script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/jsbarcode@3.11.6/dist/JsBarcode.all.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcode-generator/1.4.4/qrcode.min.js"></script>

<script>
function switchInfoTab(tab) {
    document.getElementById('tab-p-var').style.display = (tab === 'var') ? 'block' : 'none';
    document.getElementById('tab-p-spec').style.display = (tab === 'spec') ? 'block' : 'none';
    document.getElementById('btn-tab-p-var').classList.toggle('active', tab === 'var');
    document.getElementById('btn-tab-p-spec').classList.toggle('active', tab === 'spec');
}

function openProductInfoModal(id, ten, ma) {
    var titleEl = document.getElementById('pInfoTitle');
    if(titleEl) titleEl.innerHTML = 'Chi tiết: <span style="color:var(--color-primary);">' + (ma ? ma + ' — ' : '') + ten + '</span>';
    switchInfoTab('var');
    openModal('modalProductInfo');
    
    var tbV = document.getElementById('pInfoVariantsBody');
    var tbS = document.getElementById('pInfoSpecsBody');
    tbV.innerHTML = '<tr><td colspan="6" style="text-align:center; padding:24px; color:var(--color-text-muted);">Đang tra cứu từ hệ thống...</td></tr>';
    tbS.innerHTML = '<tr><td colspan="2" style="text-align:center; padding:24px; color:var(--color-text-muted);">Đang tải đặc tính kỹ thuật...</td></tr>';
    
    fetch('${pageContext.request.contextPath}/ProductServlet?action=uc12&id=' + id)
        .then(function(r){ return r.json(); })
        .then(function(data){
            var variants = Array.isArray(data) ? data : (data.variants || []);
            if(!variants.length){ 
                tbV.innerHTML = '<tr><td colspan="6" style="text-align:center; padding:24px; color:var(--color-text-muted);">Chưa có biến thể nào được tạo.</td></tr>'; 
            } else {
                tbV.innerHTML = variants.map(function(v, i){
                    var vId = v.id || v.idBienThe || (i + 1);
                    var bcId = 'bc-pinfo-svg-' + vId;
                    var qrId = 'qr-pinfo-box-' + vId;
                    var bcVal = v.barcode || v.maBienThe || '';
                    var bcHtml = bcVal 
                        ? '<div class="barcode-display-box" style="display:inline-flex;align-items:center;gap:8px;background:var(--color-surface);padding:4px 8px;border-radius:4px;border:1px solid var(--color-border)"><div id="'+qrId+'" style="flex-shrink:0;background:#fff;padding:2px;border:1px solid var(--color-border);border-radius:3px"></div><div><svg id="'+bcId+'" style="max-width:110px;height:32px"></svg><br><small style="color:var(--color-text);font-size:11px;font-weight:700;font-family:monospace">'+bcVal+'</small></div></div>'
                        : '<span style="color:var(--color-text-muted); font-size:12px;">Chưa có mã vạch</span>';
                    var stockBadge = v.soLuong > 0 ? '<span class="badge badge-success font-mono">Còn: ' + v.soLuong + '</span>' : '<span class="badge badge-danger font-mono">Hết hàng</span>';
                    return '<tr>'
                        + '<td style="font-weight:700; text-align:center;" class="font-mono">' + (i+1) + '</td>'
                        + '<td style="font-weight:600;">' + (v.mauSac || '-') + '</td>'
                        + '<td style="font-weight:600;">' + (v.size || v.trongLuong || '-') + '</td>'
                        + '<td class="money font-mono" style="font-weight:700;">' + Number(v.giaBan).toLocaleString('vi-VN') + ' đ</td>'
                        + '<td style="text-align:center;">' + stockBadge + '</td>'
                        + '<td>' + bcHtml + '</td>'
                        + '</tr>';
                }).join('');
                
                setTimeout(function() {
                    variants.forEach(function(v, i) {
                        var vId = v.id || v.idBienThe || (i + 1);
                        var bcVal = v.barcode || v.maBienThe || '';
                        if (bcVal) {
                            if (document.getElementById('bc-pinfo-svg-' + vId)) {
                                try {
                                    JsBarcode('#bc-pinfo-svg-' + vId, bcVal, {
                                        format: 'CODE128', width: 1.5, height: 32,
                                        displayValue: false, margin: 2
                                    });
                                } catch(e) {}
                            }
                            var qrBox = document.getElementById('qr-pinfo-box-' + vId);
                            if (window.qrcode && qrBox) {
                                try {
                                    var qr = qrcode(0, 'M');
                                    qr.addData(bcVal);
                                    qr.make();
                                    qrBox.innerHTML = qr.createSvgTag(2.5, 0);
                                } catch(e) {}
                            }
                        }
                    });
                }, 50);
            }
            
            var specs = [
                { ten: 'Thương hiệu', giaTri: 'DUNA Men\'s Wear (Việt Nam)' },
                { ten: 'Phân khúc', giaTri: 'Thời trang nam tầm trung thanh lịch & hiện đại' },
                { ten: 'Đặc tính kỹ thuật', giaTri: 'Vải may cao cấp, xử lý chống nhăn, giữ form tôn dáng' },
                { ten: 'Hướng dẫn bảo quản', giaTri: 'Giặt máy chế độ nhẹ hoặc giặt tay, ủi nhiệt độ thấp dưới 150°C' }
            ];
            tbS.innerHTML = specs.map(function(s){
                return '<tr>'
                    + '<td style="width:35%; font-weight:700; padding:10px 14px; border-right:1px solid var(--color-border-subtle);">' + s.ten + '</td>'
                    + '<td style="font-weight:600; padding:10px 14px;">' + s.giaTri + '</td>'
                    + '</tr>';
            }).join('');
        }).catch(function(){ 
            tbV.innerHTML = '<tr><td colspan="6" style="text-align:center; padding:20px; color:var(--color-danger);">Lỗi tải kết nối dữ liệu. Vui lòng thử lại!</td></tr>'; 
            tbS.innerHTML = '<tr><td colspan="2" style="text-align:center; padding:20px; color:var(--color-danger);">Lỗi tải kết nối dữ liệu. Vui lòng thử lại!</td></tr>'; 
        });
}
</script>

<script>
var ALL_LOOKUP_VOUCHERS = [];

function openVoucherLookupModal() {
    var inp = document.getElementById('lookupSearchInput');
    if (inp) inp.value = '';
    var sel = document.getElementById('lookupStatusFilter');
    if (sel) sel.value = 'ALL';
    openModal('modalVoucherLookup');
    loadLookupVouchersFromServer();
}

function loadLookupVouchersFromServer() {
    var container = document.getElementById('voucherLookupContainer');
    var countLbl = document.getElementById('lookupCountLabel');
    if (container) {
        container.innerHTML = '<div style="text-align:center;padding:35px;color:var(--color-text-muted);font-weight:600;">Đang tải danh sách voucher đồng bộ từ Quản lý Voucher...</div>';
    }
    fetch('${pageContext.request.contextPath}/OrderServlet?ajaxLookupVouchers=1&_t=' + Date.now())
        .then(function(r) { return r.json(); })
        .then(function(data) {
            ALL_LOOKUP_VOUCHERS = (data && Array.isArray(data.vouchers)) ? data.vouchers : [];
            filterVoucherLookup();
        })
        .catch(function() {
            ALL_LOOKUP_VOUCHERS = [];
            if (countLbl) countLbl.textContent = 'Đang hiển thị: 0 / 0 mã voucher';
            if (container) {
                container.innerHTML = '<div style="text-align:center;padding:35px;color:var(--color-danger);font-weight:600;">Không thể tải danh sách voucher từ máy chủ. Vui lòng thử lại!</div>';
            }
        });
}

function selectVoucherFromLookup(code) {
    var input = document.getElementById('voucherInput');
    if (input) input.value = code;
    closeModal('modalVoucherLookup');
    if (cart && cart.length > 0) {
        applyVoucher(false);
    } else {
        var resultEl = document.getElementById('voucherResult');
        if (resultEl) {
            resultEl.className = 'alert alert-info';
            resultEl.textContent = 'Đã điền mã ' + code + '. Thêm sản phẩm vào giỏ rồi bấm "Áp dụng" để tính giảm giá.';
            resultEl.style.display = 'block';
        }
    }
}

function filterVoucherLookup() {
    var kw = (document.getElementById('lookupSearchInput').value || '').trim().toLowerCase();
    var st = document.getElementById('lookupStatusFilter').value || 'ALL';
    var container = document.getElementById('voucherLookupContainer');
    var countLbl = document.getElementById('lookupCountLabel');

    var filtered = ALL_LOOKUP_VOUCHERS.filter(function(v) {
        var c = (v.code || '').toLowerCase();
        var t = (v.title || '').toLowerCase();
        var matchKw = (!kw || c.indexOf(kw) > -1 || t.indexOf(kw) > -1);
        var matchSt = (st === 'ALL' || v.status === st);
        return matchKw && matchSt;
    });

    if (countLbl) countLbl.textContent = 'Đang hiển thị: ' + filtered.length + ' / ' + ALL_LOOKUP_VOUCHERS.length + ' mã voucher';

    if (!filtered.length) {
        container.innerHTML = '<div style="text-align:center;padding:35px;color:var(--color-text-muted);font-weight:600;">Không tìm thấy mã voucher nào phù hợp bộ lọc!</div>';
        return;
    }

    var html = '<table class="data-table" style="margin: 0;">';
    html += '<thead>';
    html += '  <tr>';
    html += '    <th>Mã Voucher</th>';
    html += '    <th>Tên Chương Trình</th>';
    html += '    <th class="th-money">Mức Giảm</th>';
    html += '    <th>Điều Kiện Áp Dụng</th>';
    html += '    <th style="text-align:center;">Lượt dùng</th>';
    html += '    <th style="text-align:center;">Trạng Thái</th>';
    html += '    <th style="text-align:center;">Thao tác</th>';
    html += '  </tr>';
    html += '</thead>';
    html += '<tbody>';

    filtered.forEach(function(v) {
        var statusBadge = '';
        if (v.status === 'available') {
            statusBadge = '<span class="badge badge-success">Sẵn sàng</span>';
        } else if (v.status === 'used') {
            statusBadge = '<span class="badge badge-warning">Hết lượt</span>';
        } else if (v.status === 'expired') {
            statusBadge = '<span class="badge badge-neutral">Hết hạn</span>';
        } else {
            statusBadge = '<span class="badge badge-danger">Đã khóa</span>';
        }

        var isPct = (v.discountType === 'PERCENT') || (Number(v.amount || 0) <= 100);
        var discLabel = isPct
            ? ('Giảm ' + Number(v.amount || 0) + '%' + (Number(v.maxCap || 0) > 0 ? '<div style="font-size:11px;font-weight:500;color:var(--color-text-muted);">Tối đa ' + money(v.maxCap) + '</div>' : ''))
            : money(v.amount || 0);
        var usageLabel = Number(v.used || 0) + ' / ' + (Number(v.stock || 0) > 0 ? Number(v.stock) : '∞');
        var actionBtn = v.status === 'available'
            ? '<button type="button" class="btn btn-primary" style="padding:3px 10px;font-size:11.5px;" onclick="selectVoucherFromLookup(\'' + escHtml(v.code || '') + '\')">Chọn</button>'
            : '<span style="color:var(--color-text-muted);font-size:11.5px;">—</span>';

        html += '<tr>';
        html += '  <td class="font-mono" style="font-weight: 700; color: var(--color-primary);">' + escHtml(v.code || '') + '</td>';
        html += '  <td style="font-weight: 600;">' + escHtml(v.title || '') + '</td>';
        html += '  <td class="money font-mono" style="font-weight: 700; color: var(--color-accent);">' + discLabel + '</td>';
        html += '  <td style="font-size: 12.5px; color: var(--color-text-muted);">Đơn tối thiểu ' + money(v.minOrder || 0) + (v.endDate ? '<div style="font-size:11px;">HSD: ' + escHtml(v.endDate) + '</div>' : '') + '</td>';
        html += '  <td class="font-mono" style="text-align:center;font-size:12.5px;">' + usageLabel + '</td>';
        html += '  <td style="text-align:center;">' + statusBadge + '</td>';
        html += '  <td style="text-align:center;">' + actionBtn + '</td>';
        html += '</tr>';
    });

    html += '</tbody></table>';
    container.innerHTML = html;
}
</script>

<!-- Store listKH as JS data -->
<script>
var ALL_KH = [
    <c:forEach items="${listKH}" var="kh" varStatus="s">
    {id:${kh.id},ten:'${fn:escapeXml(kh.ten)}',sdt:'${fn:escapeXml(kh.sdt)}',hang:'${fn:escapeXml(kh.hang)}',discountPct:${kh.discountPct},daysLeft:${not empty kh.daysLeft ? kh.daysLeft : 'null'}}${!s.last ? ',' : ''}
    </c:forEach>
];
</script>

<script>
var cart = [];
var currentDiscountPct = 0;
var VAT_PCT = 0;
var selectedKH = null;
var currentPayMethod = 'cash';
var selectedBank = 'VCB';
var appliedVoucherCode = '';
var appliedVoucherAmount = 0;
var appliedVoucherMinOrder = 0;
var appliedVoucherType = '';
var appliedVoucherValue = 0;
var appliedVoucherMaxCap = 0;
var _voucherManuallyCancelled = false;
var _voucherManualCode = '';
var _paidManuallyEdited = false;
var _bestAutoTimer = null;

function money(v) { return Number(v||0).toLocaleString('vi-VN') + ' đ'; }

function searchCustomer(kw) {
    kw = kw.trim().toLowerCase();
    var dropdown = document.getElementById('khDropdown');
    var results = document.getElementById('khResults');
    if (!kw) { dropdown.classList.remove('open'); results.innerHTML=''; return; }
    var filtered = ALL_KH.filter(function(k) {
        return (k.ten||'').toLowerCase().indexOf(kw) >= 0
            || (k.sdt||'').indexOf(kw) >= 0
            || ('kh-'+k.id).indexOf(kw) >= 0
            || String(k.id).indexOf(kw) >= 0;
    }).slice(0, 12);
    if (!filtered.length) {
        results.innerHTML = '<div class="kh-option" style="color:var(--color-text-muted);cursor:default">Không tìm thấy khách hàng</div>';
    } else {
        results.innerHTML = filtered.map(function(k) {
            var badge = rankBadge(k.hang);
            return '<div class="kh-option" onclick="selectCustomerById(' + k.id + ')">' +
                '<span><b>' + escHtml(k.ten) + '</b> ' + badge + '</span>' +
                '<span class="font-mono" style="color:var(--color-text-muted);font-size:12px">' + escHtml(k.sdt||'') + '</span></div>';
        }).join('');
    }
    dropdown.classList.add('open');
}

function selectCustomerById(id) {
    var kh = ALL_KH.find(function(k) { return k.id === Number(id); });
    if (kh) selectCustomer(kh);
}

function escHtml(s) { return (s||'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function rankBadge(hang) {
    var cls = 'badge-neutral';
    var h = hang || '';
    if (h.indexOf('Kim') !== -1 || h.indexOf('VIP') !== -1) cls = 'badge-primary';
    else if (h.indexOf('Vàng') !== -1) cls = 'badge-warning';
    else if (h.indexOf('Bạc') !== -1) cls = 'badge-neutral';
    return '<span class="badge '+cls+'" style="font-size:11px;margin-left:4px;">'+(hang||'Thành Viên')+'</span>';
}

function setPosCustomerMode(mode) {
    var bW = document.getElementById('btnModeWalkin');
    var bM = document.getElementById('btnModeMember');
    var boxW = document.getElementById('posWalkinBox');
    var boxM = document.getElementById('posMemberBox');
    if (mode === 'member') {
        if (bW) { bW.className = 'btn btn-outline btn-sm'; bW.style.border = 'none'; }
        if (bM) { bM.className = 'btn btn-primary btn-sm'; bM.style.border = ''; }
        if (boxW) boxW.style.display = 'none';
        if (boxM) boxM.style.display = 'block';
        setTimeout(function(){ var inp = document.getElementById('khSearchInput'); if (inp && !selectedKH) inp.focus(); }, 50);
    } else {
        if (bW) { bW.className = 'btn btn-primary btn-sm'; bW.style.border = ''; }
        if (bM) { bM.className = 'btn btn-outline btn-sm'; bM.style.border = 'none'; }
        if (boxW) boxW.style.display = 'block';
        if (boxM) boxM.style.display = 'none';
        if (selectedKH) clearCustomer(true);
    }
}

function selectCustomer(kh) {
    setPosCustomerMode('member');
    selectedKH = kh;
    currentDiscountPct = kh.discountPct || 0;
    document.getElementById('idKHPost').value = kh.id;
    document.getElementById('khSearchInput').value = '';
    document.getElementById('khDropdown').classList.remove('open');
    filterSelectBox('');
    var sel = document.getElementById('customerSelectBox');
    if (sel) {
        sel.value = kh.id;
        if (window.dunaSyncSelect2) window.dunaSyncSelect2(sel);
    }
    var infoEl = document.getElementById('khSelectedInfo');
    infoEl.style.display = 'block';

    var offlineReminderHtml = '';
    if (kh.hang && kh.hang !== 'Thường' && kh.hang !== 'Thành Viên' && kh.daysLeft !== null && kh.daysLeft !== undefined && kh.daysLeft <= 14) {
        offlineReminderHtml = '<div style="margin-top: 8px; padding: 8px 12px; background: var(--warning-bg); border: 1px solid var(--warning-border); border-radius: 8px; font-size: 12.5px; color: var(--warning-ink); line-height: 1.5;">' +
            '<strong style="font-weight: 600;">Nhắc trực tiếp tại quầy:</strong> Hạng ' + escHtml(kh.hang) + ' của khách chỉ còn ' + kh.daysLeft + ' ngày nữa là hết chu kỳ 3 tháng.<br>' +
            '<span style="font-size: 12px; color: var(--text-primary);">Gợi ý: Hạng ' + escHtml(kh.hang) + ' (chiết khấu ' + currentDiscountPct + '%) sẽ tự động gia hạn thêm 3 tháng khi phát sinh đơn hôm nay.</span>' +
            '</div>';
    }

    infoEl.innerHTML = '<div style="display:flex;justify-content:space-between;align-items:center;">' +
        '<div><b>' + escHtml(kh.ten) + '</b> ' + rankBadge(kh.hang) +
        '<span style="color:var(--color-text-muted);margin-left:8px;">SĐT: ' + escHtml(kh.sdt||'-') + '</span>' +
        (currentDiscountPct > 0 ? ' &nbsp;|&nbsp; <span style="color:var(--color-success);font-weight:700">Ưu đãi hạng: ' + currentDiscountPct + '%</span>' : '') +
        '</div><button type="button" class="btn btn-outline" onclick="clearCustomer()" style="font-size:11px;padding:2px 8px;color:var(--color-danger);border-color:var(--color-danger);">Bỏ chọn</button></div>' +
        offlineReminderHtml;
    calculateTotals();
    if (appliedVoucherCode && cart.length > 0) {
        setTimeout(function(){ applyVoucher(true); }, 100);
    } else if (!window._voucherManuallyCancelled && !window._voucherManualCode && cart.length > 0) {
        scheduleAutoBestVoucher();
    }
}

function clearCustomer(skipModeSwitch) {
    selectedKH = null; currentDiscountPct = 0;
    var idPost = document.getElementById('idKHPost');
    if (idPost) idPost.value = '0';
    var searchInput = document.getElementById('khSearchInput');
    if (searchInput) searchInput.value = '';
    var selectedInfo = document.getElementById('khSelectedInfo');
    if (selectedInfo) selectedInfo.style.display = 'none';
    filterSelectBox('');
    var sel = document.getElementById('customerSelectBox');
    if (sel) {
        sel.value = '';
        sel.selectedIndex = 0;
        if (window.dunaSyncSelect2) window.dunaSyncSelect2(sel);
    }
    if (!skipModeSwitch) {
        var bW = document.getElementById('btnModeWalkin');
        var bM = document.getElementById('btnModeMember');
        var boxW = document.getElementById('posWalkinBox');
        var boxM = document.getElementById('posMemberBox');
        if (bW) { bW.className = 'btn btn-primary btn-sm'; bW.style.border = ''; }
        if (bM) { bM.className = 'btn btn-outline btn-sm'; bM.style.border = 'none'; }
        if (boxW) boxW.style.display = 'block';
        if (boxM) boxM.style.display = 'none';
    }
    calculateTotals();
    if (appliedVoucherCode && cart.length > 0) {
        setTimeout(function(){ applyVoucher(true); }, 100);
    } else if (!window._voucherManuallyCancelled && !window._voucherManualCode && cart.length > 0) {
        scheduleAutoBestVoucher();
    }
}

function onSelectBoxChange(sel) {
    if (!sel || sel.getAttribute('data-duna-s2-sync') === '1') return;
    var id = parseInt(sel.value, 10);
    if (!id) {
        clearCustomer();
        return;
    }
    var kh = ALL_KH.find(function(k){ return k.id === id; });
    if (kh) {
        selectCustomer(kh);
    } else {
        var opt = sel.options[sel.selectedIndex];
        selectCustomer({
            id: id,
            ten: opt.getAttribute('data-ten') || opt.text,
            sdt: opt.getAttribute('data-sdt') || '',
            hang: opt.getAttribute('data-hang') || 'Thường',
            discountPct: parseInt(opt.getAttribute('data-discount')||'0', 10)
        });
    }
}

function filterSelectBox(kw) {
    kw = kw.trim().toLowerCase();
    var sel = document.getElementById('customerSelectBox');
    if (!sel) return;
    var opts = sel.options;
    for (var i = 1; i < opts.length; i++) {
        var text = opts[i].text.toLowerCase();
        var ten  = (opts[i].getAttribute('data-ten') || '').toLowerCase();
        var sdt  = (opts[i].getAttribute('data-sdt') || '').toLowerCase();
        opts[i].hidden = kw ? (text.indexOf(kw) < 0 && ten.indexOf(kw) < 0 && sdt.indexOf(kw) < 0) : false;
    }
}

document.addEventListener('click', function(e) {
    if (!e.target.closest('.kh-search-wrap')) document.getElementById('khDropdown').classList.remove('open');
});

var MANUAL_PAGE_SIZE = 8;
var manualCurrentPage = 1;
var manualLastKw = '';

function filterProducts(kw, keepPage) {
    if (kw !== undefined) manualLastKw = String(kw || '').trim().toLowerCase();
    if (!keepPage) manualCurrentPage = 1;
    var rows = Array.prototype.slice.call(document.querySelectorAll('#manualProductTable tbody tr.pos-manual-row'));
    var matched = rows.filter(function(r) {
        var stEl = r.querySelector('[id^="stock_display_"]');
        var stVal = stEl ? parseInt((stEl.textContent || '0').replace(/[^0-9]/g, ''), 10) : 1;
        if (!isNaN(stVal) && stVal <= 0) return false;
        return !manualLastKw || (r.getAttribute('data-masp') || '').indexOf(manualLastKw) >= 0 || (r.getAttribute('data-name') || '').indexOf(manualLastKw) >= 0;
    });
    var totalMatched = matched.length;
    var totalPages = Math.max(1, Math.ceil(totalMatched / MANUAL_PAGE_SIZE));
    if (manualCurrentPage > totalPages) manualCurrentPage = totalPages;
    if (manualCurrentPage < 1) manualCurrentPage = 1;
    var startIdx = (manualCurrentPage - 1) * MANUAL_PAGE_SIZE;
    var endIdx = startIdx + MANUAL_PAGE_SIZE;

    rows.forEach(function(r) { r.style.display = 'none'; });
    matched.forEach(function(r, idx) {
        if (idx >= startIdx && idx < endIdx) {
            r.style.display = '';
            var sttCell = r.querySelector('.pos-manual-stt');
            if (sttCell) sttCell.textContent = String(idx + 1);
        }
    });
    document.getElementById('noProductMsg').style.display = totalMatched === 0 ? 'block' : 'none';
    var infoEl = document.getElementById('manualPageInfo');
    var lblEl = document.getElementById('manualPageLabel');
    var prevBtn = document.getElementById('manualPrevBtn');
    var nextBtn = document.getElementById('manualNextBtn');
    if (infoEl) infoEl.textContent = totalMatched > 0 ? ('Hiển thị ' + (startIdx + 1) + '–' + Math.min(endIdx, totalMatched) + ' / ' + totalMatched + ' sản phẩm') : '0 sản phẩm';
    if (lblEl) lblEl.textContent = 'Trang ' + manualCurrentPage + ' / ' + totalPages;
    if (prevBtn) prevBtn.disabled = manualCurrentPage <= 1;
    if (nextBtn) nextBtn.disabled = manualCurrentPage >= totalPages;
}

function changeManualPage(delta) {
    manualCurrentPage += delta;
    filterProducts(manualLastKw, true);
}

function syncPosWorkspaceGate(activeCode) {
    var holdIdVal = parseInt(document.getElementById('holdIdPost').value || '0', 10);
    var emptyLeft = document.getElementById('posEmptyInvoiceGate');
    var activeLeft = document.getElementById('posActiveWorkspaceLeft');
    var emptyRight = document.getElementById('posEmptyCheckoutGate');
    var activeRight = document.getElementById('posActiveCheckoutBody');
    var codeLbl = document.getElementById('activeOrderCodeLabel');
    var countBadge = document.getElementById('cartCountBadge');

    if (holdIdVal > 0) {
        if (emptyLeft) emptyLeft.style.display = 'none';
        if (activeLeft) activeLeft.style.display = 'flex';
        if (emptyRight) emptyRight.style.display = 'none';
        if (activeRight) activeRight.style.display = 'block';
        if (countBadge) countBadge.style.display = '';
        if (codeLbl && activeCode) {
            codeLbl.textContent = activeCode;
            codeLbl.style.color = 'var(--brand-accent)';
        }
    } else {
        if (emptyLeft) emptyLeft.style.display = 'flex';
        if (activeLeft) activeLeft.style.display = 'none';
        if (emptyRight) emptyRight.style.display = 'block';
        if (activeRight) activeRight.style.display = 'none';
        if (countBadge) countBadge.style.display = 'none';
        if (codeLbl) {
            codeLbl.textContent = 'Chưa chọn';
            codeLbl.style.color = 'var(--negative)';
        }
    }
}

function updatePosStepper(stateItems) {
    syncPosWorkspaceGate();
}

var MAX_POS_PENDING = 20;
var currentPosPendingCount = ${not empty pendingCount ? pendingCount : fn:length(pendingOrders)};
var isCreatingPosInvoice = false;

function renderPendingOrderTabs(orders, serverCount) {
    var box = document.getElementById('posPendingTabs');
    var countBadge = document.getElementById('pendingCountBadge');
    var createBtn = document.getElementById('btnCreatePosOrder');
    var count = (typeof serverCount === 'number' && !isNaN(serverCount)) ? serverCount : (orders ? orders.length : 0);
    currentPosPendingCount = count;
    if (countBadge) {
        countBadge.textContent = 'Đang chờ: ' + count + '/' + MAX_POS_PENDING;
        countBadge.className = 'badge ' + (count >= MAX_POS_PENDING ? 'badge-danger' : 'badge-neutral') + ' font-mono';
    }
    if (createBtn) {
        createBtn.disabled = count >= MAX_POS_PENDING;
        createBtn.title = count >= MAX_POS_PENDING ? ('Đã đạt tối đa ' + MAX_POS_PENDING + ' hóa đơn chờ tại quầy') : 'Tạo hóa đơn mới';
    }
    if (!box) return;
    var activeId = parseInt(document.getElementById('holdIdPost').value || '0', 10);
    if (!orders || !orders.length) {
        box.innerHTML = '<span id="noPendingHint" style="font-size:13px;color:var(--muted);">Chưa có hóa đơn nào đang chờ. Nhấn "<strong>Tạo hóa đơn mới</strong>" để bắt đầu.</span>';
        return;
    }
    box.innerHTML = orders.map(function(po) {
        var isAct = Number(po.id) === activeId;
        return '<div class="pos-tab-pill ' + (isAct ? 'active' : '') + '" data-oid="' + po.id + '" style="display:inline-flex;align-items:center;gap:6px;padding:6px 12px;border-radius:var(--radius-control);border:1px solid ' + (isAct ? 'var(--brand-accent)' : 'var(--border)') + ';background:' + (isAct ? 'var(--brand-accent-tint)' : 'var(--raised)') + ';font-size:12.5px;">' +
            '<a href="javascript:void(0)" onclick="switchPosOrder(' + po.id + ')" style="text-decoration:none;color:var(--text-primary);font-weight:500;">' +
            '<span class="font-mono">' + escHtml(po.maDH) + '</span> ' +
            '<span style="color:var(--muted);font-size:11.5px;">(' + (po.itemCount || 0) + ' SP)</span></a>' +
            '<button type="button" onclick="cancelPosOrderById(' + po.id + ', \'' + escHtml(po.maDH) + '\')" title="Hủy hóa đơn chờ &amp; hoàn kho" style="border:none;background:transparent;color:var(--negative);cursor:pointer;font-size:15px;line-height:1;padding:0 2px;">&times;</button>' +
            '</div>';
    }).join('');
}

function applyServerPosState(data) {
    if (!data || !data.success) return;
    document.getElementById('holdIdPost').value = data.id || '0';
    syncPosWorkspaceGate(data.maDH || ('#' + data.id));
    cart = (data.items || []).map(function(it) {
        return {
            id: it.idSP,
            idBT: it.idBT,
            maSP: it.maSP || ('SP' + it.idSP),
            tenSP: it.tenSP,
            gia: Number(it.donGia || 0),
            tonKho: Number(it.tonKho || 0) + Number(it.soLuong || 0),
            qty: Number(it.soLuong || 1),
            mauSac: it.mauSac || '',
            trongLuong: it.trongLuong || ''
        };
    });
    if (data.updatedVariantId && data.remainingVariantStock !== undefined) {
        updateLocalVariantStock(data.updatedVariantId, Number(data.remainingVariantStock));
    }
    if (data.pendingOrders) {
        renderPendingOrderTabs(data.pendingOrders);
    }
    renderCart();
    updatePosStepper(cart);
}

function updateLocalVariantStock(variantId, newStock) {
    document.querySelectorAll('[id^="vjson_"]').forEach(function(el) {
        var spId = el.id.replace('vjson_', '');
        try {
            var arr = JSON.parse(el.textContent || '[]');
            var changed = false;
            arr.forEach(function(v) {
                var vid = v.idBT || v.idBienThe || v.id;
                if (Number(vid) === Number(variantId)) {
                    v.sl = newStock;
                    v.soLuong = newStock;
                    changed = true;
                }
            });
            if (changed) {
                el.textContent = JSON.stringify(arr);
                updateCardBarcode(spId);
            }
        } catch(e) {}
    });
}

function createNewPosInvoice(cb) {
    if (isCreatingPosInvoice) return;
    if (currentPosPendingCount >= MAX_POS_PENDING) {
        alert('Đã đạt giới hạn tối đa ' + MAX_POS_PENDING + ' hóa đơn chờ tại quầy. Vui lòng thanh toán hoặc hủy bớt hóa đơn chờ trước khi tạo mới.');
        return;
    }
    isCreatingPosInvoice = true;
    fetch('${pageContext.request.contextPath}/OrderServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
        body: 'action=createPendingPosOrder'
    })
    .then(function(r) {
        if (!r.ok) throw new Error('HTTP ' + r.status);
        return r.json();
    })
    .then(function(data) {
        try {
            if (data && data.pendingOrders) {
                renderPendingOrderTabs(data.pendingOrders, data.pendingCount);
            }
            if (data && data.success && data.orderId) {
                document.getElementById('holdIdPost').value = data.orderId;
                syncPosWorkspaceGate(data.orderCode || ('#' + data.orderId));
                if (!cb) {
                    cart = [];
                    clearCustomer();
                    renderCart();
                    setTimeout(function() {
                        var bc = document.getElementById('posBarcodeInput');
                        if (bc) bc.focus();
                    }, 100);
                }
                updatePosStepper(cart);
                showFeedbackToast('Đã tạo hóa đơn mới #' + (data.orderCode || data.orderId));
                if (cb) cb(data.orderId);
            } else {
                alert((data && data.message) ? data.message : 'Không thể tạo hóa đơn mới.');
            }
        } catch (uiErr) {
            console.error('POS UI update error after createPendingPosOrder:', uiErr);
        }
    })
    .catch(function() { alert('Lỗi kết nối máy chủ khi tạo hóa đơn.'); })
    .finally(function() { isCreatingPosInvoice = false; });
}

function ensureActivePosOrder(cb) {
    var oid = parseInt(document.getElementById('holdIdPost').value || '0', 10);
    if (oid > 0) {
        cb(oid);
    } else {
        alert('Vui lòng bấm "+ Tạo hóa đơn mới" hoặc chọn 1 hóa đơn đang chờ trước khi chọn sản phẩm.');
    }
}

function switchPosOrder(orderId) {
    fetch('${pageContext.request.contextPath}/OrderServlet?ajaxPosState=1&orderId=' + encodeURIComponent(orderId))
        .then(function(r) { return r.json(); })
        .then(function(data) {
            if (data && data.success) {
                applyServerPosState(data);
                if (data.customerId && data.customerId > 0) {
                    var kh = ALL_KH.find(function(k) { return Number(k.id) === Number(data.customerId); });
                    if (kh) selectCustomer(kh);
                } else {
                    clearCustomer();
                }
                fetch('${pageContext.request.contextPath}/OrderServlet?ajaxPendingPos=1')
                    .then(function(r2){ return r2.json(); })
                    .then(function(p){ if (p && p.orders) renderPendingOrderTabs(p.orders, p.pendingCount); });
            }
        });
}

function cancelPosOrderById(orderId, codeLabel) {
    if (!confirm('Hủy hóa đơn ' + (codeLabel || ('#' + orderId)) + '? Toàn bộ sản phẩm sẽ được hoàn trả tồn kho.')) return;
    fetch('${pageContext.request.contextPath}/OrderServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
        body: 'action=cancelPosOrder&orderId=' + encodeURIComponent(orderId)
    })
    .then(function(r) { return r.json(); })
    .then(function(data) {
        if (data && data.success) {
            if (Number(document.getElementById('holdIdPost').value || 0) === Number(orderId)) {
                document.getElementById('holdIdPost').value = '0';
                cart = [];
                renderCart();
                clearCustomer();
            }
            if (data.pendingOrders) renderPendingOrderTabs(data.pendingOrders);
            updatePosStepper(cart);
            showFeedbackToast(data.message || 'Đã hủy hóa đơn và hoàn tồn kho.');
            window.location.href = '${pageContext.request.contextPath}/OrderServlet?view=sell';
        } else {
            alert((data && data.message) ? data.message : 'Không thể hủy hóa đơn.');
        }
    });
}

function cancelCurrentPosOrder() {
    var oid = parseInt(document.getElementById('holdIdPost').value || '0', 10);
    if (oid <= 0) {
        cart = [];
        renderCart();
        return;
    }
    cancelPosOrderById(oid, '#' + oid);
}

function clearAllPosCart() {
    if (!cart || cart.length === 0) {
        if (typeof showFeedbackToast === 'function') showFeedbackToast('Giỏ hàng hiện đang trống.');
        else alert('Giỏ hàng hiện đang trống.');
        return;
    }
    if (!confirm('Xóa toàn bộ sản phẩm trong giỏ hàng hiện tại và hoàn tồn kho?')) return;
    var oid = parseInt(document.getElementById('holdIdPost').value || '0', 10);
    if (navigator.onLine && oid > 0) {
        var params = new URLSearchParams();
        params.set('action', 'clearPosCart');
        params.set('orderId', String(oid));
        fetch('${pageContext.request.contextPath}/OrderServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
            body: params.toString()
        })
        .then(function(r) { return r.json(); })
        .then(function(data) {
            if (data && data.success) {
                if (Array.isArray(data.restoredStocks)) {
                    data.restoredStocks.forEach(function(st) {
                        updateLocalVariantStock(st.variantId, Number(st.stock));
                    });
                }
                if (typeof cancelVoucher === 'function') cancelVoucher(true);
                applyServerPosState(data);
                if (typeof showFeedbackToast === 'function') showFeedbackToast(data.message || 'Đã xóa toàn bộ giỏ hàng.');
            } else {
                alert((data && data.message) ? data.message : 'Không thể xóa giỏ hàng.');
            }
        });
        return;
    }
    cart = [];
    if (typeof cancelVoucher === 'function') cancelVoucher(true);
    renderCart();
    updatePosStepper(cart);
}

function syncPosItemMutation(actionName, variantId, qtyDelta, exactQty, onDone) {
    ensureActivePosOrder(function(orderId) {
        var params = new URLSearchParams();
        params.set('action', actionName);
        params.set('orderId', String(orderId));
        params.set('variantId', String(variantId));
        if (qtyDelta !== null && qtyDelta !== undefined) params.set('qtyDelta', String(qtyDelta));
        if (exactQty !== null && exactQty !== undefined) params.set('exactQty', String(exactQty));
        fetch('${pageContext.request.contextPath}/OrderServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
            body: params.toString()
        })
        .then(function(r) { return r.json(); })
        .then(function(data) {
            if (data && data.success) {
                applyServerPosState(data);
                if (onDone) onDone(true, data);
            } else {
                playErrorBeep();
                alert((data && data.message) ? data.message : 'Không thể cập nhật tồn kho sản phẩm.');
                if (onDone) onDone(false, data);
            }
        })
        .catch(function() {
            alert('Lỗi kết nối máy chủ khi cập nhật tồn kho.');
            if (onDone) onDone(false, null);
        });
    });
}

function addProductFromButton(btn) {
    var id = btn.getAttribute('data-id');
    var mauEl = document.getElementById('mau_' + id);
    var tlEl = document.getElementById('tl_' + id);
    var tonKho = parseInt(btn.getAttribute('data-stock') || '0', 10);
    var giaBan = btn.getAttribute('data-price');
    var variantId = parseInt(btn.getAttribute('data-idbt') || '0', 10);
    var jsonEl = document.getElementById('vjson_' + id);
    if (jsonEl) {
        try {
            var variants = JSON.parse(jsonEl.textContent || '[]');
            var selMau = mauEl ? mauEl.value.trim() : '';
            var selTl = tlEl ? tlEl.value.trim() : '';
            var found = variants.find(function(v) { return (v.mau || v.mauSac) === selMau && (v.tl || v.trongLuong) === selTl; });
            if (!found && variants.length > 0) found = variants.find(function(v) { return (v.mau || v.mauSac) === selMau; }) || variants[0];
            if (found) {
                var vStock = found.soLuong !== undefined ? found.soLuong : found.sl;
                var vPrice = found.giaBan !== undefined ? found.giaBan : found.gia;
                variantId = found.idBT || found.idBienThe || found.id || variantId;
                if (vStock !== undefined) tonKho = Number(vStock);
                if (vPrice !== undefined) giaBan = vPrice;
            }
        } catch(e) {}
    }
    var qtyInput = document.getElementById('qty_' + id);
    var parsedQty = qtyInput ? parseInt(qtyInput.value, 10) : 1;
    if (isNaN(parsedQty) || parsedQty <= 0) {
        alert('Số lượng thêm vào không hợp lệ (phải > 0)!');
        if (qtyInput) qtyInput.value = 1;
        return false;
    }
    if (navigator.onLine && variantId > 0) {
        syncPosItemMutation('addPosItem', variantId, parsedQty, null, function(ok) {
            if (ok) {
                if (qtyInput) qtyInput.value = 1;
                showFeedbackToast('Đã thêm & trừ kho: ' + btn.getAttribute('data-name'));
                playBeep();
            }
        });
        return false;
    }
    return addToCart(id, btn.getAttribute('data-masp'), btn.getAttribute('data-name'),
              giaBan, tonKho, mauEl ? mauEl.value : '', tlEl ? tlEl.value : '');
}

function addToCart(id, maSP, tenSP, gia, tonKho, mauSac, trongLuong) {
    var qtyInput = document.getElementById('qty_' + id);
    var parsedQty = qtyInput ? parseInt(qtyInput.value, 10) : 1;
    if (isNaN(parsedQty) || parsedQty <= 0) {
        alert('Số lượng thêm vào không hợp lệ (phải > 0)!');
        if (qtyInput) qtyInput.value = 1;
        return false;
    }
    var qty = parsedQty;
    tonKho = Number(tonKho);
    var existing = cart.find(function(i){return i.id == id && (i.mauSac||'') === (mauSac||'') && (i.trongLuong||'') === (trongLuong||'')});
    var currentQty = existing ? existing.qty : 0;
    if (currentQty + qty > tonKho) { alert('Vượt số lượng tồn kho (' + tonKho + ')!'); return false; }
    if (existing) existing.qty += qty;
    else cart.push({id:id, maSP:maSP||'SP', tenSP:tenSP, gia:Number(gia), tonKho:tonKho, qty:qty, mauSac:mauSac||'', trongLuong:trongLuong||''});
    if (qtyInput) qtyInput.value = 1;
    renderCart();
    return true;
}

function changeQty(idx, diff) {
    var item = cart[idx];
    if (!item) return;
    var next = item.qty + diff;
    if (next < 1) return;
    if (navigator.onLine && item.idBT > 0) {
        syncPosItemMutation('updatePosItemQty', item.idBT, diff, null);
        return;
    }
    if (next > item.tonKho) { alert('Vượt tồn kho hiện tại!'); return; }
    item.qty = next; renderCart();
}

function setExactCartQty(idx, rawVal) {
    var item = cart[idx];
    if (!item) return;
    var target = parseInt(rawVal, 10);
    if (isNaN(target) || target < 1) target = 1;
    if (item.tonKho > 0 && target > item.tonKho) {
        alert('Kho chỉ còn tối đa ' + item.tonKho + ' sản phẩm!');
        target = item.tonKho;
    }
    if (navigator.onLine && item.idBT > 0) {
        syncPosItemMutation('updatePosItemQty', item.idBT, 0, target);
        return;
    }
    item.qty = target;
    renderCart();
}

function removeCart(idx) {
    var item = cart[idx];
    if (!item) return;
    if (navigator.onLine && item.idBT > 0) {
        syncPosItemMutation('removePosItem', item.idBT, 0, 0);
        return;
    }
    cart.splice(idx, 1); renderCart();
}

function renderCart() {
    var display = document.getElementById('cartDisplay');
    var hidden = document.getElementById('cartContainer');
    var badge = document.getElementById('cartCountBadge');
    if (!cart.length) {
        display.innerHTML = '<div class="cart-empty" style="text-align: center; padding: 90px 16px; color: var(--color-text-muted);"><div style="font-size: 16px; font-weight: 600; color: var(--color-text);">Giỏ hàng đang trống</div><div style="font-size: 13.5px; margin-top: 4px;">Dùng súng quét mã vạch hoặc bấm "Chọn Thủ Công" để nạp sản phẩm vào đơn.</div></div>';
        hidden.innerHTML = '';
        if (badge) badge.textContent = '0 sản phẩm';
        calculateTotals();
        return;
    }
    if (badge) {
        var totQty = cart.reduce(function(s,i){return s+i.qty},0);
        badge.textContent = totQty + ' sản phẩm (' + cart.length + ' dòng)';
    }
    display.innerHTML = '<table class="data-table" style="margin-top: 4px;">' +
        '<thead><tr>' +
        '<th>Sản phẩm</th>' +
        '<th style="width: 100px;">Mã SKU</th>' +
        '<th style="width: 110px; text-align: center;">Số lượng</th>' +
        '<th class="th-money" style="width: 120px;">Đơn giá</th>' +
        '<th class="th-money" style="width: 130px;">Thành tiền</th>' +
        '<th style="width: 60px; text-align: right;">Xóa</th>' +
        '</tr></thead><tbody>' +
        cart.map(function(item, i) {
            var v = (item.mauSac||item.trongLuong)?'<div style="font-size:12px;color:var(--color-text-muted);margin-top:2px;">Màu: '+(item.mauSac||'—')+' | Size: '+(item.trongLuong||'—')+'</div>':'';
            return '<tr>' +
                '<td style="font-weight:600;color:var(--color-text);">'+item.tenSP+v+'</td>' +
                '<td class="font-mono" style="font-weight:600;color:var(--color-text-muted);">'+item.maSP+'</td>' +
                '<td style="text-align:center;"><div style="display:inline-flex;align-items:center;gap:4px;background:var(--color-bg-subtle);border:1px solid var(--color-border);border-radius:4px;padding:2px 4px;"><button type="button" class="btn btn-outline" style="width:24px;height:24px;padding:0;font-weight:700;" onclick="changeQty('+i+',-1)">-</button><input type="number" class="font-mono" min="1" max="'+item.tonKho+'" value="'+item.qty+'" onchange="setExactCartQty('+i+',this.value)" style="width:46px;height:24px;text-align:center;font-size:13px;font-weight:700;border:none;background:transparent;color:var(--text-primary);padding:0 2px;"><button type="button" class="btn btn-outline" style="width:24px;height:24px;padding:0;font-weight:700;" onclick="changeQty('+i+',1)">+</button></div></td>' +
                '<td class="money font-mono" style="font-size:13px;color:var(--color-text-muted);">'+money(item.gia)+'</td>' +
                '<td class="money font-mono" style="font-weight:700;color:var(--color-text);">'+money(item.gia*item.qty)+'</td>' +
                '<td style="text-align:right;"><button type="button" onclick="removeCart('+i+')" class="btn btn-outline" style="padding:2px 8px;font-size:11px;color:var(--color-danger);border-color:var(--color-danger);">✕</button></td>' +
                '</tr>';
        }).join('') + '</tbody></table>';
    hidden.innerHTML = cart.map(function(item){
        return '<input type="hidden" name="idSP[]" value="'+item.id+'">'+
               '<input type="hidden" name="qty[]" value="'+item.qty+'">'+
               '<input type="hidden" name="mauSac[]" value="'+(item.mauSac||'')+'">'+
               '<input type="hidden" name="trongLuong[]" value="'+(item.trongLuong||'')+'">'+
               '<input type="hidden" name="donGia[]" value="'+item.gia+'">'; }).join('');
    calculateTotals();
    if (!window._voucherManuallyCancelled && !window._voucherManualCode && navigator.onLine) {
        scheduleAutoBestVoucher();
    }
}

// -------------------------------------------------------------
// NHÓM 4: CHẾ ĐỘ BÁN HÀNG NGOẠI TUYẾN (OFFLINE POS FALLBACK)
// -------------------------------------------------------------
function initOfflinePOS() {
    var banner = document.getElementById('networkStatusBanner');
    var textEl = document.getElementById('networkStatusText');
    var actionsEl = document.getElementById('networkStatusActions');
    if (!banner || !textEl || !actionsEl) return;
    
    function updateOnlineStatus() {
        var isOnline = navigator.onLine;
        var offlineOrders = JSON.parse(localStorage.getItem('duna_offline_orders') || '[]');
        if (!isOnline) {
            banner.style.display = 'flex';
            banner.style.background = 'var(--warning-bg)';
            banner.style.color = 'var(--warning-ink)';
            banner.style.border = '1px solid var(--warning-border)';
            textEl.innerHTML = 'Mất kết nối internet: Đang bật chế độ POS ngoại tuyến, đơn hàng sẽ được lưu tạm tại trình duyệt.';
            actionsEl.innerHTML = '<span class="badge badge-warning font-mono">' + offlineOrders.length + ' đơn chờ đồng bộ</span>';
        } else if (offlineOrders.length > 0) {
            banner.style.display = 'flex';
            banner.style.background = 'var(--positive-bg)';
            banner.style.color = 'var(--positive-ink)';
            banner.style.border = '1px solid var(--positive-border)';
            textEl.innerHTML = 'Đã có mạng trở lại: Có ' + offlineOrders.length + ' đơn hàng lưu ngoại tuyến cần đồng bộ.';
            actionsEl.innerHTML = '<button type="button" class="btn btn-primary btn-sm" onclick="syncOfflineOrders()">Đồng bộ (' + offlineOrders.length + ')</button>';
        } else {
            banner.style.display = 'none';
        }
    }

    window.addEventListener('online', updateOnlineStatus);
    window.addEventListener('offline', updateOnlineStatus);
    updateOnlineStatus();
}

function syncOfflineOrders() {
    var offlineOrders = JSON.parse(localStorage.getItem('duna_offline_orders') || '[]');
    if (!offlineOrders.length) {
        alert('Không có đơn hàng ngoại tuyến nào cần đồng bộ.');
        return;
    }
    if (!confirm('Đồng bộ ' + offlineOrders.length + ' đơn hàng ngoại tuyến lên máy chủ DUNA?')) return;
    
    var order = offlineOrders.shift();
    localStorage.setItem('duna_offline_orders', JSON.stringify(offlineOrders));
    
    var formData = new FormData();
    for (var k in order) formData.append(k, order[k]);
    fetch('${pageContext.request.contextPath}/OrderServlet', {
        method: 'POST',
        body: new URLSearchParams(formData)
    }).then(function() {
        if (offlineOrders.length > 0) {
            syncOfflineOrders();
        } else {
            alert('Đã đồng bộ tất cả đơn hàng ngoại tuyến lên hệ thống DUNA.');
            location.reload();
        }
    }).catch(function(err) {
        alert('Có lỗi khi đồng bộ đơn: ' + err.message);
    });
}

function openManualProductModal() {
    openModal('modalManualProducts');
    filterProducts(document.getElementById('productSearch') ? document.getElementById('productSearch').value : '', false);
    setTimeout(function() {
        var inp = document.getElementById('productSearch');
        if (inp) inp.focus();
    }, 200);
}

var _posVariantIndex = null;
function getPosVariantIndex() {
    if (_posVariantIndex) return _posVariantIndex;
    _posVariantIndex = [];
    var rows = document.querySelectorAll('tr.pos-manual-row');
    for (var i = 0; i < rows.length; i++) {
        var btn = rows[i].querySelector('button[data-id]');
        if (!btn) continue;
        var pid = btn.getAttribute('data-id');
        var pname = btn.getAttribute('data-name') || '';
        var pcode = btn.getAttribute('data-masp') || '';
        var jsonEl = document.getElementById('vjson_' + pid);
        if (!jsonEl) continue;
        try {
            var vars = JSON.parse(jsonEl.textContent || '[]');
            vars.forEach(function(v) {
                _posVariantIndex.push({
                    id: Number(pid),
                    idBT: Number(v.idBT || v.idBienThe || v.id || 0),
                    maSP: pcode,
                    sku: v.maBienThe || '',
                    barcode: v.barcode || '',
                    tenSP: pname,
                    mauSac: v.mauSac || v.mau || '',
                    trongLuong: v.trongLuong || v.size || '',
                    giaBan: Number(v.giaBan || v.gia || 0),
                    soLuong: Number(v.soLuong || v.sl || 0)
                });
            });
        } catch (e) {}
    }
    return _posVariantIndex;
}

function handlePosAutocomplete(q) {
    var box = document.getElementById('posAutocompleteDropdown');
    if (!box) return;
    var kw = (q || '').trim().toLowerCase();
    if (kw.length < 1) {
        box.style.display = 'none';
        box.innerHTML = '';
        return;
    }
    var idx = getPosVariantIndex();
    var hits = idx.filter(function(item) {
        return (item.tenSP && item.tenSP.toLowerCase().indexOf(kw) !== -1)
            || (item.maSP && item.maSP.toLowerCase().indexOf(kw) !== -1)
            || (item.sku && item.sku.toLowerCase().indexOf(kw) !== -1)
            || (item.barcode && item.barcode.toLowerCase().indexOf(kw) !== -1);
    }).slice(0, 10);
    if (!hits.length) {
        box.innerHTML = '<div style="padding:10px 12px;font-size:12.5px;color:var(--muted);">Không tìm thấy biến thể phù hợp.</div>';
        box.style.display = 'block';
        return;
    }
    box.innerHTML = hits.map(function(h, i) {
        var stockTxt = h.soLuong > 0
            ? '<span style="color:var(--positive);font-weight:600;">Còn ' + h.soLuong + '</span>'
            : '<span style="color:var(--negative);font-weight:600;">Hết hàng (0)</span>';
        return '<div onclick="selectPosAutocompleteItem(' + i + ')" data-ac-idx="' + i + '" style="padding:8px 12px;border-bottom:1px solid var(--border);cursor:pointer;display:flex;justify-content:space-between;align-items:center;gap:8px;font-size:12.5px;">'
            + '<div><div style="font-weight:600;color:var(--text-primary);">' + h.tenSP + ' (' + h.mauSac + ' - ' + h.trongLuong + ')</div>'
            + '<div class="font-mono" style="font-size:11px;color:var(--muted);">' + h.sku + (h.barcode ? ' | ' + h.barcode : '') + '</div></div>'
            + '<div style="text-align:right;white-space:nowrap;"><div class="font-mono" style="font-weight:700;">' + Number(h.giaBan).toLocaleString('vi-VN') + ' đ</div><div>' + stockTxt + '</div></div>'
            + '</div>';
    }).join('');
    window._lastPosAcHits = hits;
    box.style.display = 'block';
}

function selectPosAutocompleteItem(i) {
    var box = document.getElementById('posAutocompleteDropdown');
    var inp = document.getElementById('posBarcodeInput');
    if (box) box.style.display = 'none';
    var hits = window._lastPosAcHits || [];
    var item = hits[i];
    if (!item) return;
    if (item.soLuong <= 0) {
        showFeedbackToast('Sản phẩm đã hết hàng (0)!', true);
        return;
    }
    if (addToCartByBarcode(item)) {
        playBeep();
        showFeedbackToast('Đã thêm: ' + item.tenSP + ' (' + item.mauSac + ' - ' + item.trongLuong + ')');
        if (inp) inp.value = '';
    }
}

document.addEventListener('click', function(ev) {
    var box = document.getElementById('posAutocompleteDropdown');
    var inp = document.getElementById('posBarcodeInput');
    if (box && ev.target !== inp && !box.contains(ev.target)) {
        box.style.display = 'none';
    }
});

function cancelExpiredPosOrders() {
    if (!confirm('Hủy toàn bộ hóa đơn chờ POS quá hạn trên 2 giờ và hoàn trả tồn kho?')) return;
    var body = new URLSearchParams();
    body.set('action', 'cancelExpiredPosOrders');
    body.set('hours', '2');
    fetch(scannerContextPath + '/OrderServlet', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
        body: body.toString()
    }).then(function(r) { return r.json(); }).then(function(d) {
        showFeedbackToast(d.message || 'Đã xử lý đơn chờ quá hạn');
        if (d.cancelled > 0) {
            setTimeout(function() { window.location.reload(); }, 600);
        }
    });
}

function handlePosBarcodeInput(event) {
    if (event.key === 'Enter' || event.keyCode === 13) {
        event.preventDefault();
        var val = (event.target.value || '').trim().toUpperCase();
        if (!val) return;
        
        var statusEl = document.getElementById('posInputStatus');
        if (statusEl) {
            statusEl.style.display = 'block';
            statusEl.className = 'alert alert-info';
            statusEl.textContent = 'Đang kiểm tra mã vạch: ' + val + '...';
        }
        
        fetch(scannerContextPath + '/ThanhVien2Servlet?action=uc25&barcode=' + encodeURIComponent(val))
            .then(function(r) { return r.json(); })
            .then(function(data) {
                var pid = data ? (data.id || data.idSanPham) : null;
                if (data && data.found !== false && pid) {
                    var sz = data.trongLuong || data.size || '';
                    var pData = {
                        found: true,
                        id: pid,
                        idBT: data.idBT || data.idBienThe || pid,
                        maSP: data.maSP || ('SP' + pid),
                        tenSP: data.tenSP || ('Sản phẩm DUNA #' + pid),
                        giaBan: Number(data.giaBan || 0),
                        soLuong: Number(data.soLuong || 0),
                        mauSac: data.mauSac || '',
                        trongLuong: sz
                    };
                    if (addToCartByBarcode(pData)) {
                        playBeep();
                        var label = pData.tenSP + (pData.mauSac || pData.trongLuong ? ' (' + pData.mauSac + (pData.trongLuong ? ' - ' + pData.trongLuong : '') + ')' : '');
                        showFeedbackToast('Đã thêm: ' + label);
                        event.target.value = '';
                        if (statusEl) {
                            statusEl.className = 'alert alert-success';
                            statusEl.textContent = 'Đã thêm: ' + label;
                            setTimeout(function() { statusEl.style.display = 'none'; }, 2500);
                        }
                    } else {
                        playErrorBeep();
                        if (statusEl) {
                            statusEl.className = 'alert alert-danger';
                            statusEl.textContent = 'Sản phẩm ' + pData.tenSP + ' đã hết hàng hoặc vượt tồn kho (' + pData.soLuong + ')!';
                        }
                    }
                } else {
                    if (statusEl) {
                        statusEl.className = 'alert alert-danger';
                        statusEl.textContent = 'Không tìm thấy sản phẩm nào khớp với mã: ' + val;
                    }
                    playErrorBeep();
                }
            })
            .catch(function() {
                if (statusEl) {
                    statusEl.className = 'alert alert-danger';
                    statusEl.textContent = 'Lỗi kết nối đến máy chủ!';
                }
            });
    }
}

function playErrorBeep() {
    try {
        var ctx = new (window.AudioContext || window.webkitAudioContext)();
        var o = ctx.createOscillator();
        var g = ctx.createGain();
        o.connect(g); g.connect(ctx.destination);
        o.frequency.value = 220;
        o.type = 'sawtooth';
        g.gain.setValueAtTime(0.4, ctx.currentTime);
        o.start(ctx.currentTime);
        o.stop(ctx.currentTime + 0.35);
    } catch(e) {}
}

function handlePaidInput(el) {
    _paidManuallyEdited = true;
    var raw = (el.value || '').replace(/[^0-9]/g, '');
    if (raw === '') {
        el.value = '';
    } else {
        raw = parseInt(raw, 10).toString();
        el.value = raw.replace(/\B(?=(\d{3})+(?!\d))/g, ".");
    }
    calculateTotals();
}

function calculateTotals() {
    var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
    if (!cart.length && appliedVoucherCode) {
        appliedVoucherCode = '';
        appliedVoucherAmount = 0;
        appliedVoucherMinOrder = 0;
        appliedVoucherType = '';
        appliedVoucherValue = 0;
        appliedVoucherMaxCap = 0;
        _paidManuallyEdited = false;
        if(document.getElementById('voucherInput')) document.getElementById('voucherInput').value = '';
        var resEl = document.getElementById('voucherResult');
        if (resEl) { resEl.className = 'voucher-result'; resEl.textContent = ''; resEl.style.display = 'none'; }
        if (document.getElementById('bestVoucherBadge')) document.getElementById('bestVoucherBadge').style.display = 'none';
        if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'none';
    } else if (appliedVoucherCode && appliedVoucherMinOrder > 0 && subtotal < appliedVoucherMinOrder) {
        appliedVoucherCode = '';
        appliedVoucherAmount = 0;
        appliedVoucherType = '';
        appliedVoucherValue = 0;
        appliedVoucherMaxCap = 0;
        var reqMin = appliedVoucherMinOrder;
        appliedVoucherMinOrder = 0;
        if(document.getElementById('voucherInput')) document.getElementById('voucherInput').value = '';
        if (document.getElementById('bestVoucherBadge')) document.getElementById('bestVoucherBadge').style.display = 'none';
        var resEl = document.getElementById('voucherResult');
        if (resEl) {
            resEl.className = 'alert alert-warning';
            resEl.textContent = 'Đã tự động gỡ voucher do đơn hàng chưa đạt mức tối thiểu (' + money(reqMin) + ')!';
            resEl.style.display = 'block';
        }
        if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'none';
    } else if (appliedVoucherCode && appliedVoucherType === 'PERCENT' && appliedVoucherValue > 0) {
        var recalcV = Math.round(subtotal * appliedVoucherValue / 100);
        if (appliedVoucherMaxCap > 0 && recalcV > appliedVoucherMaxCap) recalcV = appliedVoucherMaxCap;
        appliedVoucherAmount = Math.min(recalcV, subtotal);
    }

    var disc = Math.round(subtotal * currentDiscountPct / 100);
    var voucherDisc = appliedVoucherAmount > 0 ? Math.min(appliedVoucherAmount, Math.max(0, subtotal - disc)) : 0;
    var taxableBase = Math.max(0, subtotal - disc - voucherDisc);
    var vat = 0;
    var grand = taxableBase;

    var paidEl = document.getElementById('customerPaidInput');
    if (paidEl && !_paidManuallyEdited && currentPayMethod === 'cash') {
        paidEl.value = grand > 0 ? String(Math.round(grand)).replace(/\B(?=(\d{3})+(?!\d))/g, ".") : '0';
    }
    var paidStr = (paidEl ? paidEl.value : '0').replace(/[^0-9]/g, '');
    var paid = parseFloat(paidStr) || 0;
    if (paid < 0) paid = 0;
    var change = Math.max(0, paid - grand);
    document.getElementById('subtotalText').textContent = money(subtotal);
    document.getElementById('discountPctLabel').textContent = currentDiscountPct;
    document.getElementById('discountAmountText').textContent = '- ' + money(disc);
    var vatTextEl = document.getElementById('vatAmountText');
    if (vatTextEl) vatTextEl.textContent = '+ ' + money(0);
    document.getElementById('grandTotalText').textContent = money(grand);
    document.getElementById('changeText').textContent = money(change);
    var warnEl = document.getElementById('paidWarn');
    warnEl.style.display = (paid > 0 && paid < grand) ? 'block' : 'none';
    document.getElementById('discountAmountPost').value = disc;
    if (document.getElementById('vatAmountPost')) document.getElementById('vatAmountPost').value = 0;
    document.getElementById('customerPaidPost').value = paid;
    if (document.getElementById('voucherCodePost')) document.getElementById('voucherCodePost').value = appliedVoucherCode || '';
    if (document.getElementById('voucherAmountPost')) document.getElementById('voucherAmountPost').value = voucherDisc || 0;
    
    var vRow = document.getElementById('voucherSummaryRow');
    if (vRow) vRow.style.display = voucherDisc > 0 ? 'flex' : 'none';
    var vLbl = document.getElementById('voucherSummaryLabel');
    if (vLbl) vLbl.textContent = appliedVoucherCode ? ('Mã Voucher (' + appliedVoucherCode + '):') : 'Mã Voucher:';
    var vText = document.getElementById('voucherAmountText');
    if (vText) vText.textContent = '- ' + money(voucherDisc);
    if (currentPayMethod === 'bank') updateQR(grand);
}

function selectPayMethod(method) {
    currentPayMethod = method;
    if (typeof stopQRPolling === 'function') stopQRPolling();
    if (method === 'cash') _paidManuallyEdited = false;
    document.getElementById('btnCash').classList.toggle('active', method==='cash');
    document.getElementById('btnBank').classList.toggle('active', method==='bank');
    document.getElementById('cashSection').style.display = method==='cash' ? '' : 'none';
    document.getElementById('bankSection').classList.toggle('show', method==='bank');
    document.getElementById('thanhToanPost').value = method==='cash' ? 'Tiền mặt' : 'Chuyển khoản';
    if (method==='bank' || method==='cash') { calculateTotals(); }
}

var bankInfo = {
    VCB:   {name:'Vietcombank', account:'1234567890', owner:'DUNA MEN WEAR', guide:'STK: <b>1234567890</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>Vietcombank</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    TCB:   {name:'Techcombank', account:'19031234567890', owner:'DUNA MEN WEAR', guide:'STK: <b>19031234567890</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>Techcombank</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    MB:    {name:'MB Bank', account:'0987654321001', owner:'DUNA MEN WEAR', guide:'STK: <b>0987654321001</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>MB Bank</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    BIDV:  {name:'BIDV', account:'31410001234567', owner:'DUNA MEN WEAR', guide:'STK: <b>31410001234567</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>BIDV</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    VTB:   {name:'VietinBank', account:'102000123456789', owner:'DUNA MEN WEAR', guide:'STK: <b>102000123456789</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>VietinBank</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    ACB:   {name:'ACB', account:'333999888777', owner:'DUNA MEN WEAR', guide:'STK: <b>333999888777</b><br>Chủ TK: <b>DUNA MEN WEAR</b><br>Ngân hàng: <b>ACB</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    MOMO:  {name:'MoMo', account:'0988888888', owner:'DUNA MEN WEAR', guide:'Số điện thoại MoMo: <b>0988.888.888</b><br>Tên TK: <b>DUNA MEN WEAR</b><br>Nội dung: <b>DUNA - Tên KH</b>'},
    ZALOPAY:{name:'ZaloPay', account:'0988888888', owner:'DUNA MEN WEAR', guide:'Số điện thoại ZaloPay: <b>0988.888.888</b><br>Tên TK: <b>DUNA MEN WEAR</b><br>Nội dung: <b>DUNA - Tên KH</b>'}
};

function selectBank(el, code, name) {
    selectedBank = code;
    document.querySelectorAll('.qr-bank-btn').forEach(function(b){b.classList.remove('active')});
    el.classList.add('active');
    var info = bankInfo[code];
    document.getElementById('bankGuide').innerHTML = info ? info.guide : '';
    var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
    var disc = Math.round(subtotal * currentDiscountPct / 100);
    var voucherDisc = appliedVoucherAmount > 0 ? Math.min(appliedVoucherAmount, Math.max(0, subtotal - disc)) : 0;
    var taxableBase = Math.max(0, subtotal - disc - voucherDisc);
    var vat = Math.round(taxableBase * VAT_PCT / 100);
    var grand = taxableBase + vat;
    updateQR(grand);
}

var _lastQrAmount = 0;
var _qrRemainingSec = 0;
var _qrCountdownTimer = null;

function updateQR(amount) {
    if (typeof stopQRPolling === 'function') stopQRPolling();
    _lastQrAmount = Number(amount || 0);
    var cdWrap = document.getElementById('qrCountdownWrap');
    if (!amount || amount <= 0 || !cart.length) {
        document.getElementById('qrCodeImg').style.display='none';
        document.getElementById('qrPlaceholder').style.display='block';
        document.getElementById('qrPlaceholder').innerHTML = "Vui lòng chọn sản phẩm vào đơn để tạo mã QR.";
        var stEl = document.getElementById('qrStatusText');
        if (stEl) stEl.textContent = "Chờ thêm sản phẩm...";
        if (cdWrap) cdWrap.style.display = 'none';
        return;
    }
    var info = bankInfo[selectedBank];
    if (!info) return;
    
    document.getElementById('qrCodeImg').style.display='none';
    document.getElementById('qrPlaceholder').style.display='block';
    document.getElementById('qrPlaceholder').innerHTML = "Đang tạo mã VietQR động...";
    var stEl = document.getElementById('qrStatusText');
    if (stEl) stEl.textContent = "Chờ khách quét VietQR & xác nhận...";

    var custName = (typeof selectedKH !== 'undefined' && selectedKH) ? (selectedKH.ten || "Khách hàng") : "Khách vãng lai";
    var bankName = info.name || selectedBank;
    
    fetch("${pageContext.request.contextPath}/QRConfirmServlet?action=init&amount=" + Math.round(amount) + "&bank=" + encodeURIComponent(bankName) + "&customer=" + encodeURIComponent(custName))
        .then(function(r) { return r.json(); })
        .then(function(data) {
            if (data && data.token && data.url) {
                var img = document.getElementById('qrCodeImg');
                var fallbackQrUrl = "https://api.qrserver.com/v1/create-qr-code/?size=240x240&data=" + encodeURIComponent(data.url);
                img.onload = function(){ document.getElementById('qrPlaceholder').style.display='none'; img.style.display='block'; };
                img.onerror = function(){
                    if (img.src !== fallbackQrUrl) { img.src = fallbackQrUrl; }
                    else { document.getElementById('qrPlaceholder').innerHTML='Lỗi hiển thị ảnh QR.'; }
                };
                img.src = data.vietQrUrl || fallbackQrUrl;
                
                var guideHtml = info.guide;
                if (data.orderRef) {
                    guideHtml += '<br>Nội dung CK: <b class="font-mono">' + escHtml(data.orderRef) + '</b>';
                }
                if (data.lanIP) {
                    guideHtml += '<br><span style="color:var(--color-success);font-weight:700">Mạng nội bộ IP: ' + data.lanIP + '</span>';
                }
                document.getElementById('bankGuide').innerHTML = guideHtml;
                _qrRemainingSec = Number(data.ttlSeconds || 180);
                startQRCountdownDisplay();
                if (typeof startQRPolling === 'function') startQRPolling(data.token);
            }
        })
        .catch(function(e) {
            console.log("Lỗi tạo QR:", e);
        });
}

function startQRCountdownDisplay() {
    if (_qrCountdownTimer) clearInterval(_qrCountdownTimer);
    var cdWrap = document.getElementById('qrCountdownWrap');
    var cdText = document.getElementById('qrCountdownText');
    if (cdWrap) cdWrap.style.display = 'block';
    function draw() {
        var m = String(Math.floor(Math.max(0, _qrRemainingSec) / 60)).padStart(2, '0');
        var s = String(Math.max(0, _qrRemainingSec) % 60).padStart(2, '0');
        if (cdText) cdText.textContent = m + ':' + s;
    }
    draw();
    _qrCountdownTimer = setInterval(function() {
        _qrRemainingSec--;
        draw();
        if (_qrRemainingSec <= 0) {
            clearInterval(_qrCountdownTimer);
            _qrCountdownTimer = null;
            if (currentPayMethod === 'bank' && _lastQrAmount > 0 && cart.length > 0) {
                var stEl = document.getElementById('qrStatusText');
                if (stEl) stEl.textContent = "Mã QR đã hết hạn (180s). Đang tạo lại mã QR mới...";
                updateQR(_lastQrAmount);
            }
        }
    }, 1000);
}

function applyVoucherObjectToCart(vObj, isBestAuto) {
    if (!vObj || !vObj.voucher_code) return;
    appliedVoucherCode = vObj.voucher_code;
    appliedVoucherAmount = Number(vObj.computed_discount || 0);
    appliedVoucherType = vObj.discount_type || '';
    appliedVoucherValue = Number(vObj.discount_value || 0);
    appliedVoucherMaxCap = Number(vObj.max_discount_amount || 0);
    appliedVoucherMinOrder = Number(vObj.min_order_value || 0);
    if (document.getElementById('voucherInput')) document.getElementById('voucherInput').value = appliedVoucherCode;
    var resultEl = document.getElementById('voucherResult');
    if (resultEl) {
        resultEl.className = 'alert alert-success';
        resultEl.textContent = 'Đang áp dụng ' + appliedVoucherCode + ' (Giảm ' + money(appliedVoucherAmount) + ')';
        resultEl.style.display = 'block';
    }
    var badgeEl = document.getElementById('bestVoucherBadge');
    if (badgeEl) badgeEl.style.display = isBestAuto ? 'inline-block' : 'none';
    if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'inline-block';
    calculateTotals();
}

function scheduleAutoBestVoucher() {
    if (_bestAutoTimer) clearTimeout(_bestAutoTimer);
    _bestAutoTimer = setTimeout(autoApplyBestVoucher, 180);
}

function autoApplyBestVoucher() {
    if (!cart.length || !navigator.onLine || window._voucherManuallyCancelled || window._voucherManualCode) return;
    var subtotal = Math.round(cart.reduce(function(t,i){return t+i.gia*i.qty},0));
    if (subtotal <= 0) return;
    var custId = (selectedKH && selectedKH.id) ? selectedKH.id : 0;
    fetch('${pageContext.request.contextPath}/OrderServlet?ajaxBestVoucher=1&subtotal=' + subtotal + '&customerId=' + custId)
        .then(function(r) { return r.json(); })
        .then(function(data) {
            if (window._voucherManuallyCancelled || window._voucherManualCode) return;
            if (data && data.found && data.voucher) {
                applyVoucherObjectToCart(data.voucher, true);
            } else if (!window._voucherManualCode && appliedVoucherCode) {
                appliedVoucherCode = '';
                appliedVoucherAmount = 0;
                if (document.getElementById('voucherInput')) document.getElementById('voucherInput').value = '';
                if (document.getElementById('bestVoucherBadge')) document.getElementById('bestVoucherBadge').style.display = 'none';
                var resEl = document.getElementById('voucherResult');
                if (resEl) { resEl.style.display = 'none'; resEl.textContent = ''; }
                if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'none';
                calculateTotals();
            }
        }).catch(function(){});
}

function submitInvoice(type) {
    calculateTotals();
    if (!cart.length) { alert('Giỏ hàng trống. Vui lòng chọn sản phẩm.'); return; }

    if (!navigator.onLine) {
        var offOrders = JSON.parse(localStorage.getItem('duna_offline_orders') || '[]');
        var offCode = 'OFF-' + (Date.now() % 1000000);
        var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
        var disc = Math.round(subtotal * currentDiscountPct / 100);
        var grand = Math.max(0, subtotal - disc);
        var offOrder = {
            action: 'create',
            invoiceType: type,
            idKH: document.getElementById('idKHPost').value || 0,
            holdId: '0',
            tenKH_input: (document.getElementById('khachHangSearchInput') ? document.getElementById('khachHangSearchInput').value : 'Khách vãng lai') || 'Khách vãng lai',
            sdtKH_input: (document.getElementById('sdtKH') ? document.getElementById('sdtKH').value : '') || '',
            thanhToan: currentPayMethod === 'cash' ? 'Tiền mặt' : 'Chuyển khoản',
            customerPaid: grand,
            orderNote: 'Đơn lưu ngoại tuyến (Offline POS) #' + offCode
        };
        cart.forEach(function(item, idx) {
            offOrder['idSP[' + idx + ']'] = item.id;
            offOrder['qty[' + idx + ']'] = item.qty;
            offOrder['mauSac[' + idx + ']'] = item.mauSac || '';
            offOrder['trongLuong[' + idx + ']'] = item.trongLuong || '';
            offOrder['donGia[' + idx + ']'] = item.gia;
        });
        offOrders.push(offOrder);
        localStorage.setItem('duna_offline_orders', JSON.stringify(offOrders));
        alert('Đang mất kết nối internet. Hóa đơn đã được lưu tạm vào bộ nhớ ngoại tuyến (Mã: ' + offCode + ') và sẽ đồng bộ khi có mạng trở lại.');
        cart = [];
        renderCart();
        initOfflinePOS();
        return;
    }

    var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
    if (type === 'paid') {
        fetch('${pageContext.request.contextPath}/OrderServlet?ajaxRecheckVoucher=1&code=' + encodeURIComponent(appliedVoucherCode || '') + '&subtotal=' + Math.round(subtotal))
            .then(function(r) { return r.json(); })
            .then(function(chk) {
                if (chk && chk.status === 'EXPIRED_OR_USED_UP') {
                    alert((chk.reason || 'Voucher hiện tại vừa hết hạn hoặc hết lượt sử dụng!') + '\nHệ thống đã cập nhật lại giá trị đơn hàng trước khi thanh toán.');
                    if (chk.bestVoucher && !window._voucherManuallyCancelled) {
                        applyVoucherObjectToCart(chk.bestVoucher, true);
                    } else {
                        cancelVoucher();
                    }
                    return;
                }
                if (chk && chk.status === 'BETTER_AVAILABLE' && chk.bestVoucher) {
                    var bv = chk.bestVoucher;
                    if (confirm('Phát hiện voucher ' + bv.voucher_code + ' ưu đãi tốt hơn (giảm ' + money(bv.computed_discount) + '). Bạn có muốn tự động áp dụng voucher này không?')) {
                        applyVoucherObjectToCart(bv, true);
                    }
                }
                finalizeSubmitInvoiceAfterCheck(type);
            })
            .catch(function() {
                finalizeSubmitInvoiceAfterCheck(type);
            });
        return;
    }
    finalizeSubmitInvoiceAfterCheck(type);
}

function finalizeSubmitInvoiceAfterCheck(type) {
    calculateTotals();
    var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
    var disc = Math.round(subtotal * currentDiscountPct / 100);
    var voucherDisc = appliedVoucherAmount > 0 ? Math.min(appliedVoucherAmount, Math.max(0, subtotal - disc)) : 0;
    var grand = Math.max(0, subtotal - disc - voucherDisc);

    if (type === 'paid' && currentPayMethod === 'cash') {
        var paidStr = (document.getElementById('customerPaidInput').value || '').replace(/[^0-9]/g, '');
        var paid = parseFloat(paidStr) || 0;
        if (paid < grand) { alert('Số tiền khách đưa (' + money(paid) + ') chưa đủ để thanh toán (' + money(grand) + ')!'); return; }
        document.getElementById('orderNotePost').value = 'Bán hàng tại quầy';
    } else if (type === 'paid' && currentPayMethod === 'bank') {
        alert('Vui lòng yêu cầu khách hàng quét mã QR trên màn hình và xác nhận trên điện thoại.\n\nHệ thống sẽ tự động hoàn tất hóa đơn sau khi khách xác nhận.');
        return;
    } else {
        var paidInputEl = document.getElementById('customerPaidInput');
        if (paidInputEl && paidInputEl.value.trim() !== '') {
            paidInputEl.value = '0';
            calculateTotals();
        }
        if (appliedVoucherCode && appliedVoucherCode.trim() !== '') {
            cancelVoucher();
            voucherDisc = 0;
            grand = Math.max(0, subtotal - disc);
        }
        document.getElementById('customerPaidPost').value = 0;
        document.getElementById('orderNotePost').value = 'Hóa đơn chờ - Bán hàng tại quầy';
    }

    document.getElementById('voucherCodePost').value = appliedVoucherCode || '';
    document.getElementById('voucherAmountPost').value = voucherDisc || 0;
    document.getElementById('invoiceTypePost').value = type;
    var confirmMsg = type === 'hold'
        ? 'Tạo hóa đơn chờ ' + money(grand) + '? (Trạng thái Chưa thanh toán)'
        : 'Xác nhận thanh toán ' + money(grand) + '?';
    if (!confirm(confirmMsg)) return;
    document.getElementById('invoiceForm').submit();
}

function printInvoice(id) {
    fetch('${pageContext.request.contextPath}/OrderServlet?ajaxDetail=1&id=' + id)
        .then(function(r){return r.json()})
        .then(function(data){
            document.getElementById('prMaDH').textContent = 'Mã đơn: ' + (data.maDH||'');
            document.getElementById('prNgayTao').textContent = 'Ngày: ' + (data.ngayTao||'');
            var prQrEl = document.getElementById('prOrderQr');
            if (prQrEl) {
                if (window.qrcode) {
                    try {
                        var pqr = qrcode(0, 'M');
                        pqr.addData(String(data.maDH || ('HD' + id)));
                        pqr.make();
                        prQrEl.innerHTML = pqr.createSvgTag(2, 0);
                    } catch (e) { prQrEl.innerHTML = ''; }
                } else {
                    prQrEl.innerHTML = '';
                }
            }
            document.getElementById('prTenKH').textContent = data.tenKH||'Khách lẻ';
            document.getElementById('prSdtKH').textContent = data.sdtKH||'-';
            document.getElementById('prDiaChiKH').textContent = data.diaChiKH||'-';
            document.getElementById('prThanhToan').textContent = data.thanhToan||'Tiền mặt';
            document.getElementById('prTrangThai').textContent = data.trangThai||'';
            if (document.getElementById('prTenNV')) document.getElementById('prTenNV').textContent = data.tenNV||'Admin';

            var noteStr = data.ghiChu || '';
            var parts = noteStr.split('|');
            var cleanNotes = [];
            var vatVal = '', giamGiaVal = '', voucherVal = '', khachDuaVal = '', tienThuaVal = '';
            
            parts.forEach(function(p) {
                var pTrim = p.trim();
                if (pTrim.indexOf('VAT') > -1 && pTrim.indexOf(':') > -1) {
                    vatVal = pTrim.substring(pTrim.indexOf(':') + 1).trim();
                    var pctMatch = pTrim.match(/VAT \(([0-9]+)%\)/i);
                    if (pctMatch && document.getElementById('prVatPctLabel')) {
                        document.getElementById('prVatPctLabel').textContent = pctMatch[1];
                    } else if (document.getElementById('prVatPctLabel')) {
                        document.getElementById('prVatPctLabel').textContent = VAT_PCT;
                    }
                } else if (pTrim.toLowerCase().indexOf('voucher') > -1 && pTrim.indexOf(':') > -1) {
                    var idx = pTrim.indexOf(':');
                    var vMoney = pTrim.substring(idx + 1).trim().replace(/^-/,'');
                    voucherVal = '- ' + vMoney;
                    var vCodeMatch = pTrim.match(/\(([^)]+)\)/);
                    if (vCodeMatch && (!data.voucherCode || data.voucherCode === "")) {
                        data.voucherCode = vCodeMatch[1];
                    }
                } else if (pTrim.toLowerCase().indexOf('giảm giá') > -1 && pTrim.indexOf(':') > -1) {
                    giamGiaVal = pTrim.substring(pTrim.indexOf(':') + 1).trim();
                } else if (pTrim.toLowerCase().indexOf('khách đưa') > -1 && pTrim.indexOf(':') > -1) {
                    khachDuaVal = pTrim.substring(pTrim.indexOf(':') + 1).trim();
                } else if (pTrim.toLowerCase().indexOf('tiền thừa') > -1 && pTrim.indexOf(':') > -1) {
                    tienThuaVal = pTrim.substring(pTrim.indexOf(':') + 1).trim();
                } else if (pTrim !== '') {
                    cleanNotes.push(pTrim);
                }
            });

            if (!vatVal) {
                var calculatedVAT = (data.tienVAT !== undefined && data.tienVAT !== null)
                    ? Number(data.tienVAT)
                    : Math.round((data.tongTien || 0) * VAT_PCT / (100 + VAT_PCT));
                vatVal = Number(calculatedVAT).toLocaleString('vi-VN') + ' VNĐ';
                if (document.getElementById('prVatPctLabel')) document.getElementById('prVatPctLabel').textContent = VAT_PCT;
            }
            if (!voucherVal && data.voucherDiscount && Number(data.voucherDiscount) > 0) {
                voucherVal = '- ' + Number(data.voucherDiscount).toLocaleString('vi-VN') + ' VNĐ';
            }
            if (!giamGiaVal) {
                var vipOnly = Math.max(0, Number(data.tongGiamGia || 0) - Number(data.voucherDiscount || 0));
                giamGiaVal = vipOnly > 0 ? ('- ' + vipOnly.toLocaleString('vi-VN') + ' VNĐ') : '0 VNĐ';
            }
            if (!voucherVal) voucherVal = '0 VNĐ';
            if (!khachDuaVal && data.khachDua !== undefined && data.khachDua !== null) {
                khachDuaVal = Number(data.khachDua).toLocaleString('vi-VN') + ' VNĐ';
            }
            if (!tienThuaVal && data.tienThua !== undefined && data.tienThua !== null) {
                tienThuaVal = Number(data.tienThua).toLocaleString('vi-VN') + ' VNĐ';
            }
            if (!khachDuaVal) khachDuaVal = Number(data.tongTien || 0).toLocaleString('vi-VN') + ' VNĐ';
            if (!tienThuaVal) tienThuaVal = '0 VNĐ';
            var finalGhiChu = cleanNotes.join(' - ');
            if (!finalGhiChu) finalGhiChu = 'Bán hàng tại quầy';

            if (vatVal && vatVal.indexOf('+') === -1 && parseInt(vatVal.replace(/[^0-9]/g, ''), 10) > 0) {
                vatVal = '+ ' + vatVal.trim();
            }
            if (giamGiaVal && giamGiaVal.indexOf('-') === -1 && parseInt(giamGiaVal.replace(/[^0-9]/g, ''), 10) > 0) {
                giamGiaVal = '- ' + giamGiaVal.trim();
            }

            var elVAT = document.getElementById('prVAT');
            var elGiamGia = document.getElementById('prGiamGia');
            var elVoucher = document.getElementById('prVoucher');
            var elKhachDua = document.getElementById('prKhachDua');
            var elTienThua = document.getElementById('prTienThua');
            if (elVAT) elVAT.textContent = vatVal;
            if (elGiamGia) elGiamGia.textContent = giamGiaVal;
            if (elVoucher) {
                if (data.voucherCode && data.voucherCode !== "") {
                    var vDesc = data.voucherCode + (data.voucherName ? " - " + data.voucherName : "");
                    var isMgr = ${sessionScope.role == 'MANAGER' or sessionScope.role == 'ADMIN' or sessionScope.roleID == 1};
                    var badge = isMgr ? ('<a href="${pageContext.request.contextPath}/VoucherServlet?search=' + data.voucherCode + '" target="_blank" class="no-print" style="background:var(--color-bg-subtle);color:var(--color-primary);padding:2px 7px;border-radius:4px;font-size:12px;text-decoration:none;border:1px solid var(--color-border);font-weight:600;margin-left:4px;" title="Mở sang trang Quản lý Voucher">[' + vDesc + ']</a>') : ('<span class="no-print" style="background:var(--color-bg-subtle);color:var(--color-primary);padding:2px 7px;border-radius:4px;font-size:12px;border:1px solid var(--color-border);font-weight:600;margin-left:4px;">[' + vDesc + ']</span>');
                    elVoucher.innerHTML = '<span style="color:var(--color-danger);font-weight:700;">' + voucherVal + '</span> ' + badge + '<span style="display:none;color:var(--color-text);font-size:12px;" class="print-voucher"> (' + vDesc + ')</span>';
                } else {
                    elVoucher.textContent = voucherVal;
                }
            }
            if (elKhachDua) elKhachDua.textContent = khachDuaVal;
            if (elTienThua) elTienThua.textContent = tienThuaVal;
            document.getElementById('prGhiChu').textContent = finalGhiChu;

            document.getElementById('prTongTien').textContent = money(data.tongTien||0);
            document.getElementById('prBody').innerHTML = (data.chiTiet||[]).map(function(item,i){
                var tenSP = item.tenSP;
                var bienThe = '-';
                var match = tenSP.match(/^(.*?)\s*\(([^)]+)\)$/);
                if (match) {
                    tenSP = match[1];
                    bienThe = match[2];
                }
                return '<tr><td style="text-align:center;">'+(i+1)+'</td><td>'+tenSP+'</td><td style="white-space:nowrap;">'+bienThe+'</td><td style="text-align:center;" class="font-mono">'+item.soLuong+'</td><td class="money font-mono">'+money(item.donGia)+'</td><td class="money font-mono">'+money(item.thanhTien)+'</td></tr>';
            }).join('');
            openModal('modalPrint');
        }).catch(function(){alert('Không lấy được dữ liệu hóa đơn.');});
}

function submitAddKH(event) {
    event.preventDefault();
    var name = document.getElementById('khName').value.trim();
    var sdt = document.getElementById('khSdt').value.trim();
    var email = document.getElementById('khEmail').value.trim();
    var errEl = document.getElementById('khAddError');
    if (errEl) { errEl.style.display = 'none'; errEl.textContent = ''; }
    if (!name || !sdt) {
        if (errEl) { errEl.textContent = 'Vui lòng nhập họ tên và số điện thoại!'; errEl.style.display = 'block'; }
        return false;
    }
    if (!/^0[35789][0-9]{8}$/.test(sdt)) {
        if (errEl) {
            errEl.textContent = 'Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).';
            errEl.style.display = 'block';
        }
        document.getElementById('khSdt').focus();
        return false;
    }
    fetch('${pageContext.request.contextPath}/OrderServlet?action=uc34&name='+encodeURIComponent(name)+'&phone='+encodeURIComponent(sdt)+'&email='+encodeURIComponent(email))
        .then(function(r){return r.json()})
        .then(function(data){
            if (!data || data.success === false) {
                var msg = (data && data.message) ? data.message : 'Lỗi thêm khách hàng.';
                if (errEl) { errEl.textContent = msg; errEl.style.display = 'block'; } else { alert(msg); }
                return;
            }
            var khId = data.idKhachHang || data.id;
            if (!khId) {
                var msg2 = data.message || 'Lỗi thêm khách hàng.';
                if (errEl) { errEl.textContent = msg2; errEl.style.display = 'block'; } else { alert(msg2); }
                return;
            }
            var newKH = {
                id: Number(khId),
                ten: (data.ten || data.hoVaTen || name),
                sdt: (data.sdt || data.soDienThoai || sdt),
                hang: (data.hang || 'Thành Viên'),
                discountPct: Number(data.discountPct || 0)
            };
            var existingInList = ALL_KH.find(function(k) { return Number(k.id) === newKH.id; });
            if (!existingInList) {
                ALL_KH.push(newKH);
                var sel = document.getElementById('customerSelectBox');
                if (sel) {
                    var opt = document.createElement('option');
                    opt.value = newKH.id;
                    opt.text = newKH.ten + ' (' + newKH.sdt + ')' + (newKH.hang && newKH.hang !== 'Thường' && newKH.hang !== 'Thành Viên' ? ' — ' + newKH.hang : '');
                    opt.setAttribute('data-ten', newKH.ten);
                    opt.setAttribute('data-sdt', newKH.sdt);
                    opt.setAttribute('data-hang', newKH.hang);
                    opt.setAttribute('data-discount', newKH.discountPct);
                    sel.appendChild(opt);
                }
            }
            selectCustomer(existingInList || newKH);
            closeModal('modalAddKH');
            document.getElementById('formAddKH').reset();
        }).catch(function(){
            if (errEl) { errEl.textContent = 'Lỗi kết nối máy chủ.'; errEl.style.display = 'block'; } else { alert('Lỗi kết nối.'); }
        });
    return false;
}

function openModal(id) {
    var el = document.getElementById(id);
    if (el) { el.classList.add('open'); el.style.display = 'flex'; }
}
function closeModal(id) {
    var el = document.getElementById(id);
    if (el) { el.classList.remove('open'); el.style.display = 'none'; }
}
document.querySelectorAll('.modal-bg, .modal').forEach(function(m){
    m.addEventListener('click', function(e){ if(e.target===m) closeModal(m.id); });
});

function cancelVoucher() {
    window._voucherManuallyCancelled = true;
    window._voucherManualCode = '';
    appliedVoucherCode = '';
    appliedVoucherAmount = 0;
    appliedVoucherMinOrder = 0;
    appliedVoucherType = '';
    appliedVoucherValue = 0;
    appliedVoucherMaxCap = 0;
    if (document.getElementById('voucherInput')) document.getElementById('voucherInput').value = '';
    var resEl = document.getElementById('voucherResult');
    if (resEl) { resEl.className = 'voucher-result'; resEl.textContent = ''; resEl.style.display = 'none'; }
    if (document.getElementById('bestVoucherBadge')) document.getElementById('bestVoucherBadge').style.display = 'none';
    if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'none';
    calculateTotals();
}

function applyVoucher(isRevalidate) {
    if (!cart.length) {
        if (!isRevalidate) alert('Vui lòng thêm sản phẩm vào đơn hàng trước khi áp dụng voucher!');
        return;
    }
    var resultEl = document.getElementById('voucherResult');
    var code = (document.getElementById('voucherInput').value || '').trim().toUpperCase();
    if (!code) {
        if (!isRevalidate) {
            resultEl.className = 'alert alert-danger';
            resultEl.textContent = 'Vui lòng nhập mã voucher vào ô.';
            resultEl.style.display = 'block';
        }
        return;
    }

    var currentSubtotal = Math.round(cart.reduce(function(t,i){return t+i.gia*i.qty},0));
    if (currentSubtotal <= 0) {
        resultEl.className = 'alert alert-warning';
        resultEl.textContent = 'Vui lòng thêm sản phẩm vào đơn trước khi áp dụng voucher.';
        resultEl.style.display = 'block';
        return;
    }

    var finalCode = code;
    resultEl.className = 'alert alert-info';
    resultEl.textContent = 'Đang kiểm tra tính hợp lệ của mã...';
    resultEl.style.display = 'block';

    var custId = (selectedKH && selectedKH.id) ? selectedKH.id : 0;
    var url = '${pageContext.request.contextPath}/OrderServlet?action=uc36&code=' + encodeURIComponent(finalCode)
            + '&subtotal=' + currentSubtotal + '&customerId=' + custId;
    fetch(url)
        .then(function(r){return r.json();})
        .then(function(data){
            var discAmt = Number(data && (data.amount !== undefined ? data.amount : data.discountVoucher) || 0);
            if (data && data.valid && discAmt > 0) {
                if (!isRevalidate) {
                    window._voucherManuallyCancelled = false;
                    window._voucherManualCode = data.code || finalCode;
                }
                appliedVoucherCode = data.code || finalCode;
                appliedVoucherAmount = discAmt;
                appliedVoucherType = data.discountType || '';
                appliedVoucherValue = Number(data.discountValue || 0);
                appliedVoucherMaxCap = Number(data.maxDiscount || 0);
                appliedVoucherMinOrder = Number(data.minOrder || 0);
                if (document.getElementById('voucherInput')) document.getElementById('voucherInput').value = appliedVoucherCode;
                if (document.getElementById('bestVoucherBadge')) document.getElementById('bestVoucherBadge').style.display = 'none';
                resultEl.className = 'alert alert-success';
                resultEl.textContent = data.message || ('Áp dụng thành công mã ' + appliedVoucherCode + ' (Giảm ' + money(discAmt) + ')');
                if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'inline-block';
                calculateTotals();
            } else {
                appliedVoucherCode = '';
                appliedVoucherAmount = 0;
                appliedVoucherType = '';
                appliedVoucherValue = 0;
                appliedVoucherMaxCap = 0;
                appliedVoucherMinOrder = 0;
                resultEl.className = 'alert alert-danger';
                resultEl.textContent = (data && data.message) ? data.message : 'Mã voucher không hợp lệ, đã hết hạn hoặc chưa đạt giá trị tối thiểu!';
                if (document.getElementById('btnCancelVoucher')) document.getElementById('btnCancelVoucher').style.display = 'none';
                calculateTotals();
            }
        })
        .catch(function(){
            resultEl.className = 'alert alert-danger';
            resultEl.textContent = 'Lỗi kết nối. Vui lòng thử lại.';
        });
}

var currentQRToken = '';
var qrPollingInterval = null;

function startQRPolling(token) {
    stopQRPolling();
    currentQRToken = token;
    qrPollingInterval = setInterval(function() {
        if (!currentQRToken) return;
        fetch("${pageContext.request.contextPath}/QRConfirmServlet?action=check&token=" + currentQRToken)
            .then(function(r) { return r.json(); })
            .then(function(data) {
                if (data && data.status === 'CONFIRMED') {
                    stopQRPolling();
                    var stEl = document.getElementById('qrStatusText');
                    if (stEl) stEl.textContent = "Khách hàng đã xác nhận từ điện thoại. Đang tự động hoàn tất...";
                    var boxEl = document.getElementById('qrStatusContainer');
                    if (boxEl) { boxEl.style.background = "var(--color-bg-subtle)"; boxEl.style.borderColor = "var(--color-success)"; }
                    
                    setTimeout(function() {
                        submitInvoiceBank();
                    }, 800);
                } else if (data && data.status === 'EXPIRED' && currentPayMethod === 'bank' && _lastQrAmount > 0 && cart.length > 0) {
                    var stEl = document.getElementById('qrStatusText');
                    if (stEl) stEl.textContent = "Mã QR đã hết hạn (180s). Đang tạo lại...";
                    updateQR(_lastQrAmount);
                }
            }).catch(function(e) { console.log('QR Check Error:', e); });
    }, 1500);
}

function stopQRPolling() {
    if (qrPollingInterval) { clearInterval(qrPollingInterval); qrPollingInterval = null; }
    if (_qrCountdownTimer) { clearInterval(_qrCountdownTimer); _qrCountdownTimer = null; }
    currentQRToken = '';
}

function submitInvoiceBank() {
    if (!cart.length) { alert('Giỏ hàng trống!'); return; }
    var subtotal = cart.reduce(function(t,i){return t+i.gia*i.qty},0);
    var disc = Math.round(subtotal * currentDiscountPct / 100);
    var voucherDisc = appliedVoucherAmount > 0 ? Math.min(appliedVoucherAmount, Math.max(0, subtotal - disc)) : 0;
    var taxableBase = Math.max(0, subtotal - disc - voucherDisc);
    var vat = Math.round(taxableBase * VAT_PCT / 100);
    var grand = taxableBase + vat;
    document.getElementById('voucherCodePost').value = appliedVoucherCode || '';
    document.getElementById('voucherAmountPost').value = voucherDisc || 0;
    document.getElementById('discountAmountPost').value = disc;
    document.getElementById('vatAmountPost').value = vat;
    document.getElementById('customerPaidPost').value = grand;
    document.getElementById('thanhToanPost').value = 'Chuyển khoản';
    document.getElementById('orderNotePost').value = 'Bán hàng tại quầy';
    document.getElementById('invoiceTypePost').value = 'paid';
    document.getElementById('invoiceForm').submit();
}

selectPayMethod('cash');
renderCart();
updatePosStepper(cart);

<c:if test="${not empty holdInfo}">
(function() {
    var holdItems = [
        <c:forEach items="${holdInfo.items}" var="ci" varStatus="s">
        {
            id: '${ci.idSP}',
            idBT: ${not empty ci.idBT ? ci.idBT : 0},
            maSP: '${fn:escapeXml(not empty ci.maSP ? ci.maSP : "SP".concat(ci.idSP))}',
            tenSP: '${fn:escapeXml(ci.tenSP)}',
            gia: ${ci.donGia},
            tonKho: ${ci.tonKho + ci.soLuong},
            qty: ${ci.soLuong},
            mauSac: '${fn:escapeXml(ci.mauSac)}',
            trongLuong: '${fn:escapeXml(ci.trongLuong)}'
        }${!s.last ? ',' : ''}
        </c:forEach>
    ];
    holdItems.forEach(function(item){ cart.push(item); });
    renderCart();
    <c:if test="${not empty holdInfo.customerId and holdInfo.customerId > 0}">
    var hkh = ALL_KH.find(function(k){return k.id==${holdInfo.customerId}});
    if (hkh) { selectCustomer(hkh); }
    </c:if>
    document.getElementById('holdIdPost').value = '${holdId}';
    updatePosStepper(cart);

    var holdGhiChu = '${fn:escapeXml(holdInfo.note)}';
    var rawNotes = holdGhiChu.split('|');
    rawNotes.forEach(function(noteStr) {
        var pTrim = noteStr.trim();
        if (pTrim.toLowerCase().indexOf('voucher') > -1 && pTrim.indexOf(':') > -1) {
            var vCodeMatch = pTrim.match(/\(([^)]+)\)/);
            if (vCodeMatch) {
                var input = document.getElementById('voucherInput');
                if (input) {
                    input.value = vCodeMatch[1];
                    setTimeout(function() { applyVoucher(); }, 500);
                }
            }
        }
    });
})();
</c:if>
</script>

<c:if test="${param.success == '1' && not empty param.id}">
<script>window.addEventListener('DOMContentLoaded',function(){printInvoice('${param.id}');});</script>
</c:if>

<script>
var html5QrCode = null;
var scannerActive = false;
var lastScannedBarcode = '';
var scanDebounceTimer = null;
var scannerContextPath = '${pageContext.request.contextPath}';

function openBarcodeScanner() {
    document.getElementById('scannerModal').classList.add('open');
    document.getElementById('scanStatus').textContent = 'Đang khởi động camera...';
    document.getElementById('scanStatus').className = 'scan-status';
    document.getElementById('scanResultCard').style.display = 'none';
    startScanner();
}

function closeBarcodeScanner() {
    document.getElementById('scannerModal').classList.remove('open');
    stopScanner();
}

function startScanner() {
    if (scannerActive) return;
    if (html5QrCode) {
        try { html5QrCode.stop(); } catch(e) {}
        html5QrCode = null;
    }
    html5QrCode = new Html5Qrcode("reader");
    Html5Qrcode.getCameras().then(function(cameras) {
        if (!cameras || cameras.length === 0) {
            setScanStatus('error', 'Không tìm thấy camera khả dụng.');
            return;
        }
        var camId = cameras[cameras.length - 1].id;
        var config = {
            fps: 30,
            qrbox: function(viewfinderWidth, viewfinderHeight) {
                return {
                    width: Math.floor(viewfinderWidth * 0.96),
                    height: Math.floor(viewfinderHeight * 0.85)
                };
            },
            aspectRatio: 1.3333,
            experimentalFeatures: {
                useBarCodeDetectorIfSupported: true
            },
            videoConstraints: {
                width: { min: 640, ideal: 1280 },
                height: { min: 480, ideal: 720 }
            },
            formatsToSupport: [
                Html5QrcodeSupportedFormats.CODE_128,
                Html5QrcodeSupportedFormats.CODE_39,
                Html5QrcodeSupportedFormats.CODE_93,
                Html5QrcodeSupportedFormats.EAN_13,
                Html5QrcodeSupportedFormats.EAN_8,
                Html5QrcodeSupportedFormats.UPC_A,
                Html5QrcodeSupportedFormats.UPC_E,
                Html5QrcodeSupportedFormats.QR_CODE
            ]
        };
        html5QrCode.start(camId, config, onBarcodeDetected, null).then(function() {
            scannerActive = true;
            setScanStatus('', 'Camera sẵn sàng — Hướng mã vạch vào khung quét');
        }).catch(function(err) {
            setScanStatus('error', 'Không thể truy cập camera: ' + err);
        });
    }).catch(function(err) {
        setScanStatus('error', 'Lỗi thiết bị camera: ' + err);
    });
}

function stopScanner() {
    scannerActive = false;
    if (html5QrCode) {
        try { html5QrCode.stop().catch(function(){}); } catch(e) {}
        html5QrCode = null;
    }
    clearTimeout(scanDebounceTimer);
    lastScannedBarcode = '';
}

function onBarcodeDetected(decodedText) {
    var barcode = decodedText.trim().toUpperCase();
    if (barcode === lastScannedBarcode) return;
    lastScannedBarcode = barcode;

    setScanStatus('', 'Đang tra cứu mã: <b>' + barcode + '</b>...');

    fetch(scannerContextPath + '/ThanhVien2Servlet?action=uc25&barcode=' + encodeURIComponent(barcode))
        .then(function(r) { return r.json(); })
        .then(function(data) {
            var pid = data ? (data.id || data.idSanPham) : null;
            if (data && data.found !== false && pid) {
                var sz = data.trongLuong || data.size || '';
                var pData = {
                    found: true,
                    id: pid,
                    idBT: data.idBT || data.idBienThe || pid,
                    maSP: data.maSP || ('SP' + pid),
                    tenSP: data.tenSP || ('Sản phẩm DUNA #' + pid),
                    giaBan: Number(data.giaBan || 0),
                    soLuong: Number(data.soLuong || 0),
                    mauSac: data.mauSac || '',
                    trongLuong: sz
                };
                if (addToCartByBarcode(pData)) {
                    setScanStatus('success', 'Tìm thấy sản phẩm. Đang đưa vào giỏ hàng...');
                    showScanResult(pData);
                    playBeep();
                    showFeedbackToast('Đã thêm: ' + pData.tenSP);
                } else {
                    setScanStatus('error', 'Sản phẩm đã hết hàng hoặc vượt tồn kho (' + pData.soLuong + ')!');
                    showScanResult(pData);
                    playErrorBeep();
                }
                clearTimeout(scanDebounceTimer);
                scanDebounceTimer = setTimeout(function() {
                    lastScannedBarcode = '';
                    setScanStatus('', 'Camera sẵn sàng — Hướng mã vạch vào khung quét');
                }, 2500);
            } else {
                setScanStatus('error', 'Không tìm thấy sản phẩm');
                clearTimeout(scanDebounceTimer);
                scanDebounceTimer = setTimeout(function() {
                    lastScannedBarcode = '';
                    setScanStatus('', 'Camera sẵn sàng — Hướng mã vạch vào khung quét');
                }, 2000);
            }
        })
        .catch(function() {
            setScanStatus('error', 'Lỗi kết nối. Vui lòng thử lại.');
            clearTimeout(scanDebounceTimer);
            scanDebounceTimer = setTimeout(function() { lastScannedBarcode = ''; }, 2000);
        });
}

function addToCartByBarcode(product) {
    var maxStock = Number(product.soLuong || 0);
    if (maxStock <= 0) {
        return false;
    }
    var vid = Number(product.idBT || product.idBienThe || 0);
    if (navigator.onLine && vid > 0) {
        syncPosItemMutation('addPosItem', vid, 1, null);
        return true;
    }
    var existIdx = cart.findIndex(function(c) {
        return c.id == product.id && (c.mauSac || '') === (product.mauSac || '') && (c.trongLuong || '') === (product.trongLuong || '');
    });
    if (existIdx >= 0) {
        if (cart[existIdx].qty >= maxStock) {
            return false;
        }
        cart[existIdx].qty++;
    } else {
        cart.push({
            id: product.id,
            idBT: product.idBT,
            maSP: product.maSP || ('SP' + product.id),
            tenSP: product.tenSP,
            gia: Number(product.giaBan || 0),
            tonKho: maxStock,
            qty: 1,
            mauSac: product.mauSac || '',
            trongLuong: product.trongLuong || ''
        });
    }
    renderCart();
    return true;
}

function showScanResult(product) {
    document.getElementById('scanResultName').textContent = product.tenSP;
    document.getElementById('scanResultPrice').textContent = money(product.giaBan);
    document.getElementById('scanResultColor').textContent = 'Màu: ' + (product.mauSac || '—');
    document.getElementById('scanResultWeight').textContent = 'Size: ' + (product.trongLuong || '—');
    document.getElementById('scanResultStock').textContent = 'Tồn: ' + product.soLuong;
    document.getElementById('scanResultCard').style.display = 'block';
}

function setScanStatus(type, html) {
    var el = document.getElementById('scanStatus');
    el.innerHTML = html;
    el.className = 'scan-status' + (type ? ' ' + type : '');
}

function showFeedbackToast(msg) {
    var el = document.getElementById('scanFeedback');
    el.textContent = msg;
    el.classList.add('show');
    setTimeout(function() { el.classList.remove('show'); }, 2500);
}

function playBeep() {
    try {
        var ctx = new (window.AudioContext || window.webkitAudioContext)();
        var o = ctx.createOscillator();
        var g = ctx.createGain();
        o.connect(g); g.connect(ctx.destination);
        o.frequency.value = 880;
        o.type = 'sine';
        g.gain.setValueAtTime(0.4, ctx.currentTime);
        g.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.25);
        o.start(ctx.currentTime);
        o.stop(ctx.currentTime + 0.25);
    } catch(e) {}
}

document.getElementById('scannerModal').addEventListener('click', function(e) {
    if (e.target === this) closeBarcodeScanner();
});

function onColorChange(spId) {
    var jsonEl = document.getElementById('vjson_' + spId);
    var variants = [];
    if (jsonEl) {
        try { variants = JSON.parse(jsonEl.textContent || '[]'); } catch(e) {}
    }
    if (variants.length === 0) {
        updateCardBarcode(spId);
        return;
    }
    var mauEl = document.getElementById('mau_' + spId);
    var tlEl = document.getElementById('tl_' + spId);
    if (!mauEl || !tlEl) return;
    
    var selMau = mauEl.value.trim();
    var selTl = tlEl.value.trim();
    
    var validPair = variants.find(function(v) { return v.mau === selMau && v.tl === selTl; });
    if (!validPair) {
        var matchByColor = variants.find(function(v) { return v.mau === selMau; });
        if (matchByColor && matchByColor.tl) {
            tlEl.value = matchByColor.tl;
        }
    }
    updateCardBarcode(spId);
}

function onWeightChange(spId) {
    var jsonEl = document.getElementById('vjson_' + spId);
    var variants = [];
    if (jsonEl) {
        try { variants = JSON.parse(jsonEl.textContent || '[]'); } catch(e) {}
    }
    if (variants.length === 0) {
        updateCardBarcode(spId);
        return;
    }
    var mauEl = document.getElementById('mau_' + spId);
    var tlEl = document.getElementById('tl_' + spId);
    if (!mauEl || !tlEl) return;
    
    var selTl = tlEl.value.trim();
    var selMau = mauEl.value.trim();
    
    var validPair = variants.find(function(v) { return v.mau === selMau && v.tl === selTl; });
    if (!validPair) {
        var matchByWeight = variants.find(function(v) { return v.tl === selTl; });
        if (matchByWeight && matchByWeight.mau) {
            mauEl.value = matchByWeight.mau;
        }
    }
    updateCardBarcode(spId);
}

function updateCardBarcode(spId) {
    var jsonEl = document.getElementById('vjson_' + spId);
    var variants = [];
    if (jsonEl) {
        try { variants = JSON.parse(jsonEl.textContent || '[]'); } catch(e) {}
    }
    
    var mauEl = document.getElementById('mau_' + spId);
    var tlEl = document.getElementById('tl_' + spId);
    var selMau = mauEl ? mauEl.value.trim() : '';
    var selTl = tlEl ? tlEl.value.trim() : '';
    
    var found = variants.find(function(v) { return (v.mau || v.mauSac) === selMau && (v.tl || v.trongLuong) === selTl; });
    if (!found && variants.length > 0) {
        found = variants.find(function(v) { return (v.mau || v.mauSac) === selMau; }) || variants[0];
    }
    
    if (found) {
        var vPrice = found.giaBan !== undefined ? found.giaBan : found.gia;
        var vStock = found.soLuong !== undefined ? found.soLuong : found.sl;
        var vIdBT = found.idBienThe !== undefined ? found.idBienThe : (found.idBT !== undefined ? found.idBT : found.id);
        var priceEl = document.getElementById('price_display_' + spId);
        if (priceEl && vPrice !== undefined) {
            priceEl.textContent = Number(vPrice).toLocaleString('vi-VN') + ' đ';
        }
        var stockEl = document.getElementById('stock_display_' + spId);
        if (stockEl && vStock !== undefined) {
            stockEl.textContent = String(vStock);
            stockEl.style.color = Number(vStock) > 0 ? 'var(--positive)' : 'var(--negative)';
        }
        var qtyInput = document.getElementById('qty_' + spId);
        if (qtyInput && vStock !== undefined) {
            qtyInput.setAttribute('max', vStock);
        }
        var btn = document.querySelector('button[data-id="' + spId + '"]');
        if (btn) {
            if (vPrice !== undefined) btn.setAttribute('data-price', vPrice);
            if (vStock !== undefined) btn.setAttribute('data-stock', vStock);
            if (vIdBT !== undefined) btn.setAttribute('data-idbt', vIdBT);
            if (found.barcode !== undefined) btn.setAttribute('data-barcode', found.barcode);
        }
    }
    
    var bcSvg = '#bc_svg_' + spId;
    var bcTxtEl = document.getElementById('bc_txt_' + spId);
    var targetBc = '';
    if (found && found.barcode) {
        targetBc = found.barcode;
    } else {
        var btn2 = document.querySelector('button[data-id="' + spId + '"]');
        targetBc = btn2 ? (btn2.getAttribute('data-masp') || ('SP' + spId)).toUpperCase() : ('SP' + spId);
    }
    
    if (bcTxtEl) bcTxtEl.textContent = targetBc;
    try {
        if (window.JsBarcode && document.querySelector(bcSvg)) {
            JsBarcode(bcSvg, targetBc, {
                format: 'CODE128',
                width: 1.5,
                height: 32,
                displayValue: false,
                margin: 2,
                background: "transparent",
                lineColor: document.documentElement.classList.contains('dark-mode') ? "#f5f5f5" : "#0f172a"
            });
        }
    } catch(e) {}
    try {
        var qrBox = document.getElementById('qr_box_' + spId);
        if (window.qrcode && qrBox) {
            var qr = qrcode(0, 'M');
            qr.addData(targetBc);
            qr.make();
            qrBox.innerHTML = qr.createSvgTag(2.5, 0);
        }
    } catch(e) {}
}

window.addEventListener('DOMContentLoaded', function() {
    initOfflinePOS();
    document.querySelectorAll('[id^="vjson_"]').forEach(function(el) {
        var id = el.id.replace('vjson_', '');
        if (id) onColorChange(id);
    });
});

function openSizeConsultModal() {
    openModal('modalSizeConsult');
}

function calcSizeConsult() {
    var h = parseFloat(document.getElementById('scHeight').value) || 0;
    var w = parseFloat(document.getElementById('scWeight').value) || 0;
    var shirtEl = document.getElementById('scShirtSize');
    var pantsEl = document.getElementById('scPantsSize');

    if (w <= 0 && h <= 0) {
        shirtEl.textContent = '--';
        pantsEl.textContent = '--';
        return;
    }

    var shirtSize = 'L';
    var pantsSize = '31';

    if (w > 0 && w < 58 || (h > 0 && h < 165 && w <= 60)) {
        shirtSize = 'S';
        pantsSize = '29';
    } else if (w >= 58 && w <= 65 || (h >= 165 && h <= 170 && w <= 66)) {
        shirtSize = 'M';
        pantsSize = '30';
    } else if (w > 65 && w <= 72 || (h > 170 && h <= 175 && w <= 73)) {
        shirtSize = 'L';
        pantsSize = '31 - 32';
    } else if (w > 72 && w <= 80 || (h > 175 && h <= 180 && w <= 82)) {
        shirtSize = 'XL';
        pantsSize = '33';
    } else if (w > 80 || h > 180) {
        shirtSize = 'XXL';
        pantsSize = '34';
    }

    window._lastConsultShirtSize = shirtSize;
    shirtEl.textContent = 'Size ' + shirtSize;
    pantsEl.textContent = 'Size ' + pantsSize;
}

function savePosSizeConsultLog() {
    var h = parseFloat(document.getElementById('scHeight').value) || 0;
    var w = parseFloat(document.getElementById('scWeight').value) || 0;
    var statusEl = document.getElementById('scSaveStatus');
    if (h < 100 || h > 230 || w < 30 || w > 200) {
        statusEl.style.color = 'var(--negative)';
        statusEl.textContent = 'Vui lòng nhập chiều cao (100–230 cm) và cân nặng (30–200 kg) hợp lệ trước khi lưu.';
        return;
    }
    calcSizeConsult();
    var cid = parseInt((document.getElementById('idKHPost') && document.getElementById('idKHPost').value) || '0', 10) || 0;
    var sizeCode = window._lastConsultShirtSize || 'L';
    var firstPid = (cart && cart.length > 0 && cart[0].id) ? cart[0].id : 0;
    var params = new URLSearchParams();
    params.set('action', 'addSizeConsultation');
    params.set('customerId', String(cid));
    params.set('productId', String(firstPid));
    params.set('heightCm', String(h));
    params.set('weightKg', String(w));
    params.set('sizeCode', sizeCode);

    statusEl.style.color = 'var(--muted)';
    statusEl.textContent = 'Đang lưu nhật ký tư vấn Size...';
    fetch('${pageContext.request.contextPath}/customers', {
        method: 'POST',
        headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
        },
        body: params.toString()
    })
    .then(function(r) { return r.json(); })
    .then(function(data) {
        if (data && (data.ok || data.success)) {
            statusEl.style.color = 'var(--positive)';
            statusEl.textContent = (data.message || 'Đã lưu nhật ký tư vấn Size') + ' (Size ' + sizeCode + ').';
        } else {
            statusEl.style.color = 'var(--negative)';
            statusEl.textContent = (data && data.message) ? data.message : 'Không thể lưu nhật ký tư vấn Size.';
        }
    })
    .catch(function() {
        statusEl.style.color = 'var(--negative)';
        statusEl.textContent = 'Lỗi kết nối khi lưu nhật ký tư vấn Size.';
    });
}
</script>
</body>
</html>
