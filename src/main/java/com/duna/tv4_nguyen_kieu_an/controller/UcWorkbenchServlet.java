package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.uc.Tv1UcDispatcher;
import com.duna.common.uc.Tv2UcDispatcher;
import com.duna.common.uc.Tv3UcDispatcher;
import com.duna.common.uc.Tv4UcDispatcher;
import com.duna.common.uc.UcDispatchSupport;
import com.duna.common.uc.UcRegistry.UcMeta;
import com.duna.common.uc.UcRegistry;
import com.duna.common.util.BaseServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller dieu phoi ban do 250 Use Case & thuc thi truc tiep qua /uc-run.
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "UcWorkbenchServlet", urlPatterns = {"/uc-run"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 5 * 1024 * 1024, maxRequestSize = 15 * 1024 * 1024)
public class UcWorkbenchServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handle(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        handle(req, resp);
    }

    private void handle(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String path = req.getServletPath();
        if ("/uc-run".equals(path)) {
            executeUc(req, resp);
            return;
        }
        resp.sendRedirect(req.getContextPath() + "/OrderServlet?view=report");
    }

    private void executeUc(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String ucCode = UcDispatchSupport.str(req, "uc", "").toUpperCase();
        UcMeta meta = UcRegistry.findByCode(ucCode);
        if (meta == null) {
            if (wantsJson(req)) {
                Map<String, Object> err = new LinkedHashMap<>();
                err.put("ok", false);
                err.put("message", "Không tìm thấy Use Case: " + ucCode);
                writeJson(resp, HttpServletResponse.SC_BAD_REQUEST, err);
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/OrderServlet?view=report&error=uc_not_found");
            return;
        }

        boolean isPreview = "1".equals(req.getParameter("preview"));
        List<Map<String, Object>> rows;
        try {
            if (isPreview) {
                rows = UcDispatchSupport.previewTarget(meta, req);
            } else {
                int num = Integer.parseInt(meta.getCode().substring(2));
                if (num <= 63) {
                    rows = Tv1UcDispatcher.execute(meta.getCode(), req);
                } else if (num <= 126) {
                    rows = Tv2UcDispatcher.execute(meta.getCode(), req);
                } else if (num <= 188) {
                    rows = Tv3UcDispatcher.execute(meta.getCode(), req);
                } else {
                    rows = Tv4UcDispatcher.execute(meta.getCode(), req);
                }
            }
        } catch (Exception ex) {
            rows = UcDispatchSupport.wrapScalar(meta.getCode(), "ERROR", "Lỗi thực thi: " + ex.getMessage());
            req.setAttribute("flashError", "Lỗi thực thi " + meta.getCode() + ": " + ex.getMessage());
        }

        if (wantsJson(req)) {
            Map<String, Object> payload = new LinkedHashMap<>();
            payload.put("ok", req.getAttribute("flashError") == null);
            payload.put("uc", meta.getCode());
            payload.put("module", meta.getModule());
            payload.put("title", meta.getTitle());
            payload.put("count", rows == null ? 0 : rows.size());
            payload.put("rows", rows);
            writeJson(resp, HttpServletResponse.SC_OK, payload);
            return;
        }

        String titlePrefix = isPreview ? "Xem trước dữ liệu: " : "";
        setResultRows(req, meta.getCode(), titlePrefix + meta.getCode() + " — " + meta.getTitle(), rows);
        req.setAttribute("executedMeta", meta);
        if (!isPreview && req.getAttribute("flashError") == null && "WRITE".equalsIgnoreCase(meta.getMode()) && rows != null && !rows.isEmpty()) {
            Object note = rows.get(0).get("ghiChu");
            Object status = rows.get(0).get("status");
            Object ketQua = rows.get(0).get("ketQua");
            Object trangThai = rows.get(0).get("trangThai");
            if ("SKIPPED".equals(status) || "INVALID".equals(ketQua) || "DUPLICATE".equals(ketQua) || "ERROR".equals(ketQua)) {
                String msg = note != null ? String.valueOf(note) : (trangThai != null ? String.valueOf(trangThai) : "Không thể thực hiện thao tác");
                req.setAttribute("flashError", meta.getCode() + ": " + msg);
            } else {
                String msg = note != null ? String.valueOf(note) : meta.getTitle() + " (hiển thị " + rows.size() + " bản ghi đối chiếu)";
                req.setAttribute("flashSuccess", meta.getCode() + " thành công: " + msg);
            }
        }

        req.setAttribute("moduleUcs", UcRegistry.findByRoute(meta.getRoute()));
        req.setAttribute("moduleRoute", meta.getRoute());
        if (req.getAttribute("ucLookups") == null) {
            req.setAttribute("ucLookups", UcDispatchSupport.loadLookupOptions());
        }
        forwardView(req, resp, meta.getJspView());
    }
}
