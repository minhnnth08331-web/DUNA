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
.select2-container { width: 100% !important; min-width: 120px; }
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
        try {
            jQuery(sel).select2({
                width: '100%',
                dropdownParent: parentModal ? jQuery(parentModal) : jQuery(document.body),
                language: {
                    noResults: function() { return 'Không tìm thấy kết quả'; },
                    searching: function() { return 'Đang tìm...'; }
                }
            });
        } catch (e) {}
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
