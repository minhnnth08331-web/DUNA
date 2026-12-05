<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Phối Đồ Outfits, Phối Màu &amp; CMS — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="marketing" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Phối Đồ Outfits, Quy Tắc Phối Màu &amp; Cẩm Nang CMS</h1>
            <p class="page-subtitle">Quản lý bộ phối đồ nam DUNA, hoàn cảnh diện đồ, 4 dạng vóc dáng, quy tắc phối màu, Engine gợi ý, tủ đồ &amp; bài viết Blog</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/promotions" class="btn btn-outline btn-sm">Khuyến mãi &amp; Voucher</a>
            <a href="${pageContext.request.contextPath}/finance?uc=UC248" class="btn btn-secondary btn-sm">Hiệu quả Outfit</a>
        </div>
    </div>

    <div class="duna-tabs">
        <a href="${pageContext.request.contextPath}/marketing?uc=UC163" class="duna-tab ${activeTab == 'outfits' ? 'active' : ''}">1. Bộ Phối Đồ Outfits</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC159" class="duna-tab ${activeTab == 'occasions' ? 'active' : ''}">2. Hoàn Cảnh Diện Đồ</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC174" class="duna-tab ${activeTab == 'rules' ? 'active' : ''}">3. Vóc Dáng &amp; Phối Màu</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC179" class="duna-tab ${activeTab == 'engine' ? 'active' : ''}">4. Engine Gợi Ý &amp; Tủ Đồ</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC240" class="duna-tab ${activeTab == 'blog' ? 'active' : ''}">5. Bài Viết Blog CMS</a>
        <a href="${pageContext.request.contextPath}/marketing?uc=UC197" class="duna-tab ${activeTab == 'banners' ? 'active' : ''}">6. Banner Website</a>
    </div>

    <c:choose>
        <%-- ==================== TAB 1: OUTFITS & ITEMS ==================== --%>
        <c:when test="${activeTab == 'outfits'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                    <input type="hidden" name="uc" value="UC187">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo tên hoặc mã Outfit...">
                    </div>
                    <select name="formalLevel" class="form-control" style="min-width:210px;">
                        <option value="0">-- Tất cả mức trang trọng --</option>
                        <option value="1" ${formalLevel == 1 ? 'selected' : ''}>Từ mức 1 (Thoải mái)</option>
                        <option value="3" ${formalLevel == 3 ? 'selected' : ''}>Từ mức 3 (Smart Casual)</option>
                        <option value="4" ${formalLevel == 4 ? 'selected' : ''}>Từ mức 4 (Công sở / Vest)</option>
                        <option value="5" ${formalLevel == 5 ? 'selected' : ''}>Mức 5 (Lễ tiệc / Formal)</option>
                    </select>
                    <button type="submit" class="btn btn-secondary btn-sm">Lọc Outfit</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Tạo Bộ Phối Đồ (Outfit) mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid">
                    <input type="hidden" name="action" value="addOutfit">
                    <div class="duna-field">
                        <label class="form-label">Tên bộ phối đồ *</label>
                        <input type="text" name="outfitName" class="form-control" placeholder="VD: Smart Casual Công Sở" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Hoàn cảnh</label>
                        <select name="occasionId" class="form-control">
                            <c:forEach items="${occasionsList}" var="oc"><option value="${oc.occasion_id}">${oc.occasion_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Phong cách</label>
                        <select name="styleType" class="form-control">
                            <option value="SMART_CASUAL">Smart Casual</option>
                            <option value="FORMAL">Công sở / Formal</option>
                            <option value="CASUAL">Dạo phố / Casual</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Vóc dáng mục tiêu</label>
                        <select name="bodyShapeId" class="form-control">
                            <c:forEach items="${bodyShapes}" var="bs"><option value="${bs.body_shape_id}">${bs.shape_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Mô tả phối đồ</label>
                        <input type="text" name="description" class="form-control" placeholder="Ghi chú chất liệu, gợi ý hoàn cảnh mặc...">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Tạo Outfit</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Bộ Phối Đồ Outfits &amp; Giá Combo Ưu Đãi 10%</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã</th><th>Tên bộ phối</th><th>Hoàn cảnh (Level)</th><th>Vóc dáng mục tiêu</th><th>Số món</th><th>Giá gốc / Combo -10%</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="o">
                            <tr>
                                <td><code><c:out value="${o.outfit_code}"/></code></td>
                                <td><strong><c:out value="${o.outfit_name}"/></strong><br><small style="color:var(--muted);"><c:out value="${o.description}"/></small></td>
                                <td><c:out value="${o.occasion_name}"/> <span class="badge badge-neutral">Lv.${o.formal_level}</span></td>
                                <td><span class="badge badge-info"><c:out value="${o.shape_name}"/></span></td>
                                <td class="font-mono">${o.item_count} SP</td>
                                <td class="font-mono">
                                    <fmt:formatNumber value="${o.combo_price}" type="number" maxFractionDigits="0"/> đ &rarr;
                                    <strong style="color:var(--positive);"><fmt:formatNumber value="${o.combo_price * 0.9}" type="number" maxFractionDigits="0"/> đ</strong>
                                </td>
                                <td style="white-space:nowrap;">
                                    <a href="${pageContext.request.contextPath}/marketing?uc=UC165&amp;outfitId=${o.outfit_id}#outfitItemsBox" class="btn btn-outline btn-xs">Chi tiết món</a>
                                    <button type="button" class="btn btn-secondary btn-xs" onclick="openEditOutfitModal('${o.outfit_id}', '${o.target_body_shape_id}', '${o.description}', '${o.thumbnail_url}', '${o.banner_url}')">Sửa / Ảnh</button>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa bộ Outfit này?');">
                                        <input type="hidden" name="action" value="deleteOutfit">
                                        <input type="hidden" name="outfitId" value="${o.outfit_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div id="outfitItemsBox" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(360px,1fr));gap:16px;align-items:start;">
                <div class="duna-card" style="margin-bottom:0;">
                    <h3 class="duna-card-title">Sản phẩm trong Bộ Phối Đồ</h3>
                    <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                        <input type="hidden" name="action" value="addOutfitItem">
                        <div class="duna-field">
                            <label class="form-label">Chọn bộ Outfit</label>
                            <select name="outfitId" class="form-control">
                                <c:forEach items="${resultRows}" var="o"><option value="${o.outfit_id}" ${selectedOutfitId == o.outfit_id ? 'selected' : ''}>${o.outfit_code} - ${o.outfit_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Chọn sản phẩm</label>
                            <select name="productId" class="form-control">
                                <c:forEach items="${productsList}" var="pr"><option value="${pr.product_id}">${pr.product_code} - ${pr.product_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Vai trò món</label>
                            <input type="text" name="itemRole" class="form-control" value="Áo chính" placeholder="VD: Áo chính, Quần...">
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Tùy chọn</label>
                            <div class="duna-inline-row" style="align-items:center;">
                                <label class="duna-inline-check"><input type="checkbox" name="isOptional" value="1"> Món tùy chọn</label>
                                <button type="submit" class="btn btn-primary btn-sm">+ Thêm món</button>
                            </div>
                        </div>
                    </form>
                    <div class="table-wrap">
                        <table class="styled-table">
                            <thead><tr><th>Outfit</th><th>Sản phẩm</th><th>Vai trò</th><th>Loại</th><th>Thao tác</th></tr></thead>
                            <tbody>
                            <c:forEach items="${outfitItems}" var="oi">
                                <c:set var="_oiOpt">${oi.is_optional}</c:set>
                                <tr>
                                    <td><code>${oi.outfit_code}</code></td>
                                    <td><strong><c:out value="${oi.product_name}"/></strong></td>
                                    <td><c:out value="${oi.item_role}"/></td>
                                    <td><span class="badge ${_oiOpt == 'true' || _oiOpt == '1' ? 'badge-neutral' : 'badge-info'}">${_oiOpt == 'true' || _oiOpt == '1' ? 'Tùy chọn' : 'Bắt buộc'}</span></td>
                                    <td style="white-space:nowrap;">
                                        <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                            <input type="hidden" name="action" value="toggleOutfitItemOptional">
                                            <input type="hidden" name="itemId" value="${oi.outfit_item_id}">
                                            <button type="submit" class="btn btn-outline btn-xs">Đổi loại</button>
                                        </form>
                                        <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                            <input type="hidden" name="action" value="deleteOutfitItem">
                                            <input type="hidden" name="itemId" value="${oi.outfit_item_id}">
                                            <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Gỡ</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
                <div class="duna-card" style="margin-bottom:0;">
                    <h3 class="duna-card-title">Thống kê Outfit theo Hoàn cảnh</h3>
                    <div class="table-wrap">
                        <table class="styled-table">
                            <thead><tr><th>Hoàn cảnh</th><th>Mức</th><th>Số Outfit</th></tr></thead>
                            <tbody>
                            <c:forEach items="${occasionStats}" var="st">
                                <tr><td><c:out value="${st.occasion_name}"/></td><td class="font-mono">Lv.${st.formal_level}</td><td class="font-mono"><strong>${st.total_outfits}</strong></td></tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 2: OCCASIONS ==================== --%>
        <c:when test="${activeTab == 'occasions'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                    <input type="hidden" name="uc" value="UC159">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm hoàn cảnh diện đồ...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm hoàn cảnh</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm Hoàn cảnh diện đồ mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid">
                    <input type="hidden" name="action" value="addOccasion">
                    <div class="duna-field">
                        <label class="form-label">Tên hoàn cảnh *</label>
                        <input type="text" name="occasionName" class="form-control" placeholder="VD: Họp đối tác" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Mức độ trang trọng</label>
                        <select name="formalLevel" class="form-control">
                            <option value="1">Mức 1 (Thoải mái)</option>
                            <option value="2">Mức 2 (Thường ngày)</option>
                            <option value="3" selected>Mức 3 (Smart Casual)</option>
                            <option value="4">Mức 4 (Công sở)</option>
                            <option value="5">Mức 5 (Trang trọng)</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Mùa phù hợp</label>
                        <select name="season" class="form-control">
                            <option value="ALL_SEASON">Quanh năm</option>
                            <option value="SPRING_SUMMER">Xuân Hè</option>
                            <option value="AUTUMN_WINTER">Thu Đông</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Điều kiện thời tiết</label>
                        <input type="text" name="weatherCondition" class="form-control" value="Mát mẻ / Trong nhà" placeholder="Thời tiết">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm hoàn cảnh</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Hoàn cảnh diện đồ</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Mã</th><th>Tên hoàn cảnh</th><th>Độ trang trọng</th><th>Mùa</th><th>Thời tiết</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="oc">
                            <tr>
                                <td class="font-mono">
                                    <form id="ocf_${oc.occasion_id}" method="post" action="${pageContext.request.contextPath}/marketing" style="display:none;">
                                        <input type="hidden" name="action" value="updateOccasion">
                                        <input type="hidden" name="occasionId" value="${oc.occasion_id}">
                                    </form>
                                    #${oc.occasion_id}
                                </td>
                                <td><code>${oc.occasion_code}</code></td>
                                <td><strong><c:out value="${oc.occasion_name}"/></strong></td>
                                <td><input type="number" form="ocf_${oc.occasion_id}" name="formalLevel" value="${oc.formal_level}" min="1" max="5" class="form-control" style="width:68px;"></td>
                                <td><input type="text" form="ocf_${oc.occasion_id}" name="season" value="<c:out value='${oc.season}'/>" class="form-control" style="width:135px;"></td>
                                <td><input type="text" form="ocf_${oc.occasion_id}" name="weatherCondition" value="<c:out value='${oc.weather_condition}'/>" class="form-control" style="width:160px;"></td>
                                <td style="white-space:nowrap;">
                                    <button type="submit" form="ocf_${oc.occasion_id}" class="btn btn-outline btn-xs">Lưu</button>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa hoàn cảnh này?');">
                                        <input type="hidden" name="action" value="deleteOccasion">
                                        <input type="hidden" name="occasionId" value="${oc.occasion_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 3: BODY SHAPES & COLOR RULES ==================== --%>
        <c:when test="${activeTab == 'rules'}">
            <div class="duna-card">
                <h3 class="duna-card-title">Danh mục Dạng Vóc Dáng Nam DUNA</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="addBodyShape">
                    <div class="duna-field">
                        <label class="form-label">Tên vóc dáng *</label>
                        <input type="text" name="shapeName" class="form-control" placeholder="VD: Dáng cao gầy" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Mô tả tỷ lệ cơ thể *</label>
                        <input type="text" name="description" class="form-control" placeholder="Đặc điểm vai, ngực, eo..." required>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Lời khuyên chọn đồ DUNA</label>
                        <input type="text" name="stylingTip" class="form-control" placeholder="Gợi ý form Regular/Slim, họa tiết...">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm vóc dáng</button>
                    </div>
                </form>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã</th><th>Dạng vóc dáng</th><th>Mô tả tỷ lệ</th><th>Lời khuyên phối đồ</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${bodyShapes}" var="bs">
                            <tr>
                                <td>
                                    <form id="bsf_${bs.body_shape_id}" method="post" action="${pageContext.request.contextPath}/marketing" style="display:none;">
                                        <input type="hidden" name="action" value="updateBodyShape">
                                        <input type="hidden" name="bodyShapeId" value="${bs.body_shape_id}">
                                    </form>
                                    <code>${bs.shape_code}</code>
                                </td>
                                <td><strong><c:out value="${bs.shape_name}"/></strong></td>
                                <td><input type="text" form="bsf_${bs.body_shape_id}" name="description" value="<c:out value='${bs.description}'/>" class="form-control" style="min-width:200px;"></td>
                                <td><input type="text" form="bsf_${bs.body_shape_id}" name="stylingTip" value="<c:out value='${bs.styling_tip}'/>" class="form-control" style="min-width:200px;" placeholder="Lời khuyên phối đồ"></td>
                                <td><button type="submit" form="bsf_${bs.body_shape_id}" class="btn btn-outline btn-xs">Cập nhật</button></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Bảng Quy Tắc Phối Màu Áo - Quần</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="addColorRule">
                    <div class="duna-field">
                        <label class="form-label">Màu Áo</label>
                        <select name="topColorId" class="form-control">
                            <c:forEach items="${colorsList}" var="c"><option value="${c.color_id}">Áo: ${c.color_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Màu Quần</label>
                        <select name="bottomColorId" class="form-control">
                            <c:forEach items="${colorsList}" var="c"><option value="${c.color_id}">Quần: ${c.color_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Điểm hài hòa (1–5)</label>
                        <input type="number" name="score" min="1" max="5" value="5" class="form-control">
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Mẹo phối màu *</label>
                        <input type="text" name="styleNote" class="form-control" placeholder="Ghi chú phối màu chuẩn lịch lãm..." required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm quy tắc</button>
                    </div>
                </form>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Màu Áo</th><th>Màu Quần</th><th>Điểm (1–5)</th><th>Mẹo phối màu</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="cr">
                            <tr>
                                <td>
                                    <form id="crf_${cr.rule_id}" method="post" action="${pageContext.request.contextPath}/marketing" style="display:none;">
                                        <input type="hidden" name="action" value="updateColorRule">
                                        <input type="hidden" name="ruleId" value="${cr.rule_id}">
                                    </form>
                                    <span style="display:inline-block;width:11px;height:11px;border-radius:2px;background:${cr.top_hex};border:1px solid #cbd5e1;"></span> <strong><c:out value="${cr.top_color}"/></strong>
                                </td>
                                <td><span style="display:inline-block;width:11px;height:11px;border-radius:2px;background:${cr.bottom_hex};border:1px solid #cbd5e1;"></span> <strong><c:out value="${cr.bottom_color}"/></strong></td>
                                <td><input type="number" form="crf_${cr.rule_id}" name="score" min="1" max="5" value="${cr.matching_harmony_score}" class="form-control" style="width:70px;"></td>
                                <td><input type="text" form="crf_${cr.rule_id}" name="styleNote" value="<c:out value='${cr.style_note}'/>" class="form-control" style="min-width:220px;"></td>
                                <td style="white-space:nowrap;">
                                    <button type="submit" form="crf_${cr.rule_id}" class="btn btn-outline btn-xs">Lưu</button>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa quy tắc phối màu?');">
                                        <input type="hidden" name="action" value="deleteColorRule">
                                        <input type="hidden" name="ruleId" value="${cr.rule_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 4: RECOMMENDATION ENGINE & SAVED OUTFITS ==================== --%>
        <c:when test="${activeTab == 'engine'}">
            <div class="duna-section-grid">
                <div class="duna-card">
                    <div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;margin-bottom:12px;">
                        <h3 class="duna-card-title" style="margin:0;">Engine Gợi ý Outfit theo Vóc dáng &amp; Hoàn cảnh</h3>
                        <a href="${pageContext.request.contextPath}/cart" class="btn btn-outline btn-sm">Xem Giỏ hàng Online</a>
                    </div>
                    <form method="get" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                        <input type="hidden" name="uc" value="UC179">
                        <div class="duna-field">
                            <label class="form-label">Vóc dáng</label>
                            <select name="bodyShapeId" class="form-control">
                                <option value="0">-- Mọi vóc dáng --</option>
                                <c:forEach items="${bodyShapes}" var="bs"><option value="${bs.body_shape_id}" ${selectedBodyShapeId == bs.body_shape_id ? 'selected' : ''}>${bs.shape_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Hoàn cảnh</label>
                            <select name="occasionId" class="form-control">
                                <option value="0">-- Mọi hoàn cảnh --</option>
                                <c:forEach items="${occasionsList}" var="oc"><option value="${oc.occasion_id}" ${selectedOccasionId == oc.occasion_id ? 'selected' : ''}>${oc.occasion_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <button type="submit" class="btn btn-primary btn-sm">Gợi ý ngay</button>
                        </div>
                    </form>
                    <div class="table-wrap">
                        <table class="styled-table">
                            <thead><tr><th>Outfit</th><th>Hoàn cảnh / Dáng</th><th>Thao tác 1 chạm</th></tr></thead>
                            <tbody>
                            <c:forEach items="${resultRows}" var="ro">
                                <tr>
                                    <td><strong><c:out value="${ro.outfit_name}"/></strong><br><code>${ro.outfit_code}</code></td>
                                    <td><c:out value="${ro.occasion_name}"/> &bull; <span class="badge badge-info">${ro.shape_name}</span></td>
                                    <td style="white-space:nowrap;">
                                        <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                            <input type="hidden" name="action" value="addOutfitToCart">
                                            <input type="hidden" name="outfitId" value="${ro.outfit_id}">
                                            <button type="submit" class="btn btn-primary btn-xs">+ Giỏ hàng</button>
                                        </form>
                                        <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                            <input type="hidden" name="action" value="logRecommendation">
                                            <input type="hidden" name="userId" value="${selectedUserId}">
                                            <input type="hidden" name="outfitId" value="${ro.outfit_id}">
                                            <button type="submit" class="btn btn-outline btn-xs">Ghi Log</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title">Gợi ý Màu Quần theo Màu Áo</h3>
                    <form method="get" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                        <input type="hidden" name="uc" value="UC180">
                        <div class="duna-field" style="grid-column:span 2;">
                            <label class="form-label">Chọn màu Áo hiện có</label>
                            <select name="topColorId" class="form-control" onchange="this.form.submit()">
                                <option value="0">-- Tất cả màu áo --</option>
                                <c:forEach items="${colorsList}" var="c"><option value="${c.color_id}" ${selectedTopColorId == c.color_id ? 'selected' : ''}>Áo: ${c.color_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <button type="submit" class="btn btn-secondary btn-sm">Gợi ý màu quần</button>
                        </div>
                    </form>
                    <div class="table-wrap">
                        <table class="styled-table">
                            <thead><tr><th>Áo</th><th>Quần tương thích</th><th>Điểm</th><th>Ghi chú</th></tr></thead>
                            <tbody>
                            <c:forEach items="${bottomColors}" var="bc">
                                <tr>
                                    <td><c:out value="${bc.top_color}"/></td>
                                    <td><span style="display:inline-block;width:11px;height:11px;border-radius:2px;background:${bc.bottom_hex};border:1px solid #cbd5e1;"></span> <strong><c:out value="${bc.bottom_color}"/></strong></td>
                                    <td><span class="badge badge-success">${bc.matching_harmony_score}/5</span></td>
                                    <td><small><c:out value="${bc.style_note}"/></small></td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Tủ Đồ Cá Nhân Khách Hàng</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="saveUserOutfit">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="userId" class="form-control">
                            <c:forEach items="${usersList}" var="u"><option value="${u.user_id}" ${selectedUserId == u.user_id ? 'selected' : ''}>${u.full_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Bộ Outfit</label>
                        <select name="outfitId" class="form-control">
                            <c:forEach items="${outfitsList}" var="o"><option value="${o.outfit_id}">${o.outfit_code} - ${o.outfit_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Tên gợi nhớ</label>
                        <input type="text" name="customName" class="form-control" value="Set đồ đi làm yêu thích" placeholder="Tên đặt trong tủ đồ">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Lưu vào tủ đồ</button>
                    </div>
                </form>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Khách hàng</th><th>Tên lưu</th><th>Outfit</th><th>Phong cách</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${savedOutfits}" var="so">
                            <tr>
                                <td><c:out value="${so.user_name}"/></td>
                                <td><strong><c:out value="${so.outfit_name}"/></strong></td>
                                <td><code>${so.outfit_code}</code></td>
                                <td>${so.style_type}</td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;">
                                        <input type="hidden" name="action" value="deleteSavedOutfit">
                                        <input type="hidden" name="savedOutfitId" value="${so.saved_outfit_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 5: BLOG CMS ==================== --%>
        <c:when test="${activeTab == 'blog'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                    <input type="hidden" name="uc" value="UC240">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm tiêu đề hoặc tóm tắt bài viết...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm bài viết</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm bài viết Blog Cẩm nang mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid">
                    <input type="hidden" name="action" value="createPost">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tiêu đề bài viết *</label>
                        <input type="text" name="title" class="form-control" placeholder="VD: Cách phối áo Polo nam thanh lịch đi làm" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Slug URL (tự sinh nếu trống)</label>
                        <input type="text" name="slug" class="form-control" placeholder="cach-phoi-ao-polo">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Trạng thái</label>
                        <select name="status" class="form-control">
                            <option value="PUBLISHED">Xuất bản ngay</option>
                            <option value="DRAFT">Lưu bản nháp</option>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tóm tắt ngắn gọn</label>
                        <input type="text" name="summary" class="form-control" placeholder="Mô tả nội dung chính của bài viết...">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm bài viết</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Bài viết Blog Cẩm nang DUNA</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Tiêu đề</th><th>Slug</th><th>Trạng thái</th><th>Lượt xem</th><th>Ngày xuất bản</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="p">
                            <tr>
                                <td class="font-mono">#${p.post_id}</td>
                                <td><strong><c:out value="${p.title}"/></strong><c:if test="${p.summary != null}"><br><small style="color:var(--muted);"><c:out value="${p.summary}"/></small></c:if></td>
                                <td><code><c:out value="${p.slug}"/></code></td>
                                <td><span class="badge ${p.status == 'PUBLISHED' ? 'badge-success' : 'badge-warning'}">${p.status}</span></td>
                                <td class="font-mono">${p.view_count}</td>
                                <td class="font-mono">${p.published_at}</td>
                                <td style="white-space:nowrap;">
                                    <button type="button" class="btn btn-outline btn-xs" onclick="openEditPostModal('${p.post_id}','${p.title}','${p.summary}','${p.status}')">Sửa</button>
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
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 6: BANNERS ==================== --%>
        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/marketing" class="filter-form">
                    <input type="hidden" name="uc" value="UC197">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm tiêu đề banner...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm Banner</button>
                </form>
                <div class="action-buttons">
                    <form method="post" action="${pageContext.request.contextPath}/marketing">
                        <input type="hidden" name="action" value="hideExpired">
                        <button type="submit" class="btn btn-outline btn-sm">Ẩn Banner hết hạn</button>
                    </form>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm Banner Quảng cáo mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/marketing" class="duna-form-grid">
                    <input type="hidden" name="action" value="addBanner">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Tiêu đề banner *</label>
                        <input type="text" name="title" class="form-control" placeholder="VD: Bộ Sưu Tập Thu Đông DUNA" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Vị trí hiển thị</label>
                        <select name="bannerPosition" class="form-control">
                            <option value="HOME_HERO">Banner chính (HOME_HERO)</option>
                            <option value="HOME_MID">Banner giữa trang (HOME_MID)</option>
                            <option value="SIDEBAR">Banner cột bên (SIDEBAR)</option>
                            <option value="POPUP">Banner Popup (POPUP)</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Đường dẫn đích</label>
                        <input type="text" name="linkUrl" class="form-control" value="/products" placeholder="/products">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm Banner</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Banner Quảng cáo Website</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Tiêu đề</th><th>Vị trí</th><th>Liên kết đích</th><th>Thời gian</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${resultRows}" var="b">
                            <c:set var="_bAct">${b.is_active}</c:set>
                            <tr>
                                <td class="font-mono">#${b.banner_id}</td>
                                <td><strong><c:out value="${b.title}"/></strong></td>
                                <td><span class="badge badge-neutral">${b.banner_position}</span></td>
                                <td><code><c:out value="${b.link_url}"/></code></td>
                                <td class="font-mono">${b.start_date} &rarr; ${b.end_date}</td>
                                <td><span class="badge ${_bAct == 'true' || _bAct == '1' ? 'badge-success' : 'badge-neutral'}">${_bAct == 'true' || _bAct == '1' ? 'Đang bật' : 'Đã ẩn'}</span></td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/marketing" style="display:inline;" onsubmit="return confirm('Xóa Banner này?');">
                                        <input type="hidden" name="action" value="deleteBanner">
                                        <input type="hidden" name="bannerId" value="${b.banner_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<div class="modal-bg" id="modalEditOutfit">
    <div class="modal-box" style="max-width:500px;">
        <button type="button" class="close-btn" onclick="document.getElementById('modalEditOutfit').classList.remove('open')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật Outfit &amp; Ảnh Lookbook</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/marketing">
            <input type="hidden" name="action" value="updateOutfit">
            <input type="hidden" name="outfitId" id="eoId">
            <div class="modal-body">
                <div class="form-group">
                    <label class="form-label">Vóc dáng mục tiêu</label>
                    <select name="bodyShapeId" id="eoBs" class="form-control">
                        <c:forEach items="${bodyShapes}" var="bs"><option value="${bs.body_shape_id}">${bs.shape_name}</option></c:forEach>
                    </select>
                </div>
                <div class="form-group"><label class="form-label">Mô tả phối đồ</label><textarea name="description" id="eoDesc" class="form-control" rows="2"></textarea></div>
                <div class="form-group"><label class="form-label">URL Ảnh đại diện Lookbook</label><input type="text" name="thumbnailUrl" id="eoThumb" class="form-control" placeholder="/uploads/outfits/look1.jpg"></div>
                <div class="form-group"><label class="form-label">URL Banner Outfit</label><input type="text" name="bannerUrl" id="eoBanner" class="form-control" placeholder="/uploads/outfits/banner1.jpg"></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="document.getElementById('modalEditOutfit').classList.remove('open')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu Outfit</button>
            </div>
        </form>
    </div>
</div>

<div class="modal-bg" id="modalEditPost">
    <div class="modal-box" style="max-width:500px;">
        <button type="button" class="close-btn" onclick="document.getElementById('modalEditPost').classList.remove('open')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Cập nhật Bài Viết Blog &amp; Thumbnail</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/marketing">
            <input type="hidden" name="action" value="updatePost">
            <input type="hidden" name="postId" id="epId">
            <div class="modal-body">
                <div class="form-group"><label class="form-label">Tiêu đề *</label><input type="text" name="title" id="epTitle" class="form-control" required></div>
                <div class="form-group"><label class="form-label">Tóm tắt nội dung</label><textarea name="summary" id="epSummary" class="form-control" rows="2"></textarea></div>
                <div class="form-group"><label class="form-label">URL Thumbnail đại diện</label><input type="text" name="thumbnailUrl" class="form-control" placeholder="/img/duna-logo.png"></div>
                <div class="form-group"><label class="form-label">Trạng thái</label><select name="status" id="epStatus" class="form-control"><option value="PUBLISHED">PUBLISHED</option><option value="DRAFT">DRAFT</option></select></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="document.getElementById('modalEditPost').classList.remove('open')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu bài viết</button>
            </div>
        </form>
    </div>
</div>

<script>
function openEditOutfitModal(id, bs, desc, thumb, banner) {
    document.getElementById('eoId').value = id;
    document.getElementById('eoBs').value = bs || '1';
    if (window.dunaSyncSelect2) window.dunaSyncSelect2(document.getElementById('eoBs'));
    document.getElementById('eoDesc').value = desc || '';
    document.getElementById('eoThumb').value = thumb || '';
    document.getElementById('eoBanner').value = banner || '';
    document.getElementById('modalEditOutfit').classList.add('open');
}
function openEditPostModal(id, title, summary, status) {
    document.getElementById('epId').value = id;
    document.getElementById('epTitle').value = title || '';
    document.getElementById('epSummary').value = summary || '';
    document.getElementById('epStatus').value = status || 'PUBLISHED';
    if (window.dunaSyncSelect2) window.dunaSyncSelect2(document.getElementById('epStatus'));
    document.getElementById('modalEditPost').classList.add('open');
}
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
