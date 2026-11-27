package com.duna.tv2_nguyen_duc_anh.service;

import com.duna.tv2_nguyen_duc_anh.dao.CartWishlistDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M05 - Gio hang & Yeu thich (UC094 - UC103).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class CartWishlistService {
    private final CartWishlistDAO cartWishlistDAO = new CartWishlistDAO();

    public List<Map<String, Object>> getCartItems(int userId) {
        return cartWishlistDAO.uc094_getCartItems(userId);
    }

    public int addToCart(int cartId, int variantId, int qty) {
        return cartWishlistDAO.uc095_addToCart(cartId, variantId, qty);
    }

    public int updateCartItem(int cartId, int variantId, int qty) {
        return cartWishlistDAO.uc096_updateCartItemQuantity(cartId, variantId, qty);
    }

    public int removeCartItem(int cartId, int variantId) {
        return cartWishlistDAO.helper_removeCartItem(cartId, variantId);
    }

    public int applyVoucher(int cartId, String voucherCode) {
        return cartWishlistDAO.uc097_applyVoucherToCart(cartId, voucherCode);
    }

    public Map<String, Object> getSummary(int cartId) {
        return cartWishlistDAO.uc098_getCartSummary(cartId);
    }

    public int mergeGuestCart(int userCartId, String sessionToken) {
        return cartWishlistDAO.helper_mergeGuestCart(userCartId, sessionToken);
    }

    public int markAbandonedCarts() {
        return cartWishlistDAO.uc099_markAbandonedCarts();
    }

    public List<Map<String, Object>> listAbandonedCarts(double minVal) {
        return cartWishlistDAO.uc100_listAbandonedCarts(minVal);
    }

    public List<Map<String, Object>> listWishlist(int userId, String kw) {
        return cartWishlistDAO.uc101_listWishlist(userId, kw);
    }

    public int addToWishlist(int userId, int productId) {
        return cartWishlistDAO.uc102_addToWishlist(userId, productId);
    }

    public int removeFromWishlist(int userId, int productId) {
        return cartWishlistDAO.uc103_removeFromWishlist(userId, productId);
    }
}
