<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false"%>

<div class="footer-wrapper no-print">
    <footer class="custom-footer">
        <div class="footer-container">
            <div class="footer-brand-box">
                <img src="${pageContext.request.contextPath}/img/duna-logo.png" alt="DUNA" class="footer-brand-logo" width="28" height="28">
                <div class="footer-brand-info">
                    <span class="footer-brand-title">DU<span>NA</span> Men's Wear</span>
                </div>
            </div>
            <div class="footer-links-box">
                <div class="footer-item">
                    <span>Hotline:</span>
                    <a href="tel:0378885173" class="tabular">037 888 5173</a>
                </div>
                <span class="footer-divider">&bull;</span>
                <div class="footer-item">
                    <span>Email:</span>
                    <a href="mailto:contact@duna.vn">contact@duna.vn</a>
                </div>
            </div>
            <div class="footer-copyright">
                &copy; 2026 DUNA Men's Wear &mdash; Hệ thống quản lý bán lẻ thời trang nam tầm trung
            </div>
        </div>
    </footer>
</div>

<script>
(function() {
    if (!document.querySelector('link[rel*="icon"]')) {
        var iconLink = document.createElement('link');
        iconLink.type = 'image/png';
        iconLink.rel = 'shortcut icon';
        iconLink.href = '${pageContext.request.contextPath}/img/duna-logo.png';
        document.head.appendChild(iconLink);
    }

    var savedTheme = localStorage.getItem('duna_theme') || 'light';
    if (savedTheme === 'dark') {
        document.documentElement.classList.add('dark-mode');
    }

    var ICON_SUN = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2"/><path d="M12 20v2"/><path d="m4.93 4.93 1.41 1.41"/><path d="m17.66 17.66 1.41 1.41"/><path d="M2 12h2"/><path d="M20 12h2"/><path d="m6.34 17.66-1.41 1.41"/><path d="m19.07 4.93-1.41 1.41"/></svg>';
    var ICON_MOON = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>';

    function setupThemeToggle() {
        if (document.getElementById('ynThemeBtn')) return;

        var btn = document.createElement('button');
        btn.id = 'ynThemeBtn';
        btn.className = 'theme-toggle-btn no-print no-invert';
        btn.setAttribute('type', 'button');
        btn.title = 'Chuyển giao diện Sáng / Tối';

        function updateStyle() {
            var isDark = document.documentElement.classList.contains('dark-mode');
            btn.innerHTML = isDark ? (ICON_MOON + '<span>Tối</span>') : (ICON_SUN + '<span>Sáng</span>');
        }

        btn.onclick = function(e) {
            e.preventDefault();
            document.documentElement.classList.toggle('dark-mode');
            var isDark = document.documentElement.classList.contains('dark-mode');
            localStorage.setItem('duna_theme', isDark ? 'dark' : 'light');
            updateStyle();
            window.dispatchEvent(new CustomEvent('duna:themechange', { detail: { dark: isDark } }));
        };

        var navbar = document.querySelector('.navbar');
        if (navbar) {
            var rightCluster = navbar.querySelector('.nav-right-cluster');
            if (rightCluster) {
                rightCluster.insertBefore(btn, rightCluster.firstChild);
            } else {
                navbar.appendChild(btn);
            }
        } else {
            btn.style.position = 'fixed';
            btn.style.top = '16px';
            btn.style.right = '16px';
            btn.style.zIndex = '9999';
            document.body.appendChild(btn);
        }
        updateStyle();
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', setupThemeToggle);
    } else {
        setupThemeToggle();
    }
})();

function doAjaxPageLoad(targetUrl, isPopState) {
    var area = document.getElementById('ajax-content-area');
    if (!area) {
        window.location.href = targetUrl;
        return;
    }
    area.style.opacity = '0.4';
    area.style.pointerEvents = 'none';

    fetch(targetUrl, { headers: { 'X-Requested-With': 'XMLHttpRequest' } })
        .then(function(res) { return res.text(); })
        .then(function(html) {
            var parser = new DOMParser();
            var doc = parser.parseFromString(html, 'text/html');
            var newArea = doc.getElementById('ajax-content-area');
            if (newArea) {
                area.innerHTML = newArea.innerHTML;
                if (!isPopState) {
                    window.history.pushState({ path: targetUrl }, '', targetUrl);
                }
            } else {
                window.location.href = targetUrl;
            }
        })
        .catch(function() {
            window.location.href = targetUrl;
        })
        .finally(function() {
            area.style.opacity = '1';
            area.style.pointerEvents = 'auto';
            var rect = area.getBoundingClientRect();
            if (rect.top < -20) {
                area.scrollIntoView({ behavior: 'smooth' });
            }
        });
}

