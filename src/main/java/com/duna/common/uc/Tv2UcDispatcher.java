package com.duna.common.uc;

import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dieu phoi day du UC064 - UC126 (Thanh vien 2: Nguyen Duc Anh - TH08308).
 * Dong bo 100% cau lenh SQL chuan hoa tu Nhom6_250_usecase_CHUAN_HOA_DUNA.xlsx.
 */
public final class Tv2UcDispatcher {

    private Tv2UcDispatcher() {}

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        UcRegistry.UcMeta meta = UcRegistry.findByCode(uc);
        if (meta == null) {
            return wrapScalar(uc, "NOT_FOUND", "Không tìm thấy Use Case " + uc);
        }
        return executeUcSql(meta, req);
    }
}
