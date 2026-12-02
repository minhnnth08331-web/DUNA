<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="pageTitle" value="Biến Thể SKU & Barcode — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="variants" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>
    <div class="page-header">
        <div>
            <h1 class="page-title">Biến Thể Màu, Size, SKU &amp; Barcode</h1>
            <p class="page-subtitle">Quản lý biến thể Unique Màu–Size, tự động sinh SKU/Barcode chuẩn SPxxx-COLOR-SIZE, sửa giá ngoại cỡ và in tem treo hàng</p>
        </div>
        <div class="action-buttons">
            <form method="post" action="${pageContext.request.contextPath}/variants" style="display:inline;margin:0;">
                <input type="hidden" name="action" value="backfillBarcodes">
                <input type="hidden" name="productId" value="${selectedProductId}">
                <button type="submit" class="btn btn-outline btn-sm">Cấp Barcode còn thiếu</button>
            </form>
            <a href="${pageContext.request.contextPath}/ProductServlet" class="btn btn-outline btn-sm">Quản lý sản phẩm</a>
            <button type="button" class="btn btn-primary btn-sm" onclick="openVarAddModal()">+ Thêm biến thể mới</button>
        </div>
    </div>

    <div class="toolbar-section">
        <form method="get" action="${pageContext.request.contextPath}/variants" class="filter-form" style="width:100%;">
            <select name="productId" class="form-control" style="max-width:280px;">
                <option value="0">Tất cả sản phẩm</option>
                <c:forEach items="${productsList}" var="pr">
                    <option value="${pr.product_id}" ${selectedProductId == pr.product_id ? 'selected' : ''}>${pr.product_code} — ${pr.product_name}</option>
                </c:forEach>
            </select>
            <div class="search-box-wrap">
                <input type="text" name="keyword" class="search-box" placeholder="Tìm theo SKU, Barcode hoặc Tên sản phẩm..." value="<c:out value='${param.keyword}'/>">
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Lọc</button>
            <a href="${pageContext.request.contextPath}/variants" class="btn btn-outline btn-sm">Làm mới</a>
        </form>
    </div>

    <div class="table-wrap">
        <table class="styled-table duna-datatable">
            <thead>
            <tr>
                <th style="width:48px; text-align:center;">STT</th>
                <th>Sản phẩm</th>
                <th>Mã SKU</th>
                <th>Màu sắc</th>
                <th style="width:76px; text-align:center;">Size</th>
                <th style="width:120px; text-align:right;">Giá bán</th>
                <th style="width:90px; text-align:right;">Tồn kho</th>
                <th>Mã Barcode</th>
                <th style="width:130px; text-align:center;">Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach items="${variants}" var="v" varStatus="st">
                <tr>
                    <td class="text-center tabular" style="color:var(--muted);">${st.index + 1}</td>
                    <td>
                        <div style="font-weight:600;"><c:out value="${v.product_name}"/></div>
                        <div class="font-mono" style="font-size:11.5px; color:var(--muted);"><c:out value="${v.product_code}"/></div>
                    </td>
                    <td class="font-mono" style="font-weight:600;"><c:out value="${v.sku}"/></td>
                    <td>
                        <span style="display:inline-flex; align-items:center; gap:6px;">
                            <span style="display:inline-block; width:12px; height:12px; border-radius:3px; border:1px solid var(--border); background:${fn:escapeXml(v.hex_code)};"></span>
                            <span><c:out value="${v.color_name}"/></span>
                        </span>
                    </td>
                    <td class="text-center"><span class="badge badge-neutral font-mono"><c:out value="${v.size_code}"/></span></td>
                    <td class="text-right tabular font-bold"><fmt:formatNumber value="${v.sell_price}" type="number" groupingUsed="true"/> đ</td>
                    <td class="text-right tabular" style="font-weight:600; color:${v.stock_qty > 5 ? 'var(--text-primary)' : (v.stock_qty > 0 ? 'var(--warning)' : 'var(--negative)')};">${v.stock_qty}</td>
                    <td class="font-mono" style="font-size:12px;">
                        <c:choose>
                            <c:when test="${not empty v.barcode}"><c:out value="${v.barcode}"/></c:when>
                            <c:otherwise><span class="badge badge-warning">Chưa có</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="text-center">
                        <div style="display:inline-flex; gap:4px;">
                            <button type="button" class="btn-icon-sm" title="In tem Barcode"
                                    data-pname="${fn:escapeXml(v.product_name)}" data-color="${fn:escapeXml(v.color_name)}"
                                    data-size="${fn:escapeXml(v.size_code)}" data-price="${v.sell_price}"
                                    data-barcode="${not empty v.barcode ? fn:escapeXml(v.barcode) : fn:escapeXml(v.sku)}"
                                    onclick="openVarTagModal(this)">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>
                            </button>
                            <button type="button" class="btn-icon-sm" title="Sửa giá &amp; tồn kho biến thể"
                                    data-vid="${v.variant_id}" data-pid="${v.product_id}" data-sku="${fn:escapeXml(v.sku)}"
                                    data-color="${fn:escapeXml(v.color_name)}" data-size="${fn:escapeXml(v.size_code)}"
                                    data-price="${v.sell_price}" data-stock="${v.stock_qty}" data-barcode="${fn:escapeXml(v.barcode)}"
                                    onclick="openVarEditModal(this)">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                            </button>
                            <form method="post" action="${pageContext.request.contextPath}/variants" style="display:inline;margin:0;" onsubmit="return confirm('Xóa / ngừng biến thể này? Hệ thống sẽ kiểm tra tồn kho và đơn hàng.');">
                                <input type="hidden" name="action" value="deleteVariant">
                                <input type="hidden" name="variantId" value="${v.variant_id}">
                                <input type="hidden" name="productId" value="${selectedProductId}">
                                <button type="submit" class="btn-icon-sm btn-icon-danger" title="Xóa biến thể">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><polyline points="3 6 5 6 21 6"/><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/></svg>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty variants}">
                <tr><td colspan="9" style="text-align:center;color:var(--muted);padding:28px;">Chưa có biến thể nào phù hợp bộ lọc.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
    <%@ include file="/WEB-INF/views/common/uc-workbench.jspf" %>
