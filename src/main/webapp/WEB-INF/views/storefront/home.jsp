<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN"/>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DUNA Men's Wear — Thời trang nam thanh lịch &amp; hiện đại</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/storefront.css?v=duna_shop_6">
</head>
<body>
    <%@ include file="/WEB-INF/views/storefront/_header.jspf" %>

    <main class="sf-container">
        <c:if test="${param.registered == '1'}">
            <div style="margin-top:16px; padding:12px 16px; border-radius:10px; background:#dcfce7; color:#166534; font-weight:600;">
                Đăng ký tài khoản thành viên DUNA thành công! Bạn đã được đăng nhập và tích điểm cho đơn hàng đầu tiên.
            </div>
        </c:if>
        <c:if test="${param.error == 'access_denied'}">
            <div style="margin-top:16px; padding:12px 16px; border-radius:10px; background:#fee2e2; color:#991b1b; font-weight:600;">
                Khu vực vừa truy cập chỉ dành cho Nhân viên / Quản lý nội bộ DUNA.
            </div>
        </c:if>

        <c:if test="${!isCatalogOnly}">
            <!-- HERO BANNER -->
            <section class="sf-hero">
                <div>
                    <span class="sf-hero-tag">BỘ SƯU TẬP NAM DUNA 2026</span>
                    <h1>Mặc Đẹp Mỗi Ngày<br>Thanh Lịch Chuẩn Đàn Ông Việt</h1>
                    <p>Từ Áo Polo Pima thoáng mát, Sơ Mi Oxford chống nhăn đến Quần Âu &amp; Khaki co giãn nhẹ — chất lượng may đo tầm trung, giá hợp lý từ 250.000 đ.</p>
                    <div class="sf-hero-actions">
                        <a href="#catalog" class="sf-btn sf-btn-white">Mua sắm ngay &darr;</a>
                        <a href="${ctx}/san-pham?cat=2" class="sf-btn sf-btn-ghost">Áo Polo DUNA</a>
                        <a href="${ctx}/san-pham?cat=1" class="sf-btn sf-btn-ghost">Áo Sơ Mi Công Sở</a>
                    </div>
                </div>
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px;">
                    <div style="background:rgba(255,255,255,0.10); border:1px solid rgba(255,255,255,0.18); border-radius:14px; padding:14px; text-align:center;">
                        <div class="js-garment-art" data-cat="2" data-hex="#FFFFFF" style="height:120px;"></div>
                        <div style="font-size:12px; font-weight:600; margin-top:6px;">Polo Pima Cotton</div>
                    </div>
                    <div style="background:rgba(255,255,255,0.10); border:1px solid rgba(255,255,255,0.18); border-radius:14px; padding:14px; text-align:center;">
                        <div class="js-garment-art" data-cat="6" data-hex="#3D5245" style="height:120px;"></div>
                        <div style="font-size:12px; font-weight:600; margin-top:6px;">Blazer &amp; Khoác Nam</div>
                    </div>
                </div>
            </section>

            <!-- CAM KET DICH VU -->
            <section class="sf-perks-grid">
                <div class="sf-perk-card">
                    <div class="sf-perk-ico">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="1" y="3" width="15" height="13"/><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg>
                    </div>
                    <div>
                        <div style="font-weight:700; font-size:13px;">Freeship từ 499K</div>
                        <div style="font-size:12px; color:var(--sf-muted);">Giao nhanh toàn quốc</div>
                    </div>
                </div>
                <div class="sf-perk-card">
                    <div class="sf-perk-ico">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>
                    </div>
                    <div>
                        <div style="font-weight:700; font-size:13px;">Đổi size trong 30 ngày</div>
                        <div style="font-size:12px; color:var(--sf-muted);">Áp dụng tại mọi cửa hàng</div>
                    </div>
                </div>
                <div class="sf-perk-card">
                    <div class="sf-perk-ico">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/></svg>
                    </div>
                    <div>
                        <div style="font-weight:700; font-size:13px;">Tích điểm &amp; Hạng VIP</div>
                        <div style="font-size:12px; color:var(--sf-muted);">Đồng bộ Online &amp; Tại quầy</div>
                    </div>
                </div>
                <div class="sf-perk-card">
                    <div class="sf-perk-ico">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="3" width="18" height="18" rx="2"/><path d="M7 7h3v3H7zM14 7h3v3h-3zM7 14h3v3H7zM14 14h3v3h-3z"/></svg>
                    </div>
                    <div>
                        <div style="font-weight:700; font-size:13px;">COD &amp; VietQR 24/7</div>
                        <div style="font-size:12px; color:var(--sf-muted);">Thanh toán an toàn tức thì</div>
                    </div>
                </div>
            </section>

            <!-- DANH MUC -->
            <section>
                <div class="sf-section-head">
                    <h2 class="sf-section-title">Danh mục đồ nam</h2>
                    <a href="${ctx}/san-pham" class="sf-section-link">Xem tất cả &rarr;</a>
                </div>
                <div class="sf-cat-strip">
                    <c:forEach items="${storeCategories}" var="cat">
                        <a href="${ctx}/san-pham?cat=${cat.category_id}" class="sf-cat-card">
                            <div class="sf-cat-thumb">
                                <div class="js-garment-art" data-cat="${cat.category_id}" data-hex="#1F4E79" style="width:40px; height:42px;"></div>
                            </div>
                            <div>
                                <div style="font-weight:700; font-size:13.5px; color:var(--sf-ink);"><c:out value="${cat.category_name}"/></div>
                                <div style="font-size:12px; color:var(--sf-muted);">${cat.product_count} sản phẩm</div>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </section>

            <!-- BO SUU TAP NOI BAT -->
            <section>
                <div class="sf-section-head">
                    <h2 class="sf-section-title">Bộ sưu tập nổi bật</h2>
                </div>
                <div class="sf-collections-grid">
                    <a href="${ctx}/san-pham?cat=1&form=SLIM_FIT" class="sf-collection-banner" style="background:linear-gradient(135deg,#0f1e36,#334155);">
                        <span style="font-size:11px; font-weight:700; opacity:0.8; letter-spacing:0.08em;">SMART OFFICE</span>
                        <h3 style="margin:6px 0 4px; font-size:20px;">Sơ Mi &amp; Quần Âu Công Sở</h3>
                        <span style="font-size:12.5px; color:#cbd5e1;">Đứng form, ít nhăn &bull; Khám phá &rarr;</span>
                    </a>
                    <a href="${ctx}/san-pham?cat=2" class="sf-collection-banner" style="background:linear-gradient(135deg,#1f4e79,#2b6cb0);">
                        <span style="font-size:11px; font-weight:700; opacity:0.8; letter-spacing:0.08em;">DAILY ESSENTIAL</span>
                        <h3 style="margin:6px 0 4px; font-size:20px;">Áo Polo &amp; Thun Hằng Ngày</h3>
                        <span style="font-size:12.5px; color:#e2e8f0;">Thoáng mát Pima Cotton &bull; Khám phá &rarr;</span>
                    </a>
                    <a href="${ctx}/san-pham?cat=9" class="sf-collection-banner" style="background:linear-gradient(135deg,#1e3a2f,#3d5245);">
                        <span style="font-size:11px; font-weight:700; opacity:0.8; letter-spacing:0.08em;">DUNA ACTIVE</span>
                        <h3 style="margin:6px 0 4px; font-size:20px;">Đồ Thể Thao &amp; Khoác Nhẹ</h3>
                        <span style="font-size:12.5px; color:#d1fae5;">Co giãn 4 chiều &bull; Khám phá &rarr;</span>
                    </a>
                </div>
            </section>
        </c:if>

        <!-- TAT CA DO NAM + BO LOC + LUOI SAN PHAM -->
        <section id="catalog" style="padding-top: ${isCatalogOnly ? '24px' : '0'};">
            <div class="sf-section-head">
                <div>
                    <h2 class="sf-section-title">
                        <c:choose>
                            <c:when test="${not empty f_q}">Kết quả tìm kiếm: "<c:out value="${f_q}"/>"</c:when>
                            <c:otherwise>Tất cả đồ nam DUNA</c:otherwise>
                        </c:choose>
                    </h2>
                    <div style="font-size:13px; color:var(--sf-muted); margin-top:4px;">Hiển thị ${totalProducts} sản phẩm đang sẵn hàng</div>
                </div>
                <form action="${ctx}/san-pham" method="get" style="display:flex; align-items:center; gap:8px;">
                    <input type="hidden" name="q" value="${f_q}">
                    <input type="hidden" name="cat" value="${f_cat}">
                    <input type="hidden" name="form" value="${f_form}">
                    <input type="hidden" name="size" value="${f_size}">
                    <input type="hidden" name="color" value="${f_color}">
                    <input type="hidden" name="price" value="${f_price}">
                    <select name="sort" onchange="this.form.submit()" style="height:36px; border:1px solid var(--sf-border); border-radius:8px; padding:0 10px; font-size:13px; font-weight:600; background:#fff;">
                        <option value="newest" ${empty f_sort || f_sort == 'newest' ? 'selected' : ''}>Mới nhất</option>
                        <option value="featured" ${f_sort == 'featured' ? 'selected' : ''}>Nổi bật</option>
                        <option value="best" ${f_sort == 'best' ? 'selected' : ''}>Bán chạy nhất</option>
                        <option value="price_asc" ${f_sort == 'price_asc' ? 'selected' : ''}>Giá: Thấp đến Cao</option>
                        <option value="price_desc" ${f_sort == 'price_desc' ? 'selected' : ''}>Giá: Cao đến Thấp</option>
                    </select>
                </form>
            </div>

            <div class="sf-catalog-layout">
                <!-- NUT MO BO LOC TREN DIEN THOAI -->
                <button type="button" class="sf-filter-toggle" onclick="document.querySelector('.sf-filter-sidebar').classList.toggle('open')">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polygon points="22 3 2 3 10 12.46 10 19 14 21 14 12.46 22 3"/></svg>
                    <span>Bộ lọc sản phẩm</span>
                </button>
                <!-- SIDEBAR BO LOC -->
                <aside class="sf-filter-sidebar">
                    <div class="sf-filter-group">
                        <h3 class="sf-filter-title">Danh mục</h3>
                        <div class="sf-filter-list">
                            <a href="${ctx}/san-pham?q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}"
                               class="sf-filter-link ${f_cat == 0 ? 'active' : ''}">
                                <span>Tất cả danh mục</span>
                            </a>
                            <c:forEach items="${storeCategories}" var="c">
                                <a href="${ctx}/san-pham?cat=${c.category_id}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}"
                                   class="sf-filter-link ${f_cat == c.category_id ? 'active' : ''}">
                                    <span><c:out value="${c.category_name}"/></span>
                                    <span style="font-size:11.5px; opacity:0.75;">${c.product_count}</span>
                                </a>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="sf-filter-group">
                        <h3 class="sf-filter-title">Form dáng</h3>
                        <div class="sf-chip-wrap">
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-chip ${empty f_form ? 'active' : ''}">Tất cả</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=REGULAR_FIT&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-chip ${f_form == 'REGULAR_FIT' ? 'active' : ''}">Dáng suông</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=SLIM_FIT&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-chip ${f_form == 'SLIM_FIT' ? 'active' : ''}">Dáng ôm</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=OVERSIZE&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-chip ${f_form == 'OVERSIZE' ? 'active' : ''}">Form rộng</a>
                        </div>
                    </div>

                    <div class="sf-filter-group">
                        <h3 class="sf-filter-title">Kích thước</h3>
                        <div class="sf-chip-wrap">
                            <c:forEach items="${storeSizes}" var="sz">
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size == sz.size_code ? '' : sz.size_code}&color=${f_color}&price=${f_price}&sort=${f_sort}"
                                   class="sf-chip ${f_size == sz.size_code ? 'active' : ''}">${sz.size_code}</a>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="sf-filter-group">
                        <h3 class="sf-filter-title">Màu sắc</h3>
                        <div style="display:flex; flex-wrap:wrap; gap:8px;">
                            <c:forEach items="${storeColors}" var="cl">
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color == cl.color_id ? 0 : cl.color_id}&price=${f_price}&sort=${f_sort}"
                                   class="sf-swatch ${f_color == cl.color_id ? 'active' : ''}"
                                   style="background-color:${cl.hex_code}; width:24px; height:24px;"
                                   title="${cl.color_name}"></a>
                            </c:forEach>
                        </div>
                    </div>

                    <div class="sf-filter-group">
                        <h3 class="sf-filter-title">Khoảng giá</h3>
                        <div class="sf-filter-list">
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price == 'under300' ? '' : 'under300'}&sort=${f_sort}" class="sf-filter-link ${f_price == 'under300' ? 'active' : ''}">Dưới 300.000 đ</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price == '300to500' ? '' : '300to500'}&sort=${f_sort}" class="sf-filter-link ${f_price == '300to500' ? 'active' : ''}">300.000 đ &ndash; 500.000 đ</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price == '500to800' ? '' : '500to800'}&sort=${f_sort}" class="sf-filter-link ${f_price == '500to800' ? 'active' : ''}">500.000 đ &ndash; 800.000 đ</a>
                            <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price == 'above800' ? '' : 'above800'}&sort=${f_sort}" class="sf-filter-link ${f_price == 'above800' ? 'active' : ''}">Trên 800.000 đ</a>
                        </div>
                    </div>

                    <c:if test="${isCatalogOnly}">
                        <a href="${ctx}/san-pham" class="sf-btn sf-btn-outline" style="width:100%; height:36px; border-radius:8px; margin-top:6px;">Xóa toàn bộ bộ lọc</a>
                    </c:if>
                </aside>

                <!-- PRODUCT GRID -->
                <div>
                    <c:if test="${not empty f_q || f_cat > 0 || not empty f_form || not empty f_size || f_color > 0 || not empty f_price}">
                        <div class="sf-active-filters">
                            <span style="font-size:12px; font-weight:700; color:var(--sf-muted);">Đang lọc:</span>
                            <c:if test="${not empty f_q}">
                                <a href="${ctx}/san-pham?cat=${f_cat}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-active-chip">Từ khóa: "<c:out value="${f_q}"/>" &times;</a>
                            </c:if>
                            <c:if test="${f_cat > 0}">
                                <c:set var="activeCatName" value="Danh mục #${f_cat}" />
                                <c:forEach items="${storeCategories}" var="sc">
                                    <c:if test="${sc.category_id == f_cat}">
                                        <c:set var="activeCatName" value="${sc.category_name}" />
                                    </c:if>
                                </c:forEach>
                                <a href="${ctx}/san-pham?q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-active-chip"><c:out value="${activeCatName}"/> &times;</a>
                            </c:if>
                            <c:if test="${not empty f_form}">
                                <c:set var="activeFormName" value="${f_form == 'SLIM_FIT' ? 'Dáng ôm' : (f_form == 'OVERSIZE' ? 'Form rộng' : (f_form == 'REGULAR_FIT' ? 'Dáng suông' : f_form))}" />
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-active-chip">${activeFormName} &times;</a>
                            </c:if>
                            <c:if test="${not empty f_size}">
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&color=${f_color}&price=${f_price}&sort=${f_sort}" class="sf-active-chip">Size: ${f_size} &times;</a>
                            </c:if>
                            <c:if test="${f_color > 0}">
                                <c:set var="activeColorName" value="Màu sắc" />
                                <c:forEach items="${storeColors}" var="scl">
                                    <c:if test="${scl.color_id == f_color}">
                                        <c:set var="activeColorName" value="Màu: ${scl.color_name}" />
                                    </c:if>
                                </c:forEach>
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&price=${f_price}&sort=${f_sort}" class="sf-active-chip"><c:out value="${activeColorName}"/> &times;</a>
                            </c:if>
                            <c:if test="${not empty f_price}">
                                <c:set var="activePriceName" value="${f_price == 'under300' ? 'Dưới 300K' : (f_price == '300to500' ? '300K–500K' : (f_price == '500to800' ? '500K–800K' : (f_price == 'above800' ? 'Trên 800K' : f_price)))}" />
                                <a href="${ctx}/san-pham?cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&sort=${f_sort}" class="sf-active-chip">${activePriceName} &times;</a>
                            </c:if>
                            <a href="${ctx}/san-pham" style="font-size:12px; font-weight:700; color:var(--sf-danger); margin-left:auto; text-decoration:none;">Xóa tất cả</a>
                        </div>
                    </c:if>
                    <c:choose>
                        <c:when test="${empty products}">
                            <div style="background:var(--sf-muted-bg); border-radius:14px; padding:48px 24px; text-align:center;">
                                <h3 style="margin:0 0 8px;">Không tìm thấy sản phẩm phù hợp</h3>
                                <p style="color:var(--sf-muted); margin:0 0 16px;">Thử đổi từ khóa hoặc bỏ bớt điều kiện lọc bên trái.</p>
                                <a href="${ctx}/san-pham" class="sf-btn sf-btn-primary" style="height:38px;">Xem tất cả sản phẩm</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="sf-product-grid">
                                <c:forEach items="${products}" var="p">
                                    <c:set var="defaultHex" value="${not empty p.colors ? p.colors[0].hex_code : '#0F1E36'}" />
                                    <c:set var="defaultColorId" value="${not empty p.colors ? p.colors[0].color_id : 0}" />
                                    <c:set var="defaultVariantId" value="0" />
                                    <c:forEach items="${p.variants}" var="dv">
                                        <c:if test="${defaultVariantId == 0 && dv.color_id == defaultColorId && dv.available_qty > 0}">
                                            <c:set var="defaultVariantId" value="${dv.variant_id}" />
                                        </c:if>
                                    </c:forEach>
                                    <c:if test="${defaultVariantId == 0}">
                                        <c:forEach items="${p.variants}" var="dv">
                                            <c:if test="${defaultVariantId == 0 && dv.available_qty > 0}">
                                                <c:set var="defaultVariantId" value="${dv.variant_id}" />
                                            </c:if>
                                        </c:forEach>
                                    </c:if>
                                    <article class="sf-card" id="card-${p.product_id}">
                                        <div class="sf-card-stage">
                                            <c:choose>
                                                <c:when test="${p.total_stock <= 0}">
                                                    <span class="sf-card-badge" style="color:var(--sf-danger);">Tạm hết hàng</span>
                                                </c:when>
                                                <c:when test="${p.sold_count >= 50}">
                                                    <span class="sf-card-badge is-hot">Bán chạy</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="sf-card-badge">${p.product_code}</span>
                                                </c:otherwise>
                                            </c:choose>

                                            <a href="${ctx}/chi-tiet-san-pham?id=${p.product_id}" style="width:100%; height:100%; display:flex; align-items:center; justify-content:center;">
                                                <div class="js-garment-art" id="art-${p.product_id}" data-cat="${p.category_id}" data-hex="${defaultHex}" style="width:100%; height:100%; display:flex; align-items:center; justify-content:center;"></div>
                                            </a>

                                            <c:if test="${not empty p.variants && p.total_stock > 0}">
                                                <div class="sf-quick-add">
                                                    <div class="sf-quick-title">Thêm nhanh vào giỏ +</div>
                                                    <div class="sf-quick-sizes">
                                                        <c:forEach items="${p.variants}" var="v">
                                                            <button type="button"
                                                                    class="sf-qsize-btn"
                                                                    data-color="${v.color_id}"
                                                                    data-variant="${v.variant_id}"
                                                                    style="${v.color_id == defaultColorId ? '' : 'display:none;'}"
                                                                    ${v.available_qty <= 0 ? 'disabled' : ''}
                                                                    onclick="event.stopPropagation(); addToCartQuick(${v.variant_id}, 1)"
                                                                    title="${v.color_name} - Size ${v.size_code} (Còn ${v.available_qty})">
                                                                ${v.size_code}
                                                            </button>
                                                        </c:forEach>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </div>

                                        <div class="sf-swatches">
                                            <c:forEach items="${p.colors}" var="cl" varStatus="st">
                                                <button type="button"
                                                        class="sf-swatch ${st.first ? 'active' : ''}"
                                                        style="background-color:${cl.hex_code};"
                                                        title="${cl.color_name}"
                                                        onclick="switchCardColor(${p.product_id}, ${p.category_id}, ${cl.color_id}, '${cl.hex_code}', this)"></button>
                                            </c:forEach>
                                        </div>

                                        <a href="${ctx}/chi-tiet-san-pham?id=${p.product_id}" class="sf-card-title">
                                            <c:out value="${p.product_name}"/>
                                        </a>
                                        <div class="sf-card-meta">
                                            <c:out value="${p.material_info}"/> &bull;
                                            <c:choose>
                                                <c:when test="${p.form_fit == 'SLIM_FIT'}">Dáng ôm</c:when>
                                                <c:when test="${p.form_fit == 'OVERSIZE'}">Form rộng</c:when>
                                                <c:otherwise>Dáng suông</c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div style="display:flex; justify-content:space-between; align-items:center;">
                                            <span class="sf-card-price"><fmt:formatNumber value="${p.base_price}" type="number" maxFractionDigits="0"/> đ</span>
                                            <span style="font-size:11.5px; color:var(--sf-muted);">Đã bán ${p.sold_count}</span>
                                        </div>
                                        <c:choose>
                                            <c:when test="${p.total_stock > 0}">
                                                <div style="display:flex; gap:6px; width:100%;">
                                                    <button type="button" id="addBtn-${p.product_id}" data-variant="${defaultVariantId}"
                                                            class="sf-btn sf-btn-primary"
                                                            style="flex:1; height:34px; font-size:12px; border-radius:8px; padding:0 10px;"
                                                            onclick="addCardDefaultToCart(${p.product_id})">+ Thêm giỏ hàng</button>
                                                    <a href="${ctx}/chi-tiet-san-pham?id=${p.product_id}" class="sf-btn sf-btn-outline"
                                                       style="height:34px; font-size:12px; border-radius:8px; padding:0 10px;">Chi tiết</a>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <button type="button" class="sf-btn sf-btn-outline" disabled style="height:34px; font-size:12.5px; border-radius:8px; width:100%; opacity:0.5; cursor:not-allowed;">Tạm hết hàng</button>
                                            </c:otherwise>
                                        </c:choose>
                                    </article>
                                </c:forEach>
                            </div>

                            <!-- PAGINATION -->
                            <c:if test="${totalPages > 1}">
                                <div style="display:flex; justify-content:center; gap:6px; margin-top:32px; flex-wrap:wrap;">
                                    <c:forEach var="pg" begin="1" end="${totalPages}">
                                        <a href="${ctx}/san-pham?page=${pg}&cat=${f_cat}&q=${f_q}&form=${f_form}&size=${f_size}&color=${f_color}&price=${f_price}&sort=${f_sort}#catalog"
                                           class="sf-chip ${currentPage == pg ? 'active' : ''}" style="min-width:36px; height:36px;">
                                            ${pg}
                                        </a>
                                    </c:forEach>
                                </div>
                            </c:if>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>
    </main>

    <%@ include file="/WEB-INF/views/storefront/_footer.jspf" %>

    <script>
        function switchCardColor(prodId, catId, colorId, hex, btnEl) {
            var card = document.getElementById('card-' + prodId);
            if (!card) return;
            var swatches = card.querySelectorAll('.sf-swatch');
            for (var i = 0; i < swatches.length; i++) swatches[i].classList.remove('active');
            btnEl.classList.add('active');

            var art = document.getElementById('art-' + prodId);
            if (art) {
                art.setAttribute('data-hex', hex);
                art.innerHTML = dunaGarmentSvg(catId, hex);
            }
            var sizes = card.querySelectorAll('.sf-qsize-btn');
            var firstEnabledVid = 0;
            for (var j = 0; j < sizes.length; j++) {
                var matched = Number(sizes[j].getAttribute('data-color')) === Number(colorId);
                sizes[j].style.display = matched ? '' : 'none';
                if (matched && !sizes[j].disabled && firstEnabledVid === 0) {
                    firstEnabledVid = Number(sizes[j].getAttribute('data-variant') || 0);
                }
            }
            var addBtn = document.getElementById('addBtn-' + prodId);
            if (addBtn && firstEnabledVid > 0) {
                addBtn.setAttribute('data-variant', String(firstEnabledVid));
            }
        }

        function addCardDefaultToCart(prodId) {
            var addBtn = document.getElementById('addBtn-' + prodId);
            var vid = addBtn ? Number(addBtn.getAttribute('data-variant') || 0) : 0;
            if (vid > 0) {
                addToCartQuick(vid, 1);
            } else {
                window.location.href = DUNA_CTX + '/chi-tiet-san-pham?id=' + prodId;
            }
        }
    </script>
</body>
</html>
