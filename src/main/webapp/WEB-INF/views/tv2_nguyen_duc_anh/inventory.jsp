<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Quản Lý Tồn Kho & Nhật Ký — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="inventory" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${not empty param.notice}">
        <div class="alert ${param.msg == 'ok' ? 'alert-success' : 'alert-danger'}"><c:out value="${param.notice}"/></div>
    </c:if>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Tồn Kho &amp; Xuất Nhập</h1>
            <p class="page-subtitle">Theo dõi tồn kho theo biến thể, nhập kho bổ sung, xuất kho điều chuyển/hủy lỗi, cảnh báo sắp hết (${lowStockCount}) &amp; xuất Excel</p>
        </div>
        <div class="action-buttons">
            <button type="button" class="btn btn-primary btn-sm" onclick="openQuickInvModal('restock')">+ Nhập kho</button>
            <button type="button" class="btn btn-outline btn-sm" style="border-color:var(--negative); color:var(--negative);" onclick="openQuickInvModal('exportDamage')">&minus; Xuất kho</button>
            <a href="${pageContext.request.contextPath}/inventory?action=exportExcel&warehouseId=${selectedWarehouseId}&productId=${selectedProductId}&keyword=${fn:escapeXml(keyword)}" class="btn btn-outline btn-sm">Xuất Excel tồn kho</a>
            <a href="${pageContext.request.contextPath}/warehouses" class="btn btn-outline btn-sm">Danh sách kho</a>
            <a href="${pageContext.request.contextPath}/procurement" class="btn btn-outline btn-sm">Nhập hàng NCC</a>
        </div>
    </div>

    <%-- 4 CHỈ SỐ TỔNG QUAN KHO HÀNG (NHẬP / XUẤT / TỒN / CẢNH BÁO) --%>
    <div class="kpi-grid" style="margin-bottom:18px;">
        <div class="kpi-card">
            <span class="kpi-label">Tổng tồn khả dụng</span>
            <span class="kpi-metric tabular"><fmt:formatNumber value="${not empty invStats.total_available ? invStats.total_available : 0}" pattern="#,##0"/></span>
            <span class="kpi-trend">Tổng tồn thực tế: <strong class="tabular"><fmt:formatNumber value="${not empty invStats.total_stock ? invStats.total_stock : 0}" pattern="#,##0"/></strong> SP</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Tổng SL đã nhập kho</span>
            <span class="kpi-metric tabular" style="color:var(--positive);">+<fmt:formatNumber value="${not empty invStats.total_imported ? invStats.total_imported : 0}" pattern="#,##0"/></span>
            <span class="kpi-trend">RESTOCK &middot; TRANSFER_IN &middot; RETURN</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Tổng SL đã xuất kho</span>
            <span class="kpi-metric tabular" style="color:var(--negative);">-<fmt:formatNumber value="${not empty invStats.total_exported ? invStats.total_exported : 0}" pattern="#,##0"/></span>
            <span class="kpi-trend">SALE &middot; TRANSFER_OUT &middot; DAMAGE</span>
        </div>
        <div class="kpi-card">
            <span class="kpi-label">Biến thể sắp hết hàng</span>
            <span class="kpi-metric tabular" style="color:${lowStockCount > 0 ? 'var(--warning)' : 'var(--positive)'};">${lowStockCount}</span>
            <span class="kpi-trend"><a href="${pageContext.request.contextPath}/inventory?tab=alerts" style="color:inherit; text-decoration:underline;">Xem danh sách cảnh báo &rarr;</a></span>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/inventory?tab=stock" class="duna-tab ${activeInvTab == 'stock' ? 'active' : ''}">Tồn kho chi tiết</a>
        <a href="${pageContext.request.contextPath}/inventory?tab=alerts" class="duna-tab ${activeInvTab == 'alerts' ? 'active' : ''}">Cảnh báo sắp hết (${lowStockCount})</a>
        <a href="${pageContext.request.contextPath}/inventory?tab=logs" class="duna-tab ${activeInvTab == 'logs' ? 'active' : ''}">Nhật ký xuất nhập</a>
        <a href="${pageContext.request.contextPath}/inventory?tab=sync" class="duna-tab ${activeInvTab == 'sync' ? 'active' : ''}">Tổng hợp &amp; Đồng bộ SP cha</a>
    </div>

    <%-- THANH LỌC THEO TỪNG TAB --%>
    <c:if test="${activeInvTab != 'alerts'}">
        <div class="toolbar-section">
            <c:choose>
                <c:when test="${activeInvTab == 'sync'}">
                    <div style="display:flex; justify-content:space-between; align-items:center; width:100%; flex-wrap:wrap; gap:10px;">
                        <span style="font-size:13px; color:var(--muted);">Tổng hợp số lượng tồn kho của từng Sản phẩm cha cộng từ toàn bộ biến thể Màu/Size.</span>
                        <form method="post" action="${pageContext.request.contextPath}/inventory" style="margin:0;">
                            <input type="hidden" name="action" value="syncParentStock">
                            <input type="hidden" name="productId" value="0">
                            <button type="submit" class="btn btn-primary btn-sm">Đồng bộ tất cả sản phẩm</button>
                        </form>
                    </div>
                </c:when>
                <c:when test="${activeInvTab == 'logs'}">
                    <form method="get" action="${pageContext.request.contextPath}/inventory" class="filter-form" style="width:100%;">
                        <input type="hidden" name="tab" value="logs">
                        <div class="search-box-wrap">
                            <input type="text" name="keyword" class="search-box" placeholder="Tìm theo SKU hoặc tên sản phẩm..." value="<c:out value='${keyword}'/>">
                        </div>
                        <select name="changeType" class="form-control" style="max-width:200px;">
                            <option value="">Tất cả loại biến động</option>
                            <option value="SALE" ${selectedChangeType == 'SALE' ? 'selected' : ''}>Bán hàng (SALE)</option>
                            <option value="RESTOCK" ${selectedChangeType == 'RESTOCK' ? 'selected' : ''}>Nhập kho (RESTOCK)</option>
                            <option value="RETURN" ${selectedChangeType == 'RETURN' ? 'selected' : ''}>Hoàn trả (RETURN)</option>
                            <option value="ADJUSTMENT" ${selectedChangeType == 'ADJUSTMENT' ? 'selected' : ''}>Kiểm kê (ADJUSTMENT)</option>
                            <option value="DAMAGE" ${selectedChangeType == 'DAMAGE' ? 'selected' : ''}>Hàng lỗi / mẫu (DAMAGE)</option>
                            <option value="TRANSFER_IN" ${selectedChangeType == 'TRANSFER_IN' ? 'selected' : ''}>Chuyển đến (TRANSFER_IN)</option>
                            <option value="TRANSFER_OUT" ${selectedChangeType == 'TRANSFER_OUT' ? 'selected' : ''}>Chuyển đi (TRANSFER_OUT)</option>
                        </select>
                        <input type="date" name="fromDate" class="form-control" style="max-width:155px;" value="<c:out value='${fromDate}'/>" title="Từ ngày">
                        <input type="date" name="toDate" class="form-control" style="max-width:155px;" value="<c:out value='${toDate}'/>" title="Đến ngày">
                        <button type="submit" class="btn btn-primary btn-sm">Lọc nhật ký</button>
                        <a href="${pageContext.request.contextPath}/inventory?tab=logs" class="btn btn-outline btn-sm">Làm mới</a>
                        <button type="button" class="btn btn-primary btn-sm" onclick="openQuickInvModal('restock')">+ Nhập kho</button>
                        <button type="button" class="btn btn-outline btn-sm" style="border-color:var(--negative); color:var(--negative);" onclick="openQuickInvModal('exportDamage')">&minus; Xuất kho</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <form method="get" action="${pageContext.request.contextPath}/inventory" class="filter-form" style="width:100%;">
                        <input type="hidden" name="tab" value="stock">
                        <select name="warehouseId" class="form-control" style="max-width:200px;">
                            <option value="0">Tất cả kho hàng</option>
                            <c:forEach items="${warehouses}" var="wh">
                                <option value="${wh.warehouse_id}" ${selectedWarehouseId == wh.warehouse_id ? 'selected' : ''}>${wh.warehouse_name}</option>
                            </c:forEach>
                        </select>
                        <select name="productId" class="form-control" style="max-width:230px;">
                            <option value="0">Tất cả sản phẩm</option>
                            <c:forEach items="${productsList}" var="pr">
                                <option value="${pr.product_id}" ${selectedProductId == pr.product_id ? 'selected' : ''}>${pr.product_code} — ${pr.product_name}</option>
                            </c:forEach>
                        </select>
                        <div class="search-box-wrap">
                            <input type="text" name="keyword" class="search-box" placeholder="Tra cứu theo SKU, Barcode hoặc Tên sản phẩm..." value="<c:out value='${keyword}'/>">
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Tra cứu</button>
                        <a href="${pageContext.request.contextPath}/inventory?tab=stock" class="btn btn-outline btn-sm">Làm mới</a>
                    </form>
                </c:otherwise>
            </c:choose>
        </div>
    </c:if>

    <%-- BẢNG DỮ LIỆU CHUYÊN BIỆT --%>
    <div class="table-wrap">
        <c:choose>
            <%-- TAB: TỒN KHO CHI TIẾT & CẢNH BÁO SẮP HẾT --%>
            <c:when test="${activeInvTab == 'stock' || activeInvTab == 'alerts'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:46px; text-align:center;">STT</th>
                        <th>Sản phẩm &amp; Kho</th>
                        <th>SKU / Màu / Size</th>
                        <th style="width:88px; text-align:right;">Tồn thực</th>
                        <th style="width:86px; text-align:right;">Giữ chỗ</th>
                        <th style="width:88px; text-align:right;">Khả dụng</th>
                        <th style="width:82px; text-align:right;">Ngưỡng</th>
                        <th style="width:196px; text-align:center;">Thao tác kho</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td>
                                <div style="font-weight:600;"><c:out value="${r.product_name}"/></div>
                                <div style="font-size:12px; color:var(--muted);"><span class="font-mono"><c:out value="${r.product_code}"/></span> &middot; <c:out value="${r.warehouse_name}"/></div>
                            </td>
                            <td>
                                <div class="font-mono" style="font-weight:600;"><c:out value="${r.sku}"/></div>
                                <div style="font-size:12px; color:var(--muted);"><c:out value="${r.color_name}"/> &middot; Size <strong><c:out value="${r.size_code}"/></strong></div>
                            </td>
                            <td class="text-right tabular font-bold" style="color:${r.stock_quantity <= r.low_stock_threshold ? 'var(--negative)' : 'var(--text-primary)'};">${r.stock_quantity}</td>
                            <td class="text-right tabular" style="color:var(--warning);">${r.reserved_quantity}</td>
                            <td class="text-right tabular font-bold">${r.stock_quantity - r.reserved_quantity}</td>
                            <td class="text-right tabular" style="color:var(--muted);">${r.low_stock_threshold}</td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:3px; align-items:center;">
                                    <button type="button" class="btn-icon-sm btn-icon-accent" title="Nhập bổ sung (RESTOCK)"
                                            data-vid="${r.variant_id}" data-wh="${r.warehouse_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            data-stock="${r.stock_quantity}" data-tab="${activeInvTab}"
                                            onclick="openInvActionModal('restock', this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg>
                                    </button>
                                    <button type="button" class="btn-icon-sm" title="Xuất kho hàng lỗi / hàng mẫu (DAMAGE)"
                                            data-vid="${r.variant_id}" data-wh="${r.warehouse_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            data-stock="${r.stock_quantity}" data-tab="${activeInvTab}"
                                            onclick="openInvActionModal('exportDamage', this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><line x1="5" y1="12" x2="19" y2="12"/></svg>
                                    </button>
                                    <button type="button" class="btn-icon-sm" title="Kiểm kê điều chỉnh tồn thực tế"
                                            data-vid="${r.variant_id}" data-wh="${r.warehouse_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            data-stock="${r.stock_quantity}" data-tab="${activeInvTab}"
                                            onclick="openInvActionModal('adjustStock', this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
                                    </button>
                                    <button type="button" class="btn-icon-sm" title="Giữ chỗ / Giải phóng giữ chỗ"
                                            data-vid="${r.variant_id}" data-wh="${r.warehouse_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            data-reserved="${r.reserved_quantity}" data-avail="${r.stock_quantity - r.reserved_quantity}" data-tab="${activeInvTab}"
                                            onclick="openReserveModal(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
                                    </button>
                                    <button type="button" class="btn-icon-sm" title="Sửa ngưỡng cảnh báo"
                                            data-vid="${r.variant_id}" data-wh="${r.warehouse_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            data-threshold="${r.low_stock_threshold}" data-tab="${activeInvTab}"
                                            onclick="openThresholdModal(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg>
                                    </button>
                                    <button type="button" class="btn-icon-sm" title="Xem nhật ký biến thể này"
                                            data-vid="${r.variant_id}" data-sku="${fn:escapeXml(r.sku)}"
                                            onclick="openVariantLogsModal(this.dataset.vid, this.dataset.sku)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                                    </button>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:28px;">Không có bản ghi tồn kho nào phù hợp.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB: NHẬT KÝ XUẤT NHẬP TỒN (UC060, UC061) --%>
            <c:when test="${activeInvTab == 'logs'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th style="width:155px;">Thời gian</th>
                        <th>Mã SKU &amp; Sản phẩm</th>
                        <th>Kho</th>
                        <th style="width:130px; text-align:center;">Loại biến động</th>
                        <th style="width:90px; text-align:right;">Số lượng</th>
                        <th>Lý do &amp; Người thực hiện</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td class="font-mono" style="font-size:12px;"><c:out value="${r.created_at}"/></td>
                            <td>
                                <div class="font-mono" style="font-weight:600;"><c:out value="${r.sku}"/></div>
                                <div style="font-size:12px; color:var(--muted);"><c:out value="${r.product_name}"/></div>
                            </td>
                            <td><c:out value="${r.warehouse_name}"/></td>
                            <td class="text-center">
                                <span class="badge ${r.change_type == 'RESTOCK' || r.change_type == 'RETURN' ? 'badge-success' : (r.change_type == 'DAMAGE' || r.change_type == 'SALE' ? 'badge-danger' : 'badge-neutral')}">${r.change_type}</span>
                            </td>
                            <td class="text-right tabular font-bold" style="color:${r.quantity_changed >= 0 ? 'var(--positive)' : 'var(--negative)'};">
                                ${r.quantity_changed > 0 ? '+' : ''}${r.quantity_changed}
                            </td>
                            <td>
                                <div style="font-size:12.5px;">
                                    <c:out value="${r.reason}"/>
                                </div>
                                <div style="font-size:11.5px; color:var(--muted);">Bởi: <c:out value="${r.full_name}"/></div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="7" style="text-align:center;color:var(--muted);padding:28px;">Chưa có nhật ký biến động nào phù hợp bộ lọc.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB: TỔNG HỢP & ĐỒNG BỘ TỒN KHO SẢN PHẨM CHA (UC062) --%>
            <c:when test="${activeInvTab == 'sync'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th style="width:100px;">Mã SP</th>
                        <th>Tên sản phẩm cha</th>
                        <th style="width:110px; text-align:right;">Số biến thể</th>
                        <th style="width:110px; text-align:right;">Tổng tồn thực</th>
                        <th style="width:110px; text-align:right;">Đang giữ chỗ</th>
                        <th style="width:110px; text-align:right;">Tổng khả dụng</th>
                        <th style="width:120px; text-align:center;">Đồng bộ</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td class="font-mono font-bold"><c:out value="${r.product_code}"/></td>
                            <td><strong><c:out value="${r.product_name}"/></strong></td>
                            <td class="text-right tabular">${r.variant_count}</td>
                            <td class="text-right tabular font-bold">${r.total_stock}</td>
                            <td class="text-right tabular" style="color:var(--warning);">${r.total_reserved}</td>
                            <td class="text-right tabular font-bold" style="color:var(--positive);">${r.total_available}</td>
                            <td class="text-center">
                                <form method="post" action="${pageContext.request.contextPath}/inventory" style="display:inline;margin:0;">
                                    <input type="hidden" name="action" value="syncParentStock">
                                    <input type="hidden" name="productId" value="${r.product_id}">
                                    <button type="submit" class="btn btn-outline btn-sm" style="height:28px; padding:0 10px;">Đồng bộ</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:when>

            <c:otherwise>
                <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
            </c:otherwise>
        </c:choose>
    </div>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<%-- MODAL 1: NHẬP KHO / XUẤT HỦY / KIỂM KÊ ĐIỀU CHỈNH (UC055, UC056, UC059) --%>
