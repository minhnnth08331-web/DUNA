package com.duna.tv3_le_minh_bach.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv3_le_minh_bach.service.SepayPaymentService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.Inet4Address;
import java.net.InetAddress;
import java.net.NetworkInterface;
import java.util.Enumeration;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Controller khoi tao va doi soat thanh toan VietQR tu dong qua SePay (POS & Storefront).
 */
@WebServlet(name = "QRConfirmServlet", urlPatterns = {"/QRConfirmServlet"})
public class QRConfirmServlet extends BaseServlet {
    private static final long QR_TTL_MS = 300_000L;
    private static final long TOKEN_RETENTION_MS = 3_600_000L;
    private static final Map<String, Map<String, Object>> QR_TOKENS = new ConcurrentHashMap<>();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = RequestUtil.getString(req, "action", "");
        String token = RequestUtil.getString(req, "token", "").trim().toUpperCase();

        if ("init".equalsIgnoreCase(action)) {
            pruneOldTokens();
            String newToken = UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase();
            String amountRaw = RequestUtil.getString(req, "amount", "0").replaceAll("[^0-9]", "");
            if (amountRaw.isEmpty()) {
                amountRaw = "0";
            }
            long amountLong = 0L;
            try {
                amountLong = Long.parseLong(amountRaw);
            } catch (NumberFormatException ignored) {
            }

            String orderRef = "DUNA" + newToken.substring(0, 6);
            String bankName = SepayPaymentService.getBankName();
            String accountNumber = SepayPaymentService.getAccountNumber();
            String accountName = SepayPaymentService.getAccountName();
            String vietQrUrl = SepayPaymentService.buildVietQrUrl(amountLong, orderRef);

            Map<String, Object> entry = new LinkedHashMap<>();
            entry.put("token", newToken);
            entry.put("bank", bankName);
            entry.put("accountNumber", accountNumber);
            entry.put("accountName", accountName);
            entry.put("amount", String.valueOf(amountLong));
            entry.put("amountLong", amountLong);
            entry.put("customer", RequestUtil.getString(req, "customer", "Khach hang DUNA"));
            entry.put("orderRef", orderRef);
            entry.put("vietQrUrl", vietQrUrl);
            entry.put("createdAt", System.currentTimeMillis());
            entry.put("status", "PENDING");
            entry.put("paidBy", "");
            entry.put("sepayRef", "");
            entry.put("bankRef", "");
            entry.put("consumed", Boolean.FALSE);
            QR_TOKENS.put(newToken, entry);

            String lanIp = resolveLanIp(req.getServerName());
            String baseUrl = req.getScheme() + "://" + lanIp + ":" + req.getServerPort() + req.getContextPath();
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("ok", Boolean.TRUE);
            out.put("token", newToken);
            out.put("bank", bankName);
            out.put("accountNumber", accountNumber);
            out.put("accountName", accountName);
            out.put("orderRef", orderRef);
            out.put("vietQrUrl", vietQrUrl);
            out.put("ttlSeconds", (int) (QR_TTL_MS / 1000L));
            out.put("remainingSeconds", (int) (QR_TTL_MS / 1000L));
            out.put("status", "PENDING");
            out.put("sepayConfigured", SepayPaymentService.isConfigured());
            out.put("lanIP", lanIp);
            out.put("url", baseUrl + "/QRConfirmServlet?token=" + newToken);
            writeJson(resp, HttpServletResponse.SC_OK, out);
            return;
        }

        if ("check".equalsIgnoreCase(action)) {
            boolean forceRefresh = "1".equals(req.getParameter("force"));
            Map<String, Object> entry = QR_TOKENS.get(token);
            String status = "EXPIRED";
            long remSec = 0L;
            String paidBy = "";
            String sepayRef = "";
            String bankRef = "";
            String orderRef = "";

            if (entry != null) {
                synchronized (entry) {
                    status = String.valueOf(entry.get("status"));
                    orderRef = String.valueOf(entry.get("orderRef"));
                    long created = entry.get("createdAt") instanceof Number
                            ? ((Number) entry.get("createdAt")).longValue() : 0L;
                    long amountLong = entry.get("amountLong") instanceof Number
                            ? ((Number) entry.get("amountLong")).longValue() : 0L;
                    long elapsed = System.currentTimeMillis() - created;
                    remSec = Math.max(0L, (QR_TTL_MS - elapsed) / 1000L);

                    if ("PENDING".equals(status) && elapsed > QR_TTL_MS) {
                        status = "EXPIRED";
                        entry.put("status", "EXPIRED");
                    } else if ("PENDING".equals(status) && SepayPaymentService.isConfigured()) {
                        Map<String, Object> matched = SepayPaymentService.matchAndClaimTransaction(
                                orderRef, amountLong, created, forceRefresh);
                        if (matched != null) {
                            status = "CONFIRMED";
                            entry.put("status", "CONFIRMED");
                            entry.put("paidBy", "SEPAY");
                            entry.put("sepayRef", String.valueOf(matched.get("sepayRef")));
                            entry.put("bankRef", String.valueOf(matched.get("bankRef")));
                            entry.put("confirmedAt", System.currentTimeMillis());
                        }
                    }
                    paidBy = String.valueOf(entry.get("paidBy"));
                    sepayRef = String.valueOf(entry.get("sepayRef"));
                    bankRef = String.valueOf(entry.get("bankRef"));
                }
            }
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("ok", entry != null && !"EXPIRED".equals(status));
            out.put("token", token);
            out.put("orderRef", orderRef);
            out.put("status", status);
            out.put("paidBy", paidBy);
            out.put("sepayRef", sepayRef);
            out.put("bankRef", bankRef);
            out.put("remainingSeconds", remSec);
            writeJson(resp, HttpServletResponse.SC_OK, out);
            return;
        }

