package com.duna.storefront.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.storefront.dao.ShopDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.CatalogDAO;
import com.duna.tv3_le_minh_bach.service.PromotionService;
import com.duna.tv3_le_minh_bach.service.SepayPaymentService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Controller Storefront Ban Hang Online DUNA Men's Wear.
 * URLs: /shop, /san-pham, /chi-tiet-san-pham, /gio-hang, /thanh-toan, /don-mua.
 */
@WebServlet(name = "ShopServlet", urlPatterns = {
        "/shop", "/san-pham", "/chi-tiet-san-pham", "/gio-hang", "/thanh-toan", "/don-mua"
})
public class ShopServlet extends BaseServlet {

    public static final String SESSION_CART_KEY = "duna_shop_cart";
    public static final String SESSION_BUY_NOW_KEY = "duna_shop_buy_now";
    public static final String SESSION_CHECKOUT_SELECTED_KEY = "duna_shop_checkout_selected";
    public static final String SESSION_GUEST_ORDERS_KEY = "duna_guest_orders";
    private final ShopDAO shopDAO = new ShopDAO();
    private final PromotionService promotionService = new PromotionService();
    private final CatalogDAO catalogDAO = new CatalogDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();
        String view = RequestUtil.getString(req, "view", "");
        String action = RequestUtil.getString(req, "action", "");

        if ("cartState".equalsIgnoreCase(action)) {
            writeCartJson(resp, req, true, "OK");
            return;
        }
        if ("checkVoucher".equalsIgnoreCase(action)) {
            handleCheckVoucherJson(req, resp);
            return;
        }
        if ("sizeAdvice".equalsIgnoreCase(action)) {
            handleSizeAdviceJson(req, resp);
            return;
        }

        // Nap thong tin chung cho Header (danh muc + so luong gio hang + profile neu da login)
        attachCommonStoreAttributes(req);

        if ("/chi-tiet-san-pham".equals(servletPath) || "detail".equalsIgnoreCase(view)) {
            int pid = RequestUtil.getInt(req, "id", 0);
            Map<String, Object> prod = pid > 0 ? shopDAO.getStoreProductDetail(pid) : null;
            if (prod == null) {
                resp.sendRedirect(req.getContextPath() + "/shop?error=product_not_found");
                return;
            }
            int catId = prod.get("category_id") instanceof Number ? ((Number) prod.get("category_id")).intValue() : 0;
            req.setAttribute("product", prod);
            req.setAttribute("relatedProducts", shopDAO.listStoreProducts("", catId, "", "", 0, 0, 0, "best", 0, 4));
            forwardView(req, resp, "/WEB-INF/views/storefront/detail.jsp");
            return;
        }

        if ("/gio-hang".equals(servletPath) || "cart".equalsIgnoreCase(view)) {
            List<Map<String, Object>> items = shopDAO.buildCartItemsView(getCartMap(req, false));
            long subtotal = computeSubtotal(items);
            req.setAttribute("cartItems", items);
            req.setAttribute("cartSubtotal", subtotal);
            req.setAttribute("availableVouchers", shopDAO.listAvailableVouchers());
            forwardView(req, resp, "/WEB-INF/views/storefront/cart.jsp");
            return;
        }

        if ("auth".equalsIgnoreCase(view)) {
            req.setAttribute("nextUrl", RequestUtil.getString(req, "next", "/shop"));
            forwardView(req, resp, "/WEB-INF/views/storefront/auth.jsp");
            return;
        }

        if ("/thanh-toan".equals(servletPath) || "checkout".equalsIgnoreCase(view)) {
            Integer userId = getLoggedUserId(req);
            String mode = RequestUtil.getString(req, "mode", "");
            String checkoutMode = "buynow".equalsIgnoreCase(mode) ? "buynow" : "cart";
            List<Map<String, Object>> items = shopDAO.buildCartItemsView(resolveCheckoutMap(req, checkoutMode));
            long subtotal = computeSubtotal(items);
            req.setAttribute("checkoutMode", checkoutMode);
            req.setAttribute("cartItems", items);
            req.setAttribute("checkoutCount", computeTotalItems(items));
            req.setAttribute("checkoutSubtotal", subtotal);
            req.setAttribute("cartSubtotal", subtotal);
            req.setAttribute("availableVouchers", shopDAO.listAvailableVouchers());
            req.setAttribute("sepayBankName", SepayPaymentService.getBankName());
            req.setAttribute("sepayBankBin", SepayPaymentService.getBankBin());
            req.setAttribute("sepayAccountNumber", SepayPaymentService.getAccountNumber());
            req.setAttribute("sepayAccountName", SepayPaymentService.getAccountName());
            if (userId != null) {
                req.setAttribute("customerProfile", shopDAO.getCustomerProfile(userId));
            }
            forwardView(req, resp, "/WEB-INF/views/storefront/checkout.jsp");
            return;
        }