<div class="modal-bg" id="modalInvAction">
    <div class="modal-box" style="max-width:480px;">
        <button type="button" class="close-btn" onclick="closeInvModal('modalInvAction')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="iaTitle">Thao tác tồn kho</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/inventory" onsubmit="return confirm('Xác nhận cập nhật dữ liệu tồn kho này?');">
            <input type="hidden" name="action" id="iaAction" value="restock">
            <input type="hidden" name="tab" id="iaTab" value="stock">
            <input type="hidden" name="variantId" id="iaVid">
            <input type="hidden" name="warehouseId" id="iaWh">
            <div class="modal-body">
                <c:if test="${not empty invVariantOptions}">
                    <div style="margin-bottom:10px;">
                        <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Chọn biến thể sản phẩm thao tác</label>
                        <select id="iaVarSelect" class="form-control" onchange="switchInvActionVariant(this)">
                            <c:forEach items="${invVariantOptions}" var="r">
                                <option value="${r.variant_id}-${r.warehouse_id}"
                                        data-tab="${activeInvTab}"
                                        data-vid="${r.variant_id}"
                                        data-wh="${r.warehouse_id}"
                                        data-sku="${fn:escapeXml(r.sku)}"
                                        data-stock="${r.stock_quantity}">
                                    <c:out value="${r.sku}"/> — <c:out value="${r.product_name}"/> (Tồn: ${r.stock_quantity})
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                </c:if>
                <p style="font-size:13px; color:var(--muted); margin-top:0;">Biến thể SKU: <strong id="iaSku" class="font-mono" style="color:var(--text-primary);"></strong> (Tồn hiện tại: <strong id="iaCurStock"></strong>)</p>
                <div class="form-grid">
                    <div class="full" id="iaQtyWrap">
                        <label id="iaQtyLabel">Số lượng nhập thêm</label>
                        <input type="number" name="qty" id="iaQty" class="form-control" value="10" min="1">
                    </div>
                    <div class="full" id="iaNewQtyWrap" style="display:none;">
                        <label>Số lượng tồn thực tế sau kiểm kê</label>
                        <input type="number" name="newQty" id="iaNewQty" class="form-control" value="0" min="0">
                    </div>
                    <div class="full" id="iaTypeWrap" style="display:none;">
                        <label>Loại phiếu xuất kho</label>
                        <select name="changeType" id="iaChangeType" class="form-control">
                            <option value="TRANSFER_OUT">Xuất kho điều chuyển / cửa hàng / hàng mẫu (TRANSFER_OUT)</option>
                            <option value="DAMAGE">Xuất hủy hàng lỗi / hư hỏng (DAMAGE)</option>
                        </select>
                    </div>
                    <div class="full">
                        <label>Lý do / Ghi chú nhật ký</label>
                        <input type="text" name="reason" id="iaReason" class="form-control" required placeholder="Nhập lý do...">
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeInvModal('modalInvAction')">Hủy</button>
                <button type="submit" class="btn btn-primary">Xác nhận lưu</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 2: GIỮ CHỖ / GIẢI PHÓNG GIỮ CHỖ (UC057, UC058) --%>
