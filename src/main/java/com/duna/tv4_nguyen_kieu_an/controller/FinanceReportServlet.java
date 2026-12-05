package com.duna.tv4_nguyen_kieu_an.controller;

import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv4_nguyen_kieu_an.service.FinanceReportService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller M16 - Chi phi van hanh, Doanh thu, Loi nhuan & Dashboard dieu hanh (UC231 - UC246).
 * Tac gia: Nguyen Kieu An - TH08490
 */
@WebServlet(name = "FinanceReportServlet", urlPatterns = {"/finance"})
public class FinanceReportServlet extends BaseServlet {
    private final FinanceReportService financeService = new FinanceReportService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "UC242");
        String keyword = RequestUtil.getString(req, "keyword", "");
        String sort = RequestUtil.getString(req, "sort", "code_asc");
        int year = RequestUtil.getInt(req, "year", 2026);
        String from = RequestUtil.getSafeDate(req, "fromDate", "2026-01-01");
        String to = RequestUtil.getSafeDate(req, "toDate", "2027-12-31");

        if ("export".equalsIgnoreCase(RequestUtil.getString(req, "action", ""))) {
            List<Map<String, Object>> exportRows = buildExportRows(uc, from, to, keyword, year, sort);
            ExcelExportUtil.writeExcel(resp, "DUNA_Financial_Report_" + uc.toUpperCase() + ".xlsx", "BaoCaoTaiChinh", exportRows);
            return;
        }
        if ("UC246".equalsIgnoreCase(uc) && wantsJson(req)) {
            writeOkJson(resp, uc, "Dashboard dieu hanh", financeService.getDashboard());
            return;
        }

        List<Map<String, Object>> rows;
        if ("UC231".equalsIgnoreCase(uc)) {
            rows = financeService.listExpenses(from, to, keyword);
        } else if ("UC235".equalsIgnoreCase(uc)) {
            rows = financeService.listDailySummaries(from, to);
        } else if ("UC236".equalsIgnoreCase(uc)) {
            rows = financeService.monthlyRevenue(year);
        } else if ("UC237".equalsIgnoreCase(uc)) {
            rows = financeService.revenueByCategory();
        } else if ("UC238".equalsIgnoreCase(uc)) {
            rows = financeService.revenueByChannelAndStore();
        } else if ("UC240".equalsIgnoreCase(uc)) {
            rows = financeService.grossProfitByProduct(keyword, sort);
        } else if ("UC241".equalsIgnoreCase(uc)) {
            rows = financeService.inventoryValuation();
        } else if ("UC244".equalsIgnoreCase(uc) || "UC245".equalsIgnoreCase(uc)) {
            rows = financeService.listStaffAuditLogs(keyword, from, to);
        } else if ("UC247".equalsIgnoreCase(uc) || "UC243".equalsIgnoreCase(uc)) {
            rows = financeService.cancellationReturnRate(year);
        } else if ("UC248".equalsIgnoreCase(uc)) {
            rows = financeService.stylingEngineConversion(30);
        } else if ("UC249".equalsIgnoreCase(uc)) {
            rows = financeService.topOutfitPerformance(RequestUtil.getInt(req, "outfitId", 0));
        } else {
            rows = financeService.topVipCustomers();
        }
        if (wantsJson(req)) {
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }
        req.setAttribute("dashboard", financeService.getDashboard());
        req.setAttribute("netProfit", financeService.monthlyNetProfit(from, to));
        req.setAttribute("expenseCategories", financeService.listExpenseCategories());
        req.setAttribute("fromDate", from);
        req.setAttribute("toDate", to);
        req.setAttribute("keyword", keyword);
        req.setAttribute("sort", sort);
        req.setAttribute("year", year);
        setResultRows(req, uc, "Tài chính & Báo cáo thống kê (" + uc + ")", rows);
        forwardView(req, resp, "/WEB-INF/views/tv4_nguyen_kieu_an/finance.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        String targetUc = RequestUtil.getString(req, "uc", "UC231");
        int affected = 0;
        if ("addExpense".equals(action)) {
            int categoryId = RequestUtil.getInt(req, "categoryId", 0);
            double amount = RequestUtil.getDouble(req, "amount", 0);
            String expenseDate = RequestUtil.getSafeDate(req, "expenseDate", "2026-11-29");
            String description = RequestUtil.getString(req, "description", "");
            if (categoryId <= 0 || amount <= 0) {
                if (wantsJson(req)) {
                    writeErrJson(resp, 400, "So tien va loai chi phi khong hop le");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/finance?uc=UC231&error=invalid_expense");
                }
                return;
            }
            affected = financeService.addExpense(categoryId, null, amount, expenseDate, description, getSessionUserId(req, 1));
        } else if ("deleteExpense".equals(action)) {
            int expId = RequestUtil.getInt(req, "expenseId", 0);
            if (expId > 0) {
                affected = financeService.deleteExpense(expId);
            }
        } else if ("summarizeYesterday".equals(action)) {
            affected = financeService.summarizeYesterday();
        } else if ("recordAudit".equals(action)) {
            targetUc = "UC245";
            String auditAction = RequestUtil.getString(req, "auditAction", "").trim();
            String entityName = RequestUtil.getString(req, "entityName", "").trim();
            String newVal = RequestUtil.getString(req, "newValue", "").trim();
            if (auditAction.isEmpty() || entityName.isEmpty() || newVal.isEmpty()) {
                if (wantsJson(req)) {
                    writeErrJson(resp, 400, "Vui lòng nhập đầy đủ mã hành động, bảng dữ liệu và nội dung kiểm toán");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/finance?uc=UC245&flashType=error&flashMessage="
                            + java.net.URLEncoder.encode("Vui lòng nhập đầy đủ mã hành động, bảng dữ liệu và nội dung kiểm toán", "UTF-8"));
                }
                return;
            }
            affected = financeService.recordStaffAuditLog(getSessionUserId(req, 1),
                    auditAction,
                    entityName,
                    RequestUtil.getString(req, "entityId", "1"),
                    RequestUtil.getString(req, "oldValue", ""),
                    newVal);
        }
        if (wantsJson(req)) {
            writeOkJson(resp, action, "Thanh cong", affected);
        } else {
            resp.sendRedirect(req.getContextPath() + "/finance?uc=" + targetUc + "&msg=" + (affected > 0 ? "ok" : "skip"));
        }
    }

    private List<Map<String, Object>> buildExportRows(String uc, String from, String to, String keyword, int year, String sort) {
        List<Map<String, Object>> raw;
        if ("UC231".equalsIgnoreCase(uc)) {
            raw = financeService.listExpenses(from, to, keyword);
        } else if ("UC236".equalsIgnoreCase(uc)) {
            raw = financeService.monthlyRevenue(year);
        } else if ("UC241".equalsIgnoreCase(uc)) {
            raw = financeService.inventoryValuation();
        } else if ("UC242".equalsIgnoreCase(uc)) {
            raw = financeService.topVipCustomers();
        } else if ("UC244".equalsIgnoreCase(uc) || "UC245".equalsIgnoreCase(uc)) {
            raw = financeService.listStaffAuditLogs(keyword, from, to);
        } else {
            raw = financeService.grossProfitByProduct(keyword, sort);
        }
        Map<String, String> labels = new LinkedHashMap<>();
        labels.put("expense_id", "Mã chi");
        labels.put("category_name", "Danh mục chi phí");
        labels.put("store_name", "Cửa hàng");
        labels.put("amount", "Số tiền (VNĐ)");
        labels.put("expense_date", "Ngày chi");
        labels.put("description", "Mô tả");
        labels.put("month_no", "Tháng");
        labels.put("total_orders", "Tổng số đơn");
        labels.put("revenue", "Doanh thu (VNĐ)");
        labels.put("cogs", "Giá vốn COGS (VNĐ)");
        labels.put("gross_profit", "Lợi nhuận gộp (VNĐ)");
        labels.put("product_code", "Mã sản phẩm");
        labels.put("product_name", "Tên sản phẩm");
        labels.put("warehouse_name", "Kho hàng");
        labels.put("total_qty", "Tổng tồn kho");
        labels.put("inventory_value", "Giá trị tồn kho (VNĐ)");
        labels.put("customer_code", "Mã khách hàng");
        labels.put("full_name", "Họ và tên");
        labels.put("phone", "Số điện thoại");
        labels.put("tier_name", "Hạng thành viên");
        labels.put("total_spent", "Tổng chi tiêu (VNĐ)");

        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> row : raw) {
            Map<String, Object> mapped = new LinkedHashMap<>();
            for (Map.Entry<String, Object> entry : row.entrySet()) {
                String vi = labels.getOrDefault(entry.getKey(), entry.getKey());
                mapped.put(vi, entry.getValue());
            }
            out.add(mapped);
        }
        return out;
    }
}