        if ("/don-mua".equals(servletPath) || "orders".equalsIgnoreCase(view)) {
            Integer userId = getLoggedUserId(req);
            List<Map<String, Object>> orders;
            if (userId != null) {
                Integer custId = getLoggedCustomerId(req);
                req.setAttribute("customerProfile", shopDAO.getCustomerProfile(userId));
                orders = shopDAO.listCustomerOrders(userId, custId);
            } else {
                String lookupCode = RequestUtil.getString(req, "lookupCode", "");
                String lookupPhone = RequestUtil.normalizePhone(RequestUtil.getString(req, "lookupPhone", ""));
                req.setAttribute("lookupCode", lookupCode);
                req.setAttribute("lookupPhone", lookupPhone);
                orders = shopDAO.listGuestOrders(getGuestOrderIds(req, false), lookupCode, lookupPhone);
            }
            req.setAttribute("orders", orders);
            if ("1".equals(req.getParameter("success")) && orders != null) {
                String sucCode = RequestUtil.getString(req, "code", "").trim();
                if (!sucCode.isEmpty()) {
                    for (Map<String, Object> ord : orders) {
                        if (sucCode.equalsIgnoreCase(String.valueOf(ord.get("order_code")))) {
                            req.setAttribute("successOrder", ord);
                            break;
                        }
                    }
                }
            }
            forwardView(req, resp, "/WEB-INF/views/storefront/orders.jsp");
            return;
        }

        // Trang chu & Danh muc /shop hoac /san-pham
        String keyword = RequestUtil.getString(req, "q", RequestUtil.getString(req, "keyword", ""));
        int catId = RequestUtil.getInt(req, "cat", 0);
        String formFit = RequestUtil.getString(req, "form", "");
        String sizeCode = RequestUtil.getString(req, "size", "");
        int colorId = RequestUtil.getInt(req, "color", 0);
        String priceRange = RequestUtil.getString(req, "price", "");
        String sort = RequestUtil.getString(req, "sort", "newest");
        int page = Math.max(1, RequestUtil.getInt(req, "page", 1));
        int pageSize = 12;

        double minPrice = 0;
        double maxPrice = 0;
        if ("under300".equals(priceRange)) {
            maxPrice = 299999;
        } else if ("300to500".equals(priceRange)) {
            minPrice = 300000;
            maxPrice = 500000;
        } else if ("500to800".equals(priceRange)) {
            minPrice = 500001;
            maxPrice = 800000;
        } else if ("above800".equals(priceRange)) {
            minPrice = 800001;
        }

        int totalProducts = shopDAO.countStoreProducts(keyword, catId, formFit, sizeCode, colorId, minPrice, maxPrice);
        int totalPages = Math.max(1, (int) Math.ceil(totalProducts / (double) pageSize));
        if (page > totalPages) page = totalPages;

        List<Map<String, Object>> products = shopDAO.listStoreProducts(
                keyword, catId, formFit, sizeCode, colorId, minPrice, maxPrice,
                sort, (page - 1) * pageSize, pageSize);

        req.setAttribute("products", products);
        req.setAttribute("totalProducts", totalProducts);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("storeColors", shopDAO.listStoreColors());
        req.setAttribute("storeSizes", shopDAO.listStoreSizes());
        req.setAttribute("f_q", keyword);
        req.setAttribute("f_cat", catId);
        req.setAttribute("f_form", formFit);
        req.setAttribute("f_size", sizeCode);
        req.setAttribute("f_color", colorId);
        req.setAttribute("f_price", priceRange);
        req.setAttribute("f_sort", sort);
        req.setAttribute("isCatalogOnly", "/san-pham".equals(servletPath) || !keyword.isEmpty()
                || catId > 0 || !formFit.isEmpty() || !sizeCode.isEmpty() || colorId > 0 || !priceRange.isEmpty());
        forwardView(req, resp, "/WEB-INF/views/storefront/home.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");