<div class="modal-bg" id="modalInvReserve">
    <div class="modal-box" style="max-width:460px;">
        <button type="button" class="close-btn" onclick="closeInvModal('modalInvReserve')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Quản lý giữ chỗ tồn kho (Reserved)</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/inventory" onsubmit="return confirm('Xác nhận cập nhật trạng thái giữ chỗ tồn kho?');">
            <input type="hidden" name="tab" id="irTab" value="stock">
            <input type="hidden" name="variantId" id="irVid">
            <input type="hidden" name="warehouseId" id="irWh">
            <div class="modal-body">
                <c:if test="${(activeInvTab == 'stock' || activeInvTab == 'alerts') && not empty rows}">
                    <div style="margin-bottom:10px;">
                        <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Chọn nhanh biến thể giữ chỗ</label>
                        <select id="irVarSelect" class="form-control" onchange="switchInvReserveVariant(this)">
                            <c:forEach items="${rows}" var="r">
                                <option value="${r.variant_id}-${r.warehouse_id}"
                                        data-tab="${activeInvTab}"
                                        data-vid="${r.variant_id}"
                                        data-wh="${r.warehouse_id}"
                                        data-sku="${fn:escapeXml(r.sku)}"
                                        data-reserved="${r.reserved_quantity}"
                                        data-avail="${r.available_qty}">
                                    <c:out value="${r.sku}"/> — <c:out value="${r.product_name}"/> (Khả dụng: ${r.available_qty})
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                </c:if>
                <p style="font-size:13px; color:var(--muted); margin-top:0;">SKU: <strong id="irSku" class="font-mono" style="color:var(--text-primary);"></strong> &middot; Đang giữ: <strong id="irCurRes"></strong> &middot; Khả dụng: <strong id="irAvail"></strong></p>
                <div class="form-grid">
                    <div class="full">
                        <label>Hành động</label>
                        <select name="action" class="form-control">
                            <option value="reserveStock">Giữ chỗ thêm cho đơn đặt online</option>
                            <option value="releaseStock">Giải phóng giữ chỗ (khi hủy đơn)</option>
                        </select>
                    </div>
                    <div class="full">
                        <label>Số lượng</label>
                        <input type="number" name="qty" class="form-control" value="1" min="1" required>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeInvModal('modalInvReserve')">Hủy</button>
                <button type="submit" class="btn btn-primary">Cập nhật giữ chỗ</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 3: NGƯỠNG CẢNH BÁO HẾT HÀNG (UC054) --%>