        if ("confirm".equalsIgnoreCase(action)) {
            Map<String, Object> entry = QR_TOKENS.get(token);
            String status = "EXPIRED";
            if (entry != null) {
                synchronized (entry) {
                    long created = entry.get("createdAt") instanceof Number
                            ? ((Number) entry.get("createdAt")).longValue() : 0L;
                    if ("CONFIRMED".equals(entry.get("status"))) {
                        status = "CONFIRMED";
                    } else if (System.currentTimeMillis() - created <= QR_TTL_MS) {
                        entry.put("status", "CONFIRMED");
                        entry.put("paidBy", "MANUAL");
                        entry.put("confirmedAt", System.currentTimeMillis());
                        status = "CONFIRMED";
                    } else {
                        entry.put("status", "EXPIRED");
                    }
                }
            }
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("ok", "CONFIRMED".equals(status));
            out.put("token", token);
            out.put("status", status);
            writeJson(resp, HttpServletResponse.SC_OK, out);
            return;
        }

        // Mobile browser opens /QRConfirmServlet?token=...
        req.setAttribute("token", token);
        req.setAttribute("qrData", QR_TOKENS.get(token));
        forwardView(req, resp, "/qr-mobile.jsp");
    }

    /**
     * Kiem tra va danh dau da su dung token QR cho don hang Storefront.
     * Bat buoc token da duoc SePay doi soat (khi cau hinh SePay) va khop so tien.
     */
    public static Map<String, Object> verifyAndConsumeWebOrderToken(String token, long expectedAmount) {
        if (token == null || token.trim().isEmpty()) {
            return null;
        }
        Map<String, Object> entry = QR_TOKENS.get(token.trim().toUpperCase());
        if (entry == null) {
            return null;
        }
        synchronized (entry) {
            if (Boolean.TRUE.equals(entry.get("consumed"))) {
                return null;
            }
            long created = entry.get("createdAt") instanceof Number
                    ? ((Number) entry.get("createdAt")).longValue() : 0L;
            long amountLong = entry.get("amountLong") instanceof Number
                    ? ((Number) entry.get("amountLong")).longValue() : 0L;
            String orderRef = String.valueOf(entry.get("orderRef"));
            String status = String.valueOf(entry.get("status"));

            if ("PENDING".equals(status) && System.currentTimeMillis() - created <= QR_TTL_MS
                    && SepayPaymentService.isConfigured()) {
                Map<String, Object> matched = SepayPaymentService.matchAndClaimTransaction(
                        orderRef, amountLong, created, true);
                if (matched != null) {
                    status = "CONFIRMED";
                    entry.put("status", "CONFIRMED");
                    entry.put("paidBy", "SEPAY");
                    entry.put("sepayRef", String.valueOf(matched.get("sepayRef")));
                    entry.put("bankRef", String.valueOf(matched.get("bankRef")));
                    entry.put("confirmedAt", System.currentTimeMillis());
                }
            }

            if (!"CONFIRMED".equals(status)) {
                return null;
            }
            if (SepayPaymentService.isConfigured() && !"SEPAY".equals(entry.get("paidBy"))) {
                return null;
            }
            if (expectedAmount > 0L && amountLong < expectedAmount) {
                return null;
            }
            entry.put("consumed", Boolean.TRUE);
            return new LinkedHashMap<>(entry);
        }
    }

    private static void pruneOldTokens() {
        long cutoff = System.currentTimeMillis() - TOKEN_RETENTION_MS;
        QR_TOKENS.entrySet().removeIf(e -> {
            Object created = e.getValue().get("createdAt");
            return created instanceof Number && ((Number) created).longValue() < cutoff;
        });
    }

    private String resolveLanIp(String fallbackHost) {
        try {
            Enumeration<NetworkInterface> ifaces = NetworkInterface.getNetworkInterfaces();
            while (ifaces.hasMoreElements()) {
                NetworkInterface iface = ifaces.nextElement();
                if (iface.isLoopback() || !iface.isUp()) continue;
                Enumeration<InetAddress> addrs = iface.getInetAddresses();
                while (addrs.hasMoreElements()) {
                    InetAddress addr = addrs.nextElement();
                    if (addr instanceof Inet4Address && addr.isSiteLocalAddress()) {
                        return addr.getHostAddress();
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return fallbackHost;
    }
}
