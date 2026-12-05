<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Hồ Sơ Khách Hàng, VIP &amp; Loyalty — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="customers" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Hồ Sơ Khách Hàng, Vóc Dáng, Sở Thích &amp; Tích Điểm VIP</h1>
            <p class="page-subtitle">Quản lý 6 phân hệ CRM khách hàng: Danh sách VIP, Số đo hình thể, Phong cách &amp; Wishlist, Size ưa thích, Tích điểm 10K=1đ và Đánh giá vừa vặn</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/CustomerServlet" class="btn btn-outline btn-sm">Danh sách Classic</a>
            <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                <input type="hidden" name="action" value="autoUpgrade">
                <button type="submit" class="btn btn-secondary btn-sm">Nâng hạng VIP tự động</button>
            </form>
        </div>
    </div>

    <div class="duna-tabs" style="flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/customers?uc=UC026&amp;tab=list" class="duna-tab ${activeTab == 'list' && activeUc != 'UC031' && activeUc != 'UC035' ? 'active' : ''}">1. Khách hàng</a>
        <a href="${pageContext.request.contextPath}/customers?uc=UC031&amp;tab=list" class="duna-tab ${activeUc == 'UC031' ? 'active' : ''}">Hạng VIP</a>
        <a href="${pageContext.request.contextPath}/customers?uc=UC035&amp;tab=list" class="duna-tab ${activeUc == 'UC035' ? 'active' : ''}">Nhóm KH</a>
        <a href="${pageContext.request.contextPath}/customers?tab=body" class="duna-tab ${activeTab == 'body' ? 'active' : ''}">2. Hình thể &amp; Cân nặng</a>
        <a href="${pageContext.request.contextPath}/customers?tab=style" class="duna-tab ${activeTab == 'style' ? 'active' : ''}">3. Phong cách &amp; Wishlist</a>
        <a href="${pageContext.request.contextPath}/customers?tab=size" class="duna-tab ${activeTab == 'size' ? 'active' : ''}">4. Size ưu thích &amp; Tư vấn</a>
        <a href="${pageContext.request.contextPath}/customers?tab=loyalty" class="duna-tab ${activeTab == 'loyalty' ? 'active' : ''}">5. Tích điểm &amp; Đổi Voucher</a>
        <a href="${pageContext.request.contextPath}/customers?tab=reviews" class="duna-tab ${activeTab == 'reviews' ? 'active' : ''}">6. Đánh giá Size &amp; Vải</a>
    </div>

    <c:choose>
        <%-- ==================== TAB 2: HINH THE & CAN NANG ==================== --%>
        <c:when test="${activeTab == 'body'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="body">
                    <label style="font-size:13px;font-weight:600;margin:0;">Lọc khách hàng:</label>
                    <select name="customerId" class="form-control" style="min-width:250px;" onchange="this.form.submit()">
                        <option value="0">-- Tất cả khách hàng --</option>
                        <c:forEach items="${customerList}" var="cu">
                            <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.customer_code} - ${cu.full_name}</option>
                        </c:forEach>
                    </select>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Cập nhật Số đo hình thể khách hàng</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="saveBody">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="customerId" class="form-control">
                            <c:forEach items="${customerList}" var="cu">
                                <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.full_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field"><label class="form-label">Cao (cm) *</label><input type="number" step="0.1" name="heightCm" class="form-control" value="175" required></div>
                    <div class="duna-field"><label class="form-label">Nặng (kg) *</label><input type="number" step="0.1" name="weightKg" class="form-control" value="68" required></div>
                    <div class="duna-field"><label class="form-label">Vòng ngực (cm)</label><input type="number" step="0.1" name="chestCm" class="form-control" value="96"></div>
                    <div class="duna-field"><label class="form-label">Vòng eo (cm)</label><input type="number" step="0.1" name="waistCm" class="form-control" value="79"></div>
                    <div class="duna-field"><label class="form-label">Rộng vai (cm)</label><input type="number" step="0.1" name="shoulderCm" class="form-control" value="44"></div>
                    <div class="duna-field">
                        <label class="form-label">Vóc dáng</label>
                        <select name="bodyShapeId" class="form-control">
                            <option value="0">-- Tự phân loại --</option>
                            <c:forEach items="${bodyShapes}" var="bs">
                                <option value="${bs.body_shape_id}">${bs.shape_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">Lưu số đo</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">
                    <span>Bảng Hồ sơ Hình thể &amp; Vóc dáng</span>
                    <form method="post" action="${pageContext.request.contextPath}/customers" style="margin:0;">
                        <input type="hidden" name="action" value="autoShape">
                        <input type="hidden" name="customerId" value="${selectedCustomerId > 0 ? selectedCustomerId : 1}">
                        <button type="submit" class="btn btn-outline btn-xs">Tự động phân loại vóc dáng</button>
                    </form>
                </h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Khách hàng</th><th>Cao (cm)</th><th>Nặng (kg)</th><th>Ngực</th><th>Eo</th><th>Hông</th><th>Vai</th><th>Phân loại vóc dáng</th><th>Ngày đo</th></tr></thead>
                        <tbody>
                        <c:forEach items="${measurements}" var="m">
                            <tr>
                                <td><strong><c:out value="${m.full_name}"/></strong></td>
                                <td class="font-mono">${m.height_cm}</td><td class="font-mono"><strong>${m.weight_kg} kg</strong></td>
                                <td class="font-mono">${m.chest_cm}</td><td class="font-mono">${m.waist_cm}</td><td class="font-mono">${m.hip_cm}</td><td class="font-mono">${m.shoulder_cm}</td>
                                <td><span class="badge badge-info"><c:out value="${m.shape_name}"/></span></td>
                                <td class="font-mono">${m.measured_at}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Lịch sử biến động cân nặng</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="addWeight">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="customerId" class="form-control">
                            <c:forEach items="${customerList}" var="cu">
                                <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.full_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field"><label class="form-label">Cân nặng (kg) *</label><input type="number" step="0.1" name="weightKg" class="form-control" value="67.5" required></div>
                    <div class="duna-field"><label class="form-label">Chiều cao (cm) *</label><input type="number" step="0.1" name="heightCm" class="form-control" value="175" required></div>
                    <div class="duna-field"><button type="submit" class="btn btn-secondary btn-sm">+ Ghi cân nặng mới</button></div>
                </form>
                <c:if test="${not empty weightHistories}">
                    <div style="margin: 12px 0 18px; height: 220px; position: relative;">
                        <canvas id="weightHistoryChart"></canvas>
                    </div>
                    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
                    <script>
                    (function() {
                        var el = document.getElementById('weightHistoryChart');
                        if (!el || typeof Chart === 'undefined') return;
                        var pts = [
                            <c:forEach items="${weightHistories}" var="wh" varStatus="st">
                            { label: "${fn:escapeXml(wh.recorded_at)} (${fn:escapeXml(wh.full_name)})", weight: ${wh.weight_kg != null ? wh.weight_kg : 0} }${!st.last ? ',' : ''}
                            </c:forEach>
                        ].reverse();
                        new Chart(el.getContext('2d'), {
                            type: 'line',
                            data: {
                                labels: pts.map(function(p) { return p.label.length > 24 ? p.label.slice(0, 16) : p.label; }),
                                datasets: [{
                                    label: 'Cân nặng (kg)',
                                    data: pts.map(function(p) { return p.weight; }),
                                    borderColor: '#2563eb',
                                    backgroundColor: 'rgba(37, 99, 235, 0.12)',
                                    borderWidth: 2,
                                    pointRadius: 4,
                                    tension: 0.25,
                                    fill: true
                                }]
                            },
                            options: {
                                responsive: true,
                                maintainAspectRatio: false,
                                plugins: { legend: { display: true, position: 'top' } },
                                scales: { y: { beginAtZero: false, title: { display: true, text: 'Cân nặng (kg)' } } }
                            }
                        });
                    })();
                    </script>
                </c:if>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Khách hàng</th><th>Cân nặng (kg)</th><th>Chiều cao (cm)</th><th>Thanh trực quan</th><th>Ngày ghi nhận</th></tr></thead>
                        <tbody>
                        <c:forEach items="${weightHistories}" var="w">
                            <tr>
                                <td class="font-mono">#${w.history_id}</td>
                                <td><c:out value="${w.full_name}"/></td>
                                <td class="font-mono"><strong>${w.weight_kg} kg</strong></td>
                                <td class="font-mono">${w.height_cm} cm</td>
                                <td><div style="background:#e2e8f0; border-radius:99px; height:8px; width:140px;"><div style="background:#2563eb; height:8px; border-radius:99px; width:${w.weight_kg > 100 ? 100 : w.weight_kg}%;"></div></div></td>
                                <td class="font-mono">${w.recorded_at}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 3: PHONG CACH & WISHLIST ==================== --%>
        <c:when test="${activeTab == 'style'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="style">
                    <label style="font-size:13px;font-weight:600;margin:0;">Khách hàng:</label>
                    <select name="customerId" class="form-control" style="min-width:250px;" onchange="this.form.submit()">
                        <c:forEach items="${customerList}" var="cu">
                            <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.customer_code} - ${cu.full_name}</option>
                        </c:forEach>
                    </select>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Sở thích phong cách &amp; Bảng màu cá nhân</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="saveStyle">
                    <input type="hidden" name="customerId" value="${selectedCustomerId}">
                    <div class="duna-field">
                        <label class="form-label">Phong cách ưu tiên</label>
                        <select name="preferredStyle" class="form-control">
                            <option value="SMART_CASUAL" ${stylePref.preferred_style == 'SMART_CASUAL' ? 'selected' : ''}>Smart Casual</option>
                            <option value="FORMAL" ${stylePref.preferred_style == 'FORMAL' ? 'selected' : ''}>Lịch lãm (Formal)</option>
                            <option value="CASUAL" ${stylePref.preferred_style == 'CASUAL' ? 'selected' : ''}>Năng động (Casual)</option>
                            <option value="ACTIVE" ${stylePref.preferred_style == 'ACTIVE' ? 'selected' : ''}>Thể thao (Active)</option>
                        </select>
                    </div>
                    <c:set var="defPrefColors">["NAVY","WHITE","GREY"]</c:set>
                    <c:set var="defDislikedColors">["PINK","YELLOW"]</c:set>
                    <div class="duna-field">
                        <label class="form-label">Màu sắc ưa thích</label>
                        <input type="text" name="preferredColors" class="form-control" value="<c:out value='${not empty stylePref.preferred_colors_json ? stylePref.preferred_colors_json : defPrefColors}'/>">
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Màu sắc hạn chế</label>
                        <input type="text" name="dislikedColors" class="form-control" value="<c:out value='${not empty stylePref.disliked_colors_json ? stylePref.disliked_colors_json : defDislikedColors}'/>">
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">Lưu sở thích</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Wishlist Sản phẩm yêu thích</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="addWishlistProduct">
                    <input type="hidden" name="customerId" value="${selectedCustomerId}">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Chọn sản phẩm thêm vào Wishlist</label>
                        <select name="productId" class="form-control">
                            <c:forEach items="${productOptions}" var="po">
                                <option value="${po.product_id}">${po.product_code} - ${po.product_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field"><button type="submit" class="btn btn-secondary btn-sm">+ Thêm SP vào Wishlist</button></div>
                </form>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Khách hàng</th><th>Mã SP</th><th>Tên sản phẩm</th><th>Giá bán</th><th>Ngày thêm</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${productWishlist}" var="pw">
                            <tr>
                                <td><c:out value="${pw.full_name}"/></td>
                                <td><code>${pw.product_code}</code></td>
                                <td><strong><c:out value="${pw.product_name}"/></strong></td>
                                <td class="font-mono"><fmt:formatNumber value="${pw.base_price}" type="number" maxFractionDigits="0"/> đ</td>
                                <td class="font-mono">${pw.created_at}</td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                                        <input type="hidden" name="action" value="delWishlistProduct">
                                        <input type="hidden" name="customerId" value="${selectedCustomerId}">
                                        <input type="hidden" name="wishlistId" value="${pw.wishlist_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Wishlist Outfit phối đồ yêu thích</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid" style="margin-bottom:14px;">
                    <input type="hidden" name="action" value="addWishlistOutfit">
                    <input type="hidden" name="customerId" value="${selectedCustomerId}">
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Chọn bộ phối đồ (Outfit)</label>
                        <select name="outfitId" class="form-control">
                            <c:forEach items="${outfitOptions}" var="oo">
                                <option value="${oo.outfit_id}">${oo.outfit_code} - ${oo.outfit_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field"><button type="submit" class="btn btn-secondary btn-sm">+ Thêm Outfit vào Wishlist</button></div>
                </form>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Khách hàng</th><th>Mã Outfit</th><th>Tên bộ phối</th><th>Ngày lưu</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${outfitWishlist}" var="ow">
                            <tr>
                                <td><c:out value="${ow.full_name}"/></td>
                                <td><code>${ow.outfit_code}</code></td>
                                <td><strong><c:out value="${ow.outfit_name}"/></strong></td>
                                <td class="font-mono">${ow.created_at}</td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                                        <input type="hidden" name="action" value="delWishlistOutfit">
                                        <input type="hidden" name="customerId" value="${selectedCustomerId}">
                                        <input type="hidden" name="wishlistId" value="${ow.wishlist_id}">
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

        <%-- ==================== TAB 4: SIZE YEU THICH & TU VAN ==================== --%>
        <c:when test="${activeTab == 'size'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="size">
                    <select name="customerId" class="form-control" style="min-width:250px;" onchange="this.form.submit()">
                        <option value="0">-- Tất cả khách hàng --</option>
                        <c:forEach items="${customerList}" var="cu">
                            <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.customer_code} - ${cu.full_name}</option>
                        </c:forEach>
                    </select>
                </form>
                <div class="action-buttons">
                    <a href="${pageContext.request.contextPath}/categories?tab=sizerules" class="btn btn-outline btn-sm">Quy tắc gợi ý Size</a>
                    <a href="${pageContext.request.contextPath}/customers?action=exportSizeLogs&amp;customerId=${selectedCustomerId}" class="btn btn-outline btn-sm" style="color:var(--positive-ink); border-color:var(--positive-border);">Xuất Excel lịch sử Size</a>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Lưu kích cỡ &amp; Form dáng ưu tiên cho khách</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="addFavSize">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="customerId" class="form-control">
                            <c:forEach items="${customerList}" var="cu">
                                <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.full_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Loại trang phục</label>
                        <select name="categoryType" class="form-control">
                            <option value="SHIRT">Áo (Sơ mi / Polo)</option>
                            <option value="PANTS">Quần (Quần âu / Khaki)</option>
                            <option value="SUIT">Vest / Blazer</option>
                            <option value="SHOES">Giày</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Size mặc vừa *</label>
                        <input type="text" name="sizeCode" class="form-control" value="L" placeholder="VD: L, M, 31" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Form dáng ưu tiên</label>
                        <select name="fitForm" class="form-control">
                            <option value="REGULAR_FIT">Regular Fit</option>
                            <option value="SLIM_FIT">Slim Fit</option>
                            <option value="OVERSIZE">Oversize</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Lưu Size ưa thích</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Kích cỡ &amp; Form dáng ưu tiên theo trang phục</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Khách hàng</th><th>Loại trang phục</th><th>Kích cỡ</th><th>Form dáng ưu tiên</th><th>Cập nhật</th><th>Thao tác</th></tr></thead>
                        <tbody>
                        <c:forEach items="${favoriteSizes}" var="fs">
                            <tr>
                                <td><c:out value="${fs.full_name}"/></td>
                                <td><span class="badge badge-neutral">${fs.category_type}</span></td>
                                <td class="font-mono"><strong>${fs.preferred_size_code}</strong></td>
                                <td>${fs.preferred_fit_form}</td>
                                <td class="font-mono">${fs.updated_at}</td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                                        <input type="hidden" name="action" value="delFavSize">
                                        <input type="hidden" name="favSizeId" value="${fs.fav_size_id}">
                                        <button type="submit" class="btn btn-outline btn-xs" style="color:var(--negative);">Xóa</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Ghi nhận lượt tra cứu tư vấn Size mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="addSizeConsultation">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="customerId" class="form-control">
                            <option value="0">-- Khách tại quầy / Mặc định --</option>
                            <c:forEach items="${customerList}" var="cu">
                                <option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.full_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Sản phẩm *</label>
                        <select name="productId" class="form-control" required>
                            <c:forEach items="${productOptions}" var="po">
                                <option value="${po.product_id}">${po.product_code} - ${po.product_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Chiều cao (cm) *</label>
                        <input type="number" step="0.5" min="100" max="230" id="crmConsultHeight" name="heightCm" class="form-control" value="172" oninput="autoPickCrmSize()" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Cân nặng (kg) *</label>
                        <input type="number" step="0.5" min="30" max="200" id="crmConsultWeight" name="weightKg" class="form-control" value="68" oninput="autoPickCrmSize()" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Size gợi ý *</label>
                        <select name="sizeId" id="crmConsultSizeId" class="form-control" required>
                            <c:forEach items="${sizeOptions}" var="so">
                                <option value="${so.size_id}" data-code="${so.size_code}" ${so.size_code == 'L' ? 'selected' : ''}>${so.size_code}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Lưu nhật ký tư vấn Size</button>
                    </div>
                </form>
                <script>
                function autoPickCrmSize() {
                    var h = parseFloat(document.getElementById('crmConsultHeight').value) || 0;
                    var w = parseFloat(document.getElementById('crmConsultWeight').value) || 0;
                    var sel = document.getElementById('crmConsultSizeId');
                    if (!sel || (h <= 0 && w <= 0)) return;
                    var code = 'L';
                    if ((w > 0 && w < 58) || (h > 0 && h < 165 && w <= 60)) code = 'S';
                    else if ((w >= 58 && w <= 65) || (h >= 165 && h <= 170 && w <= 66)) code = 'M';
                    else if ((w > 65 && w <= 72) || (h > 170 && h <= 175 && w <= 73)) code = 'L';
                    else if ((w > 72 && w <= 80) || (h > 175 && h <= 180 && w <= 82)) code = 'XL';
                    else if (w > 80 || h > 180) code = 'XXL';
                    for (var i = 0; i < sel.options.length; i++) {
                        if ((sel.options[i].getAttribute('data-code') || '').toUpperCase() === code) {
                            sel.selectedIndex = i;
                            break;
                        }
                    }
                }
                </script>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Nhật ký tra cứu tư vấn Size</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Khách hàng</th><th>Sản phẩm</th><th>Cao (cm)</th><th>Nặng (kg)</th><th>Size gợi ý</th><th>Ngày tư vấn</th></tr></thead>
                        <tbody>
                        <c:forEach items="${consultationLogs}" var="cl">
                            <tr>
                                <td class="font-mono">#${cl.consultation_id}</td>
                                <td><c:out value="${cl.full_name}"/></td>
                                <td><c:out value="${cl.product_name}"/></td>
                                <td class="font-mono">${cl.input_height_cm}</td><td class="font-mono">${cl.input_weight_kg}</td>
                                <td><span class="badge badge-info">${cl.size_code}</span></td>
                                <td class="font-mono">${cl.consulted_at}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 5: TICH DIEM & DOI VOUCHER ==================== --%>
        <c:when test="${activeTab == 'loyalty'}">
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="loyalty">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm theo tên khách hàng, SĐT hoặc mã KH...">
                    </div>
                    <button type="submit" class="btn btn-secondary btn-sm">Tìm ví điểm</button>
                </form>
            </div>

            <div class="duna-section-grid">
                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Tích điểm từ đơn hàng</span><span class="badge badge-success">10K = 1đ</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="earnPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Giá trị đơn hàng (VNĐ)</label>
                            <input type="number" name="orderAmount" class="form-control" value="650000" min="10000" step="10000">
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-primary btn-sm">Tích điểm ngay</button>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Đổi điểm lấy Voucher</span><span class="badge badge-info">Ưu đãi VIP</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="redeemPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-field">
                            <label class="form-label">Số điểm muốn đổi</label>
                            <input type="number" name="points" class="form-control" value="100" min="10">
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-secondary btn-sm">Đổi Voucher</button>
                        </div>
                    </form>
                </div>

                <div class="duna-card">
                    <h3 class="duna-card-title"><span>Điều chỉnh điểm thủ công</span><span class="badge badge-warning">Cộng / Trừ</span></h3>
                    <form method="post" action="${pageContext.request.contextPath}/customers">
                        <input type="hidden" name="action" value="adjustPoints">
                        <div class="duna-field">
                            <label class="form-label">Khách hàng</label>
                            <select name="customerId" class="form-control">
                                <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}">${cu.full_name}</option></c:forEach>
                            </select>
                        </div>
                        <div class="duna-form-grid" style="grid-template-columns:100px 1fr;">
                            <div class="duna-field"><label class="form-label">Điểm (+/-)</label><input type="number" name="delta" class="form-control" value="50"></div>
                            <div class="duna-field"><label class="form-label">Lý do điều chỉnh</label><input type="text" name="reason" class="form-control" value="Thưởng VIP"></div>
                        </div>
                        <div class="duna-form-actions">
                            <button type="submit" class="btn btn-outline btn-sm">Lưu điều chỉnh</button>
                        </div>
                    </form>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Điểm thưởng &amp; Phân hạng (BRONZE / SILVER / GOLD / VIP)</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Mã KH</th><th>Khách hàng</th><th>SĐT</th><th>Hạng thẻ</th><th>Chiết khấu</th><th>Tổng chi tiêu</th><th>Điểm hiện có</th><th>Điểm tích lũy</th></tr></thead>
                        <tbody>
                        <c:forEach items="${loyaltyAccounts}" var="la">
                            <tr>
                                <td><code>${la.customer_code}</code></td>
                                <td><strong><c:out value="${la.full_name}"/></strong></td>
                                <td class="font-mono">${la.phone}</td>
                                <td><span class="badge badge-info">${la.tier_name}</span></td>
                                <td class="font-mono">${la.discount_percent}%</td>
                                <td class="font-mono"><fmt:formatNumber value="${la.total_spent}" type="number" maxFractionDigits="0"/> đ</td>
                                <td class="font-mono" style="color:var(--primary); font-weight:700;">${la.points_balance} điểm</td>
                                <td class="font-mono">${la.lifetime_points} điểm</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Lịch sử giao dịch cộng / trừ điểm</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>ID</th><th>Khách hàng</th><th>Loại</th><th>Số điểm</th><th>Nội dung</th><th>Thời gian</th></tr></thead>
                        <tbody>
                        <c:forEach items="${loyaltyTxns}" var="txn">
                            <tr>
                                <td class="font-mono">#${txn.loyalty_txn_id}</td>
                                <td><c:out value="${txn.full_name}"/></td>
                                <td><span class="badge badge-neutral">${txn.txn_type}</span></td>
                                <td class="font-mono" style="font-weight:700; color:${txn.points >= 0 ? 'var(--positive)' : 'var(--negative)'};">${txn.points >= 0 ? '+' : ''}${txn.points}</td>
                                <td><c:out value="${txn.description}"/></td>
                                <td class="font-mono">${txn.created_at}</td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 6: DANH GIA SIZE & CHAT LIEU ==================== --%>
        <c:when test="${activeTab == 'reviews'}">
            <div class="duna-section-grid">
                <div class="duna-card">
                    <h4 class="duna-card-title">Tỷ lệ phản hồi Độ vừa Size</h4>
                    <c:forEach items="${fitSummary}" var="fs">
                        <div style="display:flex; justify-content:space-between; font-size:13px; margin-bottom:6px;">
                            <span>${fs.fit_result == 'FIT_PERFECTLY' ? 'Vừa vặn chuẩn' : (fs.fit_result == 'SLIGHTLY_TIGHT' ? 'Hơi ôm / chật' : (fs.fit_result == 'SLIGHTLY_LOOSE' ? 'Hơi rộng' : fs.fit_result))}</span>
                            <strong class="font-mono">${fs.feedback_count} lượt (${fs.percentage}%)</strong>
                        </div>
                    </c:forEach>
                </div>
                <div class="duna-card">
                    <h4 class="duna-card-title">Đánh giá Chất liệu sản phẩm</h4>
                    <c:forEach items="${materialStats}" var="ms">
                        <div style="display:flex; justify-content:space-between; font-size:13px; margin-bottom:6px;">
                            <span><c:out value="${ms.material_name}"/></span>
                            <strong class="font-mono">${ms.avg_rating} &#9733; (${ms.review_count} đánh giá)</strong>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form">
                    <input type="hidden" name="tab" value="reviews">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="search-box" placeholder="Tìm sản phẩm, khách hàng hoặc nội dung bình luận...">
                    </div>
                    <select name="fitFilter" class="form-control" style="min-width:165px;">
                        <option value="">-- Mọi độ vừa --</option>
                        <option value="TRUE_TO_SIZE" ${fitFilter == 'TRUE_TO_SIZE' ? 'selected' : ''}>Vừa chuẩn</option>
                        <option value="TOO_SMALL" ${fitFilter == 'TOO_SMALL' ? 'selected' : ''}>Hơi chật</option>
                        <option value="TOO_LARGE" ${fitFilter == 'TOO_LARGE' ? 'selected' : ''}>Hơi rộng</option>
                    </select>
                    <select name="sortBy" class="form-control" style="min-width:185px;">
                        <option value="rating_desc" ${sortBy == 'rating_desc' ? 'selected' : ''}>Số sao: Cao &rarr; Thấp</option>
                        <option value="rating_asc" ${sortBy == 'rating_asc' ? 'selected' : ''}>Số sao: Thấp &rarr; Cao</option>
                        <option value="newest" ${sortBy == 'newest' ? 'selected' : ''}>Mới nhất trước</option>
                    </select>
                    <button type="submit" class="btn btn-secondary btn-sm">Lọc đánh giá</button>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Ghi nhận phản hồi độ vừa Size</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="addSizeFeedback">
                    <div class="duna-field">
                        <label class="form-label">Khách hàng</label>
                        <select name="customerId" class="form-control">
                            <c:forEach items="${customerList}" var="cu"><option value="${cu.customer_id}" ${selectedCustomerId == cu.customer_id ? 'selected' : ''}>${cu.full_name}</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Biến thể sản phẩm</label>
                        <select name="variantId" class="form-control">
                            <c:forEach items="${variantOptions}" var="vo"><option value="${vo.variant_id}">${vo.product_code} ${vo.product_name} (${vo.color_name}/${vo.size_code})</option></c:forEach>
                        </select>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Độ vừa vặn</label>
                        <select name="fitResult" class="form-control">
                            <option value="FIT_PERFECTLY">Vừa vặn chuẩn</option>
                            <option value="SLIGHTLY_TIGHT">Hơi ôm / chật</option>
                            <option value="SLIGHTLY_LOOSE">Hơi rộng</option>
                        </select>
                    </div>
                    <div class="duna-field" style="grid-column:span 2;">
                        <label class="form-label">Nhận xét chi tiết *</label>
                        <input type="text" name="comment" class="form-control" placeholder="Nhận xét về độ vừa vai, ngực, chiều dài..." required>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Ghi phản hồi Size</button>
                    </div>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Danh sách Đánh giá &amp; Kiểm duyệt bình luận</h3>
                <div class="table-wrap">
                    <table class="styled-table">
                        <thead><tr><th>Sản phẩm</th><th>Chất liệu</th><th>Khách hàng</th><th>Sao</th><th>Độ vừa</th><th>Nội dung</th><th>Trạng thái</th><th>Kiểm duyệt</th></tr></thead>
                        <tbody>
                        <c:forEach items="${filteredReviews}" var="rv">
                            <tr>
                                <td><strong><c:out value="${rv.product_name}"/></strong></td>
                                <td><c:out value="${rv.material_name}"/></td>
                                <td><c:out value="${rv.full_name}"/></td>
                                <td class="font-mono" style="color:#d97706; font-weight:700;">${rv.rating} &#9733;</td>
                                <td>${rv.fit_feedback}</td>
                                <td><c:out value="${rv.content}"/></td>
                                <td><span class="badge ${rv.status == 'APPROVED' ? 'badge-success' : 'badge-danger'}">${rv.status == 'APPROVED' ? 'Hiển thị' : 'Đã ẩn'}</span></td>
                                <td>
                                    <form method="post" action="${pageContext.request.contextPath}/customers" style="display:inline;">
                                        <input type="hidden" name="action" value="moderateReview">
                                        <input type="hidden" name="reviewId" value="${rv.review_id}">
                                        <input type="hidden" name="newStatus" value="${rv.status == 'APPROVED' ? 'REJECTED' : 'APPROVED'}">
                                        <button type="submit" class="btn btn-outline btn-xs">${rv.status == 'APPROVED' ? 'Ẩn bình luận' : 'Hiển thị lại'}</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:when>

        <%-- ==================== TAB 1 (MAC DINH): DANH SACH KHACH HANG & VIP ==================== --%>
        <c:otherwise>
            <div class="toolbar-section">
                <form method="get" action="${pageContext.request.contextPath}/customers" class="filter-form" style="width:100%;">
                    <input type="hidden" name="uc" value="UC027">
                    <div class="search-box-wrap">
                        <input type="text" name="keyword" class="search-box" placeholder="Tìm khách hàng theo mã KH, SĐT hoặc họ tên..." value="<c:out value='${param.keyword}'/>">
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">Tìm kiếm</button>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-outline btn-sm">Làm mới</a>
                </form>
            </div>

            <div class="duna-card">
                <h3 class="duna-card-title">Thêm nhanh khách hàng mới</h3>
                <form method="post" action="${pageContext.request.contextPath}/customers" class="duna-form-grid">
                    <input type="hidden" name="action" value="addCustomer">
                    <div class="duna-field">
                        <label class="form-label">Họ tên khách hàng *</label>
                        <input type="text" name="fullName" class="form-control" placeholder="VD: Nguyễn Văn Nam" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Số điện thoại (10 số) *</label>
                        <input type="tel" name="phone" class="form-control font-mono" placeholder="0912345678" maxlength="10" pattern="0[35789][0-9]{8}" title="Số điện thoại bắt đầu bằng số 0, gồm đúng 10 chữ số (03, 05, 07, 08, 09)" oninput="this.value=this.value.replace(/[^0-9]/g,'').slice(0,10)" required>
                    </div>
                    <div class="duna-field">
                        <label class="form-label">Giới tính</label>
                        <select name="gender" class="form-control">
                            <option value="MALE">Nam</option>
                            <option value="FEMALE">Nữ</option>
                        </select>
                    </div>
                    <div class="duna-field">
                        <button type="submit" class="btn btn-primary btn-sm">+ Thêm khách hàng</button>
                    </div>
                </form>
            </div>

            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </c:otherwise>
    </c:choose>

    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>
<jsp:include page="/footer.jsp" />
</body>
</html>