<div class="modal-bg" id="modalInvThreshold">
    <div class="modal-box" style="max-width:420px;">
        <button type="button" class="close-btn" onclick="closeInvModal('modalInvThreshold')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật ngưỡng cảnh báo</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/inventory" onsubmit="return confirm('Xác nhận lưu ngưỡng cảnh báo tồn kho mới?');">
            <input type="hidden" name="action" value="updateThreshold">
            <input type="hidden" name="tab" id="itTab" value="stock">
            <input type="hidden" name="variantId" id="itVid">
            <input type="hidden" name="warehouseId" id="itWh">
            <div class="modal-body">
                <c:if test="${(activeInvTab == 'stock' || activeInvTab == 'alerts') && not empty rows}">
                    <div style="margin-bottom:10px;">
                        <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Chọn nhanh biến thể cấu hình ngưỡng</label>
                        <select id="itVarSelect" class="form-control" onchange="switchInvThresholdVariant(this)">
                            <c:forEach items="${rows}" var="r">
                                <option value="${r.variant_id}-${r.warehouse_id}"
                                        data-tab="${activeInvTab}"
                                        data-vid="${r.variant_id}"
                                        data-wh="${r.warehouse_id}"
                                        data-sku="${fn:escapeXml(r.sku)}"
                                        data-threshold="${r.low_stock_threshold}">
                                    <c:out value="${r.sku}"/> — <c:out value="${r.product_name}"/> (Ngưỡng: ${r.low_stock_threshold})
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                </c:if>
                <p style="font-size:13px; color:var(--muted); margin-top:0;">SKU: <strong id="itSku" class="font-mono" style="color:var(--text-primary);"></strong></p>
                <label>Ngưỡng tồn kho tối thiểu (SP)</label>
                <input type="number" name="threshold" id="itThreshold" class="form-control" min="0" required>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeInvModal('modalInvThreshold')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu ngưỡng</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 4: XEM NHẬT KÝ CỦA 1 BIẾN THỂ (UC060) --%>
