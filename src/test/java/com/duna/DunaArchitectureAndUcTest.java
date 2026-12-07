package com.duna;

import com.duna.common.uc.UcDispatchSupport;
import com.duna.common.uc.UcRegistry;
import com.duna.common.util.DBConnection;
import com.duna.common.util.PasswordUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.CustomerDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.ProductDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.RolePermissionDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.UserDAO;
import com.duna.tv1_nguyen_ngoc_minh.service.AuthAccountService;
import com.duna.tv2_nguyen_duc_anh.dao.InventoryDAO;
import com.duna.tv2_nguyen_duc_anh.dao.OrderDAO;
import com.duna.tv3_le_minh_bach.dao.PromotionVoucherDAO;
import com.duna.tv4_nguyen_kieu_an.dao.FinanceReportDAO;
import com.duna.tv4_nguyen_kieu_an.dao.HumanResourceDAO;
import com.duna.tv4_nguyen_kieu_an.dao.SystemSettingDAO;
import junit.framework.TestCase;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Bo kiem thu tich hop kien truc 4 thanh vien, 83 bang & 168 UC cot loi (JUnit 3.8.1).
 */
public class DunaArchitectureAndUcTest extends TestCase {

    private static final Set<String> DELETED_UCS = new HashSet<>(Arrays.asList(
            "UC018", "UC019", "UC020", "UC021", "UC034", "UC045",
            "UC069", "UC070", "UC071", "UC073", "UC074", "UC075", "UC077",
            "UC131",
            "UC159", "UC160", "UC161", "UC162", "UC163", "UC164", "UC165", "UC166", "UC167", "UC168",
            "UC169", "UC170", "UC171", "UC172", "UC173", "UC174", "UC175", "UC176", "UC177", "UC178",
            "UC179", "UC180", "UC181", "UC182", "UC183", "UC184", "UC185", "UC186", "UC187", "UC188",
            "UC189", "UC190", "UC191", "UC192", "UC193", "UC194", "UC195", "UC196", "UC197", "UC198",
            "UC199", "UC200", "UC201", "UC202",
            "UC204", "UC205", "UC206", "UC207", "UC208",
            "UC229", "UC230", "UC231", "UC232", "UC233", "UC234", "UC235",
            "UC236", "UC237", "UC238", "UC239",
            "UC240", "UC241", "UC242", "UC243",
            "UC244", "UC245", "UC248", "UC249"
    ));

    private static final String[] DROPPED_TABLES = {
            "outfit_performance_analytics", "outfit_recommendation_logs", "user_outfit_wishlists",
            "user_saved_outfits", "outfit_items", "outfits", "styling_engine_analytics",
            "color_matching_rules", "occasions", "body_shapes",
            "size_chart_details", "customer_measurements", "user_weight_histories",
            "user_style_preferences", "user_favorite_sizes", "size_consultation_logs", "user_size_feedbacks",
            "review_media", "review_replies", "product_reviews", "wishlists",
            "support_ticket_messages", "support_tickets", "ticket_categories", "faqs",
            "blog_posts", "blog_categories", "banners", "newsletter_subscribers",
            "user_verifications", "password_reset_tokens", "role_permissions", "permissions"
    };

