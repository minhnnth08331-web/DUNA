package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.RequestUtil;
import com.duna.tv4_nguyen_kieu_an.service.SystemConfigService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Controller M17 - Cau hinh he thong & Cong viec chay ngam (UC247 - UC250).
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "SystemConfigServlet", urlPatterns = {"/system"})
public class SystemConfigServlet extends BaseServlet {
    private final SystemConfigService service = new SystemConfigService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC247");
        String keyword = RequestUtil.getString(req, "keyword", "");
        List<Map<String, Object>> rows = "UC249".equalsIgnoreCase(uc)
                ? service.listScheduledJobs(keyword)
                : service.listSettings(keyword);
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        setResultRows(req, uc, "Cấu hình Hệ thống & Job ngầm (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv4_nguyen_kieu_an/system.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        int affected = 0;
        if ("updateSetting".equals(action)) {
            affected = service.updateSetting(RequestUtil.getString(req, "settingKey", ""),
                    RequestUtil.getString(req, "settingValue", ""));
        } else if ("updateJob".equals(action)) {
            affected = service.updateScheduledJob(RequestUtil.getString(req, "jobName", ""),
                    "1".equals(req.getParameter("isEnabled")),
                    RequestUtil.getString(req, "cronExpression", "0 0 * * * *"));
        }
        if (wantsJson(req)) {
            writeOkJson(resp, action, "Thanh cong", affected);
        } else {
            resp.sendRedirect(req.getContextPath() + "/system?msg=" + (affected > 0 ? "ok" : "skip"));
        }
    }
}