<div class="modal-bg" id="modalVarLogs">
    <div class="modal-box wide" style="max-width:760px;">
        <button type="button" class="close-btn" onclick="closeInvModal('modalVarLogs')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="vlTitle">Nhật ký biến thể</h3></div>
        <div class="modal-body">
            <div class="table-wrap">
                <table class="styled-table">
                    <thead>
                    <tr>
                        <th>Thời gian</th>
                        <th>Kho</th>
                        <th>Loại</th>
                        <th style="text-align:right;">SL</th>
                        <th>Lý do</th>
                        <th>Người thực hiện</th>
                    </tr>
                    </thead>
                    <tbody id="vlBody"></tbody>
                </table>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-outline" onclick="closeInvModal('modalVarLogs')">Đóng</button>
        </div>
    </div>
</div>

<script>
function openInvModal(id) { var el = document.getElementById(id); if (el) el.classList.add('open'); }
function closeInvModal(id) { var el = document.getElementById(id); if (el) el.classList.remove('open'); }
document.querySelectorAll('.modal-bg').forEach(function(el) {
    el.addEventListener('click', function(e) { if (e.target === el) el.classList.remove('open'); });
});

function openQuickInvModal(mode) {
    var sel = document.getElementById('iaVarSelect');
    if (sel && sel.options.length > 0) {
        var opt = sel.options[sel.selectedIndex >= 0 ? sel.selectedIndex : 0];
        openInvActionModal(mode, opt);
        return;
    }
    var selSelector = mode === 'restock' ? "button[onclick*=\"openInvActionModal('restock'\"]"
        : (mode === 'exportDamage' ? "button[onclick*=\"openInvActionModal('exportDamage'\"]"
        : "button[onclick*=\"openInvActionModal('adjustStock'\"]");
    var fallbackBtn = document.querySelector(selSelector);
    if (fallbackBtn) {
        openInvActionModal(mode, fallbackBtn);
    } else {
        alert('Chưa có biến thể nào trong kho để thao tác. Vui lòng tạo biến thể trước.');
    }
}