</div>

<%-- MODAL THÊM BIẾN THỂ UNIQUE MÀU - SIZE (UC047, UC048) --%>
<div class="modal-bg" id="modalVarAdd">
    <div class="modal-box">
        <button type="button" class="close-btn" onclick="closeVarModal('modalVarAdd')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">Thêm biến thể Màu &amp; Size mới</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/variants">
            <input type="hidden" name="action" value="addVariant">
            <div class="modal-body">
                <div class="form-grid">
                    <div class="full">
                        <label>Sản phẩm</label>
                        <select name="productId" id="vaPid" class="form-control" required>
                            <c:forEach items="${productsList}" var="pr">
                                <option value="${pr.product_id}" ${selectedProductId == pr.product_id ? 'selected' : ''}>${pr.product_code} — ${pr.product_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Màu sắc</label>
                        <select name="colorId" id="vaColor" class="form-control" required>
                            <c:forEach items="${colors}" var="cl">
                                <option value="${cl.color_id}">${cl.color_name}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Kích cỡ (Size)</label>
                        <select name="sizeId" id="vaSize" class="form-control" required>
                            <c:forEach items="${sizes}" var="sz">
                                <option value="${sz.size_id}">${sz.size_code} (${sz.category_type})</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div>
                        <label>Mã SKU</label>
                        <div style="display:flex; gap:6px;">
                            <input type="text" name="sku" id="vaSku" class="form-control font-mono" placeholder="Tự sinh nếu để trống">
                            <button type="button" class="btn btn-outline btn-sm" onclick="previewAutoSku()" title="Tự sinh mã SKU &amp; Barcode">Tạo mã</button>
                        </div>
                    </div>
                    <div>
                        <label>Mã vạch Barcode</label>
                        <input type="text" name="barcode" id="vaBarcode" class="form-control font-mono" maxlength="20" placeholder="8936...">
                    </div>
                    <div>
                        <label>Giá bán (VNĐ)</label>
                        <input type="number" name="price" class="form-control" value="390000" min="0" required>
                    </div>
                    <div>
                        <label>Tồn kho ban đầu</label>
                        <input type="number" name="stock" class="form-control" value="15" min="0" required>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeVarModal('modalVarAdd')">Hủy</button>
                <button type="submit" class="btn btn-primary">Lưu biến thể</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL SỬA BIẾN THỂ & GIÁ NGOẠI CỠ (UC050) --%>
<div class="modal-bg" id="modalVarEdit">
    <div class="modal-box" style="max-width:480px;">
        <button type="button" class="close-btn" onclick="closeVarModal('modalVarEdit')">&times;</button>
        <div class="modal-header"><h3 class="modal-title" id="veTitle">Cập nhật giá &amp; tồn biến thể</h3></div>
        <form method="post" action="${pageContext.request.contextPath}/variants">
            <input type="hidden" name="action" value="editVariant">
            <input type="hidden" name="variantId" id="veVid">
            <input type="hidden" name="productId" value="${selectedProductId}">
            <div class="modal-body">
                <div class="form-grid">
                    <div>
                        <label>Màu sắc</label>
                        <input type="text" name="mauSac" id="veColor" class="form-control" readonly>
                    </div>
                    <div>
                        <label>Size</label>
                        <input type="text" name="trongLuong" id="veSize" class="form-control" readonly>
                    </div>
                    <div>
                        <label>Giá bán riêng (VNĐ)</label>
                        <input type="number" name="giaBan" id="vePrice" class="form-control" min="0" required>
                    </div>
                    <div>
                        <label>Số lượng tồn kho</label>
                        <input type="number" name="soLuong" id="veStock" class="form-control" min="0" required>
                    </div>
                    <div class="full">
                        <label>Mã vạch Barcode (tối đa 20 ký tự)</label>
                        <input type="text" name="barcode" id="veBarcode" class="form-control font-mono" maxlength="20">
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-outline" onclick="closeVarModal('modalVarEdit')">Hủy</button>
                <button type="submit" class="btn btn-primary">Cập nhật biến thể</button>
            </div>
        </form>
    </div>
</div>

<%-- MODAL IN TEM BARCODE (UC049) --%>
<div class="modal-bg" id="modalVarTag">
    <div class="modal-box" style="max-width:420px;">
        <button type="button" class="close-btn" onclick="closeVarModal('modalVarTag')">&times;</button>
        <div class="modal-header"><h3 class="modal-title">In Tem Mác Barcode DUNA</h3></div>
        <div style="margin-bottom:10px;">
            <label style="font-size:12px; color:var(--muted); display:block; margin-bottom:4px;">Chọn nhanh biến thể cần in tem</label>
            <select id="vtVariantSelect" class="form-control" onchange="switchVarTag(this)">
                <c:forEach items="${variants}" var="v">
                    <option value="${v.variant_id}"
                            data-pname="${fn:escapeXml(v.product_name)}"
                            data-color="${fn:escapeXml(v.color_name)}"
                            data-size="${fn:escapeXml(v.size_code)}"
                            data-price="${v.sell_price}"
                            data-barcode="${fn:escapeXml(v.barcode)}">
                        <c:out value="${v.sku}"/> — <c:out value="${v.color_name}"/> / <c:out value="${v.size_code}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div style="display:flex; justify-content:center; margin:14px 0;">
            <div class="tag-preview-card">
                <div class="tag-brand">DUNA</div>
                <div class="tag-sub">Thời trang nam tầm trung</div>
                <div class="tag-name" id="vtName"></div>
                <div style="background:#f0eee8; padding:6px 12px; border-radius:4px; font-size:12.5px; margin-bottom:10px; color:#1c1b18;">
                    Màu: <strong id="vtColor"></strong> &middot; Size: <strong id="vtSize"></strong>
                </div>
                <svg id="vtBarcodeSvg" style="max-width:100%; height:44px; display:block; margin:0 auto;"></svg>
                <div id="vtBarcodeTxt" class="tag-sku" style="margin-top:4px;"></div>
                <div class="tag-price" id="vtPrice" style="margin-top:8px;"></div>
            </div>
        </div>
        <div class="modal-footer">
            <button type="button" class="btn btn-outline" onclick="closeVarModal('modalVarTag')">Đóng</button>
            <button type="button" class="btn btn-primary" onclick="window.print()">In tem</button>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/jsbarcode@3.11.6/dist/JsBarcode.all.min.js"></script>
<script>
function openVarModal(id) { var el = document.getElementById(id); if (el) el.classList.add('open'); }
function closeVarModal(id) { var el = document.getElementById(id); if (el) el.classList.remove('open'); }
document.querySelectorAll('.modal-bg').forEach(function(el) {
    el.addEventListener('click', function(e) { if (e.target === el) el.classList.remove('open'); });
});

function openVarAddModal() { openVarModal('modalVarAdd'); }
function openVarEditModal(btn) {
    var d = btn.dataset;
    document.getElementById('veTitle').textContent = 'Cập nhật biến thể: ' + (d.sku || '');
    document.getElementById('veVid').value = d.vid;
    document.getElementById('veColor').value = d.color || '';
    document.getElementById('veSize').value = d.size || '';
    document.getElementById('vePrice').value = d.price || 0;
    document.getElementById('veStock').value = d.stock || 0;
    document.getElementById('veBarcode').value = d.barcode || '';
    openVarModal('modalVarEdit');
}
function openVarTagModal(btn) {
    var d = btn.dataset;
    document.getElementById('vtName').textContent = d.pname || '';
    document.getElementById('vtColor').textContent = d.color || '';
    document.getElementById('vtSize').textContent = d.size || '';
    document.getElementById('vtPrice').textContent = Number(d.price || 0).toLocaleString('vi-VN') + ' đ';
    document.getElementById('vtBarcodeTxt').textContent = d.barcode || '';
    var sel = document.getElementById('vtVariantSelect');
    if (sel && d.barcode) {
        for (var i = 0; i < sel.options.length; i++) {
            if (sel.options[i].dataset.barcode === d.barcode) { sel.selectedIndex = i; break; }
        }
    }
    try {
        JsBarcode('#vtBarcodeSvg', d.barcode || 'DUNA', { format: 'CODE128', width: 1.35, height: 44, displayValue: false, margin: 2 });
    } catch (e) {}
    openVarModal('modalVarTag');
}
function switchVarTag(sel) {
    if (!sel || sel.selectedIndex < 0) return;
    openVarTagModal(sel.options[sel.selectedIndex]);
}
function previewAutoSku() {
    var pid = document.getElementById('vaPid').value;
    var cid = document.getElementById('vaColor').value;
    var sid = document.getElementById('vaSize').value;
    fetch('${pageContext.request.contextPath}/ProductServlet?action=generateSku&productId=' + pid + '&colorId=' + cid + '&sizeId=' + sid)
        .then(function(r) { return r.json(); })
        .then(function(res) {
            if (res && res.data) {
                document.getElementById('vaSku').value = res.data.sku || '';
                document.getElementById('vaBarcode').value = res.data.barcode || '';
                if (window.dunaToast) window.dunaToast('Đã tạo gợi ý mã SKU & Barcode.', 'info');
            }
        });
}
document.addEventListener('DOMContentLoaded', function() {
    try {
        var sp = new URLSearchParams(window.location.search);
        var openMode = sp.get('open');
        if (!openMode) return;
        sp.delete('open');
        var cleanUrl = window.location.pathname + (sp.toString() ? '?' + sp.toString() : '');
        window.history.replaceState({}, '', cleanUrl);
        if (openMode === 'add') {
            openVarAddModal();
        } else if (openMode === 'tag') {
            var tagBtn = document.querySelector('button[onclick*="openVarTagModal"]');
            if (tagBtn) openVarTagModal(tagBtn);
            else if (window.dunaToast) window.dunaToast('Chưa có biến thể nào để in tem.', 'warning');
        }
    } catch (e) {}
});
</script>
<jsp:include page="/footer.jsp" />
</body>
</html>