    public void testDatabaseHas100TablesAndSeedData() throws Exception {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT (SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE' AND TABLE_NAME <> 'sysdiagrams'), "
                             + "(SELECT COUNT(*) FROM customers), (SELECT COUNT(*) FROM products)");
             ResultSet rs = ps.executeQuery()) {
            assertTrue(rs.next());
            assertEquals("Expected 83 remaining base tables after cleanup", 83, rs.getInt(1));
            assertTrue(rs.getInt(2) >= 1);
            assertTrue(rs.getInt(3) >= 2);
        }
        assertEquals(33, DROPPED_TABLES.length);
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE' AND TABLE_NAME = ?")) {
            for (String tbl : DROPPED_TABLES) {
                ps.setString(1, tbl);
                try (ResultSet rs = ps.executeQuery()) {
                    assertTrue(rs.next());
                    assertEquals("Dropped table must not exist in DB: " + tbl, 0, rs.getInt(1));
                }
            }
        }
    }

    public void testPasswordHashingAndAuthLogin() {
        assertEquals("3b612c75a7b5048a435fb6ec81e52ff92d6d795a8b5a9c17070f6a63c97a53b2",
                PasswordUtil.hashPassword("Admin123"));
        AuthAccountService auth = new AuthAccountService();
        Map<String, Object> admin = auth.login("admin@duna.vn", "Admin123", "127.0.0.1", "JUnit");
        assertNotNull("Admin login must succeed", admin);
        assertEquals("ADMIN", String.valueOf(admin.get("role_code")));
    }

    public void testMember1DaosUc001ToUc071() {
        RolePermissionDAO rp = new RolePermissionDAO();
        assertTrue(rp.uc001_listRoles("").size() >= 4);

        CustomerDAO cdao = new CustomerDAO();
        assertFalse(cdao.uc026_listCustomersPaged("", 0, 10).isEmpty());

        ProductDAO pdao = new ProductDAO();
        List<Map<String, Object>> prods = pdao.uc054_searchProducts("SP001");
        assertFalse(prods.isEmpty());
    }

    public void testMember2To4DaosUc072ToUc250() {
        InventoryDAO idao = new InventoryDAO();
        assertFalse(idao.uc076_listVariantInventories(0).isEmpty());

        OrderDAO odao = new OrderDAO();
        String nextCode = odao.uc109_generateNextOrderCode();
        assertTrue(nextCode.startsWith("DN"));

        PromotionVoucherDAO vdao = new PromotionVoucherDAO();
        assertNotNull(vdao.uc158_listVouchers(""));

        FinanceReportDAO fdao = new FinanceReportDAO();
        assertNotNull(fdao.uc246_getExecutiveDashboard());

        SystemSettingDAO sdao = new SystemSettingDAO();
        assertFalse(sdao.uc247_listSettings("").isEmpty());
    }

    public void testClassicUiAdaptersAgainstDunaMensWear() {
        ProductDAO pdao = new ProductDAO();
        assertFalse(pdao.listClassicProducts("", "", "", 1, 10).isEmpty());

        CustomerDAO cdao = new CustomerDAO();
        assertFalse(cdao.listClassicCustomers("", "", "", 0, 10).isEmpty());

        OrderDAO odao = new OrderDAO();
        assertNotNull(odao.buildClassicReportData(2026, 11, 2026, 11, 2026));

        PromotionVoucherDAO vdao = new PromotionVoucherDAO();
        assertNotNull(vdao.listClassicVouchers("", "", ""));
        assertNotNull(vdao.getClassicVoucherStats());

        HumanResourceDAO hrDao = new HumanResourceDAO();
        assertNotNull(hrDao.listClassicEmployees("", "", "MANAGER"));
        assertNotNull(hrDao.getClassicEmployeeDetail(1));

        // Verify variant barcode & order print chiTiet keys + 1:1 customer-user linkage
        List<Map<String, Object>> prods = pdao.listClassicProducts("SP099", "", "", 0, 5);
        assertFalse(prods.isEmpty());
        int sp099Id = ((Number) prods.get(0).get("id")).intValue();
        List<Map<String, Object>> vars = pdao.listClassicVariants(sp099Id);
        assertTrue(vars.size() >= 2);
        assertNotNull(vars.get(0).get("barcode"));

        List<Map<String, Object>> orders = odao.listClassicOrders("DN20261106", "", "", "", "", 0, 5);
        assertFalse(orders.isEmpty());
        long oid = ((Number) orders.get(0).get("id")).longValue();
        Map<String, Object> printDetail = odao.getClassicOrderDetailJson(oid);
        assertNotNull(printDetail.get("chiTiet"));
        assertFalse(((List<?>) printDetail.get("chiTiet")).isEmpty());
    }

    public void testDatabaseIntegrityCustomerUserLinkedOneToOne() throws Exception {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT (SELECT COUNT(*) FROM customers WHERE user_id IS NULL), "
                             + "(SELECT COUNT(*) FROM customers c WHERE NOT EXISTS (SELECT 1 FROM loyalty_accounts la WHERE la.customer_id = c.customer_id)), "
                             + "(SELECT COUNT(*) FROM membership_tiers), "
                             + "(SELECT COUNT(*) FROM customers c WHERE c.total_spent <> ISNULL((SELECT SUM(o.total_amount) FROM orders o WHERE o.customer_id = c.customer_id AND o.status IN ('COMPLETED','DELIVERED')),0)), "
                             + "(SELECT COUNT(*) FROM customers c WHERE c.tier_id <> (SELECT TOP 1 t.tier_id FROM membership_tiers t WHERE t.min_spend <= c.total_spent ORDER BY t.min_spend DESC)), "
                             + "(SELECT COUNT(*) FROM employees WHERE user_id IS NULL OR department_id IS NULL OR position_id IS NULL)");
             ResultSet rs = ps.executeQuery()) {
            assertTrue(rs.next());
            assertEquals("Every customer must link to a user account", 0, rs.getInt(1));
            assertEquals("Every customer must have a loyalty account", 0, rs.getInt(2));
            assertEquals("membership_tiers must have exactly 4 clean tiers", 4, rs.getInt(3));
            assertEquals("Every customer total_spent must match real completed orders", 0, rs.getInt(4));
            assertEquals("Every customer tier_id must match membership_tiers threshold", 0, rs.getInt(5));
            assertEquals("Every employee must link to user, department, and position", 0, rs.getInt(6));
        }
        CustomerDAO cdao = new CustomerDAO();
        List<Map<String, Object>> kh600 = cdao.listClassicCustomers("KH000600", "", "", 0, 5);
        assertFalse(kh600.isEmpty());
        assertTrue(((Number) kh600.get(0).get("userId")).intValue() > 0);
        assertTrue(((Number) kh600.get(0).get("orderCount")).intValue() > 0);
        assertTrue(((Number) kh600.get(0).get("tongSP")).intValue() > 0);
        assertTrue(((Number) kh600.get(0).get("discountPct")).intValue() > 0);
    }

    public void testUcRegistry250CoverageAndUserM01Dao() throws Exception {
        assertEquals("Expected 82 deleted UCs", 82, DELETED_UCS.size());
        assertEquals("UcRegistry must cover all 168 remaining Use Cases", 168, UcRegistry.findAll().size());
        assertEquals(57, UcRegistry.filter("", "TV1", "").size());
        assertEquals(56, UcRegistry.filter("", "TV2", "").size());
        assertEquals(31, UcRegistry.filter("", "TV3", "").size());
        assertEquals(24, UcRegistry.filter("", "TV4", "").size());

        assertNotNull("UC092 (Camera WebRTC) must be preserved", UcRegistry.findByCode("UC092"));
        assertNotNull("UC215 (3-month rolling tier job) must be preserved", UcRegistry.findByCode("UC215"));

        Map<String, List<Map<String, String>>> lookups = UcDispatchSupport.loadLookupOptions();
        for (String key : new String[]{"products", "categories", "colors", "sizes", "variants", "users", "roles", "customers", "orders", "vouchers", "payments", "size_rules"}) {
            assertNotNull("Missing lookup list: " + key, lookups.get(key));
            assertFalse("Empty lookup list: " + key, lookups.get(key).isEmpty());
        }

        int verifiedCount = 0;
        for (int i = 1; i <= 250; i++) {
            String code = String.format("UC%03d", i);
            UcRegistry.UcMeta meta = UcRegistry.findByCode(code);
            if (DELETED_UCS.contains(code)) {
                assertNull("Deleted UC must not exist in UcRegistry: " + code, meta);
            } else {
                assertNotNull("Missing surviving UC metadata: " + code, meta);
                assertFalse("Empty title for " + code, meta.getTitle().isEmpty());
                assertFalse("Empty route for " + code, meta.getRoute().isEmpty());
                assertFalse("Empty jspView for " + code, meta.getJspView().isEmpty());
                assertFalse("Empty sql for " + code, meta.getSql().isEmpty());
                assertFalse("Empty params for " + code, meta.getParams().isEmpty());
                UcDispatchSupport.verifyUcSqlInRollback(meta);
                verifiedCount++;
            }
        }
        assertEquals(168, verifiedCount);
        assertNull("UC251 must not exist", UcRegistry.findByCode("UC251"));
        assertNull("UC300 must not exist", UcRegistry.findByCode("UC300"));
        UserDAO udao = new UserDAO();
        Map<String, Object> stats = udao.getUserStats();
        assertTrue(((Number) stats.get("totalUsers")).intValue() >= 603);
        assertTrue(udao.countUsersFiltered("", "", "") >= 603);
        assertFalse(udao.listAllProvinces().isEmpty());
    }
}