function openInvActionModal(mode, btn) {
    var d = btn.dataset;
    document.getElementById('iaAction').value = mode;
    document.getElementById('iaTab').value = d.tab || '${activeInvTab}' || 'stock';
    document.getElementById('iaVid').value = d.vid;
    document.getElementById('iaWh').value = d.wh;
    var iaSel = document.getElementById('iaVarSelect');
    if (iaSel && d.vid && d.wh) {
        iaSel.value = d.vid + '-' + d.wh;
        if (window.dunaSyncSelect2) window.dunaSyncSelect2(iaSel);
    }
    document.getElementById('iaSku').textContent = d.sku || '';
    document.getElementById('iaCurStock').textContent = d.stock || '0';
    document.getElementById('iaQtyWrap').style.display = mode === 'adjustStock' ? 'none' : 'block';
    document.getElementById('iaNewQtyWrap').style.display = mode === 'adjustStock' ? 'block' : 'none';
    document.getElementById('iaTypeWrap').style.display = mode === 'exportDamage' ? 'block' : 'none';
    if (mode === 'restock') {
        document.getElementById('iaTitle').textContent = 'Nhập kho sản phẩm (RESTOCK)';
        document.getElementById('iaQtyLabel').textContent = 'Số lượng nhập kho';
        document.getElementById('iaQty').value = 10;
        document.getElementById('iaReason').value = 'Nhập kho bổ sung từ xưởng may DUNA';
    } else if (mode === 'exportDamage') {
        document.getElementById('iaTitle').textContent = 'Xuất kho sản phẩm (XUẤT KHO)';
        document.getElementById('iaQtyLabel').textContent = 'Số lượng xuất kho';
        document.getElementById('iaQty').value = 1;
        var ctSel = document.getElementById('iaChangeType');
        if (ctSel) ctSel.value = 'TRANSFER_OUT';
        document.getElementById('iaReason').value = 'Xuất kho điều chuyển / giao cửa hàng';
    } else {
        document.getElementById('iaTitle').textContent = 'Kiểm kê & điều chỉnh tồn thực tế';
        document.getElementById('iaNewQty').value = d.stock || '0';
        document.getElementById('iaReason').value = 'Kiểm kê định kỳ điều chỉnh chênh lệch';
    }
    openInvModal('modalInvAction');
}
function switchInvActionVariant(sel) {
    if (!sel || sel.getAttribute('data-duna-s2-sync') === '1' || sel.selectedIndex < 0) return;
    openInvActionModal(document.getElementById('iaAction').value || 'restock', sel.options[sel.selectedIndex]);
}

