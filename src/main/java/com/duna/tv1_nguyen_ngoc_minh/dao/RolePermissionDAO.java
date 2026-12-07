package com.duna.tv1_nguyen_ngoc_minh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M01 - Vai tro he thong (UC072, UC076, UC078).
 * Tac gia: Nguyen Ngoc Minh - TH08331
 */
public class RolePermissionDAO extends BaseDAO {

    // UC001 / UC072: Xem danh sach vai tro he thong
    public List<Map<String, Object>> uc001_listRoles(String keyword) {
        String sql = "SELECT role_id, role_code, role_name, description, is_active "
                + "FROM roles WHERE role_name LIKE ? OR role_code LIKE ? ORDER BY role_id ASC";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat);
    }
}