function jumpToPage(inputEl, urlParams, maxPage) {
    if (!inputEl) return;
    var val = parseInt(inputEl.value, 10);
    if (isNaN(val) || val < 1) {
        val = 1;
        inputEl.value = 1;
    }
    if (maxPage && val > maxPage) {
        val = maxPage;
        inputEl.value = maxPage;
    }
    var targetUrl = '?page=' + val + (urlParams || '');
    doAjaxPageLoad(targetUrl, false);
}

document.addEventListener('click', function(e) {
    var link = e.target.closest('.pagination-bar a');
    if (link && link.getAttribute('href') && !link.getAttribute('href').startsWith('#') && !link.classList.contains('active')) {
        e.preventDefault();
        doAjaxPageLoad(link.getAttribute('href'), false);
    }
});

window.addEventListener('popstate', function() {
    if (document.getElementById('ajax-content-area')) {
        doAjaxPageLoad(window.location.href, true);
    }
});
</script>
<link rel="stylesheet" href="https://cdn.datatables.net/1.13.8/css/jquery.dataTables.min.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css">
<style>
.select2-container { width: 100% !important; min-width: 110px; max-width: 100%; }
.filter-form > .select2-container,
.toolbar-section .filter-form .select2-container,
.duna-inline-row > .select2-container {
    width: auto !important;
    min-width: 155px;
    max-width: 260px;
    flex: 0 1 auto;
}
.filter-form > .form-control,
.filter-form > input[type="text"],
.filter-form > input[type="number"],
.filter-form > input[type="date"],
.filter-form > input[type="tel"],
.filter-form > input[type="password"],
.filter-form > select,
.duna-inline-row > input,
.duna-inline-row > select {
    width: auto;
    flex: 0 1 auto;
}
.filter-form > .search-box-wrap { flex: 1 1 240px; min-width: 200px; }
.filter-form > .search-box-wrap input { width: 100%; }