function openReserveModal(btn) {
    var d = btn.dataset;
    document.getElementById('irTab').value = d.tab || 'stock';
    document.getElementById('irVid').value = d.vid;
    document.getElementById('irWh').value = d.wh;
    var irSel = document.getElementById('irVarSelect');
    if (irSel && d.vid && d.wh) {
        irSel.value = d.vid + '-' + d.wh;
        if (window.dunaSyncSelect2) window.dunaSyncSelect2(irSel);
    }
    document.getElementById('irSku').textContent = d.sku || '';
    document.getElementById('irCurRes').textContent = d.reserved || '0';
    document.getElementById('irAvail').textContent = d.avail || '0';
    openInvModal('modalInvReserve');
}
function switchInvReserveVariant(sel) {
    if (!sel || sel.getAttribute('data-duna-s2-sync') === '1' || sel.selectedIndex < 0) return;
    openReserveModal(sel.options[sel.selectedIndex]);
}

function openThresholdModal(btn) {
    var d = btn.dataset;
    document.getElementById('itTab').value = d.tab || 'stock';
    document.getElementById('itVid').value = d.vid;
    document.getElementById('itWh').value = d.wh;
    var itSel = document.getElementById('itVarSelect');
    if (itSel && d.vid && d.wh) {
        itSel.value = d.vid + '-' + d.wh;
        if (window.dunaSyncSelect2) window.dunaSyncSelect2(itSel);
    }
    document.getElementById('itSku').textContent = d.sku || '';
    document.getElementById('itThreshold').value = d.threshold || '5';
    openInvModal('modalInvThreshold');
}
function switchInvThresholdVariant(sel) {
    if (!sel || sel.getAttribute('data-duna-s2-sync') === '1' || sel.selectedIndex < 0) return;
    openThresholdModal(sel.options[sel.selectedIndex]);
}

