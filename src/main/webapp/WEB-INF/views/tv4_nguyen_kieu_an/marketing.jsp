<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Nội Dung &amp; Marketing Web — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="marketing" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Nội Dung &amp; Marketing Web</h1>
            <p class="page-subtitle">Quản lý banner trang chủ, bài viết cẩm nang thời trang nam và bản tin khuyến mãi</p>
        </div>
        <a href="${pageContext.request.contextPath}/promotions" class="btn btn-outline btn-sm">Quản lý Khuyến mãi &amp; Voucher</a>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/marketing?uc=UC197" class="duna-tab ${activeUc != 'UC199' ? 'active' : ''}">Danh sách Banner</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC199" class="duna-tab ${activeUc == 'UC199' ? 'active' : ''}">Bài viết Blog</a>
    </div>

    <c:choose>
        <c:when test="${activeUc == 'UC199'}">
            <div class="toolbar-section" style="flex-direction:column; align-items:stretch; gap:12px;">
                <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                    <input type="hidden" name="uc" value="UC199">
                    <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" style="max-width:260px;" placeholder="Tìm tiêu đề hoặc tóm tắt bài viết...">
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm bài viết</button>
                </form>

                <form method="post" action="${pageContext.request.contextPath}/marketing" class="filter-form" style="border-top:1px solid var(--border); padding-top:10px;">
                    <input type="hidden" name="action" value="createPost">
                    <input type="hidden" name="uc" value="UC199">
                    <input type="text" name="title" class="form-control" style="min-width:220px;" placeholder="Tiêu đề bài viết Blog mới" required>
                    <input type="text" name="slug" class="form-control" style="max-width:190px;" placeholder="Slug URL (tự sinh nếu trống)">
                    <input type="text" name="summary" class="form-control" style="min-width:220px;" placeholder="Tóm tắt ngắn gọn nội dung">
                    <select name="status" class="form-control" style="max-width:150px;">
                        <option value="PUBLISHED">Xuất bản ngay</option>
                        <option value="DRAFT">Lưu bản nháp</option>
                    </select>
                    <button type="submit" class="btn btn-primary btn-sm">+ Thêm bài viết Blog</button>
                </form>
            </div>

            <div class="duna-card" style="padding:16px; margin-bottom:18px;">
                <h3 style="margin:0 0 12px 0; font-size:15px;">Danh sách Bài viết Blog Cẩm nang DUNA</h3>
                <div class="table-responsive">
                    <table class="duna-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Tiêu đề</th>
                            <th>Slug</th>
                            <th>Chuyên mục</th>
                            <th>Trạng thái</th>
                            <th>Lượt xem</th>
                            <th>Ngày xuất bản</th>
                            <th>Thao tác</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="p">
                            <tr>
                                <td>#${p.post_id}</td>
                                <td>
                                    <strong><c:out value="${p.title}"/></strong>
                                    <c:if test="${p.summary != null}"><br><small class="text-muted"><c:out value="${p.summary}"/></small></c:if>
                                </td>
                                <td><code><c:out value="${p.slug}"/></code></td>
                                <td><c:out value="${p.category_name}"/></td>
                                <td><span class="badge ${p.status == 'PUBLISHED' ? 'badge-success' : 'badge-warning'}">${p.status}</span></td>
                                <td>${p.view_count}</td>
                                <td>${p.published_at}</td>
                                <td style="white-space:nowrap;">
                                    <c:if test="${p.status == 'DRAFT'}">
                                        <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                            <input type="hidden" name="action" value="publishPost">
                                            <input type="hidden" name="postId" value="${p.post_id}">
                                            <button type="submit" class="btn btn-secondary btn-xs">Xuất bản</button>
                                        </form>
                                    </c:if>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa bài viết Blog này?');">
                                        <input type="hidden" name="action" value="deletePost">
                                        <input type="hidden" name="postId" value="${p.post_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--danger); border-color:var(--danger);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty resultRows}">
                            <tr><td colspan="8" class="text-center">Chưa có bài viết Blog nào.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <c:otherwise>
            <div class="toolbar-section" style="flex-direction:column; align-items:stretch; gap:12px;">
                <div style="display:flex; justify-content:space-between; flex-wrap:wrap; gap:10px;">
                    <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                        <input type="hidden" name="uc" value="UC197">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" style="max-width:250px;" placeholder="Tìm tiêu đề banner...">
                        <button type="submit" class="btn btn-secondary btn-sm">Tìm Banner</button>
                    </form>
                    <form method="post" action="${pageContext.request.contextPath}/marketing">
                        <input type="hidden" name="action" value="hideExpired">
                        <button type="submit" class="btn btn-outline btn-sm">Ẩn Banner hết hạn</button>
                    </form>
                </div>

                <form method="post" action="${pageContext.request.contextPath}/marketing" class="filter-form" style="border-top:1px solid var(--border); padding-top:10px;">
                    <input type="hidden" name="action" value="addBanner">
                    <input type="text" name="title" class="form-control" style="min-width:220px;" placeholder="Tiêu đề banner mới" required>
                    <select name="bannerPosition" class="form-control" style="max-width:190px;">
                        <option value="HOME_HERO">Banner chính (HOME_HERO)</option>
                        <option value="HOME_MID">Banner giữa trang (HOME_MID)</option>
                        <option value="SIDEBAR">Banner cột bên (SIDEBAR)</option>
                        <option value="POPUP">Banner Popup (POPUP)</option>
                    </select>
                    <input type="text" name="linkUrl" class="form-control" style="max-width:170px;" value="/products" placeholder="Đường dẫn đích">
                    <button type="submit" class="btn btn-primary btn-sm">+ Thêm Banner</button>
                </form>
            </div>

            <div class="duna-card" style="padding:16px; margin-bottom:18px;">
                <h3 style="margin:0 0 12px 0; font-size:15px;">Danh sách Banner Quảng cáo Website</h3>
                <div class="table-responsive">
                    <table class="duna-table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Tiêu đề</th>
                            <th>Vị trí</th>
                            <th>Liên kết đích</th>
                            <th>Thứ tự</th>
                            <th>Thời gian</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="b">
                            <tr>
                                <td>#${b.banner_id}</td>
                                <td><strong><c:out value="${b.title}"/></strong></td>
                                <td><span class="badge badge-secondary">${b.banner_position}</span></td>
                                <td><code><c:out value="${b.link_url}"/></code></td>
                                <td>${b.display_order}</td>
                                <td>${b.start_date} &rarr; ${b.end_date}</td>
                                <td><span class="badge ${b.is_active == true || b.is_active == 1 ? 'badge-success' : 'badge-secondary'}">${b.is_active == true || b.is_active == 1 ? 'Đang bật' : 'Đã ẩn'}</span></td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa Banner này?');">
                                        <input type="hidden" name="action" value="deleteBanner">
                                        <input type="hidden" name="bannerId" value="${b.banner_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--danger); border-color:var(--danger);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty resultRows}">
                            <tr><td colspan="8" class="text-center">Chưa có Banner nào.</td></tr>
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
