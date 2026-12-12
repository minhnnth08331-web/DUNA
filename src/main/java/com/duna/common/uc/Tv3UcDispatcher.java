package com.duna.common.uc;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dieu phoi Use Case Thanh vien 3 (Le Minh Bach - TH08442).
 */
public final class Tv3UcDispatcher {

    private Tv3UcDispatcher() {
    }

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        UcRegistry.UcMeta meta = UcRegistry.findByCode(uc);
        if (meta == null) {
            return wrapScalar(uc, "NOT_FOUND", "Không tìm thấy Use Case " + uc);
        }
        return executeUcSql(meta, req);
    }
}
