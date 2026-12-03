<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Quản Lý Đổi Trả Hàng — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="returns" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Quản Lý Yêu Cầu Đổi Trả Hàng</h1>
            <p class="page-subtitle">Tiếp nhận phiếu đổi size/màu, xét duyệt yêu cầu và đồng bộ nhập lại tồn kho</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/OrderServlet" class="btn btn-outline btn-sm">Quay lại Đơn hàng</a>
            <a href="${pageContext.request.contextPath}/payments" class="btn btn-secondary btn-sm">Thanh toán &amp; Hoàn tiền</a>
        </div>
    </div>

    <div class="toolbar-section" style="flex-direction:column; align-items:stretch; gap:12px;">
        <div style="display:flex; justify-content:space-between; flex-wrap:wrap; gap:10px; align-items:center;">
            <form method="get" action="${pageContext.request.contextPath}/returns" class="filter-form">
                <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" style="max-width:240px;" placeholder="Mã phiếu đổi, mã đơn, khách...">
                <select name="status" class="form-control" style="max-width:190px;">
                    <option value="">-- Mọi trạng thái --</option>
                    <option value="PENDING" ${status == 'PENDING' ? 'selected' : ''}>Chờ duyệt (PENDING)</option>
                    <option value="APPROVED" ${status == 'APPROVED' ? 'selected' : ''}>Đã duyệt (APPROVED)</option>
                    <option value="RECEIVED" ${status == 'RECEIVED' ? 'selected' : ''}>Đã nhập kho (RECEIVED)</option>
                    <option value="REJECTED" ${status == 'REJECTED' ? 'selected' : ''}>Từ chối (REJECTED)</option>
                </select>
                <button type="submit" class="btn btn-secondary btn-sm">Lọc yêu cầu</button>
            </form>
        </div>

        <details style="background:rgba(15,23,42,0.03); padding:10px 14px; border-radius:8px; border:1px solid var(--border);">
            <summary style="cursor:pointer; font-weight:700; font-size:13px; color:var(--primary);">+ Tạo yêu cầu Đổi / Trả hàng mới (UC122)</summary>
            <form method="post" action="${pageContext.request.contextPath}/returns" class="filter-form" style="margin-top:10px; flex-wrap:wrap;">
                <input type="hidden" name="action" value="create">
                <select name="orderId" class="form-control" style="max-width:260px;" required>
                    <option value="">-- Chọn đơn hàng --</option>
                    <c:forEach items="${recentOrders}" var="o">
                        <option value="${o.order_id}">${o.order_code} (${o.status})</option>
                    </c:forEach>
                </select>
                <select name="requestType" class="form-control" style="max-width:150px;">
                    <option value="RETURN">Trả hàng hoàn tiền</option>
                    <option value="EXCHANGE">Đổi size / đổi màu</option>
                </select>
                <input type="number" name="quantity" class="form-control" style="max-width:90px;" value="1" min="1" placeholder="SL">
                <input type="text" name="reason" class="form-control" style="min-width:220px;" placeholder="Lý do đổi/trả (VD: Rộng vai, đổi sang L)" required>
                <input type="text" name="conditionNote" class="form-control" style="max-width:180px;" value="Nguyên tem mác" placeholder="Tình trạng SP">
                <button type="submit" class="btn btn-primary btn-sm">Tạo phiếu</button>
            </form>
        </details>
    </div>

    <div class="duna-card" style="padding:16px; margin-bottom:18px;">
        <h3 style="margin:0 0 12px 0; font-size:15px;">Danh sách phiếu Đổi / Trả hàng</h3>
        <div class="table-responsive">
            <table class="duna-table">
                <thead>
                <tr>
                    <th>ID</th>
                    <th>Mã phiếu</th>
                    <th>Mã đơn</th>
                    <th>Khách hàng</th>
                    <th>Loại</th>
                    <th>Lý do</th>
                    <th>Trạng thái</th>
                    <th>Ngày tạo</th>
                    <th>Thao tác</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${resultRows}" var="r">
                    <tr>
                        <td>#${r.return_id}</td>
                        <td><strong><c:out value="${r.return_code}"/></strong></td>
                        <td><c:out value="${r.order_code}"/></td>
                        <td><c:out value="${r.full_name != null ? r.full_name : 'Khách lẻ'}"/></td>
                        <td>
                            <span class="badge ${r.request_type == 'EXCHANGE' ? 'badge-info' : 'badge-warning'}">
                                ${r.request_type == 'EXCHANGE' ? 'Đổi hàng' : 'Trả hàng'}
                            </span>
                        </td>
                        <td><c:out value="${r.reason}"/></td>
                        <td><span class="badge badge-secondary">${r.status}</span></td>
                        <td>${r.created_at}</td>
                        <td style="white-space:nowrap;">
                            <c:if test="${r.status == 'PENDING'}">
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="approve">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <button type="submit" class="btn btn-primary btn-xs">Duyệt (UC124)</button>
                                </form>
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="reject">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <input type="hidden" name="reason" value="Không đạt điều kiện đổi trả">
                                    <button type="submit" class="btn btn-outline btn-xs" style="color:var(--danger);border-color:var(--danger);">Từ chối</button>
                                </form>
                            </c:if>
                            <c:if test="${r.status == 'APPROVED'}">
                                <form method="post" action="${pageContext.request.contextPath}/returns" style="display:inline;">
                                    <input type="hidden" name="action" value="receive">
                                    <input type="hidden" name="returnId" value="${r.return_id}">
                                    <input type="hidden" name="warehouseId" value="1">
                                    <input type="hidden" name="variantId" value="${r.variant_id}">
                                    <input type="hidden" name="quantity" value="${r.quantity}">
                                    <button type="submit" class="btn btn-secondary btn-xs">Nhập kho +${r.quantity} (UC125)</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty resultRows}">
                    <tr><td colspan="9" class="text-center">Chưa có phiếu đổi/trả hàng phù hợp.</td></tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
