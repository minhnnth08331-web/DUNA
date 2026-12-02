<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="Danh Mục, Thuộc Tính & Tư Vấn Size — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="categories" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Danh Mục, Thuộc Tính &amp; Tư Vấn Size</h1>
            <p class="page-subtitle">Quản lý danh mục Cha–Con, bộ sưu tập theo mùa, bảng màu Hex, kích cỡ, bảng thông số Size Chart và quy tắc tư vấn size</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/ProductServlet" class="btn btn-outline btn-sm">Quản lý sản phẩm</a>
            <c:choose>
                <c:when test="${activeCatTab == 'collections'}">
                    <button type="button" class="btn btn-primary btn-sm" onclick="openCollectionModal()">+ Thêm bộ sưu tập</button>
                </c:when>
                <c:when test="${activeCatTab == 'colors'}">
                    <button type="button" class="btn btn-primary btn-sm" onclick="openColorModal()">+ Thêm màu sắc</button>
                </c:when>
                <c:when test="${activeCatTab == 'sizes'}">
                    <button type="button" class="btn btn-primary btn-sm" onclick="openSizeModal()">+ Thêm kích cỡ</button>
                </c:when>
                <c:when test="${activeCatTab == 'sizechart'}">
                    <button type="button" class="btn btn-primary btn-sm" onclick="openSizeChartModal()">+ Thêm thông số đo</button>
                </c:when>
                <c:when test="${activeCatTab == 'sizerules'}">
                    <button type="button" class="btn btn-primary btn-sm" onclick="openSizeRuleModal()">+ Thêm quy tắc tư vấn</button>
                </c:when>
                <c:otherwise>
                    <button type="button" class="btn btn-primary btn-sm" onclick="openCategoryModal()">+ Thêm danh mục</button>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/categories?tab=categories" class="duna-tab ${activeCatTab == 'categories' ? 'active' : ''}">Danh mục (Cha–Con)</a>
        <a href="${pageContext.request.contextPath}/categories?tab=collections" class="duna-tab ${activeCatTab == 'collections' ? 'active' : ''}">Bộ sưu tập theo mùa</a>
        <a href="${pageContext.request.contextPath}/categories?tab=colors" class="duna-tab ${activeCatTab == 'colors' ? 'active' : ''}">Bảng màu sắc</a>
        <a href="${pageContext.request.contextPath}/categories?tab=sizes" class="duna-tab ${activeCatTab == 'sizes' ? 'active' : ''}">Bảng kích cỡ</a>
        <a href="${pageContext.request.contextPath}/categories?tab=sizechart" class="duna-tab ${activeCatTab == 'sizechart' ? 'active' : ''}">Size Chart chuẩn</a>
        <a href="${pageContext.request.contextPath}/categories?tab=sizerules" class="duna-tab ${activeCatTab == 'sizerules' ? 'active' : ''}">Quy tắc tư vấn Size</a>
    </div>

    <%-- BỘ LỌC TÌM KIẾM THEO TỪNG TAB --%>
    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/categories" class="filter-form" style="width:100%;">
            <input type="hidden" name="tab" value="${activeCatTab}">
            <c:choose>
                <c:when test="${activeCatTab == 'sizechart' || activeCatTab == 'sizerules'}">
                    <select name="categoryId" class="form-control" style="max-width:240px;">
                        <option value="0">Tất cả danh mục</option>
                        <c:forEach items="${categories}" var="cat">
                            <option value="${cat.category_id}" ${selectedCategoryId == cat.category_id ? 'selected' : ''}>${not empty cat.parent_id ? '↳ ' : ''}${cat.category_name}</option>
                        </c:forEach>
                    </select>
                    <c:if test="${activeCatTab == 'sizerules'}">
                        <select name="formFit" class="form-control" style="max-width:200px;">
                            <option value="">Tất cả Form dáng</option>
                            <option value="REGULAR_FIT" ${selectedFormFit == 'REGULAR_FIT' ? 'selected' : ''}>Dáng suông (Regular Fit)</option>
                            <option value="SLIM_FIT" ${selectedFormFit == 'SLIM_FIT' ? 'selected' : ''}>Dáng ôm (Slim Fit)</option>
                            <option value="OVERSIZE" ${selectedFormFit == 'OVERSIZE' ? 'selected' : ''}>Form rộng (Oversize)</option>
                        </select>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" value="<c:out value='${keyword}'/>"
                               placeholder="Tìm kiếm trong ${activeCatTab == 'colors' ? 'màu sắc, mã hex, nhóm màu' : (activeCatTab == 'sizes' ? 'mã size' : (activeCatTab == 'collections' ? 'tên bộ sưu tập' : 'tên danh mục, slug'))}...">
                    </div>
                    <c:if test="${activeCatTab == 'sizes'}">
                        <select name="categoryType" class="form-control" style="max-width:200px;">
                            <option value="">Tất cả nhóm đồ</option>
                            <option value="SHIRT" ${selectedCategoryType == 'SHIRT' ? 'selected' : ''}>Áo (SHIRT)</option>
                            <option value="PANTS" ${selectedCategoryType == 'PANTS' ? 'selected' : ''}>Quần (PANTS)</option>
                            <option value="SUIT" ${selectedCategoryType == 'SUIT' ? 'selected' : ''}>Vest / Blazer (SUIT)</option>
                            <option value="SHOES" ${selectedCategoryType == 'SHOES' ? 'selected' : ''}>Giày (SHOES)</option>
                            <option value="ACCESSORY" ${selectedCategoryType == 'ACCESSORY' ? 'selected' : ''}>Phụ kiện (ACCESSORY)</option>
                        </select>
                    </c:if>
                </c:otherwise>
            </c:choose>
            <button type="submit" class="btn btn-primary btn-sm">Lọc</button>
            <a href="${pageContext.request.contextPath}/categories?tab=${activeCatTab}" class="btn btn-outline btn-sm">Làm mới</a>
        </form>
    </div>

    <%-- CÔNG CỤ THỬ TƯ VẤN SIZE NHANH Ở TAB SIZERULES --%>
    <c:if test="${activeCatTab == 'sizerules'}">
        <div class="panel" style="margin-bottom:16px; padding:16px 20px; background:var(--raised);">
            <div style="font-size:13.5px; font-weight:600; color:var(--text-primary); margin-bottom:10px;">Kiểm tra nhanh thuật toán tư vấn Size cho khách hàng</div>
            <div class="filter-form" style="gap:10px; align-items:flex-end;">
                <div>
                    <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Danh mục</label>
                    <select id="testSzCat" class="form-control" style="min-width:190px;">
                        <c:forEach items="${categories}" var="cat">
                            <option value="${cat.category_id}">${cat.category_name}</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Form dáng</label>
                    <select id="testSzFit" class="form-control" style="min-width:170px;">
                        <option value="REGULAR_FIT">Dáng suông (Regular Fit)</option>
                        <option value="SLIM_FIT">Dáng ôm (Slim Fit)</option>
                        <option value="OVERSIZE">Form rộng (Oversize)</option>
                    </select>
                </div>
                <div>
                    <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Chiều cao (cm)</label>
                    <input type="number" id="testSzHeight" class="form-control" value="172" min="140" max="210" style="width:120px;">
                </div>
                <div>
                    <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Cân nặng (kg)</label>
                    <input type="number" id="testSzWeight" class="form-control" value="68" min="35" max="150" style="width:120px;">
                </div>
                <button type="button" class="btn btn-primary btn-sm" onclick="runSizeConsultTest()">Gợi ý Size</button>
                <div id="testSzOutput" style="font-size:13px; font-weight:600; padding:6px 12px; border-radius:var(--radius-control); background:var(--surface); border:1px solid var(--border); min-width:180px;">
                    Chưa kiểm tra
                </div>
            </div>
        </div>
    </c:if>

    <%-- BẢNG DỮ LIỆU CHUYÊN BIỆT THEO TỪNG TAB --%>
    <div class="table-wrap">
        <c:choose>
            <%-- TAB 1: DANH MỤC (UC001 - UC005) --%>
            <c:when test="${activeCatTab == 'categories'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th>Tên danh mục &amp; Cây phân cấp</th>
                        <th>Slug đường dẫn</th>
                        <th>Mô tả</th>
                        <th style="width:80px; text-align:center;">Thứ tự</th>
                        <th style="width:80px; text-align:right;">Số SP</th>
                        <th style="width:110px; text-align:center;">Trạng thái</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty r.parent_id}">
                                        <span style="color:var(--muted); margin-right:4px;">↳</span>
                                        <strong style="font-weight:600;"><c:out value="${r.category_name}"/></strong>
                                        <div style="font-size:11.5px; color:var(--muted); margin-left:14px;">Thuộc: <c:out value="${r.parent_name}"/></div>
                                    </c:when>
                                    <c:otherwise>
                                        <strong style="font-weight:600;"><c:out value="${r.category_name}"/></strong>
                                        <span class="badge badge-neutral" style="margin-left:6px; font-size:10.5px;">Gốc</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="font-mono" style="font-size:12.5px; color:var(--muted);"><c:out value="${r.slug}"/></td>
                            <td style="font-size:12.5px; color:var(--muted);"><c:out value="${r.description}"/></td>
                            <td class="text-center tabular">
                                <c:choose>
                                    <c:when test="${not empty r.parent_id}">
                                        <span class="font-mono" style="font-size:12px; color:var(--muted);">${r.parent_order}.${r.display_order}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-neutral font-mono" style="font-weight:600;">${r.display_order}</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="text-right tabular" style="font-weight:600;">${r.product_count}</td>
                            <td class="text-center">
                                <span class="badge ${r.is_active ? 'badge-success' : 'badge-neutral'}">${r.is_active ? 'Hoạt động' : 'Tạm ẩn'}</span>
                            </td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Sửa danh mục"
                                            data-id="${r.category_id}" data-name="${fn:escapeXml(r.category_name)}"
                                            data-slug="${fn:escapeXml(r.slug)}" data-parent="${not empty r.parent_id ? r.parent_id : 0}"
                                            data-order="${r.display_order}" data-desc="${fn:escapeXml(r.description)}"
                                            data-active="${r.is_active ? '1' : '0'}"
                                            onclick="openCategoryEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa danh mục này? Hệ thống sẽ kiểm tra ràng buộc sản phẩm & danh mục con.');">
                                        <input type="hidden" name="action" value="deleteCategory">
                                        <input type="hidden" name="categoryId" value="${r.category_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa danh mục">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:28px;">Không có danh mục nào phù hợp.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB 2: BỘ SƯU TẬP (UC006 - UC009) --%>
            <c:when test="${activeCatTab == 'collections'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th>Tên bộ sưu tập</th>
                        <th style="width:130px;">Mùa</th>
                        <th>Banner &amp; Mô tả</th>
                        <th style="width:160px;">Thời gian</th>
                        <th style="width:80px; text-align:right;">Số SP</th>
                        <th style="width:100px; text-align:center;">Trạng thái</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td><strong><c:out value="${r.collection_name}"/></strong></td>
                            <td>
                                <span class="badge badge-neutral">
                                    <c:choose>
                                        <c:when test="${r.season == 'FALL_WINTER'}">Thu Đông</c:when>
                                        <c:when test="${r.season == 'SPRING_SUMMER'}">Xuân Hè</c:when>
                                        <c:otherwise>Cả năm</c:otherwise>
                                    </c:choose>
                                </span>
                            </td>
                            <td style="font-size:12.5px; color:var(--muted);">
                                <div class="font-mono" style="font-size:11.5px;"><c:out value="${r.banner_image_url}"/></div>
                                <div><c:out value="${r.description}"/></div>
                            </td>
                            <td class="font-mono" style="font-size:12px;">
                                <c:out value="${not empty r.start_date ? r.start_date : '--'}"/> → <c:out value="${not empty r.end_date ? r.end_date : '--'}"/>
                            </td>
                            <td class="text-right tabular" style="font-weight:600;">${r.product_count}</td>
                            <td class="text-center">
                                <span class="badge ${r.is_active ? 'badge-success' : 'badge-neutral'}">${r.is_active ? 'Đang chạy' : 'Tạm ẩn'}</span>
                            </td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Sửa bộ sưu tập"
                                            data-id="${r.collection_id}" data-name="${fn:escapeXml(r.collection_name)}"
                                            data-season="${fn:escapeXml(r.season)}" data-banner="${fn:escapeXml(r.banner_image_url)}"
                                            data-desc="${fn:escapeXml(r.description)}" data-start="${fn:escapeXml(r.start_date)}"
                                            data-end="${fn:escapeXml(r.end_date)}" data-active="${r.is_active ? '1' : '0'}"
                                            onclick="openCollectionEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa bộ sưu tập này? Các sản phẩm thuộc bộ sưu tập sẽ được đưa về mặc định.');">
                                        <input type="hidden" name="action" value="deleteCollection">
                                        <input type="hidden" name="collectionId" value="${r.collection_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa bộ sưu tập">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:28px;">Chưa có bộ sưu tập nào.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB 3: BẢNG MÀU SẮC (UC010 - UC013) --%>
            <c:when test="${activeCatTab == 'colors'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th style="width:70px; text-align:center;">Mẫu màu</th>
                        <th>Tên màu sắc</th>
                        <th style="width:120px;">Mã Hex</th>
                        <th style="width:140px;">Nhóm màu</th>
                        <th style="width:110px; text-align:right;">Biến thể dùng</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td class="text-center">
                                <span style="display:inline-block; width:24px; height:24px; border-radius:4px; border:1px solid var(--border); background:${fn:escapeXml(r.hex_code)}; vertical-align:middle;"></span>
                            </td>
                            <td><strong><c:out value="${r.color_name}"/></strong></td>
                            <td class="font-mono"><c:out value="${r.hex_code}"/></td>
                            <td><span class="badge badge-neutral"><c:out value="${r.color_group}"/></span></td>
                            <td class="text-right tabular">${r.variant_count}</td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Sửa màu sắc"
                                            data-id="${r.color_id}" data-name="${fn:escapeXml(r.color_name)}"
                                            data-hex="${fn:escapeXml(r.hex_code)}" data-group="${fn:escapeXml(r.color_group)}"
                                            onclick="openColorEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa mã màu này? Hệ thống sẽ kiểm tra biến thể & ảnh đang dùng.');">
                                        <input type="hidden" name="action" value="deleteColor">
                                        <input type="hidden" name="colorId" value="${r.color_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa màu sắc">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB 4: BẢNG KÍCH CỠ (UC014 - UC017) --%>
            <c:when test="${activeCatTab == 'sizes'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th>Mã Kích cỡ (Size)</th>
                        <th>Nhóm trang phục</th>
                        <th style="width:120px; text-align:center;">Thứ tự hiển thị</th>
                        <th style="width:110px; text-align:right;">Biến thể dùng</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td><span class="badge badge-neutral font-mono" style="font-size:13px;"><c:out value="${r.size_code}"/></span></td>
                            <td><c:out value="${r.category_type}"/></td>
                            <td class="text-center tabular" style="font-weight:600;">${r.display_order}</td>
                            <td class="text-right tabular">${r.variant_count}</td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Sửa kích cỡ & thứ tự"
                                            data-id="${r.size_id}" data-code="${fn:escapeXml(r.size_code)}"
                                            data-type="${fn:escapeXml(r.category_type)}" data-order="${r.display_order}"
                                            onclick="openSizeEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa kích cỡ này? Hệ thống sẽ kiểm tra ràng buộc biến thể & bảng size.');">
                                        <input type="hidden" name="action" value="deleteSize">
                                        <input type="hidden" name="sizeId" value="${r.size_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa kích cỡ">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB 5: SIZE CHART CHUẨN (UC018 - UC021) --%>
            <c:when test="${activeCatTab == 'sizechart'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th>Danh mục</th>
                        <th style="width:70px; text-align:center;">Size</th>
                        <th style="text-align:center;">Chiều cao (cm)</th>
                        <th style="text-align:center;">Cân nặng (kg)</th>
                        <th style="text-align:center;">Vòng ngực (cm)</th>
                        <th style="text-align:center;">Vòng eo (cm)</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td><strong><c:out value="${r.category_name}"/></strong></td>
                            <td class="text-center"><span class="badge badge-neutral font-mono"><c:out value="${r.size_code}"/></span></td>
                            <td class="text-center tabular">${r.min_height_cm} – ${r.max_height_cm}</td>
                            <td class="text-center tabular">${r.min_weight_kg} – ${r.max_weight_kg}</td>
                            <td class="text-center tabular">${r.min_chest_cm} – ${r.max_chest_cm}</td>
                            <td class="text-center tabular">${r.min_waist_cm} – ${r.max_waist_cm}</td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Sửa thông số đo"
                                            data-id="${r.chart_detail_id}" data-cat="${r.category_id}" data-size="${r.size_id}"
                                            data-minh="${r.min_height_cm}" data-maxh="${r.max_height_cm}"
                                            data-minw="${r.min_weight_kg}" data-maxw="${r.max_weight_kg}"
                                            data-minc="${r.min_chest_cm}" data-maxc="${r.max_chest_cm}"
                                            data-minwa="${r.min_waist_cm}" data-maxwa="${r.max_waist_cm}"
                                            onclick="openSizeChartEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa dòng thông số Size Chart này?');">
                                        <input type="hidden" name="action" value="deleteSizeChart">
                                        <input type="hidden" name="chartDetailId" value="${r.chart_detail_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa thông số">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="8" style="text-align:center;color:var(--muted);padding:28px;">Chưa có bảng thông số Size Chart cho bộ lọc này.</td></tr>
                    </c:if>
                    </tbody>
                </table>
            </c:when>

            <%-- TAB 6: QUY TẮC TƯ VẤN SIZE (UC022 - UC025) --%>
            <c:when test="${activeCatTab == 'sizerules'}">
                <table class="styled-table duna-datatable">
                    <thead>
                    <tr>
                        <th style="width:48px; text-align:center;">STT</th>
                        <th>Danh mục</th>
                        <th style="width:150px;">Form dáng</th>
                        <th style="text-align:center;">Khoảng chiều cao (cm)</th>
                        <th style="text-align:center;">Khoảng cân nặng (kg)</th>
                        <th style="width:110px; text-align:center;">Size gợi ý</th>
                        <th style="width:100px; text-align:center;">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${rows}" var="r" varStatus="st">
                        <tr>
                            <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                            <td><strong><c:out value="${r.category_name}"/></strong></td>
                            <td>
                                <span class="badge badge-neutral">
                                    <c:choose>
                                        <c:when test="${r.form_fit == 'SLIM_FIT'}">Dáng ôm (Slim)</c:when>
                                        <c:when test="${r.form_fit == 'OVERSIZE'}">Form rộng (Oversize)</c:when>
                                        <c:otherwise>Dáng suông (Regular)</c:otherwise>
                                    </c:choose>
                                </span>
                            </td>
                            <td class="text-center tabular">${r.height_min} – ${r.height_max} cm</td>
                            <td class="text-center tabular">${r.weight_min} – ${r.weight_max} kg</td>
                            <td class="text-center"><span class="badge badge-success font-mono">${r.size_code}</span></td>
                            <td class="text-center">
                                <div style="display:inline-flex; gap:4px;">
                                    <button type="button" class="btn-icon-sm" title="Điều chỉnh quy tắc"
                                            data-id="${r.rule_id}" data-cat="${r.category_id}" data-fit="${fn:escapeXml(r.form_fit)}"
                                            data-hmin="${r.height_min}" data-hmax="${r.height_max}"
                                            data-wmin="${r.weight_min}" data-wmax="${r.weight_max}"
                                            data-size="${r.recommended_size_id}"
                                            onclick="openSizeRuleEdit(this)">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                                    </button>
                                    <form method="post" action="${pageContext.request.contextPath}/categories" style="display:inline;margin:0;" onsubmit="return confirm('Xóa quy tắc tư vấn Size này?');">
                                        <input type="hidden" name="action" value="deleteSizeRule">
                                        <input type="hidden" name="ruleId" value="${r.rule_id}">
                                        <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa quy tắc">
                                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty rows}">
                        <tr><td colspan="7" style="text-align:center;color:var(--muted);padding:28px;">Chưa có quy tắc tư vấn Size phù hợp.</td></tr>
                    </c:if>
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

