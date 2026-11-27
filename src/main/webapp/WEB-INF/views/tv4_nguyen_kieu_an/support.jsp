<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Hỗ Trợ Khách Hàng & FAQ — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="support" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Hỗ Trợ Khách Hàng &amp; Câu Hỏi Thường Gặp</h1>
            <p class="page-subtitle">Tiếp nhận yêu cầu hỗ trợ đổi size, giao hàng và cập nhật kho câu hỏi thường gặp (FAQ)</p>
        </div>
    </div>

    <div class="action-buttons" style="margin-bottom: 14px; flex-wrap: wrap;">
        <a href="${pageContext.request.contextPath}/support?uc=UC191" class="btn ${activeUc == 'UC191' ? 'btn-primary' : 'btn-outline'} btn-sm">Danh sách Ticket hỗ trợ</a>
        <a href="${pageContext.request.contextPath}/support?uc=UC195" class="btn ${activeUc == 'UC195' ? 'btn-primary' : 'btn-outline'} btn-sm">Câu hỏi thường gặp (FAQ)</a>
    </div>

    <div class="toolbar-section">
        <form method="post" action="${pageContext.request.contextPath}/support" class="filter-form" style="width:100%;">
            <input type="hidden" name="action" value="addFaq">
            <input type="text" name="faqGroup" class="form-control" style="max-width:150px;" value="Đổi trả" placeholder="Nhóm FAQ">
            <input type="text" name="question" class="form-control" style="max-width:260px;" placeholder="Câu hỏi thường gặp" required>
            <input type="text" name="answer" class="form-control" style="max-width:300px;" placeholder="Nội dung giải đáp" required>
            <button type="submit" class="btn btn-primary btn-sm">+ Thêm FAQ mới</button>
        </form>
    </div>

    <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
