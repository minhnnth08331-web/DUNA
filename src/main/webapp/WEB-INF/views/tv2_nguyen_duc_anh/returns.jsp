<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Quản Lý Đổi Trả Hàng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="returns" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Yêu Cầu Đổi Trả &amp; Hoàn Tiền</h1>
            <p class="page-subtitle">Tiếp nhận phiếu đổi size/màu, upload ảnh bằng chứng, kiểm tra điều kiện 7 ngày, tính bù trừ chênh lệch &amp; đồng bộ tồn kho</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/returns?action=export&amp;status=${status}&amp;keyword=${keyword}" class="btn btn-outline btn-sm" style="color:var(--positive-ink);border-color:var(--positive-border);">Xuất Excel đổi trả</a>
            <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline btn-sm">Quay lại Đơn hàng</a>
            <a href="${pageContext.request.contextPath}/payments?uc=UC141" class="btn btn-secondary btn-sm">Lịch sử Hoàn tiền</a>
        </div>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/returns" class="filter-form">
            <div class="search-box-wrap">
                <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo mã phiếu đổi, mã đơn hoặc tên khách hàng...">
            </div>
            <select name="status" class="form-control" style="min-width:190px;">
                <option value="">-- Mọi trạng thái --</option>
                <option value="PENDING" ${status == 'PENDING' ? 'selected' : ''}>Chờ duyệt (PENDING)</option>
                <option value="APPROVED" ${status == 'APPROVED' ? 'selected' : ''}>Đã duyệt (APPROVED)</option>
                <option value="RECEIVED" ${status == 'RECEIVED' ? 'selected' : ''}>Đã nhập kho (RECEIVED)</option>
                <option value="COMPLETED" ${status == 'COMPLETED' ? 'selected' : ''}>Đã đổi size (COMPLETED)</option>
                <option value="REFUNDED" ${status == 'REFUNDED' ? 'selected' : ''}>Đã hoàn tiền (REFUNDED)</option>
                <option value="REJECTED" ${status == 'REJECTED' ? 'selected' : ''}>Từ chối (REJECTED)</option>
            </select>
            <button type="submit" class="btn btn-secondary btn-sm">Lọc yêu cầu</button>
        </form>
    </div>

    <details open class="duna-card" style="padding:16px 20px;">
        <summary style="cursor:pointer; font-weight:600; font-size:14.5px; color:var(--primary);">+ Tạo yêu cầu Đổi Size / Trả Hàng kèm Bằng Chứng &amp; Biến Thể Thay Thế</summary>
        <form method="post" action="${pageContext.request.contextPath}/returns" enctype="multipart/form-data" class="duna-form-grid" style="margin-top:14px;">
            <input type="hidden" name="action" value="create">
            <div class="duna-field">
                <label class="form-label">Đơn hàng *</label>
                <select name="orderId" class="form-control" required>
                    <option value="">-- Chọn đơn hàng --</option>
                    <c:forEach items="${recentOrders}" var="o"><option value="${o.order_id}">${o.order_code} (${o.status})</option></c:forEach>
                </select>
            </div>
            <div class="duna-field">
                <label class="form-label">Hình thức yêu cầu</label>
                <select name="requestType" class="form-control">
                    <option value="EXCHANGE">Đổi size / đổi màu</option>
                    <option value="RETURN">Trả hàng hoàn tiền</option>
                </select>
            </div>
            <div class="duna-field" style="grid-column:span 2;">
                <label class="form-label">Biến thể Size / Màu thay thế</label>
                <select name="exchangeVariantId" class="form-control">
                    <option value="0">-- Chọn biến thể đổi thay thế (nếu đổi hàng) --</option>
                    <c:forEach items="${exchangeVariants}" var="ev">
                        <option value="${ev.variant_id}">${ev.product_code} ${ev.product_name} (${ev.color_name}/${ev.size_code} - <fmt:formatNumber value="${ev.price}" type="number" maxFractionDigits="0"/>đ)</option>
                    </c:forEach>
                </select>
            </div>
            <div class="duna-field">
                <label class="form-label">Số lượng</label>
                <input type="number" name="quantity" class="form-control" value="1" min="1">
            </div>
            <div class="duna-field" style="grid-column:span 2;">
                <label class="form-label">Lý do đổi / trả *</label>
                <input type="text" name="reason" class="form-control" placeholder="VD: Đổi sang size L cho vừa vai..." required>
            </div>
            <div class="duna-field">
                <label class="form-label">Tình trạng sản phẩm</label>
                <input type="text" name="conditionNote" class="form-control" value="Nguyên tem mác" placeholder="Tình trạng SP">
            </div>
            <div class="duna-field">
                <label class="form-label">Ảnh bằng chứng</label>
                <input type="file" name="evidenceFile" accept="image/*" class="form-control">
            </div>
            <div class="duna-field">
                <button type="submit" class="btn btn-primary btn-sm">+ Tạo phiếu đổi trả</button>
            </div>
        </form>
    </details>

    <div class="duna-card">
        <h3 class="duna-card-title">Danh sách &amp; Chi tiết Bù Trừ Tiền Đổi Trả</h3>
        <div class="table-wrap">
            <table class="styled-table">
                <thead>
                <tr>
                    <th>Mã phiếu / Đơn</th>
                    <th>Khách hàng &amp; Điều kiện 7 ngày</th>
                    <th>Loại &amp; Biến thể đổi</th>
                    <th>Bù trừ / Hoàn tiền</th>
                    <th>Trạng thái</th>
                    <th>Thao tác xử lý</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${resultRows}" var="r">
                    <tr>
                        <td>
                            <strong class="font-mono"><c:out value="${r.return_code}"/></strong> (#${r.return_id})<br>
                            <small class="font-mono" style="color:var(--muted);"><c:out value="${r.order_code}"/></small>
                        </td>
                        <td>
                            <div><c:out value="${r.full_name != null ? r.full_name : 'Khách lẻ'}"/></div>
                            <span class="badge ${r.days_since_purchase <= 7 ? 'badge-success' : 'badge-warning'}" style="margin-top:3px;">
                                Đã mua ${r.days_since_purchase} ngày (${r.days_since_purchase <= 7 ? 'Hợp lệ ≤7 ngày' : 'Ngoài 7 ngày'})
                            </span>
                        </td>
                        <td>
                            <span class="badge ${r.request_type == 'EXCHANGE' ? 'badge-info' : 'badge-warning'}">${r.request_type == 'EXCHANGE' ? 'Đổi hàng' : 'Trả hàng'}</span>
                            <div style="font-size:12px;margin-top:3px;"><c:out value="${r.reason}"/></div>
                            <c:if test="${not empty r.condition_note}">
                                <div style="font-size:11.5px;color:var(--muted);margin-top:2px;"><c:out value="${r.condition_note}"/></div>
                            </c:if>
                            <c:if test="${fn:contains(r.condition_note, '/uploads/')}">
                                <c:set var="evRaw" value="${fn:substringAfter(r.condition_note, '/uploads/')}"/>
                                <c:set var="evPath" value="/uploads/${fn:trim(fn:substringBefore(evRaw.concat(' '), ' '))}"/>
                                <div style="margin-top:4px;display:flex;align-items:center;gap:6px;">
                                    <a href="${pageContext.request.contextPath}${evPath}" target="_blank" rel="noopener" style="display:inline-flex;align-items:center;gap:6px;font-size:11.5px;font-weight:600;color:var(--brand-accent);text-decoration:none;">
                                        <img src="${pageContext.request.contextPath}${evPath}" alt="Bằng chứng" style="height:32px;width:32px;object-fit:cover;border-radius:4px;border:1px solid var(--border);" onerror="this.style.display='none'">
                                        <span>Xem ảnh bằng chứng</span>
                                    </a>
                                </div>
                            </c:if>
                            <c:if test="${r.exchange_variant_id > 0}">
                                <div style="font-size:11.5px;color:var(--brand-accent);">Đổi sang: <strong><c:out value="${r.exchange_label}"/></strong></div>
                            </c:if>
                        </td>
                        <td class="font-mono" style="font-size:12.5px;">
                            <div>Cũ: <fmt:formatNumber value="${r.old_price}" type="number" maxFractionDigits="0"/> đ</div>
                            <c:if test="${r.exchange_variant_id > 0}">
                                <div>Mới: <fmt:formatNumber value="${r.new_price}" type="number" maxFractionDigits="0"/> đ</div>
                                <strong style="color:${r.price_diff > 0 ? 'var(--negative)' : 'var(--positive)'};">
                                    ${r.price_diff > 0 ? 'Bù thêm +' : (r.price_diff < 0 ? 'Hoàn lại ' : 'Ngang giá ')}
                                    <fmt:formatNumber value="${r.price_diff}" type="number" maxFractionDigits="0"/> đ
                                </strong>
                            </c:if>
                        </td>
                        <td><span class="badge badge-neutral">${r.status}</span></td>
                        <td style="white-space:nowrap;">
                            <c:if test="${r.status == 'PENDING'}">
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="approve">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <button type="submit" class="btn btn-primary btn-xs">Duyệt</button>
                                </form>
                                <button type="button" class="btn btn-outline btn-xs" style="color:var(--negative);" onclick="openRejectReturnModal(${r.return_id}, '${fn:escapeXml(r.return_code)}')">Từ chối</button>
                            </c:if>
                            <c:if test="${r.status == 'APPROVED'}">
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="receive">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <input type="hidden" name="warehouseId" value="1">
                                    <input type="hidden" name="variantId" value="${r.variant_id}">
                                    <input type="hidden" name="quantity" value="${r.quantity}">
                                    <button type="submit" class="btn btn-secondary btn-xs">Nhập kho +${r.quantity}</button>
                                </form>
                                <c:if test="${r.request_type == 'EXCHANGE' && r.exchange_variant_id > 0}">
                                    <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                        <input type="hidden" name="action" value="exchangeStock">
                                        <input type="hidden" name="returnId" value="${r.return_id}">
                                        <input type="hidden" name="warehouseId" value="1">
                                        <button type="submit" class="btn btn-primary btn-xs">Đổi Size &amp; Trừ kho</button>
                                    </form>
                                </c:if>
                            </c:if>
                            <c:if test="${r.status == 'APPROVED' || r.status == 'RECEIVED'}">
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="createRefundFromReturn">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <input type="hidden" name="orderId" value="${r.order_id}">
                                    <input type="hidden" name="refundAmount" value="${r.old_price > 0 ? r.old_price * r.quantity : 150000}">
                                    <button type="submit" class="btn btn-outline btn-xs">Hoàn tiền ngay</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty resultRows}">
                    <tr><td colspan="6" style="text-align:center;color:var(--muted);">Chưa có phiếu đổi/trả hàng phù hợp.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <div class="modal-bg" id="modalRejectReturn">
        <div class="modal-box" style="max-width:480px;">
            <button type="button" class="close-btn" onclick="closeRejectReturnModal()">&times;</button>
            <div class="modal-header"><h3 class="modal-title" id="rejReturnTitle">Từ chối phiếu đổi trả</h3></div>
            <form method="post" action="${pageContext.request.contextPath}/returns">
                <input type="hidden" name="action" value="reject">
                <input type="hidden" name="returnId" id="rejReturnId" value="">
                <div class="modal-body">
                    <div class="duna-field">
                        <label class="form-label">Lý do từ chối cụ thể <span style="color:var(--negative)">*</span></label>
                        <textarea name="reason" id="rejReturnReason" class="form-control" rows="3" required placeholder="VD: Quá thời hạn 7 ngày, sản phẩm mất tem mác hoặc đã qua sử dụng..."></textarea>
                    </div>
                </div>
                <div class="modal-footer" style="display:flex;justify-content:flex-end;gap:8px;margin-top:12px;">
                    <button type="button" class="btn btn-outline btn-sm" onclick="closeRejectReturnModal()">Hủy</button>
                    <button type="submit" class="btn btn-primary btn-sm" style="background:var(--negative);border-color:var(--negative);">Xác nhận từ chối</button>
                </div>
            </form>
        </div>
    </div>

    <script>
    function openRejectReturnModal(returnId, returnCode) {
        document.getElementById('rejReturnId').value = returnId;
        document.getElementById('rejReturnTitle').textContent = 'Từ chối phiếu ' + (returnCode || ('#' + returnId));
        document.getElementById('rejReturnReason').value = '';
        var m = document.getElementById('modalRejectReturn');
        if (m) m.classList.add('open');
    }
    function closeRejectReturnModal() {
        var m = document.getElementById('modalRejectReturn');
        if (m) m.classList.remove('open');
    }
    </script>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