        if ("addToCart".equalsIgnoreCase(action) || "buyNow".equalsIgnoreCase(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int qty = Math.max(1, RequestUtil.getInt(req, "qty", 1));
            Map<String, Object> v = variantId > 0 ? shopDAO.getVariantForCart(variantId) : null;
            if (v == null) {
                if (wantsShopJson(req)) {
                    writeErrJson(resp, 400, "Biến thể sản phẩm không tồn tại hoặc đã ngừng bán.");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/shop?error=variant_invalid");
                }
                return;
            }
            int avail = v.get("available_qty") instanceof Number ? ((Number) v.get("available_qty")).intValue() : 0;
            if (avail <= 0) {
                if (wantsShopJson(req)) {
                    writeErrJson(resp, 400, "Sản phẩm này hiện tạm hết hàng.");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/chi-tiet-san-pham?id=" + v.get("product_id") + "&error=out_of_stock");
                }
                return;
            }
            if ("buyNow".equalsIgnoreCase(action)) {
                Map<Integer, Integer> buyNow = new LinkedHashMap<>();
                buyNow.put(variantId, Math.min(avail, qty));
                req.getSession(true).setAttribute(SESSION_BUY_NOW_KEY, buyNow);
                resp.sendRedirect(req.getContextPath() + "/thanh-toan?mode=buynow");
                return;
            }
            Map<Integer, Integer> cart = getCartMap(req, true);
            int current = cart.getOrDefault(variantId, 0);
            boolean capped = (current + qty) > avail;
            int nextQty = Math.min(avail, current + qty);
            cart.put(variantId, nextQty);
            if (wantsShopJson(req)) {
                String msg = capped
                        ? ("Chỉ còn " + avail + " sản phẩm trong kho, đã cập nhật số lượng tối đa trong giỏ.")
                        : ("Đã thêm " + v.get("product_name") + " (" + v.get("size_code") + ") vào giỏ!");
                writeCartJson(resp, req, true, msg);
            } else {
                resp.sendRedirect(req.getContextPath() + "/gio-hang");
            }
            return;
        }

        if ("checkoutSelected".equalsIgnoreCase(action)) {
            Map<Integer, Integer> cart = getCartMap(req, false);
            String[] rawIds = req.getParameterValues("selectedVariantId");
            Set<Integer> selected = new LinkedHashSet<>();
            if (rawIds != null && cart != null && !cart.isEmpty()) {
                for (String rawId : rawIds) {
                    try {
                        int vid = Integer.parseInt(rawId.trim());
                        if (cart.containsKey(vid)) {
                            selected.add(vid);
                        }
                    } catch (NumberFormatException ignored) {
                    }
                }
            }
            if (selected.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/gio-hang?error="
                        + URLEncoder.encode("Vui lòng tích chọn ít nhất 1 sản phẩm để thanh toán.", "UTF-8"));
                return;
            }
            HttpSession session = req.getSession(true);
            session.setAttribute(SESSION_CHECKOUT_SELECTED_KEY, selected);
            session.removeAttribute(SESSION_BUY_NOW_KEY);
            resp.sendRedirect(req.getContextPath() + "/thanh-toan?mode=cart");
            return;
        }

