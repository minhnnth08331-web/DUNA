package com.duna.tv1_nguyen_ngoc_minh.service;

import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.CustomerDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M02 - Khach hang, Hang thanh vien & So do co the (UC026 - UC038).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class CustomerService {
    private final CustomerDAO customerDAO = new CustomerDAO();

    public List<Map<String, Object>> listCustomers(String keyword, int offset, int limit) {
        return customerDAO.uc026_listCustomersPaged(keyword, offset, limit);
    }

    public List<Map<String, Object>> searchCustomers(String keyword) {
        return customerDAO.uc027_searchCustomers(keyword);
    }

    public Map<String, Object> getCustomerDetail(int customerId) {
        return customerDAO.uc028_getCustomerDetail(customerId);
    }

    public int addWalkInCustomer(String fullName, String phone, String gender) {
        return addCustomerFull(fullName, phone, "", gender, "", "");
    }

    public int addCustomerFull(String fullName, String phone, String email, String gender, String birthDate, String address) {
        String norm = RequestUtil.normalizePhone(phone);
        if (!RequestUtil.isValidVnPhone(norm)) {
            return -2;
        }
        String code = "KH" + String.format("%06d", Math.abs((norm + System.currentTimeMillis()).hashCode() % 900000) + 100000);
        return customerDAO.addClassicCustomerFull(code, fullName, norm, email, gender, birthDate, address);
    }

    public Map<String, Object> findByExactPhone(String phone) {
        return customerDAO.findByExactPhone(phone);
    }

    public int updateCustomer(int customerId, String phone, String email, String birthDate) {
        String norm = RequestUtil.normalizePhone(phone);
        if (!RequestUtil.isValidVnPhone(norm)) {
            return -2;
        }
        return customerDAO.uc030_updateCustomer(customerId, norm, email, birthDate);
    }

    public int setCustomerActive(int customerId, boolean active) {
        return customerDAO.helper_toggleCustomerActive(customerId, active);
    }

    public int deleteCustomer(int customerId) {
        return customerDAO.helper_deleteCustomerIfNoOrders(customerId);
    }

    public List<Map<String, Object>> listTiers(String keyword) {
        return customerDAO.uc031_listMembershipTiers(keyword);
    }

    public int addTier(String name, double minSpend, double discountPct, double multiplier, String benefits) {
        return customerDAO.uc032_addMembershipTier(name, minSpend, discountPct, multiplier, benefits);
    }

    public int updateTier(int tierId, double minSpend, double discountPct) {
        return customerDAO.uc033_updateMembershipTier(tierId, minSpend, discountPct);
    }

    public int autoUpgradeTiers() {
        return customerDAO.uc034_autoUpgradeAllCustomerTiers();
    }

    public int resetExpiredCustomerTiers(int months) {
        return customerDAO.resetExpiredCustomerTiers(months);
    }

    public int countUpcomingBirthdayCustomers(int withinDays) {
        return customerDAO.countUpcomingBirthdayCustomers(withinDays);
    }

    public int issueBirthdayVouchers(int withinDays) {
        return customerDAO.issueBirthdayVouchers(withinDays);
    }

    public List<Map<String, Object>> listGroups(String keyword) {
        return customerDAO.uc035_listCustomerGroups(keyword);
    }

    public int addGroup(String name, String desc) {
        return customerDAO.uc036_addCustomerGroup(name, desc);
    }

    public int assignToGroup(int customerId, int groupId) {
        return customerDAO.helper_assignCustomerToGroup(customerId, groupId);
    }

    public int saveMeasurement(int customerId, double h, double w, double chest, double waist, double hip, double shoulder) {
        return customerDAO.uc037_saveMeasurement(customerId, h, w, chest, waist, hip, shoulder);
    }

    public Map<String, Object> getLatestMeasurement(int customerId) {
        return customerDAO.uc038_getLatestMeasurement(customerId);
    }

    public List<Map<String, Object>> listCustomerDropdown() { return customerDAO.listCustomerDropdown(); }
    public List<Map<String, Object>> listBodyShapes() { return customerDAO.listBodyShapes(); }
    public List<Map<String, Object>> listSimpleProducts() { return customerDAO.listSimpleProducts(); }
    public List<Map<String, Object>> listSimpleOutfits() { return customerDAO.listSimpleOutfits(); }
    public List<Map<String, Object>> listMeasurements(int cid) { return customerDAO.listMeasurements(cid); }
    public int saveBodyMeasurement(int cid, double h, double w, double ch, double wa, double hi, double sh, Integer shape) {
        return customerDAO.saveBodyMeasurement(cid, h, w, ch, wa, hi, sh, shape);
    }
    public int autoClassifyBodyShape(int cid) { return customerDAO.autoClassifyBodyShape(cid); }
    public List<Map<String, Object>> listWeightHistories(int cid) { return customerDAO.listWeightHistories(cid); }
    public int addWeightHistory(int cid, double w, double h) { return customerDAO.addWeightHistory(cid, w, h); }
    public Map<String, Object> getStylePreference(int cid) { return customerDAO.getStylePreference(cid); }
    public int saveStylePreference(int cid, String style, String prefCol, String disCol) {
        return customerDAO.saveStylePreference(cid, style, prefCol, disCol);
    }
    public List<Map<String, Object>> listProductWishlist(int cid) { return customerDAO.listProductWishlist(cid); }
    public int addProductWishlist(int cid, int pid) { return customerDAO.addProductWishlist(cid, pid); }
    public int removeProductWishlist(int wid) { return customerDAO.removeProductWishlist(wid); }
    public List<Map<String, Object>> listOutfitWishlist(int cid) { return customerDAO.listOutfitWishlist(cid); }
    public int addOutfitWishlist(int cid, int oid) { return customerDAO.addOutfitWishlist(cid, oid); }
    public int removeOutfitWishlist(int wid) { return customerDAO.removeOutfitWishlist(wid); }
    public List<Map<String, Object>> listFavoriteSizes(int cid) { return customerDAO.listFavoriteSizes(cid); }
    public int addFavoriteSize(int cid, String cat, String sz, String fit) { return customerDAO.addFavoriteSize(cid, cat, sz, fit); }
    public int deleteFavoriteSize(int fid) { return customerDAO.deleteFavoriteSize(fid); }
    public List<Map<String, Object>> listSimpleSizes() { return customerDAO.listSimpleSizes(); }
    public int addSizeConsultationLog(int cid, int fallbackUid, int pid, double h, double w, int sizeId, String sizeCode) {
        return customerDAO.addSizeConsultationLog(cid, fallbackUid, pid, h, w, sizeId, sizeCode);
    }
    public List<Map<String, Object>> listSizeConsultationLogs(int cid) { return customerDAO.listSizeConsultationLogs(cid); }
    public List<Map<String, Object>> listLoyaltyAccounts(String kw) { return customerDAO.listLoyaltyAccounts(kw); }
    public int earnLoyaltyByOrderAmount(int cid, long amt, String note) { return customerDAO.earnLoyaltyByOrderAmount(cid, amt, note); }
    public String redeemPointsToVoucher(int cid, int pts) { return customerDAO.redeemPointsToVoucher(cid, pts); }
    public int adjustLoyaltyPoints(int cid, int delta, String reason) { return customerDAO.adjustLoyaltyPoints(cid, delta, reason); }
    public List<Map<String, Object>> listLoyaltyTransactions(int cid) { return customerDAO.listLoyaltyTransactions(cid); }
    public List<Map<String, Object>> listFitFeedbackSummary() { return customerDAO.listFitFeedbackSummary(); }
    public List<Map<String, Object>> listMaterialReviewStats() { return customerDAO.listMaterialReviewStats(); }
    public List<Map<String, Object>> listCustomerReviewsFiltered(String kw, String fit, String sort) {
        return customerDAO.listCustomerReviewsFiltered(kw, fit, sort);
    }
    public int setReviewStatus(int revId, String status) { return customerDAO.setReviewStatus(revId, status); }
    public int addSizeFeedback(int cid, int vid, String fit, String comment) { return customerDAO.addSizeFeedback(cid, vid, fit, comment); }
    public List<Map<String, Object>> listVariantOptionsForFeedback() { return customerDAO.listVariantOptionsForFeedback(); }
}
