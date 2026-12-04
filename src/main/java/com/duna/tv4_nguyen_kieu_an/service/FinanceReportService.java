package com.duna.tv4_nguyen_kieu_an.service;

import com.duna.tv4_nguyen_kieu_an.dao.FinanceReportDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M16 - Chi phi, Doanh thu, Loi nhuan & Dashboard dieu hanh (UC231 - UC246).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class FinanceReportService {
    private final FinanceReportDAO financeDAO = new FinanceReportDAO();

    public List<Map<String, Object>> listExpenses(String from, String to, String kw) {
        return financeDAO.uc231_listExpenses(from, to, kw);
    }

    public List<Map<String, Object>> listExpenseCategories() {
        return financeDAO.listExpenseCategories();
    }

    public int addExpenseCategory(String name) {
        return financeDAO.uc232_addExpenseCategory(name);
    }

    public int addExpense(int catId, Integer storeId, double amount, String date, String desc, int userId) {
        return financeDAO.uc233_addExpense(catId, storeId, amount, date, desc, userId);
    }

    public int updateExpense(int id, double amount, String desc) {
        return financeDAO.helper_updateExpense(id, amount, desc);
    }

    public int deleteExpense(int id) {
        return financeDAO.helper_deleteExpense(id);
    }

    public int summarizeYesterday() {
        return financeDAO.uc234_summarizeYesterdayRevenue();
    }

    public List<Map<String, Object>> listDailySummaries(String from, String to) {
        return financeDAO.uc235_listDailySalesSummaries(from, to);
    }

    public List<Map<String, Object>> monthlyRevenue(int year) {
        return financeDAO.uc236_monthlyRevenue(year);
    }

    public List<Map<String, Object>> revenueByCategory() {
        return financeDAO.uc237_revenueByCategory();
    }

    public List<Map<String, Object>> revenueByChannelAndStore() {
        return financeDAO.uc238_revenueByChannelAndStore();
    }

    public List<Map<String, Object>> topProductsByRevenue(String from, String to) {
        return financeDAO.uc239_topProductsByRevenue(from, to);
    }

    public List<Map<String, Object>> grossProfitByProduct() {
        return financeDAO.uc240_grossProfitByProduct();
    }

    public List<Map<String, Object>> grossProfitByProduct(String keyword, String sortBy) {
        return financeDAO.uc240_grossProfitByProduct(keyword, sortBy);
    }

    public List<Map<String, Object>> inventoryValuation() {
        return financeDAO.uc241_inventoryValuationByWarehouse();
    }

    public List<Map<String, Object>> topVipCustomers() {
        return financeDAO.uc242_topVipCustomers();
    }

    public List<Map<String, Object>> cancellationReturnRate(int year) {
        return financeDAO.uc243_cancellationAndReturnRate(year);
    }

    public List<Map<String, Object>> newCustomersByMonth() {
        return financeDAO.uc244_newCustomersByMonth();
    }

    public Map<String, Object> monthlyNetProfit(String from, String to) {
        return financeDAO.uc245_monthlyNetProfit(from, to);
    }

    public Map<String, Object> getDashboard() {
        return financeDAO.uc246_getExecutiveDashboard();
    }

    public List<Map<String, Object>> listStaffAuditLogs(String keyword, String fromDate, String toDate) {
        return financeDAO.uc245_listStaffAuditLogs(keyword, fromDate, toDate);
    }

    public int recordStaffAuditLog(int userId, String actionCode, String entityName, String entityId, String oldVal, String newVal) {
        return financeDAO.uc244_recordStaffAuditLog(userId, actionCode, entityName, entityId, oldVal, newVal);
    }

    public List<Map<String, Object>> stylingEngineConversion(int topDays) {
        return financeDAO.uc248_stylingEngineConversion(topDays);
    }

    public List<Map<String, Object>> topOutfitPerformance(int outfitId) {
        return financeDAO.uc249_topOutfitPerformance(outfitId);
    }
}
