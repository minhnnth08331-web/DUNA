<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Nhà Cung Cấp & Nhập Hàng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="procurement" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <c:if test="${not empty param.notice}">
        <div class="alert ${param.msg == 'ok' ? 'alert-success' : 'alert-danger'}"><c:out value="${param.notice}"/></div>
    </c:if>

    <div class="page-header">
        <div>
            <h1 class="page-title">Nhà Cung Cấp &amp; Nhập Hàng</h1>
            <p class="page-subtitle">Quản lý danh sách xưởng may đối tác, đơn đặt hàng nhập (PO), nhập kho theo PO &amp; lịch sử kiểm kê</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/inventory?tab=stock" class="btn btn-outline btn-sm">Quay lại Tồn kho</a>
            <a href="${pageContext.request.contextPath}/inventory?tab=logs" class="btn btn-primary btn-sm">Nhật ký xuất nhập</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/procurement?uc=UC082" class="duna-tab ${activeUc == 'UC082' ? 'active' : ''}">Danh sách Nhà cung cấp</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC086" class="duna-tab ${activeUc == 'UC086' ? 'active' : ''}">Đơn đặt hàng nhập (PO)</a>
        <a href="${pageContext.request.contextPath}/procurement?uc=UC091" class="duna-tab ${activeUc == 'UC091' ? 'active' : ''}">Lịch sử kiểm kê kho</a>
    </div>

    <c:choose>
        <%-- TAB UC082: NHÀ CUNG CẤP & XƯỞNG MAY --%>
        <c:when test="${activeUc == 'UC082'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Thêm xưởng may / Nhà cung cấp mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/procurement" class="duna-form-grid">
                    <input type="hidden" name="action" value="createSupplier">
                    <div class="duna-field">
                        <label class="form-label">Mã NCC *</label>
                        <input type="text" name="supplierCode" class="form-control" placeholder="VD: NCC-HN03" required>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tên xưởng may / Nhà cung cấp *</label>
                        <input type="text" name="supplierName" class="form-control" placeholder="Tên xưởng may đối tác..." required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Người liên hệ</label>
                        <input type="text" name="contactPerson" class="form-control" placeholder="Họ tên đại diện">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số điện thoại</label>
                        <input type="text" name="phone" class="form-control" placeholder="09xxxxxxxx">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Email</label>
                        <input type="email" name="email" class="form-control" placeholder="lienhe@xuongmay.vn">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Điều khoản thanh toán</label>
                        <input type="text" name="paymentTerms" class="form-control" value="Công nợ 30 ngày">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">&nbsp;</label>
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm nhà cung cấp</button>
                    </div>
                </form>
            </div>

            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/procurement" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC082">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm theo mã hoặc tên nhà cung cấp..." value="<c:out value='${keyword}'/>">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
                    <a href="${pageContext.request.contextPath}/procurement?uc=UC082" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>

            <div class="table-wrap">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:46px; text-align:center;">STT</th>
                        <th style="width:110px;">Mã NCC</th>
                        <th>Tên xưởng may / Nhà cung cấp</th>
                        <th>Người liên hệ</th>
                        <th>Số điện thoại</th>
                        <th>Email</th>
                        <th>Điều khoản TT</th>
                        <th style="width:120px; text-align:center;">Trạng thái</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td class="font-mono font-bold"><c:out value="${r.supplier_code}"/></td>
                            <td><strong><c:out value="${r.supplier_name}"/></strong></td>
                            <td><c:out value="${r.contact_person}"/></td>
                            <td class="tabular"><c:out value="${r.phone}"/></td>
                            <td><c:out value="${r.email}"/></td>
                            <td><c:out value="${r.payment_terms}"/></td>
                            <td class="text-center">
                                <span class="badge ${r.is_active ? 'badge-success' : 'badge-neutral'}">${r.is_active ? 'Đang hợp tác' : 'Tạm ngưng'}</span>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:24px;">Chưa có nhà cung cấp nào phù hợp.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:when>

        <%-- TAB UC086: ĐƠN ĐẶT HÀNG NHẬP KHO (PO) --%>
        <c:when test="${activeUc == 'UC086'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Tạo đơn đặt hàng nhập kho (PO)</h3>
                <form method="post" action="${pageContext.request.contextPath}/procurement" class="duna-form-grid">
                    <input type="hidden" name="action" value="createPO">
                    <div class="duna-field">
                        <label class="form-label">Mã đơn PO *</label>
                        <input type="text" name="poCode" class="form-control" placeholder="Để trống tự sinh mã PO-...">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Nhà cung cấp *</label>
                        <select name="supplierId" class="form-control" required>
                            <c:forEach items="${suppliers}" var="sup">
                                <option value="${sup.supplier_id}"><c:out value="${sup.supplier_code}"/> — <c:out value="${sup.supplier_name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Kho nhận hàng *</label>
                        <select name="warehouseId" class="form-control" required>
                            <c:forEach items="${warehouses}" var="wh">
                                <option value="${wh.warehouse_id}"><c:out value="${wh.warehouse_name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Biến thể sản phẩm đặt nhập *</label>
                        <select name="variantId" class="form-control" required>
                            <c:forEach items="${variants}" var="v">
                                <option value="${v.variant_id}"><c:out value="${v.sku}"/> — <c:out value="${v.product_name}"/> (Tồn: ${v.stock_quantity})</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số lượng đặt *</label>
                        <input type="number" name="quantity" class="form-control" value="30" min="1" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Đơn giá nhập (VNĐ) *</label>
                        <input type="number" name="unitCost" class="form-control" value="180000" min="1000" step="1000" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Ngày dự kiến nhận</label>
                        <input type="date" name="expectedDate" class="form-control" value="2026-12-30">
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Ghi chú đơn nhập</label>
                        <input type="text" name="note" class="form-control" placeholder="VD: Nhập bổ sung lô áo polo vụ mới">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">&nbsp;</label>
                        <button type="submit" class="btn btn-primary btn-sm">+ Tạo đơn nhập PO</button>
                    </div>
                </form>
            </div>

            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/procurement" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC086">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm theo mã đơn PO..." value="<c:out value='${keyword}'/>">
                    </div>
                    <select name="status" class="form-control" style="max-width:190px;">
                        <option value="">Tất cả trạng thái</option>
                        <option value="DRAFT" ${status == 'DRAFT' ? 'selected' : ''}>Nháp (DRAFT)</option>
                        <option value="CONFIRMED" ${status == 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận (CONFIRMED)</option>
                        <option value="PARTIAL" ${status == 'PARTIAL' ? 'selected' : ''}>Nhận một phần (PARTIAL)</option>
                        <option value="RECEIVED" ${status == 'RECEIVED' ? 'selected' : ''}>Đã nhập kho (RECEIVED)</option>
                        <option value="CANCELLED" ${status == 'CANCELLED' ? 'selected' : ''}>Đã hủy (CANCELLED)</option>
                    </select>
                    <button type="submit" class="btn btn-primary btn-sm">Lọc đơn PO</button>
                    <a href="${pageContext.request.contextPath}/procurement?uc=UC086" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>

            <div class="table-wrap">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:46px; text-align:center;">STT</th>
                        <th>Mã PO</th>
                        <th>Nhà cung cấp &amp; Kho nhận</th>
                        <th>Biến thể / Số lượng</th>
                        <th style="text-align:right;">Tổng tiền nhập</th>
                        <th>Ngày dự kiến</th>
                        <th style="text-align:center;">Trạng thái</th>
                        <th style="width:170px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td>
                                <div class="font-mono font-bold"><c:out value="${r.po_code}"/></div>
                                <c:if test="${not empty r.note}">
                                    <div style="font-size:11.5px; color:var(--muted);"><c:out value="${r.note}"/></div>
                                </c:if>
                            </td>
                            <td>
                                <div style="font-weight:600;"><c:out value="${r.supplier_name}"/></div>
                                <div style="font-size:12px; color:var(--muted);"><c:out value="${r.warehouse_name}"/></div>
                            </td>
                            <td>
                                <div class="font-mono" style="font-size:12.5px;"><c:out value="${not empty r.sku ? r.sku : '—'}"/></div>
                                <div style="font-size:12px; color:var(--muted);">Đặt: <strong class="tabular">${r.quantity}</strong> &middot; Đã nhận: <strong class="tabular">${r.received_quantity}</strong></div>
                            </td>
                            <td class="text-right tabular font-bold"><fmt:formatNumber value="${r.total_amount}" pattern="#,##0"/> đ</td>
                            <td class="font-mono" style="font-size:12.5px;"><c:out value="${r.expected_date}"/></td>
                            <td class="text-center">
                                <span class="badge ${r.status == 'RECEIVED' ? 'badge-success' : (r.status == 'CANCELLED' ? 'badge-danger' : 'badge-neutral')}">${r.status}</span>
                            </td>
                            <td class="text-center">
                                <c:if test="${r.status == 'DRAFT'}">
                                    <form method="post" action="${pageContext.request.contextPath}/procurement" style="display:inline; margin:0;">
                                        <input type="hidden" name="action" value="confirmPO">
                                        <input type="hidden" name="poId" value="${r.po_id}">
                                        <button type="submit" class="btn btn-outline btn-sm">Xác nhận PO</button>
                                    </form>
                                </c:if>
                                <c:if test="${(r.status == 'CONFIRMED' || r.status == 'PARTIAL') && r.variant_id > 0}">
                                    <form method="post" action="${pageContext.request.contextPath}/procurement" style="display:inline; margin:0;" onsubmit="return confirm('Xác nhận nhập kho hàng từ đơn PO này và cộng tồn kho ngay?');">
                                        <input type="hidden" name="action" value="receivePO">
                                        <input type="hidden" name="poId" value="${r.po_id}">
                                        <input type="hidden" name="poCode" value="${r.po_code}">
                                        <input type="hidden" name="warehouseId" value="${r.warehouse_id}">
                                        <input type="hidden" name="variantId" value="${r.variant_id}">
                                        <input type="hidden" name="quantity" value="${r.quantity - r.received_quantity > 0 ? r.quantity - r.received_quantity : r.quantity}">
                                        <input type="hidden" name="unitCost" value="${r.unit_cost}">
                                        <button type="submit" class="btn btn-primary btn-sm">Nhập kho ngay</button>
                                    </form>
                                </c:if>
                                <c:if test="${r.status == 'RECEIVED' || r.status == 'CANCELLED'}">
                                    <span style="font-size:12px; color:var(--muted);">Đã xử lý</span>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:24px;">Chưa có đơn đặt hàng nhập (PO) nào phù hợp.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:when>

        <%-- TAB UC091: LỊCH SỬ KIỂM KÊ KHO --%>
        <c:otherwise>
            <div class="duna-card">
                <h3 class="duna-card-title">Mở phiếu kiểm kê tồn kho định kỳ</h3>
                <form method="post" action="${pageContext.request.contextPath}/procurement" class="duna-form-grid">
                    <input type="hidden" name="action" value="createStocktake">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Chọn kho cần kiểm kê *</label>
                        <select name="warehouseId" class="form-control" required>
                            <c:forEach items="${warehouses}" var="wh">
                                <option value="${wh.warehouse_id}"><c:out value="${wh.warehouse_code}"/> — <c:out value="${wh.warehouse_name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">&nbsp;</label>
                        <button type="submit" class="btn btn-primary btn-sm">+ Mở phiếu kiểm kê mới</button>
                    </div>
                </form>
            </div>

            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/procurement" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC091">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm theo mã phiếu kiểm kê hoặc tên kho..." value="<c:out value='${keyword}'/>">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
                    <a href="${pageContext.request.contextPath}/procurement?uc=UC091" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>

            <div class="table-wrap">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:46px; text-align:center;">STT</th>
                        <th>Mã phiếu kiểm kê</th>
                        <th>Kho hàng</th>
                        <th style="text-align:right;">Số biến thể</th>
                        <th>Người lập phiếu</th>
                        <th>Bắt đầu</th>
                        <th>Hoàn tất</th>
                        <th style="text-align:center;">Trạng thái</th>
                        <th style="width:140px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td class="font-mono font-bold"><c:out value="${r.stocktake_code}"/></td>
                            <td><c:out value="${r.warehouse_name}"/></td>
                            <td class="text-right tabular font-bold">${r.item_count}</td>
                            <td><c:out value="${r.created_by_name}"/></td>
                            <td class="font-mono" style="font-size:12px;"><c:out value="${r.started_at}"/></td>
                            <td class="font-mono" style="font-size:12px;"><c:out value="${not empty r.completed_at ? r.completed_at : '—'}"/></td>
                            <td class="text-center">
                                <span class="badge ${r.status == 'COMPLETED' ? 'badge-success' : (r.status == 'CANCELLED' ? 'badge-danger' : 'badge-neutral')}">${r.status}</span>
                            </td>
                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${r.status == 'OPEN'}">
                                        <form method="post" action="${pageContext.request.contextPath}/procurement" style="display:inline; margin:0;" onsubmit="return confirm('Xác nhận chốt phiếu kiểm kê kho này?');">
                                            <input type="hidden" name="action" value="completeStocktake">
                                            <input type="hidden" name="stocktakeId" value="${r.stocktake_id}">
                                            <input type="hidden" name="warehouseId" value="${r.warehouse_id}">
                                            <button type="submit" class="btn btn-primary btn-sm">Chốt kiểm kê</button>
                                        </form>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="font-size:12px; color:var(--muted);">Đã hoàn tất</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="9" style="text-align:center;color:var(--muted);padding:24px;">Chưa có phiếu kiểm kê kho nào.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>