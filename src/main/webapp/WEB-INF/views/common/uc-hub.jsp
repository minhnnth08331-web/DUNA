<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="pageTitle" value="Bản đồ 17 Module & 250 Use Case — DUNA Men's Wear" scope="request"/>
<c:set var="activeNav" value="uchub" scope="request"/>
<%@ include file="/WEB-INF/views/common/head.jspf" %>
<%@ include file="/WEB-INF/views/common/navbar.jspf" %>

<div class="page-container">
    <%@ include file="/WEB-INF/views/common/alerts.jspf" %>

    <div class="page-header">
        <div>
            <h1 class="page-title">Tổng Quan 17 Module &amp; 250 Use Case (DUNA_MensWear)</h1>
            <p class="page-subtitle">Phân công 4 thành viên Group 6 theo đúng file 250 Use Case (116 bảng SQL Server / 250 UC điều phối trực tiếp qua <code>/uc-run</code>)</p>
        </div>
        <div class="action-buttons">
            <a href="${pageContext.request.contextPath}/finance?action=export" class="btn btn-secondary">Xuất Excel Tài Chính</a>
            <a href="${pageContext.request.contextPath}/order-export" class="btn btn-primary">Xuất Excel Đơn Hàng</a>
        </div>
    </div>

    <div class="kpi-grid">
        <div class="stat-card">
            <div class="stat-label">TV1 • Nguyễn Ngọc Minh (TH08331)</div>
            <div class="stat-value">63 UC</div>
            <div class="stat-sub">UC001–UC063 (Danh mục, Size, Sản phẩm, Biến thể &amp; Tồn kho)</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">TV2 • Nguyễn Đức Anh (TH08308)</div>
            <div class="stat-value">63 UC</div>
            <div class="stat-sub">UC064–UC126 (Xác thực, RBAC, Địa chỉ, POS &amp; Đơn hàng)</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">TV3 • Lê Minh Bách (TH08442)</div>
            <div class="stat-value">62 UC</div>
            <div class="stat-sub">UC127–UC188 (Thanh toán, Đổi trả, Hoàn cảnh, Outfits &amp; Phối màu)</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">TV4 • Nguyễn Kiều An (TH08490)</div>
            <div class="stat-value">62 UC</div>
            <div class="stat-sub">UC189–UC250 (Số đo, Sở thích, VIP Loyalty, Voucher, Ticket &amp; Báo cáo)</div>
        </div>
    </div>

    <c:if test="${not empty resultRows}">
        <div style="margin-top:20px;">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px;">
                <h2 style="font-size:16px;font-weight:700;margin:0;color:#0f172a;">Kết quả thực thi: <c:out value="${resultTitle}"/></h2>
                <c:if test="${not empty executedMeta}">
                    <a href="${pageContext.request.contextPath}${executedMeta.route}" class="btn btn-outline btn-sm">Mở trang ${executedMeta.module} (${executedMeta.route})</a>
                </c:if>
            </div>
            <%@ include file="/WEB-INF/views/common/result-table.jspf" %>
        </div>
    </c:if>

    <div class="table-wrap" style="margin-top:20px;">
        <table class="data-table">
            <thead>
            <tr>
                <th>Module</th>
                <th>Phạm vi UC</th>
                <th>Thành viên phụ trách</th>
                <th>Truy cập nhanh</th>
            </tr>
            </thead>
            <tbody>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M01#explorer">M01 - Tài khoản, RBAC &amp; Địa chỉ</a></td><td>UC064–UC088 (25)</td><td>Nguyễn Đức Anh</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/roles">Vai trò &amp; Quyền</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/users">Tài khoản &amp; Địa chỉ</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M02#explorer">M02 - Số đo, Phong cách &amp; Phản hồi Size</a></td><td>UC189–UC208 (20)</td><td>Nguyễn Kiều An</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/CustomerServlet">Khách hàng (600)</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/customers">Hồ sơ Số đo &amp; Size</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M03#explorer">M03 - Danh mục, Size Chart, Sản phẩm &amp; Biến thể</a></td><td>UC001–UC051 (51)</td><td>Nguyễn Ngọc Minh</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/ProductServlet">Sản phẩm (100)</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/categories">Danh mục &amp; Size</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/variants">Biến thể</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M04#explorer">M04 - Quản lý Tồn kho &amp; Nhật ký kho</a></td><td>UC052–UC063 (12)</td><td>Nguyễn Ngọc Minh</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/inventory">Tồn kho</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/warehouses">Kho hàng</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M05#explorer">M05 - POS Barcode &amp; Giỏ hàng</a></td><td>UC089–UC101 (13)</td><td>Nguyễn Đức Anh</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/OrderServlet?view=sell">Bán hàng tại quầy (POS)</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/account">Hồ sơ &amp; Bảo mật</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M06#explorer">M06 - Đặt hàng, Hóa đơn &amp; Đổi trả</a></td><td>UC108–UC126, UC143–UC158 (35)</td><td>Nguyễn Đức Anh &amp; Lê Minh Bách</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/OrderServlet">Đơn hàng</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/orders">Quản lý Đơn</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/returns">Đổi trả</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M07#explorer">M07 - Thanh toán Tiền mặt, VietQR &amp; Hoàn tiền</a></td><td>UC127–UC142 (16)</td><td>Lê Minh Bách</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/payments">Thanh toán</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M09#explorer">M09 - Voucher, Chiết khấu VIP &amp; POS Coupon</a></td><td>UC102–UC107, UC216–UC228 (19)</td><td>Nguyễn Đức Anh &amp; Nguyễn Kiều An</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/VoucherServlet">Voucher</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/promotions">Voucher &amp; Khuyến mãi</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M10#explorer">M10 - Khách hàng VIP &amp; Tích điểm Loyalty</a></td><td>UC209–UC215 (7)</td><td>Nguyễn Kiều An</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/loyalty">Tích điểm Loyalty</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M11#explorer">M11 - Đánh giá &amp; Ticket Hỗ trợ</a></td><td>UC229–UC239 (11)</td><td>Nguyễn Kiều An</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/reviews">Đánh giá</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/customers?tab=style">Wishlist (/customers)</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/support">Ticket Hỗ trợ</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M12#explorer">M12 - Phối đồ Outfits, Dáng người, Phối màu &amp; CMS</a></td><td>UC159–UC188, UC240–UC243 (34)</td><td>Lê Minh Bách &amp; Nguyễn Kiều An</td><td><a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/marketing">Styling &amp; Cẩm nang</a></td></tr>
            <tr><td><a href="${pageContext.request.contextPath}/uc-hub?module=M16#explorer">M16 - Audit Log, Báo cáo Doanh thu &amp; Dashboard</a></td><td>UC244–UC250 (7)</td><td>Nguyễn Kiều An</td><td><a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/OrderServlet?view=report">Biểu đồ Doanh thu</a> <a class="btn btn-outline btn-sm" href="${pageContext.request.contextPath}/finance">Tài chính &amp; Styling Analytics</a></td></tr>
            </tbody>
        </table>
    </div>

    <div id="explorer" style="margin-top:24px;background:var(--surface);border:1px solid var(--border);border-radius:var(--radius-card);padding:20px 24px;">
        <div style="display:flex;flex-wrap:wrap;justify-content:space-between;align-items:center;gap:12px;margin-bottom:16px;">
            <div>
                <h2 style="font-size:16px;font-weight:500;margin:0;color:var(--text-primary);">Danh sách và thực thi 250 Use Case (${ucList.size()} / ${totalUcCount} UC)</h2>
                <p style="font-size:13px;color:var(--muted);margin:4px 0 0;">Lọc theo phân hệ, thành viên hoặc từ khóa rồi nhấn Xem hoặc Chạy để kiểm thử trên CSDL</p>
            </div>
        </div>

        <form method="get" action="${pageContext.request.contextPath}/uc-hub#explorer" style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:16px;">
            <select name="module" class="form-control" style="max-width:170px;">
                <option value="">Tất cả 17 Module</option>
                <c:forTokens items="M01,M02,M03,M04,M05,M06,M07,M08,M09,M10,M11,M12,M13,M14,M15,M16,M17" delims="," var="modCode">
                    <option value="${modCode}" ${selectedModule eq modCode ? 'selected' : ''}>Phân hệ ${modCode}</option>
                </c:forTokens>
            </select>
            <select name="owner" class="form-control" style="max-width:210px;">
                <option value="">Tất cả Thành viên</option>
                <option value="TV1" ${selectedOwner eq 'TV1' ? 'selected' : ''}>TV1 • Nguyễn Ngọc Minh</option>
                <option value="TV2" ${selectedOwner eq 'TV2' ? 'selected' : ''}>TV2 • Nguyễn Đức Anh</option>
                <option value="TV3" ${selectedOwner eq 'TV3' ? 'selected' : ''}>TV3 • Lê Minh Bách</option>
                <option value="TV4" ${selectedOwner eq 'TV4' ? 'selected' : ''}>TV4 • Nguyễn Kiều An</option>
            </select>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" style="max-width:280px;" placeholder="Tìm mã UC (VD: UC137) hoặc tên chức năng...">
            <button type="submit" class="btn btn-primary btn-sm">Lọc Danh Sách</button>
            <a href="${pageContext.request.contextPath}/uc-hub#explorer" class="btn btn-outline btn-sm">Xem Cả 250 UC</a>
        </form>

        <div class="table-wrap">
            <table class="data-table">
                <thead>
                <tr>
                    <th style="width:90px;">Mã UC</th>
                    <th style="width:70px;">Module</th>
                    <th style="width:175px;">Phụ trách</th>
                    <th>Chức năng &amp; Mục Chọn / Nhập Dữ Liệu Thực Thi</th>
                    <th style="width:175px;">Trang chính</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="u" items="${ucList}">
                    <tr>
                        <td><strong class="font-mono" style="font-weight: 500;">${u.code}</strong><br><span style="font-size:11px;color:${u.mode eq 'READ' ? 'var(--brand-accent)' : 'var(--warning)'};font-weight:500;">${u.mode}</span></td>
                        <td><a href="${pageContext.request.contextPath}/uc-hub?module=${u.module}#explorer">${u.module}</a></td>
                        <td style="font-size:12.5px;"><c:out value="${u.owner}"/></td>
                        <td>
                            <div style="font-weight:500;color:var(--text-primary);margin-bottom:10px;"><c:out value="${u.title}"/></div>
                            <c:set var="hasFileParam" value="false"/>
                            <c:forEach var="chkP" items="${u.params}">
                                <c:if test="${chkP.type eq 'file'}"><c:set var="hasFileParam" value="true"/></c:if>
                            </c:forEach>
                            <form method="${u.mode eq 'READ' ? 'get' : 'post'}" action="${pageContext.request.contextPath}/uc-run"
                                  ${hasFileParam ? 'enctype="multipart/form-data"' : ''}
                                  style="display:flex;flex-wrap:wrap;gap:8px;align-items:flex-end;">
                                <input type="hidden" name="uc" value="${u.code}">
                                <input type="hidden" name="from" value="hub">
                                <c:forEach var="p" items="${u.params}">
                                    <div style="display:flex;flex-direction:column;gap:3px;min-width:140px;">
                                        <label style="font-size:11px;font-weight:600;color:var(--muted);"><c:out value="${p.label}"/></label>
                                        <c:choose>
                                            <c:when test="${p.type eq 'select'}">
                                                <select name="${p.name}" class="form-control" style="height:32px;padding:0 8px;font-size:12px;min-width:165px;max-width:250px;">
                                                    <c:choose>
                                                        <c:when test="${not empty p.lookupKey}">
                                                            <c:forEach var="opt" items="${ucLookups[p.lookupKey]}">
                                                                <option value="<c:out value='${opt.value}'/>" ${opt.value eq p.defaultValue ? 'selected' : ''}><c:out value="${opt.label}"/></option>
                                                            </c:forEach>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <c:forEach var="opt" items="${p.staticOptions}">
                                                                <option value="<c:out value='${opt[0]}'/>" ${opt[0] eq p.defaultValue ? 'selected' : ''}><c:out value="${opt[1]}"/></option>
                                                            </c:forEach>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </select>
                                            </c:when>
                                            <c:when test="${p.type eq 'file'}">
                                                <input type="file" name="${p.name}" accept="image/*" required
                                                       style="height:32px;padding:4px 6px;font-size:11.5px;border:1px solid var(--control-border);border-radius:var(--radius-sm);background:var(--surface);color:var(--text);max-width:210px;">
                                            </c:when>
                                            <c:when test="${p.type eq 'readonly'}">
                                                <input type="text" name="${p.name}" value="<c:out value='${p.defaultValue}'/>" readonly
                                                       title="Mã tự động sinh bởi hệ thống"
                                                       style="height:32px;padding:0 8px;font-size:12px;border:1px solid var(--control-border);border-radius:var(--radius-sm);background:var(--raised);color:var(--muted);min-width:140px;cursor:not-allowed;">
                                            </c:when>
                                            <c:otherwise>
                                                <c:set var="allowNeg" value="${u.code eq 'UC214' and p.name eq 'points'}"/>
                                                <c:set var="minAttr" value="${p.type eq 'number' and not allowNeg ? ((p.name eq 'quantity' or p.name eq 'score' or p.name eq 'rating' or p.name eq 'formalLevel' or p.name eq 'minScore' or p.name eq 'usageLimit') ? 'min=\"1\"' : 'min=\"0\"') : ''}"/>
                                                <input type="${p.type}" ${p.type eq 'number' ? 'step="any"' : ''} ${minAttr}
                                                       ${p.name ne 'keyword' ? 'required' : ''}
                                                       ${not empty p.lookupKey ? 'list=\"dl_' += u.code += '_' += p.name += '\"' : ''}
                                                       name="${p.name}" value="<c:out value='${p.defaultValue}'/>"
                                                       placeholder="<c:out value='${p.label}'/>"
                                                       style="height:32px;padding:0 8px;font-size:12px;border:1px solid var(--control-border);border-radius:var(--radius-sm);background:var(--surface);color:var(--text);min-width:140px;">
                                                <c:if test="${not empty p.lookupKey}">
                                                    <datalist id="dl_${u.code}_${p.name}">
                                                        <c:forEach var="opt" items="${ucLookups[p.lookupKey]}">
                                                            <option value="<c:out value='${opt.value}'/>"><c:out value="${opt.label}"/></option>
                                                        </c:forEach>
                                                    </datalist>
                                                </c:if>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </c:forEach>
                                <c:if test="${u.code eq 'UC127' or u.code eq 'UC130' or u.code eq 'UC131' or u.code eq 'UC132' or u.code eq 'UC136' or u.code eq 'UC140' or u.code eq 'UC150' or u.code eq 'UC151' or u.code eq 'UC152' or u.code eq 'UC153' or u.code eq 'UC154' or u.code eq 'UC155' or u.code eq 'UC161' or u.code eq 'UC162' or u.code eq 'UC167' or u.code eq 'UC168' or u.code eq 'UC169' or u.code eq 'UC170' or u.code eq 'UC173' or u.code eq 'UC176' or u.code eq 'UC177' or u.code eq 'UC178' or u.code eq 'UC179' or u.code eq 'UC181' or u.code eq 'UC188'}">
                                    <button type="submit" name="preview" value="1" formnovalidate class="btn btn-outline btn-sm" style="height:32px;">Xem trước</button>
                                </c:if>
                                <button type="submit" class="btn ${u.mode eq 'READ' ? 'btn-outline' : 'btn-primary'} btn-sm" style="height:32px;">
                                    ${u.mode eq 'READ' ? 'Xem' : 'Chạy'}
                                </button>
                            </form>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${u.route.contains('action=exportExcel')}">
                                    <a class="btn btn-primary btn-sm" style="font-size:11.5px; white-space:normal; text-align:center; height:auto; padding:5px 8px; line-height:1.3;"
                                       href="${pageContext.request.contextPath}${u.route}" title="${u.route}"
                                       onclick="if(window.dunaToast) window.dunaToast('Đang tạo và tải xuống file Excel...', 'info');">Tải Excel (.xlsx) &#8595;</a>
                                </c:when>
                                <c:otherwise>
                                    <a class="btn btn-outline btn-sm" style="font-size:11.5px; white-space:normal; text-align:center; height:auto; padding:5px 8px; line-height:1.3;" href="${pageContext.request.contextPath}${u.route}" title="${u.route}">${u.route}</a>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<jsp:include page="/footer.jsp" />
</body>
</html>
