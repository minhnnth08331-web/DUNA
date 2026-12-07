package com.duna.tv1_nguyen_ngoc_minh.service;

import com.duna.common.util.PasswordUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.RolePermissionDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.UserDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M01 - Xac thuc, Tai khoan & Vai tro (UC064 - UC088).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class AuthAccountService {
    private final RolePermissionDAO rolePermissionDAO = new RolePermissionDAO();
    private final UserDAO userDAO = new UserDAO();

    public List<Map<String, Object>> listRoles(String keyword) {
        return rolePermissionDAO.uc001_listRoles(keyword);
    }

    public List<Map<String, Object>> listUsers(String keyword, int offset, int limit) {
        return userDAO.uc010_listUsersPaged(keyword, offset, limit);
    }

    public List<Map<String, Object>> searchUsers(String keyword) {
        return userDAO.uc011_searchUsers(keyword);
    }

    public List<Map<String, Object>> filterUsers(String roleCode, String status, String keyword) {
        return userDAO.uc012_filterUsersByRoleAndStatus(roleCode, status, keyword);
    }

    public List<Map<String, Object>> filterUsersPaged(String roleCode, String status, String keyword, int offset, int limit) {
        return userDAO.uc012_filterUsersByRoleAndStatusPaged(roleCode, status, keyword, offset, limit);
    }

    public int countUsersFiltered(String roleCode, String status, String keyword) {
        return userDAO.countUsersFiltered(roleCode, status, keyword);
    }

    public Map<String, Object> getUserStats() {
        return userDAO.getUserStats();
    }

    public List<Map<String, Object>> listLoginHistories(String keyword, boolean onlyFailed) {
        return userDAO.uc014_listLoginHistories(keyword, onlyFailed);
    }

    public int updateProfileAndSync(int userId, String fullName, String phone, String email) {
        String normPhone = RequestUtil.normalizePhone(phone);
        if (!normPhone.isEmpty() && !RequestUtil.isValidVnPhone(normPhone)) {
            return -3;
        }
        return userDAO.uc016_updateProfileAndSync(userId, fullName, normPhone, email);
    }

    public int adminResetPassword(int userId, String newPassword, int actorUserId) {
        if (!PasswordUtil.isStrongPassword(newPassword)) {
            return -1;
        }
        return userDAO.adminResetPassword(userId, PasswordUtil.hashPassword(newPassword), actorUserId);
    }

    public List<Map<String, Object>> listProvinces() {
        return userDAO.listAllProvinces();
    }

    public List<Map<String, Object>> listWardsByProvince(int provinceId) {
        return userDAO.listWardsByProvince(provinceId);
    }

    public long registerCustomer(String email, String phone, String rawPassword, String fullName) {
        if (!PasswordUtil.isStrongPassword(rawPassword)) {
            return -2L;
        }
        String normPhone = RequestUtil.normalizePhone(phone);
        if (!RequestUtil.isValidVnPhone(normPhone)) {
            return -3L;
        }
        String hash = PasswordUtil.hashPassword(rawPassword);
        return userDAO.uc013_registerCustomerUser(email.trim(), normPhone, hash, fullName.trim());
    }

    public Map<String, Object> login(String loginId, String rawPassword, String ip, String userAgent) {
        String id = loginId == null ? "" : loginId.trim();
        String hash = PasswordUtil.hashPassword(rawPassword);
        Map<String, Object> user = userDAO.uc014_findActiveUserForLogin(id, hash);
        if (user != null) {
            int userId = ((Number) user.get("user_id")).intValue();
            userDAO.uc014_recordLoginAttempt(userId, id, ip, userAgent, true, null);
            return user;
        }
        userDAO.uc014_recordLoginAttempt(null, id, ip, userAgent, false, "Sai thong tin dang nhap hoac tai khoan bi khoa");
        userDAO.uc015_lockIfTooManyFails(id);
        return null;
    }

    public int updateProfile(int userId, String fullName, String phone, String avatarUrl) {
        return userDAO.uc016_updateProfile(userId, fullName, RequestUtil.normalizePhone(phone), avatarUrl);
    }

    public int changePassword(int userId, String oldPassword, String newPassword) {
        if (!PasswordUtil.isStrongPassword(newPassword)) {
            return -1;
        }
        return userDAO.uc017_changePassword(userId, PasswordUtil.hashPassword(oldPassword), PasswordUtil.hashPassword(newPassword));
    }

    public int toggleUserStatus(int userId) {
        return userDAO.uc020_toggleUserStatus(userId);
    }

    public int deleteUser(int userId) {
        return userDAO.helper_deleteUserIfUnused(userId);
    }

    public List<Map<String, Object>> listAddresses(int userId) {
        return userDAO.uc021_listAddresses(userId);
    }

    public int addAddress(int userId, String name, String phone, Integer provId, Integer wardId, String line, boolean def) {
        return userDAO.uc022_addAddress(userId, name, RequestUtil.normalizePhone(phone), provId, wardId, line, def);
    }

    public int setDefaultAddress(int userId, int addressId, String addressLine) {
        return userDAO.uc023_updateAndSetDefaultAddress(userId, addressId, addressLine);
    }

    public int deleteAddress(int addressId) {
        return userDAO.uc024_deleteAddress(addressId);
    }

    public List<Map<String, Object>> listAuditLogs(String fromDate, String toDate, String actionKeyword) {
        return userDAO.uc025_listAuditLogs(fromDate, toDate, actionKeyword);
    }

    public Map<String, Object> getUserProfile(int userId) {
        return userDAO.findUserProfileById(userId);
    }

    public int updateUserRole(int userId, int roleId) {
        return userDAO.updateUserRole(userId, roleId);
    }

    public int updateAddressFull(int addressId, int userId, String receiverName, String receiverPhone, String addressLine) {
        String normPhone = RequestUtil.normalizePhone(receiverPhone);
        if (!normPhone.isEmpty() && !RequestUtil.isValidVnPhone(normPhone)) {
            return -3;
        }
        return userDAO.updateAddressFull(addressId, userId, receiverName, normPhone.isEmpty() ? receiverPhone : normPhone, addressLine);
    }

    public int updateUserAvatar(int userId, String avatarUrl) {
        return userDAO.updateUserAvatar(userId, avatarUrl);
    }
}
