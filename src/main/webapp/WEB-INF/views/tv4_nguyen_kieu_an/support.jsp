<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Hỗ Trợ Khách Hàng &amp; FAQ — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="support" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Chăm Sóc Khách Hàng &amp; FAQ</h1>
            <p class="page-subtitle">Tiếp nhận ticket hỗ trợ, phân công nhân viên, khung chat xử lý trực tiếp và quản lý câu hỏi thường gặp</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/reviews" class="btn btn-outline btn-sm">Chuyển Đánh giá SP</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/support?uc=UC191" class="duna-tab ${activeUc != 'UC195' ? 'active' : ''}">Danh sách Ticket hỗ trợ</a>
        <a href="${pageContext.request.contextPath}/support?uc=UC195" class="duna-tab ${activeUc == 'UC195' ? 'active' : ''}">Câu hỏi thường gặp (FAQ)</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC195'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/support" class="filter-form">
                    <input type="hidden" name="uc" value="UC195">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm câu hỏi hoặc nhóm FAQ...">
                    </div>
                    <select name="sortBy" class="form-control" style="min-width:220px;">
                        <option value="default" ${sortBy == 'default' ? 'selected' : ''}>Sắp xếp: Nhóm &amp; Thứ tự</option>
                        <option value="most_asked" ${sortBy == 'most_asked' ? 'selected' : ''}>Thường được hỏi nhiều nhất</option>
                        <option value="best_rated" ${sortBy == 'best_rated' ? 'selected' : ''}>Đánh giá hữu ích cao nhất</option>
                        <option value="worst_rated" ${sortBy == 'worst_rated' ? 'selected' : ''}>Phản hồi chưa hài lòng nhiều</option>
                        <option value="least_viewed" ${sortBy == 'least_viewed' ? 'selected' : ''}>Ít được quan tâm nhất</option>
                    </select>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm &amp; Sắp xếp</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm câu hỏi thường gặp (FAQ)</h3>
                <form method="post" action="${pageContext.request.contextPath}/support" class="duna-form-grid">
                    <input type="hidden" name="action" value="addFaq">
                    <input type="hidden" name="uc" value="UC195">
                    <div class="duna-field">
                        <label class="form-label">Nhóm chủ đề</label>
                        <input type="text" name="faqGroup" class="form-control" value="Đổi trả" placeholder="VD: Đổi trả, Giao hàng">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Thứ tự</label>
                        <input type="number" name="displayOrder" class="form-control" value="1" min="1">
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Câu hỏi thường gặp *</label>
                        <input type="text" name="question" class="form-control" placeholder="Nhập câu hỏi thường gặp của khách hàng..." required>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Nội dung giải đáp *</label>
                        <input type="text" name="answer" class="form-control" placeholder="Nội dung giải đáp chi tiết..." required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm FAQ mới</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Câu hỏi thường gặp (FAQ)</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nhóm</th>
                            <th>Thứ tự</th>
                            <th>Câu hỏi</th>
                            <th>Nội dung giải đáp</th>
                            <th>Lượt xem</th>
                            <th>Hữu ích</th>
                            <th>Chưa ổn</th>
                            <th>Đánh giá FAQ</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="f">
                            <tr>
                                <td class="font-mono">#${f.faq_id}</td>
                                <td><span class="badge badge-neutral"><c:out value="${f.faq_group}"/></span></td>
                                <td class="font-mono">${f.display_order}</td>
                                <td><strong><c:out value="${f.question}"/></strong></td>
                                <td><c:out value="${f.answer}"/></td>
                                <td class="font-mono">${f.view_count}</td>
                                <td class="font-mono" style="color:var(--positive); font-weight:700;">+${f.helpful_count}</td>
                                <td class="font-mono" style="color:var(--negative); font-weight:700;">${f.bad_feedback_count}</td>
                                <td style="white-space:nowrap;">
                                    <form method="post" action="${pageContext.request.contextPath}/support" style="display:inline;">
                                        <input type="hidden" name="action" value="voteFaq">
                                        <input type="hidden" name="faqId" value="${f.faq_id}">
                                        <input type="hidden" name="voteType" value="helpful">
                                        <button type="submit" class="btn btn-outline btn-xs">Hữu ích (+1)</button>
                                    </form>
                                    <form method="post" action="${pageContext.request.contextPath}/support" style="display:inline;">
                                        <input type="hidden" name="action" value="voteFaq">
                                        <input type="hidden" name="faqId" value="${f.faq_id}">
                                        <input type="hidden" name="voteType" value="bad">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Chưa ổn</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty resultRows}">
                            <tr><td colspan="9" style="text-align:center;color:var(--muted);">Không tìm thấy câu hỏi phù hợp.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/support" class="filter-form">
                    <input type="hidden" name="uc" value="UC191">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo mã ticket, tiêu đề hoặc tên khách hàng...">
                    </div>
                    <select name="status" class="form-control" style="min-width:190px;">
                        <option value="">-- Mọi trạng thái --</option>
                        <option value="OPEN" ${status == 'OPEN' ? 'selected' : ''}>Mới mở (OPEN)</option>
                        <option value="IN_PROGRESS" ${status == 'IN_PROGRESS' ? 'selected' : ''}>Đang xử lý (IN_PROGRESS)</option>
                        <option value="RESOLVED" ${status == 'RESOLVED' ? 'selected' : ''}>Đã xử lý (RESOLVED)</option>
                        <option value="CLOSED" ${status == 'CLOSED' ? 'selected' : ''}>Đã đóng (CLOSED)</option>
                    </select>
                    <button type="submit" class="btn btn-secondary btn-sm">Lọc Ticket</button>
                </form>
            </div>

            <details class="duna-card" style="padding:14px 18px;">
                <summary style="cursor:pointer; font-weight:600; font-size:14px; color:var(--primary);">+ Tạo Ticket hỗ trợ mới</summary>
                <form method="post" action="${pageContext.request.contextPath}/support" class="duna-form-grid" style="margin-top:14px;">
                    <input type="hidden" name="action" value="createTicket">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tiêu đề yêu cầu hỗ trợ *</label>
                        <input type="text" name="subject" class="form-control" placeholder="VD: Hỗ trợ đổi size áo sơ mi" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Mức độ ưu tiên</label>
                        <select name="priority" class="form-control">
                            <option value="NORMAL">Thường</option>
                            <option value="HIGH">Cao</option>
                            <option value="URGENT">Khẩn cấp</option>
                            <option value="LOW">Thấp</option>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Nội dung mô tả từ khách hàng *</label>
                        <input type="text" name="message" class="form-control" placeholder="Mô tả chi tiết vấn đề cần xử lý..." required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">Tiếp nhận Ticket</button>
                    </div>
                </form>
            </details>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Ticket hỗ trợ khách hàng</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead>
                        <tr>
                            <th>Mã Ticket</th>
                            <th>Khách hàng</th>
                            <th>Tiêu đề</th>
                            <th>Ưu tiên</th>
                            <th>Trạng thái</th>
                            <th>Phân công nhân viên</th>
                            <th>Xử lý &amp; Chat</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="t">
                            <tr style="${t.ticket_id == selectedTicketId ? 'background:rgba(37,99,235,0.06);' : ''}">
                                <td class="font-mono"><strong><c:out value="${t.ticket_code}"/></strong><br><small style="color:var(--muted);">#${t.ticket_id}</small></td>
                                <td><c:out value="${t.full_name != null ? t.full_name : 'Khách vãng lai'}"/></td>
                                <td>
                                    <strong><c:out value="${t.subject}"/></strong>
                                    <c:if test="${t.category_name != null}"><br><small style="color:var(--muted);">${t.category_name}</small></c:if>
                                </td>
                                <td><span class="badge ${t.priority == 'URGENT' || t.priority == 'HIGH' ? 'badge-danger' : 'badge-neutral'}">${t.priority}</span></td>
                                <td><span class="badge ${t.status == 'CLOSED' ? 'badge-neutral' : (t.status == 'OPEN' ? 'badge-warning' : 'badge-info')}">${t.status}</span></td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/support" class="duna-inline-row" style="gap:6px;align-items:center;">
                                        <input type="hidden" name="action" value="assignTicket">
                                        <input type="hidden" name="ticketId" value="${t.ticket_id}">
                                        <select name="staffUserId" class="form-control" style="min-width:165px;max-width:190px;">
                                            <c:forEach items="${staffList}" var="st">
                                                <option value="${st.user_id}" ${t.assigned_to == st.user_id ? 'selected' : ''}>
                                                    ${st.username} - ${st.full_name}
                                                </option>
                                            </c:forEach>
                                        </select>
                                        <button type="submit" class="btn btn-outline btn-xs">Giao</button>
                                    </form>
                                </td>
                                <td style="white-space:nowrap;">
                                    <a href="${pageContext.request.contextPath}/support?uc=UC191&amp;ticketId=${t.ticket_id}#chatBox" class="btn btn-primary btn-xs">Mở Chat</a>
                                    <c:if test="${t.status != 'IN_PROGRESS'}">
                                        <form method="post" action="${pageContext.request.contextPath}/support" style="display:inline;">
                                            <input type="hidden" name="action" value="updateTicketStatus">
                                            <input type="hidden" name="ticketId" value="${t.ticket_id}">
                                            <input type="hidden" name="newStatus" value="${t.status == 'CLOSED' ? 'OPEN' : 'IN_PROGRESS'}">
                                            <button type="submit" class="btn btn-secondary btn-xs">${t.status == 'CLOSED' ? 'Mở lại' : 'Xử lý'}</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${t.status != 'CLOSED'}">
                                        <form method="post" action="${pageContext.request.contextPath}/support" style="display:inline;">
                                            <input type="hidden" name="action" value="closeTicket">
                                            <input type="hidden" name="ticketId" value="${t.ticket_id}">
                                            <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative); border-color:var(--negative);">Đóng</button>
                                        </form>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty resultRows}">
                            <tr><td colspan="7" style="text-align:center;color:var(--muted);">Chưa có Ticket hỗ trợ nào.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>

            <c:if test="${selectedTicketId > 0}">
                <div id="chatBox" class="duna-card" style="border-color:var(--brand-accent);">
                    <h3 class="duna-card-title">Khung Chat &amp; Trao đổi Ticket #${selectedTicketId}</h3>
                    <div style="max-height:300px; overflow-y:auto; padding:12px; background:var(--raised); border-radius:8px; margin-bottom:12px; border:1px solid var(--border);">
                        <c:forEach items="${chatMessages}" var="m">
                            <c:set var="_mStaff">${m.is_staff}</c:set>
                            <div style="margin-bottom:10px; padding:10px 12px; border-radius:8px; ${_mStaff == 'true' || _mStaff == '1' ? 'background:var(--info-bg); border-left:3px solid var(--brand-accent);' : 'background:var(--surface); border-left:3px solid var(--positive);'}">
                                <div style="display:flex; justify-content:space-between; font-size:12px; color:var(--muted); margin-bottom:4px;">
                                    <strong>
                                        <c:choose>
                                            <c:when test="${_mStaff == 'true' || _mStaff == '1'}">[NV: <c:out value="${m.sender_code}"/>] <c:out value="${m.full_name}"/></c:when>
                                            <c:otherwise>[Khách hàng] <c:out value="${m.full_name}"/></c:otherwise>
                                        </c:choose>
                                    </strong>
                                    <span class="font-mono">${m.created_at}</span>
                                </div>
                                <div style="font-size:13.5px;"><c:out value="${m.message_content}"/></div>
                            </div>
                        </c:forEach>
                        <c:if test="${empty chatMessages}">
                            <div style="font-size:13px;color:var(--muted);">Chưa có tin nhắn trong hội thoại của Ticket #${selectedTicketId}.</div>
                        </c:if>
                    </div>
                    <form method="post" action="${pageContext.request.contextPath}/support" class="filter-form">
                        <input type="hidden" name="action" value="replyTicket">
                        <input type="hidden" name="ticketId" value="${selectedTicketId}">
                        <div class="search-box-wrap">
                            <input type="text" name="messageContent" class="search-box" placeholder="Nhập nội dung phản hồi tới khách hàng..." required>
                        </div>
                        <button type="submit" class="btn btn-primary btn-sm">Gửi phản hồi</button>
                    </form>
                </div>
            </c:if>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
