<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thêm Phiếu Giảm Giá Mới — DUNA Men's Wear</title>
    <link rel="shortcut icon" href="${pageContext.request.contextPath}/img/duna-logo.png" type="image/png">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/theme.css?v=duna_unslop_1">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/style.css?v=duna_unslop_1">
    <script>if (localStorage.getItem('duna_theme') === 'dark') document.documentElement.classList.add('dark-mode');</script>
    <style>
        .voucher-add-grid {
            display: grid;
            grid-template-columns: minmax(460px, 1fr) 380px;
            gap: 20px;
            align-items: start;
        }
        @media (max-width: 1080px) {
            .voucher-add-grid { grid-template-columns: 1fr; }
        }
        .form-section-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            padding: 18px 22px;
            margin-bottom: 16px;
        }
        .form-section-head {
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.04em;
            color: var(--muted);
            text-transform: uppercase;
            padding-bottom: 10px;
            margin-bottom: 14px;
            border-bottom: 1px solid var(--border);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .form-section-dot {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: var(--brand-accent);
        }
        .input-suffix-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        .input-suffix-wrap input {
            padding-right: 54px;
        }
        .input-suffix {
            position: absolute;
            right: 12px;
            font-size: 12px;
            font-weight: 600;
            color: var(--muted);
            pointer-events: none;
        }
        .discount-type-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
            margin-bottom: 14px;
        }
        .discount-type-card {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 14px;
            border: 1.5px solid var(--border);
            border-radius: var(--radius-control);
            background: var(--surface);
            cursor: pointer;
            text-align: left;
            transition: border-color var(--t-fast) var(--ease), background-color var(--t-fast) var(--ease);
        }
        .discount-type-card.active {
            border-color: var(--brand-accent);
            background: var(--brand-accent-tint);
        }
        .discount-type-ico {
            width: 34px;
            height: 34px;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 15px;
            background: var(--raised);
            color: var(--muted);
            flex-shrink: 0;
        }
        .discount-type-card.active .discount-type-ico {
            background: var(--brand-accent);
            color: #ffffff;
        }
        .voucher-ticket-preview {
            display: flex;
            border: 1px solid var(--border);
            border-radius: var(--radius-card);
            overflow: hidden;
            background: var(--surface);
            box-shadow: var(--shadow-subtle);
        }
        .voucher-ticket-left {
            width: 126px;
            flex-shrink: 0;
            background: var(--brand-accent);
            color: #ffffff;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 16px 10px;
            text-align: center;
        }
        .voucher-ticket-right {
            flex: 1;
            padding: 14px 16px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            gap: 4px;
            min-width: 0;
        }
        .field-hint {
            font-size: 11.5px;
            color: var(--muted);
            margin-top: 4px;
        }
    </style>
