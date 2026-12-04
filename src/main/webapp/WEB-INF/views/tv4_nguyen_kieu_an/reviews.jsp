<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="pageTitle" value="Đánh Giá Sản Phẩm — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="reviews" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Đánh Giá Sản Phẩm &amp; Phản Hồi Size</h1>
            <p class="page-subtitle">Gửi đánh giá 1–5 sao, theo dõi điểm trung bình theo sản phẩm và kiểm duyệt ẩn/hiện bình luận</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/customers?tab=reviews" class="btn btn-outline btn-sm">Phân tích Chất liệu &amp; Size</a>
            <a href="${pageContext.request.contextPath}/support" class="btn btn-secondary btn-sm">Ticket Hỗ Trợ</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/reviews?uc=UC230" class="duna-tab ${activeUc == 'UC230' || activeUc == 'UC229' || activeUc == 'UC231' ? 'active' : ''}">Tất cả đánh giá &amp; Kiểm duyệt</a>
        <a href="${pageContext.request.contextPath}/reviews?uc=UC186" class="duna-tab ${activeUc == 'UC186' ? 'active' : ''}">Đánh giá chờ duyệt</a>
        <a href="${pageContext.request.contextPath}/reviews?uc=UC189" class="duna-tab ${activeUc == 'UC189' ? 'active' : ''}">Thống kê Sao &amp; Độ vừa Size</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC189'}">
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/reviews" class="filter-form">
                    <input type="hidden" name="uc" value="${activeUc}">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo tên sản phẩm, khách hàng hoặc nội dung đánh giá...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm đánh giá</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Gửi đánh giá sản phẩm mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/reviews" class="duna-form-grid">
                    <input type="hidden" name="action" value="submitReview">
                    <div class="duna-field">
                        <label class="form-label">Sản phẩm *</label>
                        <select name="productId" class="form-control" required>
                            <c:forEach items="${productsList}" var="pr"><option value="${pr.product_id}">${pr.product_code} - ${pr.product_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="reviewUserId" class="form-control">
                            <c:forEach items="${usersList}" var="u"><option value="${u.user_id}">${u.full_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Đánh giá sao</label>
                        <select name="rating" class="form-control">
                            <option value="5">5 &#9733;</option>
                            <option value="4">4 &#9733;</option>
                            <option value="3">3 &#9733;</option>
                            <option value="2">2 &#9733;</option>
                            <option value="1">1 &#9733;</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Phản hồi độ vừa Size</label>
                        <select name="fitFeedback" class="form-control">
                            <option value="TRUE_TO_SIZE">Vừa chuẩn</option>
                            <option value="TOO_SMALL">Hơi chật</option>
                            <option value="TOO_LARGE">Hơi rộng</option>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Nội dung nhận xét *</label>
                        <input type="text" name="content" class="form-control" placeholder="Nhận xét về chất liệu, đường may, form áo/quần..." required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Gửi đánh giá</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Đánh giá &amp; Kiểm duyệt bình luận</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Sản phẩm</th><th>Khách hàng</th><th>Sao</th><th>Nội dung</th><th>Độ vừa</th><th>Trạng thái</th><th>Kiểm duyệt</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="rv">
                            <tr>
                                <td class="font-mono">#${rv.review_id}</td>
                                <td><strong><c:out value="${rv.product_name}"/></strong></td>
                                <td><c:out value="${rv.full_name}"/></td>
                                <td class="font-mono" style="color:#d97706;font-weight:700;">${rv.rating} &#9733;</td>
                                <td><c:out value="${rv.content}"/></td>
                                <td><span class="badge badge-neutral">${rv.fit_feedback}</span></td>
                                <td><span class="badge ${rv.status == 'APPROVED' ? 'badge-success' : (rv.status == 'REJECTED' ? 'badge-danger' : 'badge-warning')}">${rv.status}</span></td>
                                <td style="white-space:nowrap;">
                                    <c:if test="${rv.status != 'APPROVED'}">
                                        <form method="post" action="${pageContext.request.contextPath}/reviews" style="display:inline;">
                                            <input type="hidden" name="action" value="approveReview">
                                            <input type="hidden" name="reviewId" value="${rv.review_id}">
                                            <button type="submit" class="btn btn-primary btn-xs">Hiển thị</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${rv.status != 'REJECTED'}">
                                        <form method="post" action="${pageContext.request.contextPath}/reviews" style="display:inline;">
                                            <input type="hidden" name="action" value="rejectReview">
                                            <input type="hidden" name="reviewId" value="${rv.review_id}">
                                            <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Ẩn bình luận</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty resultRows}">
                            <tr><td colspan="8" style="text-align:center;color:var(--muted);">Chưa có đánh giá nào phù hợp.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