        if ("updateCartQty".equalsIgnoreCase(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            int qty = RequestUtil.getInt(req, "qty", 1);
            Map<Integer, Integer> cart = getCartMap(req, true);
            if (qty <= 0) {
                cart.remove(variantId);
                removeFromCheckoutSelected(req, variantId);
            } else {
                Map<String, Object> v = shopDAO.getVariantForCart(variantId);
                int avail = v != null && v.get("available_qty") instanceof Number ? ((Number) v.get("available_qty")).intValue() : 0;
                if (avail <= 0) {
                    cart.remove(variantId);
                    removeFromCheckoutSelected(req, variantId);
                } else {
                    cart.put(variantId, Math.min(avail, qty));
                }
            }
            if (wantsShopJson(req)) {
                writeCartJson(resp, req, true, "Đã cập nhật số lượng.");
            } else {
                resp.sendRedirect(req.getContextPath() + "/gio-hang");
            }
            return;
        }

        if ("removeFromCart".equalsIgnoreCase(action)) {
            int variantId = RequestUtil.getInt(req, "variantId", 0);
            Map<Integer, Integer> cart = getCartMap(req, false);
            if (cart != null) cart.remove(variantId);
            removeFromCheckoutSelected(req, variantId);
            if (wantsShopJson(req)) {
                writeCartJson(resp, req, true, "Đã xóa sản phẩm khỏi giỏ.");
            } else {
                resp.sendRedirect(req.getContextPath() + "/gio-hang");
            }
            return;
        }

        if ("placeOrder".equalsIgnoreCase(action)) {
            Integer userId = getLoggedUserId(req);
            String checkoutMode = RequestUtil.getString(req, "checkoutMode", "cart");
            String modeParam = "buynow".equalsIgnoreCase(checkoutMode) ? "buynow" : "cart";
            String receiverName = RequestUtil.getString(req, "receiverName", "");
            String receiverPhone = RequestUtil.normalizePhone(RequestUtil.getString(req, "receiverPhone", ""));
            String address = RequestUtil.getString(req, "shippingAddress", "");
            String voucherCode = RequestUtil.getString(req, "voucherCode", "");
            String payMethod = RequestUtil.getString(req, "payMethod", "COD");
            boolean qrPaid = "1".equals(req.getParameter("qrConfirmed"));
            String qrToken = RequestUtil.getString(req, "qrToken", "");
            String note = RequestUtil.getString(req, "note", "");

            if (receiverName.isEmpty() || !RequestUtil.isValidVnPhone(receiverPhone) || address.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/thanh-toan?mode=" + modeParam + "&error="
                        + URLEncoder.encode("Vui lòng nhập đầy đủ họ tên, SĐT 10 số hợp lệ và địa chỉ nhận hàng.", "UTF-8"));
                return;
            }

            Map<Integer, Integer> orderCart = resolveCheckoutMap(req, modeParam);
            if (orderCart.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/thanh-toan?mode=" + modeParam + "&error="
                        + URLEncoder.encode("Không có sản phẩm nào được chọn để đặt hàng.", "UTF-8"));
                return;
            }
            Map<String, Object> placed = shopDAO.placeWebOrder(
                    userId != null ? userId : 0, getLoggedCustomerId(req), receiverName, receiverPhone, address,
                    voucherCode, payMethod, qrPaid, qrToken, note, orderCart);
            if (Boolean.TRUE.equals(placed.get("ok"))) {
                HttpSession session = req.getSession(false);
                if ("buynow".equals(modeParam)) {
                    if (session != null) session.removeAttribute(SESSION_BUY_NOW_KEY);
                } else {
                    Map<Integer, Integer> sessionCart = getCartMap(req, false);
                    if (sessionCart != null) {
                        for (Integer vid : orderCart.keySet()) {
                            sessionCart.remove(vid);
                        }
                    }
                    if (session != null) session.removeAttribute(SESSION_CHECKOUT_SELECTED_KEY);
                }
                if (userId == null && placed.get("orderId") instanceof Number) {
                    getGuestOrderIds(req, true).add(((Number) placed.get("orderId")).longValue());
                }
                resp.sendRedirect(req.getContextPath() + "/don-mua?success=1"
                        + (Boolean.TRUE.equals(placed.get("paid")) ? "&paid=1" : "")
                        + "&code=" + URLEncoder.encode(String.valueOf(placed.get("orderCode")), "UTF-8"));
            } else {
                resp.sendRedirect(req.getContextPath() + "/thanh-toan?mode=" + modeParam + "&error="
                        + URLEncoder.encode(String.valueOf(placed.get("message")), "UTF-8"));
            }
            return;
        }

        if ("cancelOrder".equalsIgnoreCase(action)) {
            Integer userId = getLoggedUserId(req);
            long orderId = RequestUtil.getLong(req, "orderId", 0L);
            String lookupCode = RequestUtil.getString(req, "lookupCode", "").trim().toUpperCase();
            String lookupPhone = RequestUtil.normalizePhone(RequestUtil.getString(req, "lookupPhone", ""));
            int affected = 0;
            if (userId != null) {
                affected = shopDAO.cancelOwnPendingOrder(orderId, userId, getLoggedCustomerId(req));
            } else {
                List<Long> guestIds = getGuestOrderIds(req, false);
                if (guestIds != null && guestIds.contains(orderId)) {
                    affected = shopDAO.cancelGuestPendingOrder(orderId);
                } else if (!lookupPhone.isEmpty()) {
                    affected = shopDAO.cancelGuestPendingOrderByLookup(orderId, lookupCode, lookupPhone);
                }
            }
            StringBuilder redir = new StringBuilder(req.getContextPath())
                    .append("/don-mua?cancelled=").append(affected > 0 ? "1" : "0");
            if (!lookupPhone.isEmpty()) {
                redir.append("&lookupPhone=").append(URLEncoder.encode(lookupPhone, "UTF-8"));
                if (!lookupCode.isEmpty()) {
                    redir.append("&lookupCode=").append(URLEncoder.encode(lookupCode, "UTF-8"));
                }
            }
            resp.sendRedirect(redir.toString());
            return;
        }

        resp.sendRedirect(req.getContextPath() + "/shop");
    }

    private boolean wantsShopJson(HttpServletRequest req) {
        return wantsJson(req) || "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));
    }

    private void attachCommonStoreAttributes(HttpServletRequest req) {
        req.setAttribute("storeCategories", shopDAO.listStoreCategories());
        List<Map<String, Object>> cartItems = shopDAO.buildCartItemsView(getCartMap(req, false));
        req.setAttribute("cartCount", computeTotalItems(cartItems));
        req.setAttribute("cartSubtotal", computeSubtotal(cartItems));
        Integer uid = getLoggedUserId(req);
        if (uid != null) {
            req.setAttribute("customerProfile", shopDAO.getCustomerProfile(uid));
        }
    }

    private void handleCheckVoucherJson(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String code = RequestUtil.getString(req, "code", "").toUpperCase();
        String mode = RequestUtil.getString(req, "mode", "cart");
        List<Map<String, Object>> items = shopDAO.buildCartItemsView(resolveCheckoutMap(req, mode));
        double subtotal = computeSubtotal(items);
        if (subtotal <= 0) {
            subtotal = RequestUtil.getDouble(req, "subtotal", 0);
        }
        Integer userId = getLoggedUserId(req);
        Map<String, Object> vRes = promotionService.validateVoucherDetailed(code, subtotal, userId);
        writeJson(resp, 200, vRes);
    }

    private void handleSizeAdviceJson(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int catId = RequestUtil.getInt(req, "categoryId", 1);
        String form = RequestUtil.getString(req, "formFit", "REGULAR_FIT").toUpperCase();
        double h = RequestUtil.getDouble(req, "height", 170);
        double w = RequestUtil.getDouble(req, "weight", 65);
        Map<String, Object> rule = catalogDAO.uc051_recommendSize(catId, form, h, w);
        String recSize = rule != null && rule.get("size_code") != null ? String.valueOf(rule.get("size_code")) : fallbackSize(h, w);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("ok", Boolean.TRUE);
        out.put("size", recSize);
        out.put("message", "Gợi ý size phù hợp nhất cho chiều cao " + Math.round(h) + "cm, cân nặng " + Math.round(w) + "kg là size " + recSize);
        writeJson(resp, 200, out);
    }

    private String fallbackSize(double h, double w) {
        if (h < 165 && w < 57) return "S";
        if (h <= 172 && w <= 65) return "M";
        if (h <= 178 && w <= 74) return "L";
        if (h <= 184 && w <= 83) return "XL";
        return "XXL";
    }

    private void writeCartJson(HttpServletResponse resp, HttpServletRequest req, boolean ok, String msg) throws IOException {
        List<Map<String, Object>> items = shopDAO.buildCartItemsView(getCartMap(req, false));
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("ok", ok);
        out.put("message", msg);
        out.put("items", items);
        out.put("totalQty", computeTotalItems(items));
        out.put("subtotal", computeSubtotal(items));
        writeJson(resp, 200, out);
    }

    @SuppressWarnings("unchecked")
    private Map<Integer, Integer> getCartMap(HttpServletRequest req, boolean create) {
        HttpSession session = req.getSession(create);
        if (session == null) return null;
        Object obj = session.getAttribute(SESSION_CART_KEY);
        if (obj instanceof Map) {
            return (Map<Integer, Integer>) obj;
        }
        if (!create) return null;
        Map<Integer, Integer> map = new LinkedHashMap<>();
        session.setAttribute(SESSION_CART_KEY, map);
        return map;
    }

    @SuppressWarnings("unchecked")
    private Map<Integer, Integer> getBuyNowMap(HttpServletRequest req, boolean create) {
        HttpSession session = req.getSession(create);
        if (session == null) return null;
        Object obj = session.getAttribute(SESSION_BUY_NOW_KEY);
        if (obj instanceof Map) {
            return (Map<Integer, Integer>) obj;
        }
        if (!create) return null;
        Map<Integer, Integer> map = new LinkedHashMap<>();
        session.setAttribute(SESSION_BUY_NOW_KEY, map);
        return map;
    }

    @SuppressWarnings("unchecked")
    private Set<Integer> getCheckoutSelectedIds(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        Object obj = session.getAttribute(SESSION_CHECKOUT_SELECTED_KEY);
        return obj instanceof Set ? (Set<Integer>) obj : null;
    }

    private void removeFromCheckoutSelected(HttpServletRequest req, int variantId) {
        Set<Integer> selected = getCheckoutSelectedIds(req);
        if (selected != null) {
            selected.remove(variantId);
        }
    }

    private Map<Integer, Integer> resolveCheckoutMap(HttpServletRequest req, String mode) {
        Map<Integer, Integer> resolved = new LinkedHashMap<>();
        if ("buynow".equalsIgnoreCase(mode)) {
            Map<Integer, Integer> buyNow = getBuyNowMap(req, false);
            if (buyNow != null) {
                resolved.putAll(buyNow);
            }
            return resolved;
        }
        Map<Integer, Integer> cart = getCartMap(req, false);
        if (cart == null || cart.isEmpty()) {
            return resolved;
        }
        Set<Integer> selected = getCheckoutSelectedIds(req);
        if (selected != null) {
            if (selected.isEmpty()) {
                return resolved;
            }
            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                if (selected.contains(entry.getKey())) {
                    resolved.put(entry.getKey(), entry.getValue());
                }
            }
            return resolved;
        }
        resolved.putAll(cart);
        return resolved;
    }

    private int computeTotalItems(List<Map<String, Object>> items) {
        int sum = 0;
        for (Map<String, Object> it : items) {
            sum += it.get("quantity") instanceof Number ? ((Number) it.get("quantity")).intValue() : 0;
        }
        return sum;
    }

    private long computeSubtotal(List<Map<String, Object>> items) {
        long sum = 0L;
        for (Map<String, Object> it : items) {
            sum += it.get("line_total") instanceof Number ? ((Number) it.get("line_total")).longValue() : 0L;
        }
        return sum;
    }

    private Integer getLoggedUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("shopUserId") == null) return null;
        Object u = s.getAttribute("shopUserId");
        return u instanceof Number ? ((Number) u).intValue() : null;
    }

    private Integer getLoggedCustomerId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("shopCustomerId") == null) return null;
        Object c = s.getAttribute("shopCustomerId");
        return c instanceof Number ? ((Number) c).intValue() : null;
    }

    @SuppressWarnings("unchecked")
    private List<Long> getGuestOrderIds(HttpServletRequest req, boolean create) {
        HttpSession session = req.getSession(create);
        if (session == null) return null;
        Object obj = session.getAttribute(SESSION_GUEST_ORDERS_KEY);
        if (obj instanceof List) {
            return (List<Long>) obj;
        }
        if (!create) return null;
        List<Long> ids = new ArrayList<>();
        session.setAttribute(SESSION_GUEST_ORDERS_KEY, ids);
        return ids;
    }
}