/* Shared DUNA UI Card & Form Grid System */
.duna-card {
    background: var(--surface, #fff);
    border: 1px solid var(--border, #e5e7eb);
    border-radius: var(--radius-card, 10px);
    padding: 18px 20px;
    box-shadow: var(--shadow-subtle, 0 1px 2px rgba(0,0,0,.04));
    margin-bottom: 16px;
}
.duna-card-title {
    font-size: 14.5px;
    font-weight: 600;
    color: var(--text-primary, #111827);
    margin: 0 0 12px 0;
    padding-bottom: 10px;
    border-bottom: 1px solid var(--border, #e5e7eb);
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 8px;
}
.duna-card-sub { font-size: 12.5px; color: var(--muted, #6b7280); font-weight: 400; margin: -6px 0 12px 0; }
.duna-section-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
    gap: 16px;
    margin-bottom: 16px;
    align-items: stretch;
}
.duna-section-grid > .duna-card { margin-bottom: 0; display: flex; flex-direction: column; }
.duna-section-grid > .duna-card > form { display: flex; flex-direction: column; flex: 1; gap: 12px; }
.duna-form-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(175px, 1fr));
    gap: 12px 14px;
    align-items: end;
}
.duna-field { display: flex; flex-direction: column; gap: 5px; min-width: 0; }
.duna-field > .form-label, .duna-field > label { margin: 0; font-size: 12.5px; font-weight: 500; color: var(--muted, #6b7280); }
.duna-field-full { grid-column: 1 / -1; }
.duna-form-actions { display: flex; align-items: center; justify-content: flex-end; gap: 8px; flex-wrap: wrap; margin-top: auto; padding-top: 4px; }
.duna-inline-row { display: flex; align-items: flex-end; gap: 10px; flex-wrap: wrap; }
.duna-badge {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 3px 8px; border-radius: var(--radius-sm, 6px);
    font-size: 12px; font-weight: 500; line-height: 1.2; white-space: nowrap;
    background: var(--neutral-pill-bg, #f3f4f6); color: var(--neutral-pill-ink, #374151);
    border: 1px solid var(--neutral-pill-border, #e5e7eb);
}
.duna-inline-check {
    display: inline-flex !important; align-items: center; gap: 6px;
    height: var(--control-h, 36px); padding: 0 10px;
    border: 1px solid var(--border, #e5e7eb); border-radius: var(--radius-control, 6px);
    background: var(--raised, #f9fafb); font-size: 13px; color: var(--text-primary, #111827);
    cursor: pointer; white-space: nowrap; width: auto !important;
}
.btn-xs {
    height: 28px;
    padding: 0 10px;
    font-size: 12px;
    gap: 4px;
}
.styled-table td .form-control,
.styled-table td input[type="text"],
.styled-table td input[type="number"],
.styled-table td select {
    height: 32px; font-size: 12.5px; padding: 0 8px;
}
.styled-table td .select2-container { min-width: 90px; }
.styled-table td .select2-container--default .select2-selection--single { height: 32px; }
.styled-table td .select2-container--default .select2-selection--single .select2-selection__rendered { line-height: 30px; font-size: 12.5px; }
.styled-table td .select2-container--default .select2-selection--single .select2-selection__arrow { height: 30px; }
.select2-container--default .select2-selection--single {
    height: 36px; border: 1px solid var(--border, #d1d5db); border-radius: var(--radius-sm, 6px);
    background: var(--surface, var(--card, #fff)); color: var(--text-primary, #111827);
    display: flex; align-items: center;
}
.select2-container--default .select2-selection--single .select2-selection__rendered {
    color: var(--text-primary, #111827); line-height: 34px; padding-left: 10px; padding-right: 26px; font-size: 13px;
}
.select2-container--default .select2-selection--single .select2-selection__arrow { height: 34px; right: 6px; }
.select2-dropdown {
    background: var(--surface, var(--card, #fff)); border: 1px solid var(--border, #d1d5db);
    color: var(--text-primary, #111827); z-index: 99999 !important;
}
.select2-search--dropdown .select2-search__field {
    background: var(--raised, #f9fafb); color: var(--text-primary, #111827);
    border: 1px solid var(--border, #d1d5db); border-radius: 4px; padding: 5px 8px; font-size: 12.5px;
}
.select2-container--default .select2-results__option { font-size: 13px; padding: 6px 10px; color: var(--text-primary, #111827); }
.select2-container--default .select2-results__option--highlighted[aria-selected] {
    background: var(--brand-accent, #3b82f6); color: #fff;
}
.select2-container--default .select2-results__option[aria-selected=true] {
    background: var(--raised, rgba(59,130,246,0.12)); color: var(--text-primary, #111827); font-weight: 600;
}
.duna-dt-top .select2-container { width: auto !important; min-width: 70px; display: inline-block; }
</style>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.datatables.net/1.13.8/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcode-generator/1.4.4/qrcode.min.js"></script>
<script>
window.initDunaSelect2 = function(scope) {
    if (!window.jQuery || !jQuery.fn || !jQuery.fn.select2) return;
    var root = scope || document;
    var selects = root.querySelectorAll ? root.querySelectorAll('select') : [];
    for (var i = 0; i < selects.length; i++) {
        var sel = selects[i];
        if (!sel || sel.disabled || sel.multiple) continue;
        if (sel.classList.contains('no-select2') || sel.classList.contains('select2-hidden-accessible')) continue;
        if (sel.closest && (sel.closest('.dataTables_length') || sel.closest('#modalManualProducts table'))) continue;
        var parentModal = sel.closest ? sel.closest('.modal-bg, .modal-box') : null;
        var inFilter = sel.closest && sel.closest('.filter-form, .duna-inline-row');
        var explicitW = sel.style && sel.style.width ? sel.style.width : (inFilter ? 'resolve' : '100%');
        try {
            jQuery(sel).select2({
                width: explicitW,
                dropdownParent: parentModal ? jQuery(parentModal) : jQuery(document.body),
                language: {
                    noResults: function() { return 'Không tìm thấy kết quả'; },
                    searching: function() { return 'Đang tìm...'; }
                }
            });
            var s2c = jQuery(sel).next('.select2-container')[0];
            if (s2c && sel.style) {
                if (sel.style.minWidth) s2c.style.minWidth = sel.style.minWidth;
                if (sel.style.maxWidth) s2c.style.maxWidth = sel.style.maxWidth;
                if (sel.style.flex) s2c.style.flex = sel.style.flex;
            }
        } catch (e) {}
    }
};
window.dunaSyncSelect2 = function(el) {
    if (!el || !window.jQuery || !jQuery.fn || !jQuery.fn.select2) return;
    var dom = el.jquery ? el[0] : el;
    if (!dom || !jQuery(dom).hasClass('select2-hidden-accessible')) return;
    if (dom.getAttribute('data-duna-s2-sync') === '1') return;
    var prevOnchange = dom.onchange;
    dom.onchange = null;
    dom.setAttribute('data-duna-s2-sync', '1');
    try {
        jQuery(dom).trigger('change.select2');
    } catch (e) {
    } finally {
        dom.removeAttribute('data-duna-s2-sync');
        dom.onchange = prevOnchange;
    }
};
window.initDunaDataTables = function(scope) {
    if (!window.jQuery || !jQuery.fn || !jQuery.fn.DataTable) return;
    var root = scope || document;
    var tables = root.querySelectorAll('table.duna-datatable');
    for (var i = 0; i < tables.length; i++) {
        var tbl = tables[i];
        var hasDataRows = tbl.querySelector('tbody tr') && !tbl.querySelector('tbody tr td[colspan]');
        if (!hasDataRows) continue;
        if (jQuery.fn.DataTable.isDataTable(tbl)) continue;
        jQuery(tbl).DataTable({
            searching: false,
            order: [],
            pageLength: 10,
            lengthMenu: [[10, 20, 50, 100], [10, 20, 50, 100]],
            dom: '<"duna-dt-top"l>rt<"duna-dt-bottom"ip>',
            language: {
                lengthMenu: 'Hiển thị _MENU_ dòng',
                zeroRecords: 'Không có dữ liệu phù hợp',
                info: 'Hiển thị _START_ – _END_ / _TOTAL_ bản ghi',
                infoEmpty: 'Không có bản ghi nào',
                infoFiltered: '(lọc từ _MAX_ bản ghi)',
                paginate: { first: 'Đầu', last: 'Cuối', next: 'Sau', previous: 'Trước' }
            }
        });
    }
};
window.dunaToast = function(message, type) {
    if (!message) return;
    var container = document.getElementById('dunaToastContainer');
    if (!container) {
        container = document.createElement('div');
        container.id = 'dunaToastContainer';
        container.className = 'duna-toast-container no-print';
        document.body.appendChild(container);
    }
    var kind = type || 'info';
    var toast = document.createElement('div');
    toast.className = 'duna-toast ' + kind;
    var span = document.createElement('span');
    span.textContent = message;
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'duna-toast-close';
    btn.innerHTML = '&times;';
    btn.onclick = function() { if (toast.parentNode) toast.parentNode.removeChild(toast); };
    toast.appendChild(span);
    toast.appendChild(btn);
    container.appendChild(toast);
    setTimeout(function() {
        if (toast.parentNode) toast.parentNode.removeChild(toast);
    }, 4500);
};
document.addEventListener('DOMContentLoaded', function() {
    window.initDunaDataTables(document);
    window.initDunaSelect2(document);
    try {
        if (window.MutationObserver && document.body) {
            var s2Obs = new MutationObserver(function(muts) {
                for (var i = 0; i < muts.length; i++) {
                    var m = muts[i];
                    if (m.type === 'attributes' && m.attributeName === 'class' && m.target && m.target.classList && m.target.classList.contains('open')) {
                        window.initDunaSelect2(m.target);
                    }
                }
            });
            s2Obs.observe(document.body, { attributes: true, subtree: true, attributeFilter: ['class'] });
        }
    } catch (e) {}
    try {
        var sp = new URLSearchParams(window.location.search);
        var msg = sp.get('msg');
        var err = sp.get('error');
        var customMsg = sp.get('notice');
        var hadOneShot = false;
        if (customMsg) {
            window.dunaToast(customMsg, err ? 'error' : (msg === 'skip' ? 'warning' : 'success'));
            hadOneShot = true;
        } else if (sp.get('success') === '1' || msg === 'ok') {
            window.dunaToast('Thao tác đã được lưu thành công vào hệ thống DUNA.', 'success');
            hadOneShot = true;
        } else if (msg === 'skip') {
            window.dunaToast('Không có dữ liệu thay đổi (trùng mã hoặc đang được tham chiếu).', 'warning');
            hadOneShot = true;
        } else if (err) {
            window.dunaToast(err === 'duplicate_variant' ? 'Cặp Màu sắc & Size này đã tồn tại!' : err, 'error');
            hadOneShot = true;
        }
        if (hadOneShot && window.history && window.history.replaceState) {
            ['msg', 'notice', 'success', 'error'].forEach(function(k) { sp.delete(k); });
            var qs = sp.toString();
            var cleanUrl = window.location.pathname + (qs ? '?' + qs : '') + window.location.hash;
            window.history.replaceState({}, '', cleanUrl);
        }
    } catch (e) {}
});
</script>