<%-- MODAL 1: THÊM / SỬA DANH MỤC (UC002, UC003, UC005) --%>
<div class="modal-bg" id="modalCategory">
    <div class="modal-box">
        <button type="button" class="close-btn" onclick="closeCatModal('modalCategory')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="catModalTitle">Thêm danh mục mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="catAction" value="createCategory">
            <input type="hidden" name="categoryId" id="catId">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Tên danh mục <span style="color:var(--negative)">*</span></label>
                        <input type="text" name="categoryName" id="catName" class="form-control" required placeholder="Áo Polo Nam DUNA">
                    </div>
                    <div>
                        <label>Slug đường dẫn SEO</label>
                        <input type="text" name="slug" id="catSlug" class="form-control" placeholder="Tự tạo nếu để trống">
                    </div>
                    <div>
                        <label>Danh mục cha (Cấp 1 để trống)</label>
                        <select name="parentId" id="catParent" class="form-control">
                            <option value="0">-- Danh mục gốc (Cấp 1) --</option>
                            <c:forEach items="${categories}" var="cat">
                                <option value="${cat.category_id}">${not empty cat.parent_id ? '↳ ' : ''}${cat.category_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Thứ tự hiển thị</label>
                        <input type="number" name="displayOrder" id="catOrder" class="form-control" value="1" min="0">
                    </div>
                    <div class="full">
                        <label>Mô tả danh mục</label>
                        <textarea name="description" id="catDesc" class="form-control" rows="2"></textarea>
                    </div>
                    <div id="catActiveWrap" class="full" style="display:none; align-items:center; gap:8px;">
                        <select name="isActive" id="catActive" class="form-control" style="max-width:200px;">
                            <option value="1">Đang hoạt động</option>
                            <option value="0">Tạm ẩn</option>
                        </select>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalCategory')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu danh mục</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 2: THÊM / SỬA BỘ SƯU TẬP (UC007, UC008) --%>
<div class="modal-bg" id="modalCollection">
    <div class="modal-box">
        <button type="button" class="close-btn" onclick="closeCatModal('modalCollection')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="colModalTitle">Thêm bộ sưu tập mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="colAction" value="createCollection">
            <input type="hidden" name="collectionId" id="colId">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Tên bộ sưu tập <span style="color:var(--negative)">*</span></label>
                        <input type="text" name="collectionName" id="colName" class="form-control" required placeholder="DUNA Smart Casual 2026">
                    </div>
                    <div>
                        <label>Mùa thời trang</label>
                        <select name="season" id="colSeason" class="form-control">
                            <option value="FALL_WINTER">Thu Đông (FALL_WINTER)</option>
                            <option value="SPRING_SUMMER">Xuân Hè (SPRING_SUMMER)</option>
                            <option value="ALL_SEASON">Cả năm (ALL_SEASON)</option>
                        </select>
                    </div>
                    <div class="full">
                        <label>URL hình ảnh Banner</label>
                        <input type="text" name="bannerImageUrl" id="colBanner" class="form-control" placeholder="/assets/banner_fw2026.jpg">
                    </div>
                    <div>
                        <label>Ngày bắt đầu</label>
                        <input type="date" name="startDate" id="colStart" class="form-control">
                    </div>
                    <div>
                        <label>Ngày kết thúc</label>
                        <input type="date" name="endDate" id="colEnd" class="form-control">
                    </div>
                    <div class="full">
                        <label>Mô tả bộ sưu tập</label>
                        <textarea name="description" id="colDesc" class="form-control" rows="2"></textarea>
                    </div>
                    <div id="colActiveWrap" class="full" style="display:none;">
                        <select name="isActive" id="colActive" class="form-control" style="max-width:200px;">
                            <option value="1">Đang chạy</option>
                            <option value="0">Tạm ẩn</option>
                        </select>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalCollection')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu bộ sưu tập</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 3: THÊM / SỬA MÀU SẮC (UC011, UC012) --%>
<div class="modal-bg" id="modalColor">
    <div class="modal-box" style="max-width:460px;">
        <button type="button" class="close-btn" onclick="closeCatModal('modalColor')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="clrModalTitle">Thêm màu sắc mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="clrAction" value="createColor">
            <input type="hidden" name="colorId" id="clrId">
            <div class="modal-body">
                <div class="form-grid">
                    <div class="full">
                        <label>Tên màu <span style="color:var(--negative)">*</span></label>
                        <input type="text" name="colorName" id="clrName" class="form-control" required placeholder="Xanh Navy Đậm">
                    </div>
                    <div>
                        <label>Mã Hex trực quan</label>
                        <div style="display:flex; gap:8px; align-items:center;">
                            <input type="color" id="clrPicker" value="#1F4E79" style="width:42px;height:36px;padding:2px;border:1px solid var(--border);border-radius:4px;" oninput="document.getElementById('clrHex').value=this.value.toUpperCase()">
                            <input type="text" name="hexCode" id="clrHex" class="form-control font-mono" value="#1F4E79" required oninput="if(/^#[0-9A-Fa-f]{6}$/.test(this.value)) document.getElementById('clrPicker').value=this.value">
                        </div>
                    </div>
                    <div>
                        <label>Nhóm màu (color_group)</label>
                        <input type="text" name="colorGroup" id="clrGroup" class="form-control" value="BLUE" placeholder="BLUE, BLACK, WHITE, BEIGE...">
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalColor')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu màu sắc</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 4: THÊM / SỬA KÍCH CỠ (UC015, UC016) --%>
<div class="modal-bg" id="modalSize">
    <div class="modal-box" style="max-width:460px;">
        <button type="button" class="close-btn" onclick="closeCatModal('modalSize')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="szModalTitle">Thêm kích cỡ mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="szAction" value="createSize">
            <input type="hidden" name="sizeId" id="szId">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Mã Size <span style="color:var(--negative)">*</span></label>
                        <input type="text" name="sizeCode" id="szCode" class="form-control" required placeholder="XL, 32...">
                    </div>
                    <div>
                        <label>Nhóm trang phục</label>
                        <select name="categoryType" id="szType" class="form-control">
                            <option value="SHIRT">Áo (SHIRT)</option>
                            <option value="PANTS">Quần (PANTS)</option>
                            <option value="SUIT">Vest / Blazer (SUIT)</option>
                            <option value="SHOES">Giày (SHOES)</option>
                            <option value="ACCESSORY">Phụ kiện (ACCESSORY)</option>
                        </select>
                    </div>
                    <div class="full">
                        <label>Thứ tự sắp xếp</label>
                        <input type="number" name="displayOrder" id="szOrder" class="form-control" value="1" min="0" required>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalSize')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu kích cỡ</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 5: THÊM / SỬA SIZE CHART (UC019, UC020) --%>
<div class="modal-bg" id="modalSizeChart">
    <div class="modal-box">
        <button type="button" class="close-btn" onclick="closeCatModal('modalSizeChart')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="scModalTitle">Thêm thông số Size Chart</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="scAction" value="createSizeChart">
            <input type="hidden" name="chartDetailId" id="scId">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Danh mục</label>
                        <select name="categoryId" id="scCat" class="form-control">
                            <c:forEach items="${categories}" var="cat">
                                <option value="${cat.category_id}">${cat.category_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Kích cỡ (Size)</label>
                        <select name="sizeId" id="scSize" class="form-control">
                            <c:forEach items="${sizes}" var="sz">
                                <option value="${sz.size_id}">${sz.size_code} (${sz.category_type})</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div><label>Cao tối thiểu (cm)</label><input type="number" step="0.5" name="minHeightCm" id="scMinH" class="form-control" value="165" required></div>
                    <div><label>Cao tối đa (cm)</label><input type="number" step="0.5" name="maxHeightCm" id="scMaxH" class="form-control" value="172" required></div>
                    <div><label>Nặng tối thiểu (kg)</label><input type="number" step="0.5" name="minWeightKg" id="scMinW" class="form-control" value="58" required></div>
                    <div><label>Nặng tối đa (kg)</label><input type="number" step="0.5" name="maxWeightKg" id="scMaxW" class="form-control" value="65" required></div>
                    <div><label>Ngực tối thiểu (cm)</label><input type="number" step="0.5" name="minChestCm" id="scMinC" class="form-control" value="88"></div>
                    <div><label>Ngực tối đa (cm)</label><input type="number" step="0.5" name="maxChestCm" id="scMaxC" class="form-control" value="94"></div>
                    <div><label>Eo tối thiểu (cm)</label><input type="number" step="0.5" name="minWaistCm" id="scMinWa" class="form-control" value="74"></div>
                    <div><label>Eo tối đa (cm)</label><input type="number" step="0.5" name="maxWaistCm" id="scMaxWa" class="form-control" value="80"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalSizeChart')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu thông số</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL 6: THÊM / SỬA QUY TẮC TƯ VẤN SIZE (UC023, UC024) --%>
<div class="modal-bg" id="modalSizeRule">
    <div class="modal-box">
        <button type="button" class="close-btn" onclick="closeCatModal('modalSizeRule')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="srModalTitle">Thêm quy tắc tư vấn Size</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/categories">
            <input type="hidden" name="action" id="srAction" value="createSizeRule">
            <input type="hidden" name="ruleId" id="srId">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Danh mục</label>
                        <select name="categoryId" id="srCat" class="form-control">
                            <c:forEach items="${categories}" var="cat">
                                <option value="${cat.category_id}">${cat.category_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Form dáng</label>
                        <select name="formFit" id="srFit" class="form-control">
                            <option value="REGULAR_FIT">Dáng suông (REGULAR_FIT)</option>
                            <option value="SLIM_FIT">Dáng ôm (SLIM_FIT)</option>
                            <option value="OVERSIZE">Form rộng (OVERSIZE)</option>
                        </select>
                    </div>
                    <div><label>Chiều cao từ (cm)</label><input type="number" step="0.5" name="heightMin" id="srHMin" class="form-control" value="165" required></div>
                    <div><label>Chiều cao đến (cm)</label><input type="number" step="0.5" name="heightMax" id="srHMax" class="form-control" value="172" required></div>
                    <div><label>Cân nặng từ (kg)</label><input type="number" step="0.5" name="weightMin" id="srWMin" class="form-control" value="58" required></div>
                    <div><label>Cân nặng đến (kg)</label><input type="number" step="0.5" name="weightMax" id="srWMax" class="form-control" value="65" required></div>
                    <div class="full">
                        <label>Size gợi ý</label>
                        <select name="recommendedSizeId" id="srSize" class="form-control">
                            <c:forEach items="${sizes}" var="sz">
                                <option value="${sz.size_id}">${sz.size_code} (${sz.category_type})</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeCatModal('modalSizeRule')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu quy tắc</button>
            </div>
        </form>
    </div>
</div>

<script>
function openCatModal(id) { var el = document.getElementById(id); if (el) el.classList.add('open'); }
function closeCatModal(id) { var el = document.getElementById(id); if (el) el.classList.remove('open'); }
document.querySelectorAll('.modal-bg').forEach(function(el) {
    el.addEventListener('click', function(e) { if (e.target === el) el.classList.remove('open'); });
});

function openCategoryModal() {
    document.getElementById('catModalTitle').textContent = 'Thêm danh mục thời trang mới';
    document.getElementById('catAction').value = 'createCategory';
    document.getElementById('catId').value = '';
    document.getElementById('catName').value = '';
    document.getElementById('catSlug').value = '';
    document.getElementById('catParent').value = '0';
    document.getElementById('catOrder').value = '1';
    document.getElementById('catDesc').value = '';
    document.getElementById('catActiveWrap').style.display = 'none';
    openCatModal('modalCategory');
}
function openCategoryEdit(btn) {
    var d = btn.dataset;
    document.getElementById('catModalTitle').textContent = 'Cập nhật danh mục';
    document.getElementById('catAction').value = 'updateCategory';
    document.getElementById('catId').value = d.id;
    document.getElementById('catName').value = d.name || '';
    document.getElementById('catSlug').value = d.slug || '';
    document.getElementById('catParent').value = d.parent || '0';
    document.getElementById('catOrder').value = d.order || '0';
    document.getElementById('catDesc').value = d.desc || '';
    document.getElementById('catActive').value = d.active === '0' ? '0' : '1';
    document.getElementById('catActiveWrap').style.display = 'flex';
    openCatModal('modalCategory');
}

function openCollectionModal() {
    document.getElementById('colModalTitle').textContent = 'Thêm bộ sưu tập mới';
    document.getElementById('colAction').value = 'createCollection';
    document.getElementById('colId').value = '';
    document.getElementById('colName').value = '';
    document.getElementById('colSeason').value = 'FALL_WINTER';
    document.getElementById('colBanner').value = '/assets/banner_duna.jpg';
    document.getElementById('colStart').value = '';
    document.getElementById('colEnd').value = '';
    document.getElementById('colDesc').value = '';
    document.getElementById('colActiveWrap').style.display = 'none';
    openCatModal('modalCollection');
}
function openCollectionEdit(btn) {
    var d = btn.dataset;
    document.getElementById('colModalTitle').textContent = 'Cập nhật bộ sưu tập';
    document.getElementById('colAction').value = 'updateCollection';
    document.getElementById('colId').value = d.id;
    document.getElementById('colName').value = d.name || '';
    document.getElementById('colSeason').value = d.season || 'ALL_SEASON';
    document.getElementById('colBanner').value = d.banner || '';
    document.getElementById('colStart').value = d.start || '';
    document.getElementById('colEnd').value = d.end || '';
    document.getElementById('colDesc').value = d.desc || '';
    document.getElementById('colActive').value = d.active === '0' ? '0' : '1';
    document.getElementById('colActiveWrap').style.display = 'block';
    openCatModal('modalCollection');
}

function openColorModal() {
    document.getElementById('clrModalTitle').textContent = 'Thêm mã màu mới';
    document.getElementById('clrAction').value = 'createColor';
    document.getElementById('clrId').value = '';
    document.getElementById('clrName').value = '';
    document.getElementById('clrHex').value = '#1F4E79';
    document.getElementById('clrPicker').value = '#1F4E79';
    document.getElementById('clrGroup').value = 'BLUE';
    openCatModal('modalColor');
}
function openColorEdit(btn) {
    var d = btn.dataset;
    document.getElementById('clrModalTitle').textContent = 'Cập nhật màu sắc';
    document.getElementById('clrAction').value = 'updateColor';
    document.getElementById('clrId').value = d.id;
    document.getElementById('clrName').value = d.name || '';
    var hex = d.hex || '#1F4E79';
    document.getElementById('clrHex').value = hex;
    if (/^#[0-9A-Fa-f]{6}$/.test(hex)) document.getElementById('clrPicker').value = hex;
    document.getElementById('clrGroup').value = d.group || 'OTHER';
    openCatModal('modalColor');
}

function openSizeModal() {
    document.getElementById('szModalTitle').textContent = 'Thêm kích cỡ mới';
    document.getElementById('szAction').value = 'createSize';
    document.getElementById('szId').value = '';
    document.getElementById('szCode').value = '';
    document.getElementById('szType').value = 'SHIRT';
    document.getElementById('szOrder').value = '1';
    openCatModal('modalSize');
}
function openSizeEdit(btn) {
    var d = btn.dataset;
    document.getElementById('szModalTitle').textContent = 'Cập nhật kích cỡ & thứ tự';
    document.getElementById('szAction').value = 'updateSize';
    document.getElementById('szId').value = d.id;
    document.getElementById('szCode').value = d.code || '';
    document.getElementById('szType').value = d.type || 'SHIRT';
    document.getElementById('szOrder').value = d.order || '1';
    openCatModal('modalSize');
}

function openSizeChartModal() {
    document.getElementById('scModalTitle').textContent = 'Thêm thông số Size Chart';
    document.getElementById('scAction').value = 'createSizeChart';
    document.getElementById('scId').value = '';
    openCatModal('modalSizeChart');
}
function openSizeChartEdit(btn) {
    var d = btn.dataset;
    document.getElementById('scModalTitle').textContent = 'Cập nhật số đo Size Chart';
    document.getElementById('scAction').value = 'updateSizeChart';
    document.getElementById('scId').value = d.id;
    document.getElementById('scCat').value = d.cat;
    document.getElementById('scSize').value = d.size;
    document.getElementById('scMinH').value = d.minh;
    document.getElementById('scMaxH').value = d.maxh;
    document.getElementById('scMinW').value = d.minw;
    document.getElementById('scMaxW').value = d.maxw;
    document.getElementById('scMinC').value = d.minc;
    document.getElementById('scMaxC').value = d.maxc;
    document.getElementById('scMinWa').value = d.minwa;
    document.getElementById('scMaxWa').value = d.maxwa;
    openCatModal('modalSizeChart');
}

function openSizeRuleModal() {
    document.getElementById('srModalTitle').textContent = 'Thêm quy tắc tư vấn Size';
    document.getElementById('srAction').value = 'createSizeRule';
    document.getElementById('srId').value = '';
    openCatModal('modalSizeRule');
}
function openSizeRuleEdit(btn) {
    var d = btn.dataset;
    document.getElementById('srModalTitle').textContent = 'Điều chỉnh quy tắc tư vấn Size';
    document.getElementById('srAction').value = 'updateSizeRule';
    document.getElementById('srId').value = d.id;
    document.getElementById('srCat').value = d.cat;
    document.getElementById('srFit').value = d.fit;
    document.getElementById('srHMin').value = d.hmin;
    document.getElementById('srHMax').value = d.hmax;
    document.getElementById('srWMin').value = d.wmin;
    document.getElementById('srWMax').value = d.wmax;
    document.getElementById('srSize').value = d.size;
    openCatModal('modalSizeRule');
}

function runSizeConsultTest() {
    var catId = document.getElementById('testSzCat').value;
    var fit = document.getElementById('testSzFit').value;
    var h = document.getElementById('testSzHeight').value;
    var w = document.getElementById('testSzWeight').value;
    var out = document.getElementById('testSzOutput');
    out.textContent = 'Đang tra cứu...';
    fetch('${pageContext.request.contextPath}/categories?action=testRecommendSize&categoryId=' + encodeURIComponent(catId) + '&formFit=' + encodeURIComponent(fit) + '&heightCm=' + encodeURIComponent(h) + '&weightKg=' + encodeURIComponent(w), {
        headers: { 'Accept': 'application/json' }
    }).then(function(r) { return r.json(); }).then(function(res) {
        if (res && res.ok && res.size) {
            out.style.color = 'var(--positive)';
            out.textContent = 'Gợi ý chuẩn: Size ' + res.size;
            if (window.dunaToast) window.dunaToast('Tư vấn Size gợi ý: ' + res.size, 'success');
        } else {
            out.style.color = 'var(--warning)';
            out.textContent = 'Chưa khớp quy tắc nào';
        }
    }).catch(function() {
        out.style.color = 'var(--negative)';
        out.textContent = 'Lỗi tra cứu quy tắc';
    });
}
document.addEventListener('DOMContentLoaded', function() {
    try {
        var sp = new URLSearchParams(window.location.search);
        if (sp.get('open') === 'add') {
            var tab = '${activeCatTab}';
            if (tab === 'collections') openCollectionModal();
            else if (tab === 'colors') openColorModal();
            else if (tab === 'sizes') openSizeModal();
            else if (tab === 'sizechart') openSizeChartModal();
            else if (tab === 'sizerules') openSizeRuleModal();
            else openCategoryModal();
            if (window.history && window.history.replaceState) {
                sp.delete('open');
                var qs = sp.toString();
                window.history.replaceState({}, '', window.location.pathname + (qs ? '?' + qs : ''));
            }
        }
    } catch (e) {}
});
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
