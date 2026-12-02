package com.duna.common.uc;

import javax.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dieu phoi day du UC127 - UC188 (Thanh vien 3: Le Minh Bach - TH08442).
 * Dong bo 100% cau lenh SQL chuan hoa tu Nhom6_250_usecase_CHUAN_HOA_DUNA.xlsx.
 */
public final class Tv3UcDispatcher {

    private Tv3UcDispatcher() {}

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        UcRegistry.UcMeta meta = UcRegistry.findByCode(uc);
        if (meta == null) {
            return wrapScalar(uc, "NOT_FOUND", "Không tìm thấy Use Case " + uc);
        }
        return executeUcSql(meta, req);
    }
}
