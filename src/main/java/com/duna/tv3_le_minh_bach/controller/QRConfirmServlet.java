package com.duna.tv3_le_minh_bach.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;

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
 * Controller xac nhan thanh toan VietQR tren thiet bi di dong (UC126 / POS QR Polling).
 */
@WebServlet(name = "QRConfirmServlet", urlPatterns = {"/QRConfirmServlet"})
public class QRConfirmServlet extends BaseServlet {
    private static final long QR_TTL_MS = 180_000L;
    private static final Map<String, Map<String, Object>> QR_TOKENS = new ConcurrentHashMap<>();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = RequestUtil.getString(req, "action", "");
        String token = RequestUtil.getString(req, "token", "");

        if ("init".equalsIgnoreCase(action)) {
            String newToken = UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase();
            String bank = RequestUtil.getString(req, "bank", "MB Bank");
            String amountRaw = RequestUtil.getString(req, "amount", "0").replaceAll("[^0-9]", "");
            if (amountRaw.isEmpty()) amountRaw = "0";
            String orderRef = "DUNA" + newToken.substring(0, 6);
            String bin = resolveBankBin(bank);
            String vietQrUrl = "https://img.vietqr.io/image/" + bin + "-0865006150-compact2.png?amount="
                    + amountRaw + "&addInfo=" + orderRef + "&accountName=DUNA%20MENS%20WEAR";

            Map<String, Object> entry = new LinkedHashMap<>();
            entry.put("token", newToken);
            entry.put("bank", bank);
            entry.put("amount", amountRaw);
            entry.put("customer", RequestUtil.getString(req, "customer", "Khach hang DUNA"));
            entry.put("orderRef", orderRef);
            entry.put("vietQrUrl", vietQrUrl);
            entry.put("createdAt", System.currentTimeMillis());
            entry.put("status", "PENDING");
            QR_TOKENS.put(newToken, entry);

            String lanIp = resolveLanIp(req.getServerName());
            String baseUrl = req.getScheme() + "://" + lanIp + ":" + req.getServerPort() + req.getContextPath();
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("ok", Boolean.TRUE);
            out.put("token", newToken);
            out.put("orderRef", orderRef);
            out.put("vietQrUrl", vietQrUrl);
            out.put("ttlSeconds", (int) (QR_TTL_MS / 1000L));
            out.put("remainingSeconds", (int) (QR_TTL_MS / 1000L));
            out.put("status", "PENDING");
            out.put("lanIP", lanIp);
            out.put("url", baseUrl + "/QRConfirmServlet?token=" + newToken);
            writeJson(resp, HttpServletResponse.SC_OK, out);
            return;
        }

        if ("check".equalsIgnoreCase(action)) {
            Map<String, Object> entry = QR_TOKENS.get(token);
            String status = "EXPIRED";
            long remSec = 0L;
            if (entry != null) {
                status = String.valueOf(entry.get("status"));
                long created = entry.get("createdAt") instanceof Number ? ((Number) entry.get("createdAt")).longValue() : 0L;
                long elapsed = System.currentTimeMillis() - created;
                remSec = Math.max(0L, (QR_TTL_MS - elapsed) / 1000L);
                if ("PENDING".equals(status) && elapsed > QR_TTL_MS) {
                    status = "EXPIRED";
                    entry.put("status", "EXPIRED");
                }
            }
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("ok", entry != null && !"EXPIRED".equals(status));
            out.put("token", token);
            out.put("status", status);
            out.put("remainingSeconds", remSec);
            writeJson(resp, HttpServletResponse.SC_OK, out);
            return;
        }

        if ("confirm".equalsIgnoreCase(action)) {
            Map<String, Object> entry = QR_TOKENS.get(token);
            String status = "EXPIRED";
            if (entry != null) {
                long created = entry.get("createdAt") instanceof Number ? ((Number) entry.get("createdAt")).longValue() : 0L;
                if (System.currentTimeMillis() - created <= QR_TTL_MS || "CONFIRMED".equals(entry.get("status"))) {
                    entry.put("status", "CONFIRMED");
                    status = "CONFIRMED";
                } else {
                    entry.put("status", "EXPIRED");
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

    private String resolveBankBin(String bank) {
        String b = bank == null ? "" : bank.toLowerCase();
        if (b.contains("vietcombank") || b.contains("vcb")) return "970436";
        if (b.contains("techcombank") || b.contains("tcb")) return "970407";
        if (b.contains("bidv")) return "970418";
        if (b.contains("vpbank")) return "970432";
        if (b.contains("acb")) return "970416";
        return "970422"; // MB Bank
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