</head>
<body>
    <c:set var="activeNav" value="promotions" scope="request"/>
    <%@ include file="/WEB-INF/views/common/navbar.jspf" %>

    <main class="page-container">
        <c:if test="${param.error == 'exist'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Lỗi: Mã phiếu giảm giá vừa nhập đã tồn tại trong hệ thống.</div>
        </c:if>
        <c:if test="${param.error == 'invalid'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Lỗi: Giá trị giảm không hợp lệ (Phần trăm từ 1% đến 100%, Số tiền phải lớn hơn 0).</div>
        </c:if>
        <c:if test="${param.error == 'date'}">
            <div class="alert alert-danger" style="margin-bottom: 14px;">Lỗi: Thời gian bắt đầu không được ở trong quá khứ và thời gian kết thúc phải lớn hơn thời gian bắt đầu.</div>
        </c:if>
        <div id="vInlineError" class="alert alert-danger" style="display:none; margin-bottom: 14px;"></div>

        <div class="page-header" style="margin-bottom: 18px;">
            <div>
                <h1 class="page-title" style="display:flex; align-items:center; gap:10px;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><line x1="7" y1="7" x2="7.01" y2="7"/></svg>
                    <span>Thêm phiếu giảm giá mới</span>
                </h1>
                <p class="page-subtitle">Thiết lập chương trình khuyến mãi, điều kiện áp dụng và thời gian hiệu lực</p>
            </div>
            <div>
                <a href="${pageContext.request.contextPath}/VoucherServlet" class="btn btn-outline btn-sm">&larr; Quay lại</a>
            </div>
        </div>

        <form method="post" action="${pageContext.request.contextPath}/VoucherServlet" id="addVoucherForm" onsubmit="return validateAddVoucherForm()">
            <input type="hidden" name="action" value="addFull">
            <input type="hidden" name="loaiGiam" id="loaiGiamInput" value="PERCENT">

            <div class="voucher-add-grid">
                <!-- CỘT TRÁI: CÁC KHỐI NHẬP LIỆU -->
                <div>
                    <!-- 1. THÔNG TIN PHIẾU GIẢM GIÁ -->
                    <section class="form-section-card">
                        <div class="form-section-head">
                            <span class="form-section-dot"></span>
                            <span>Thông tin phiếu giảm giá</span>
                        </div>
                        <div style="display:flex; flex-direction:column; gap:14px;">
                            <div>
                                <label class="form-label" for="vTenCT">Tên chương trình / Phiếu giảm giá <span style="color:var(--negative)">*</span></label>
                                <input type="text" id="vTenCT" name="tenChuongTrinh" class="form-control" required placeholder="VD: Sale chào mùa hè 2027" oninput="updateTicketPreview(); validateVoucherRealtime();">
                                <div class="field-hint">Tên sẽ hiển thị với khách hàng và nhân viên thu ngân tại quầy.</div>
                            </div>
                            <div style="display:grid; grid-template-columns: 1fr 1fr; gap:14px;">
                                <div>
                                    <label class="form-label" for="vCodeInput">Mã Voucher (tùy chọn)</label>
                                    <input type="text" id="vCodeInput" name="voucherCode" class="form-control font-mono" style="text-transform:uppercase;" placeholder="Để trống = hệ thống tự sinh" oninput="updateTicketPreview()">
                                    <div class="field-hint">Tự động sinh mã DUNA nếu bỏ trống.</div>
                                </div>
                                <div>
                                    <label class="form-label" for="vSoLuong">Số lượng phát hành <span style="color:var(--negative)">*</span></label>
                                    <div class="input-suffix-wrap">
                                        <input type="number" id="vSoLuong" name="soLuong" class="form-control font-mono" value="100" min="1" max="100000" required oninput="validateVoucherRealtime()">
                                        <span class="input-suffix">lượt</span>
                                    </div>
                                    <div class="field-hint">Tổng số lượt áp dụng phiếu.</div>
                                </div>
                            </div>
                            <div>
                                <label class="form-label" for="vMoTa">Mô tả / Điều khoản áp dụng</label>
                                <textarea id="vMoTa" name="moTa" rows="2" class="form-control" placeholder="Ghi chú điều khoản, đối tượng áp dụng, sản phẩm được giảm giá..."></textarea>
                            </div>
                        </div>
                    </section>

                    <!-- 2. GIÁ TRỊ & ĐIỀU KIỆN GIẢM GIÁ -->
                    <section class="form-section-card">
                        <div class="form-section-head">
                            <span class="form-section-dot"></span>
                            <span>Giá trị &amp; điều kiện giảm giá</span>
                        </div>

                        <label class="form-label">Loại giảm giá <span style="color:var(--negative)">*</span></label>
                        <div class="discount-type-grid">
                            <button type="button" id="cardTypePercent" class="discount-type-card active" onclick="setVoucherDiscountType('PERCENT')">
                                <span class="discount-type-ico">%</span>
                                <div>
                                    <div style="font-size:13.5px; font-weight:600; color:var(--text-primary);">Phần trăm (%)</div>
                                    <div style="font-size:11.5px; color:var(--muted);">Giảm theo tỷ lệ % đơn hàng</div>
                                </div>
                            </button>
                            <button type="button" id="cardTypeFixed" class="discount-type-card" onclick="setVoucherDiscountType('FIXED')">
                                <span class="discount-type-ico">đ</span>
                                <div>
                                    <div style="font-size:13.5px; font-weight:600; color:var(--text-primary);">Số tiền cố định (VNĐ)</div>
                                    <div style="font-size:11.5px; color:var(--muted);">Giảm trực tiếp số tiền cố định</div>
                                </div>
                            </button>
                        </div>

                        <div style="display:grid; grid-template-columns: 1fr 1fr; gap:14px; margin-bottom:14px;">
                            <div>
                                <label class="form-label" for="vGiamGia">Giá trị giảm <span style="color:var(--negative)">*</span></label>
                                <div class="input-suffix-wrap">
                                    <input type="number" id="vGiamGia" name="giamGia" class="form-control font-mono" value="10" min="1" step="1" required oninput="updateTicketPreview(); validateVoucherRealtime();">
                                    <span class="input-suffix" id="vGiamSuffix">%</span>
                                </div>
                                <div class="field-hint" id="vGiamHint">Nhập từ 1% đến 100%.</div>
                            </div>
                            <div id="vMaxCapWrap">
                                <label class="form-label" for="vGiamToiDa">Giảm tối đa (tùy chọn)</label>
                                <div class="input-suffix-wrap">
                                    <input type="number" id="vGiamToiDa" name="giamToiDa" class="form-control font-mono" min="0" step="1" placeholder="Để trống = không giới hạn" oninput="updateTicketPreview(); validateVoucherRealtime();">
                                    <span class="input-suffix">VNĐ</span>
                                </div>
                                <div class="field-hint">Giới hạn số tiền giảm tối đa khi đơn giá trị lớn.</div>
                            </div>
                        </div>

                        <div>
                            <label class="form-label" for="vDonToiThieu">Đơn hàng tối thiểu</label>
                            <div class="input-suffix-wrap">
                                <input type="number" id="vDonToiThieu" name="donToiThieu" class="form-control font-mono" value="0" min="0" step="1" oninput="updateTicketPreview(); validateVoucherRealtime();">
                                <span class="input-suffix">VNĐ</span>
                            </div>
                            <div class="field-hint">Áp dụng với đơn &ge; mức này (0 = mọi đơn).</div>
                        </div>
                    </section>

                    <!-- 3. THỜI GIAN ÁP DỤNG -->
                    <section class="form-section-card" style="margin-bottom: 0;">
                        <div class="form-section-head">
                            <span class="form-section-dot"></span>
                            <span>Thời gian áp dụng</span>
                        </div>
                        <div style="display:grid; grid-template-columns: 1fr auto 1fr; gap:12px; align-items:end;">
                            <div>
                                <label class="form-label" for="vStartDate">Thời gian bắt đầu <span style="color:var(--negative)">*</span></label>
                                <input type="datetime-local" id="vStartDate" name="ngayBatDau" class="form-control" required onchange="updateTicketPreview(); validateVoucherRealtime();" oninput="validateVoucherRealtime();">
                            </div>
                            <div style="padding-bottom:9px; color:var(--muted); font-weight:600;">&rarr;</div>
                            <div>
                                <label class="form-label" for="vEndDate">Thời gian kết thúc <span style="color:var(--negative)">*</span></label>
                                <input type="datetime-local" id="vEndDate" name="ngayKetThuc" class="form-control" required onchange="updateTicketPreview(); validateVoucherRealtime();" oninput="validateVoucherRealtime();">
                            </div>
                        </div>
                    </section>
                </div>

                <!-- CỘT PHẢI: XEM TRƯỚC THẺ VOUCHER & LƯU -->
                <aside style="position: sticky; top: 76px; display:flex; flex-direction:column; gap:14px;">
                    <div class="panel" style="padding: 16px;">
                        <div style="display:flex; align-items:center; gap:6px; font-size:12.5px; font-weight:600; color:var(--text-primary); margin-bottom:10px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="var(--brand-accent)" stroke-width="1.8"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                            <span>Xem trước thẻ Voucher</span>
                        </div>
                        <div class="voucher-ticket-preview">
                            <div class="voucher-ticket-left">
                                <div id="pvValBig" class="font-mono" style="font-size:22px; font-weight:700; line-height:1.1;">10%</div>
                                <div style="font-size:11px; opacity:0.9; margin-top:4px; letter-spacing:0.06em;">GIẢM</div>
                            </div>
                            <div class="voucher-ticket-right">
                                <div id="pvCode" class="font-mono" style="font-size:11px; font-weight:700; color:var(--brand-accent);">DUNA - AUTO</div>
                                <div id="pvName" style="font-size:13.5px; font-weight:600; color:var(--text-primary); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">Tên chương trình ưu đãi</div>
                                <div id="pvCondition" style="font-size:11.5px; color:var(--muted);">Áp dụng cho mọi đơn hàng</div>
                                <div id="pvExpiry" class="font-mono" style="font-size:11px; color:var(--faint);">HSD: --/--/----</div>
                            </div>
                        </div>
                    </div>

                    <div class="panel" style="padding: 16px;">
                        <div style="font-size:12.5px; font-weight:600; color:var(--text-primary); margin-bottom:8px;">Lưu ý khi tạo phiếu</div>
                        <ul style="margin:0; padding-left:16px; font-size:12px; color:var(--muted); line-height:1.75;">
                            <li>Phiếu %, đặt giảm tối đa để tránh giảm quá lớn.</li>
                            <li>Điều kiện đơn = 0 nghĩa là áp dụng mọi đơn.</li>
                            <li>Hết lượt dùng, phiếu tự động ngưng áp dụng.</li>
                            <li>Mã phiếu tự động sinh sau khi lưu nếu bỏ trống.</li>
                        </ul>
                    </div>

                    <button type="submit" class="btn btn-primary" style="width:100%; height:42px; font-size:14px; font-weight:600;">
                        Lưu Phiếu Giảm Giá Mới
                    </button>
                    <a href="${pageContext.request.contextPath}/VoucherServlet" class="btn btn-outline" style="width:100%; height:38px; justify-content:center; text-decoration:none;">
                        Hủy bỏ
                    </a>
                </aside>
            </div>
        </form>
    </main>

    <jsp:include page="footer.jsp" />

    <script>
        function fmtLocalDtInput(d) {
            var m = String(d.getMonth() + 1).padStart(2, '0');
            var day = String(d.getDate()).padStart(2, '0');
            var hh = String(d.getHours()).padStart(2, '0');
            var mm = String(d.getMinutes()).padStart(2, '0');
            return d.getFullYear() + '-' + m + '-' + day + 'T' + hh + ':' + mm;
        }
        (function initDefaultDates() {
            var sd = document.getElementById('vStartDate');
            var ed = document.getElementById('vEndDate');
            var now = new Date();
            var later = new Date(now.getTime() + 30 * 86400000);
            var minIso = fmtLocalDtInput(now);
            if (sd) {
                sd.min = minIso;
                if (!sd.value) sd.value = minIso;
            }
            if (ed) {
                ed.min = minIso;
                if (!ed.value) ed.value = fmtLocalDtInput(later);
            }
            updateTicketPreview();
        })();

        function setVoucherDiscountType(type) {
            document.getElementById('loaiGiamInput').value = type;
            document.getElementById('cardTypePercent').classList.toggle('active', type === 'PERCENT');
            document.getElementById('cardTypeFixed').classList.toggle('active', type === 'FIXED');
            var valInp = document.getElementById('vGiamGia');
            var suffix = document.getElementById('vGiamSuffix');
            var hint = document.getElementById('vGiamHint');
            var maxWrap = document.getElementById('vMaxCapWrap');
            if (type === 'PERCENT') {
                suffix.textContent = '%';
                hint.textContent = 'Nhập từ 1% đến 100%.';
                valInp.max = '100';
                if (Number(valInp.value) > 100 || Number(valInp.value) <= 0) valInp.value = 10;
                maxWrap.style.display = 'block';
            } else {
                suffix.textContent = 'VNĐ';
                hint.textContent = 'Nhập số tiền giảm trực tiếp (VNĐ).';
                valInp.removeAttribute('max');
                if (Number(valInp.value) <= 100) valInp.value = 50000;
                maxWrap.style.display = 'none';
            }
            updateTicketPreview();
            validateVoucherRealtime();
        }

        function updateTicketPreview() {
            var type = document.getElementById('loaiGiamInput').value;
            var val = Number(document.getElementById('vGiamGia').value || 0);
            var code = (document.getElementById('vCodeInput').value || '').trim().toUpperCase();
            var name = (document.getElementById('vTenCT').value || '').trim();
            var minOrder = Number(document.getElementById('vDonToiThieu').value || 0);
            var endIso = document.getElementById('vEndDate').value || '';

            document.getElementById('pvValBig').textContent = (type === 'PERCENT')
                ? (val + '%')
                : (val >= 1000 ? Math.round(val / 1000) + 'K' : (val.toLocaleString('vi-VN') + 'đ'));
            document.getElementById('pvCode').textContent = code || 'DUNA - AUTO';
            document.getElementById('pvName').textContent = name || 'Tên chương trình ưu đãi';
            document.getElementById('pvCondition').textContent = minOrder > 0
                ? ('Áp dụng đơn từ ' + minOrder.toLocaleString('vi-VN') + ' đ')
                : 'Áp dụng cho mọi đơn hàng';
            if (endIso && endIso.indexOf('-') > -1) {
                var datePart = endIso.split('T')[0];
                var timePart = endIso.split('T')[1] || '';
                var p = datePart.split('-');
                document.getElementById('pvExpiry').textContent = 'HSD: ' + p[2] + '/' + p[1] + '/' + p[0] + (timePart ? (' ' + timePart) : '');
            } else {
                document.getElementById('pvExpiry').textContent = 'HSD: --/--/----';
            }
        }

        function getVoucherValidationError() {
            var ten = (document.getElementById('vTenCT').value || '').trim();
            var soLuong = Number(document.getElementById('vSoLuong').value || 0);
            var type = document.getElementById('loaiGiamInput').value;
            var val = Number(document.getElementById('vGiamGia').value || 0);
            var maxValRaw = document.getElementById('vGiamToiDa').value;
            var minOrder = Number(document.getElementById('vDonToiThieu').value || 0);
            var sd = document.getElementById('vStartDate').value;
            var ed = document.getElementById('vEndDate').value;

            if (!ten) return 'Vui lòng nhập tên chương trình giảm giá.';
            if (!soLuong || soLuong < 1) return 'Số lượng phát hành phải lớn hơn 0.';
            if (type === 'PERCENT' && (val <= 0 || val > 100)) return 'Phần trăm giảm phải trong khoảng từ 1% đến 100%.';
            if (type === 'FIXED' && val <= 0) return 'Số tiền giảm cố định phải lớn hơn 0 VNĐ.';
            if (maxValRaw !== '' && Number(maxValRaw) < 0) return 'Giảm tối đa không được âm.';
            if (minOrder < 0) return 'Đơn hàng tối thiểu không được âm.';
            if (sd) {
                var sdDate = new Date(sd);
                var nowGrace = new Date(Date.now() - 15 * 60000);
                if (isNaN(sdDate.getTime()) || sdDate < nowGrace) {
                    return 'Thời gian bắt đầu không được ở trong quá khứ.';
                }
            }
            if (sd && ed && new Date(ed) <= new Date(sd)) {
                return 'Thời gian kết thúc phải lớn hơn thời gian bắt đầu.';
            }
            return '';
        }

        function validateVoucherRealtime() {
            var errEl = document.getElementById('vInlineError');
            if (!errEl) return;
            var msg = getVoucherValidationError();
            if (msg) {
                errEl.textContent = msg;
                errEl.style.display = 'block';
            } else {
                errEl.style.display = 'none';
            }
        }

        function validateAddVoucherForm() {
            var msg = getVoucherValidationError();
            if (msg) {
                var errEl = document.getElementById('vInlineError');
                if (errEl) { errEl.textContent = msg; errEl.style.display = 'block'; }
                alert(msg);
                return false;
            }
            return confirm('Xác nhận lưu phiếu giảm giá mới này vào hệ thống DUNA?');
        }
    </script>
</body>
</html>