function openVariantLogsModal(vid, sku) {
    document.getElementById('vlTitle').textContent = 'Nhật ký xuất nhập biến thể: ' + sku;
    var tb = document.getElementById('vlBody');
    tb.innerHTML = '<tr><td colspan="6" style="text-align:center;color:var(--muted);padding:18px;">Đang tải nhật ký...</td></tr>';
    openInvModal('modalVarLogs');
    fetch('${pageContext.request.contextPath}/inventory?action=variantLogs&variantId=' + vid)
        .then(function(r) { return r.json(); })
        .then(function(res) {
            var rows = (res && res.data) ? res.data : [];
            if (!rows.length) {
                tb.innerHTML = '<tr><td colspan="6" style="text-align:center;color:var(--muted);padding:18px;">Biến thể này chưa có lịch sử biến động.</td></tr>';
                return;
            }
            tb.innerHTML = rows.map(function(l) {
                var q = Number(l.quantity_changed || 0);
                return '<tr>'
                    + '<td class="font-mono" style="font-size:12px;">' + (l.created_at || '') + '</td>'
                    + '<td>' + (l.warehouse_name || '') + '</td>'
                    + '<td><span class="badge badge-neutral">' + (l.change_type || '') + '</span></td>'
                    + '<td class="text-right tabular font-bold" style="color:' + (q >= 0 ? 'var(--positive)' : 'var(--negative)') + ';">' + (q > 0 ? '+' : '') + q + '</td>'
                    + '<td>' + (l.reason || '') + '</td>'
                    + '<td>' + (l.full_name || 'Hệ thống') + '</td>'
                    + '</tr>';
            }).join('');
        });
}
document.addEventListener('DOMContentLoaded', function() {
    try {
        var sp = new URLSearchParams(window.location.search);
        var openMode = sp.get('open');
        if (!openMode) return;
        sp.delete('open');
        var cleanUrl = window.location.pathname + (sp.toString() ? '?' + sp.toString() : '');
        window.history.replaceState({}, '', cleanUrl);
        if (openMode === 'restock') {
            openQuickInvModal('restock');
        } else if (openMode === 'damage') {
            openQuickInvModal('exportDamage');
        } else if (openMode === 'adjust') {
            var b3 = document.querySelector('button[onclick*="openInvActionModal(\'adjustStock\'"]');
            if (b3) openInvActionModal('adjustStock', b3);
        } else if (openMode === 'reserve') {
            var b4 = document.querySelector('button[onclick*="openReserveModal"]');
            if (b4) openReserveModal(b4);
        } else if (openMode === 'threshold') {
            var b5 = document.querySelector('button[onclick*="openThresholdModal"]');
            if (b5) openThresholdModal(b5);
        }
    } catch (e) {}
});
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
