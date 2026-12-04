package com.duna.tv4_nguyen_kieu_an.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M16 - Chi phi van hanh, Tong hop doanh thu & Bao cao tai chinh (UC231 - UC246).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class FinanceReportDAO extends BaseDAO {

    // UC231: Xem danh sach chi phi van hanh theo khoang ngay
    public List<Map<String, Object>> uc231_listExpenses(String fromDate, String toDate, String categoryKeyword) {
        String sql = "SELECT e.expense_id, c.category_name, ISNULL(s.store_name, N'Cửa hàng chính') AS store_name, "
                + "e.amount, e.expense_date, e.description "
                + "FROM expenses e JOIN expense_categories c ON e.expense_category_id = c.expense_category_id "
                + "LEFT JOIN stores s ON e.store_id = s.store_id "
                + "WHERE e.expense_date BETWEEN ? AND ? "
                + "AND (c.category_name LIKE ? OR ISNULL(e.description, N'') LIKE ?) "
                + "ORDER BY e.expense_date DESC, e.expense_id DESC";
        String pat = likePattern(categoryKeyword);
        return queryRows(sql, fromDate, toDate, pat, pat);
    }

    public List<Map<String, Object>> listExpenseCategories() {
        return queryRows("SELECT expense_category_id, category_name FROM expense_categories ORDER BY expense_category_id ASC");
    }

    // UC232: Them moi loai chi phi
    public int uc232_addExpenseCategory(String categoryName) {
        return executeUpdate("INSERT INTO expense_categories (category_name) VALUES (?)", categoryName);
    }

    // UC233: Ghi nhan khoan chi phi phat sinh
    public int uc233_addExpense(int categoryId, Integer storeId, double amount, String expenseDate, String desc, int createdBy) {
        return executeUpdate("INSERT INTO expenses (expense_category_id, store_id, amount, expense_date, description, created_by) "
                + "VALUES (?, ?, ?, ?, ?, ?)", categoryId, storeId, amount, expenseDate, desc, createdBy);
    }

    // Helper: Cap nhat so tien va noi dung khoan chi phi
    public int helper_updateExpense(int expenseId, double amount, String desc) {
        return executeUpdate("UPDATE expenses SET amount = ?, description = ? WHERE expense_id = ?", amount, desc, expenseId);
    }

    // Helper: Xoa khoan chi phi nhap sai
    public int helper_deleteExpense(int expenseId) {
        return executeUpdate("DELETE FROM expenses WHERE expense_id = ?", expenseId);
    }

    // UC234: Tu dong tong hop doanh thu ngay hom truoc vao bang bao cao
    public int uc234_summarizeYesterdayRevenue() {
        String sql = "INSERT INTO daily_sales_summaries (summary_date, store_id, channel, total_orders, total_revenue, total_discount) "
                + "SELECT CAST(o.ordered_at AS DATE), o.store_id, o.channel, COUNT(*), SUM(o.total_amount), SUM(o.discount_amount) "
                + "FROM orders o WHERE o.status IN ('DELIVERED', 'COMPLETED') "
                + "AND CAST(o.ordered_at AS DATE) = CAST(DATEADD(DAY, -1, GETDATE()) AS DATE) "
                + "GROUP BY CAST(o.ordered_at AS DATE), o.store_id, o.channel";
        return executeUpdate(sql);
    }

    // UC235: Xem bang tong hop doanh thu theo ngay va kenh ban
    public List<Map<String, Object>> uc235_listDailySalesSummaries(String fromDate, String toDate) {
        String sql = "SELECT summary_date, channel, total_orders, total_revenue, total_cost, total_discount, "
                + "(total_revenue - total_cost) AS gross_profit "
                + "FROM daily_sales_summaries WHERE summary_date BETWEEN ? AND ? ORDER BY summary_date DESC";
        return queryRows(sql, fromDate, toDate);
    }

    // UC236: Bao cao doanh thu theo thang trong nam (du 12 thang 1..12)
    public List<Map<String, Object>> uc236_monthlyRevenue(int year) {
        String sql = "SELECT m.month_no, COUNT(o.order_id) AS total_orders, ISNULL(SUM(o.total_amount), 0) AS revenue "
                + "FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) AS m(month_no) "
                + "LEFT JOIN orders o ON MONTH(o.ordered_at) = m.month_no "
                + "AND YEAR(o.ordered_at) = ? AND o.status IN ('DELIVERED', 'COMPLETED') "
                + "GROUP BY m.month_no ORDER BY m.month_no ASC";
        return queryRows(sql, year);
    }

    // UC237: Bao cao doanh thu theo danh muc san pham
    public List<Map<String, Object>> uc237_revenueByCategory() {
        String sql = "SELECT c.category_name, ISNULL(SUM(oi.quantity), 0) AS items_sold, ISNULL(SUM(oi.line_total), 0) AS revenue "
                + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                + "JOIN product_variants pv ON oi.variant_id = pv.variant_id "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN categories c ON p.category_id = c.category_id "
                + "WHERE o.status IN ('DELIVERED', 'COMPLETED') GROUP BY c.category_name ORDER BY revenue DESC";
        return queryRows(sql);
    }

    // UC238: Bao cao doanh thu theo kenh ban va theo cua hang
    public List<Map<String, Object>> uc238_revenueByChannelAndStore() {
        String sql = "SELECT o.channel, ISNULL(s.store_name, N'Online Web') AS store_name, COUNT(*) AS total_orders, "
                + "ISNULL(SUM(o.total_amount), 0) AS revenue "
                + "FROM orders o LEFT JOIN stores s ON o.store_id = s.store_id "
                + "WHERE o.status IN ('DELIVERED', 'COMPLETED') GROUP BY o.channel, s.store_name ORDER BY revenue DESC";
        return queryRows(sql);
    }

    // UC239: Top 10 san pham ban chay theo doanh thu trong ky
    public List<Map<String, Object>> uc239_topProductsByRevenue(String fromDate, String toDate) {
        String sql = "SELECT TOP 10 p.product_code, p.product_name, SUM(oi.quantity) AS qty_sold, SUM(oi.line_total) AS revenue "
                + "FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                + "JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id "
                + "WHERE o.status IN ('DELIVERED', 'COMPLETED') AND o.ordered_at BETWEEN ? AND ? "
                + "GROUP BY p.product_code, p.product_name ORDER BY revenue DESC";
        return queryRows(sql, fromDate, toDate);
    }

    // UC240: Bao cao loi nhuan gop theo san pham
    public List<Map<String, Object>> uc240_grossProfitByProduct() {
        return uc240_grossProfitByProduct("", "code_asc");
    }

    public List<Map<String, Object>> uc240_grossProfitByProduct(String keyword, String sortBy) {
        String orderClause = "p.product_code ASC";
        if ("profit_desc".equalsIgnoreCase(sortBy)) {
            orderClause = "gross_profit DESC, p.product_code ASC";
        } else if ("revenue_desc".equalsIgnoreCase(sortBy)) {
            orderClause = "revenue DESC, p.product_code ASC";
        } else if ("name_asc".equalsIgnoreCase(sortBy)) {
            orderClause = "p.product_name ASC";
        }
        String sql = "SELECT p.product_code, p.product_name, "
                + "ISNULL(SUM(CASE WHEN o.status IN ('DELIVERED', 'COMPLETED') THEN oi.line_total ELSE 0 END), 0) AS revenue, "
                + "ISNULL(SUM(CASE WHEN o.status IN ('DELIVERED', 'COMPLETED') THEN oi.quantity * p.cost_price ELSE 0 END), 0) AS cogs, "
                + "ISNULL(SUM(CASE WHEN o.status IN ('DELIVERED', 'COMPLETED') THEN oi.line_total - (oi.quantity * p.cost_price) ELSE 0 END), 0) AS gross_profit "
                + "FROM products p "
                + "LEFT JOIN product_variants pv ON pv.product_id = p.product_id "
                + "LEFT JOIN order_items oi ON oi.variant_id = pv.variant_id "
                + "LEFT JOIN orders o ON oi.order_id = o.order_id "
                + "WHERE (p.product_code LIKE ? OR p.product_name LIKE ?) "
                + "GROUP BY p.product_code, p.product_name "
                + "ORDER BY " + orderClause;
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat);
    }

    // UC241: Bao cao gia tri ton kho theo tung kho hang
    public List<Map<String, Object>> uc241_inventoryValuationByWarehouse() {
        String sql = "SELECT w.warehouse_name, ISNULL(SUM(inv.stock_quantity), 0) AS total_qty, "
                + "ISNULL(SUM(inv.stock_quantity * p.cost_price), 0) AS inventory_value "
                + "FROM inventories inv JOIN warehouses w ON inv.warehouse_id = w.warehouse_id "
                + "JOIN product_variants pv ON inv.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id "
                + "GROUP BY w.warehouse_name";
        return queryRows(sql);
    }

    // UC242: Danh sach top khach hang VIP chi tieu cao nhat
    public List<Map<String, Object>> uc242_topVipCustomers() {
        String sql = "SELECT TOP 10 c.customer_code, c.full_name, c.phone, t.tier_name, c.total_orders, c.total_spent "
                + "FROM customers c LEFT JOIN membership_tiers t ON c.tier_id = t.tier_id "
                + "WHERE c.is_active = 1 ORDER BY c.total_spent DESC";
        return queryRows(sql);
    }

    // UC243: Bao cao ty le huy don va doi tra theo thang
    public List<Map<String, Object>> uc243_cancellationAndReturnRate(int year) {
        String sql = "SELECT MONTH(o.ordered_at) AS month_no, COUNT(*) AS total_orders, "
                + "SUM(CASE WHEN o.status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders, "
                + "(SELECT COUNT(*) FROM return_requests r WHERE MONTH(r.created_at) = MONTH(o.ordered_at) AND YEAR(r.created_at) = ?) AS return_requests "
                + "FROM orders o WHERE YEAR(o.ordered_at) = ? GROUP BY MONTH(o.ordered_at) ORDER BY month_no";
        return queryRows(sql, year, year);
    }

    // UC244: Thong ke khach hang moi theo thang
    public List<Map<String, Object>> uc244_newCustomersByMonth() {
        String sql = "SELECT YEAR(created_at) AS year_no, MONTH(created_at) AS month_no, COUNT(*) AS new_customers "
                + "FROM customers GROUP BY YEAR(created_at), MONTH(created_at) ORDER BY year_no DESC, month_no DESC";
        return queryRows(sql);
    }

    // UC245: Bao cao loi nhuan rong thang
    public Map<String, Object> uc245_monthlyNetProfit(String fromDate, String toDate) {
        String sql = "SELECT "
                + "(SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE status <> 'CANCELLED' AND CAST(ordered_at AS DATE) BETWEEN ? AND ?) AS revenue, "
                + "(SELECT ISNULL(SUM(oi.quantity * p.cost_price), 0) FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                + "JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id "
                + "WHERE o.status <> 'CANCELLED' AND CAST(o.ordered_at AS DATE) BETWEEN ? AND ?) AS cogs, "
                + "(SELECT ISNULL(SUM(amount), 0) FROM expenses WHERE expense_date BETWEEN ? AND ?) AS operating_expenses";
        return queryFirstRow(sql, fromDate, toDate, fromDate, toDate, fromDate, toDate);
    }

    // UC246: Bang dieu khien tong quan tai chinh, doanh thu, gia von, chi phi & ton thap
    public Map<String, Object> uc246_getExecutiveDashboard() {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM orders WHERE CAST(ordered_at AS DATE) = CAST(GETDATE() AS DATE)) AS orders_today, "
                + "(SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE CAST(ordered_at AS DATE) = CAST(GETDATE() AS DATE) AND status <> 'CANCELLED') AS revenue_today, "
                + "(SELECT COUNT(*) FROM orders WHERE status <> 'CANCELLED') AS total_orders_all, "
                + "(SELECT ISNULL(SUM(total_amount), 0) FROM orders WHERE status <> 'CANCELLED') AS total_revenue_all, "
                + "(SELECT ISNULL(SUM(oi.quantity * p.cost_price), 0) FROM order_items oi JOIN orders o ON oi.order_id = o.order_id "
                + "JOIN product_variants pv ON oi.variant_id = pv.variant_id JOIN products p ON pv.product_id = p.product_id WHERE o.status <> 'CANCELLED') AS total_cogs_all, "
                + "(SELECT ISNULL(SUM(amount), 0) FROM expenses) AS total_expenses_all, "
                + "(SELECT COUNT(*) FROM expenses) AS expense_count, "
                + "(SELECT COUNT(*) FROM inventories WHERE stock_quantity <= low_stock_threshold) AS low_stock_items, "
                + "(SELECT COUNT(*) FROM support_tickets WHERE status IN ('OPEN', 'IN_PROGRESS')) AS open_tickets, "
                + "(SELECT COUNT(*) FROM return_requests WHERE status = 'PENDING') AS pending_returns";
        Map<String, Object> row = queryFirstRow(sql);
        if (row != null) {
            long rev = row.get("total_revenue_all") instanceof Number ? ((Number) row.get("total_revenue_all")).longValue() : 0L;
            long cogs = row.get("total_cogs_all") instanceof Number ? ((Number) row.get("total_cogs_all")).longValue() : 0L;
            long exp = row.get("total_expenses_all") instanceof Number ? ((Number) row.get("total_expenses_all")).longValue() : 0L;
            row.put("gross_profit_all", rev - cogs);
            row.put("net_profit_all", rev - cogs - exp);
        }
        return row;
    }

    // UC245: Tra cuu nhat ky thao tac nhan vien (thanh toan, sua gia, don hang...)
    public List<Map<String, Object>> uc245_listStaffAuditLogs(String keyword, String fromDate, String toDate) {
        String kw = likePattern(keyword);
        String sql = "SELECT TOP 100 al.audit_id, ISNULL(u.email, 'SYSTEM') AS staff_code, "
                + "ISNULL(u.full_name, N'Hệ thống') AS staff_name, al.action, al.entity_name, al.entity_id, "
                + "al.old_value, al.new_value, al.created_at "
                + "FROM audit_logs al LEFT JOIN users u ON al.user_id = u.user_id "
                + "WHERE CAST(al.created_at AS DATE) BETWEEN ? AND ? "
                + "AND (al.action LIKE ? OR al.entity_name LIKE ? OR ISNULL(u.full_name, N'') LIKE ? OR ISNULL(u.email, '') LIKE ? OR ISNULL(al.new_value, N'') LIKE ?) "
                + "ORDER BY al.audit_id DESC";
        return queryRows(sql, fromDate, toDate, kw, kw, kw, kw, kw);
    }

    // UC244: Ghi nhan nhat ky hanh dong nhan vien thu ngan / quan ly
    public int uc244_recordStaffAuditLog(int userId, String actionCode, String entityName, String entityId, String oldVal, String newVal) {
        if (actionCode == null || actionCode.trim().isEmpty() || entityName == null || entityName.trim().isEmpty()) {
            return 0;
        }
        return executeUpdate(
                "INSERT INTO audit_logs (user_id, action, entity_name, entity_id, old_value, new_value) VALUES (?, ?, ?, ?, ?, ?)",
                userId > 0 ? userId : 1, actionCode.trim(), entityName.trim(), entityId, oldVal, newVal);
    }

    // UC248: Hieu qua chuyen doi Engine Goi y Outfit
    public List<Map<String, Object>> uc248_stylingEngineConversion(int topDays) {
        int n = topDays > 0 ? Math.min(topDays, 365) : 30;
        return queryRows("SELECT TOP " + n + " stat_date, total_outfit_recommendations, outfit_to_cart_conversions, conversion_rate_percent "
                + "FROM styling_engine_analytics ORDER BY stat_date DESC");
    }

    // UC249: Xep hang Outfit ban chay nhat
    public List<Map<String, Object>> uc249_topOutfitPerformance(int outfitId) {
        return queryRows("SELECT o.outfit_id, o.outfit_code, o.outfit_name, opa.view_count, opa.add_to_cart_count, "
                + "opa.purchased_count, opa.total_revenue_generated, opa.stat_month "
                + "FROM outfit_performance_analytics opa JOIN outfits o ON opa.outfit_id = o.outfit_id "
                + "WHERE (? <= 0 OR opa.outfit_id = ?) ORDER BY opa.purchased_count DESC, opa.total_revenue_generated DESC",
                outfitId, outfitId);
    }
}
