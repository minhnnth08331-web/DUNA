package com.duna.common.util;

import java.sql.Connection;
import java.sql.Statement;

/**
 * Tu dong bo sung cot/du lieu va sua loi encoding con thieu trong CSDL DUNA_MensWear
 * mot cach an toan (idempotent) ngay khi khoi dong ket noi dau tien.
 */
public final class DunaSchemaPatcher {

    private static volatile boolean patched = false;

    private DunaSchemaPatcher() {
    }

    public static void ensurePatched(Connection conn) {
        if (patched || conn == null) {
            return;
        }
        synchronized (DunaSchemaPatcher.class) {
            if (patched) {
                return;
            }
            patched = true;
            try (Statement st = conn.createStatement()) {
                // 1. Cot xac thuc SĐT cho UC071
                st.execute("IF COL_LENGTH('dbo.users', 'is_phone_verified') IS NULL "
                        + "ALTER TABLE dbo.users ADD is_phone_verified BIT NOT NULL CONSTRAINT DF_users_phone_verified DEFAULT 0");

                // 2. Cot thong ke luot xem / huu ich cho FAQ (ho tro bo loc FAQ TV4)
                st.execute("IF OBJECT_ID('dbo.faqs', 'U') IS NOT NULL AND COL_LENGTH('dbo.faqs', 'view_count') IS NULL "
                        + "ALTER TABLE dbo.faqs ADD view_count INT NOT NULL CONSTRAINT DF_faqs_view_count DEFAULT 0");
                st.execute("IF OBJECT_ID('dbo.faqs', 'U') IS NOT NULL AND COL_LENGTH('dbo.faqs', 'helpful_count') IS NULL "
                        + "ALTER TABLE dbo.faqs ADD helpful_count INT NOT NULL CONSTRAINT DF_faqs_helpful_count DEFAULT 0");
                st.execute("IF OBJECT_ID('dbo.faqs', 'U') IS NOT NULL AND COL_LENGTH('dbo.faqs', 'bad_feedback_count') IS NULL "
                        + "ALTER TABLE dbo.faqs ADD bad_feedback_count INT NOT NULL CONSTRAINT DF_faqs_bad_fb DEFAULT 0");

                // 3. Lam sach cac chuoi bi loi '?' hoac mojibake trong bang styling/color
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Đi làm Công sở hàng ngày', description = N'Thanh lịch, gọn gàng phù hợp môi trường văn phòng' WHERE occasion_code = 'OFFICE_WORK' AND (occasion_name LIKE N'%?%' OR occasion_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Dự tiệc & Sự kiện trang trọng', description = N'Lịch lãm với Blazer và quần âu cao cấp' WHERE occasion_code = 'GALA_PARTY' AND (occasion_name LIKE N'%?%' OR occasion_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Dạo phố & Cà phê cuối tuần', description = N'Trẻ trung, năng động với Polo hoặc Linen' WHERE occasion_code = 'WEEKEND_CAFE' AND (occasion_name LIKE N'%?%' OR occasion_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Gặp gỡ Đối tác & Thuyết trình', description = N'Chuyên nghiệp, tạo thiện cảm tin cậy' WHERE occasion_code = 'BUSINESS_MEETING' AND (occasion_name LIKE N'%?%' OR occasion_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Thể thao & Vận động nhẹ', description = N'Co giãn thoáng khí, thấm hút mồ hôi tốt' WHERE occasion_code = 'SPORT_ACTIVE' AND (occasion_name LIKE N'%?%' OR occasion_name LIKE N'%Ã%')");

                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Chữ Nhật (Cân đối)' WHERE shape_code = 'RECTANGLE' AND (shape_name LIKE N'%?%' OR shape_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Tam Giác Ngược (Vai rộng)' WHERE shape_code = 'INVERTED_TRIANGLE' AND (shape_name LIKE N'%?%' OR shape_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Đầy Đặn (Oval)' WHERE shape_code = 'OVAL' AND (shape_name LIKE N'%?%' OR shape_name LIKE N'%Ã%')");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Hình Thang (Thể thao)' WHERE shape_code = 'TRAPEZOID' AND (shape_name LIKE N'%?%' OR shape_name LIKE N'%Ã%')");

                // 4. Bo sung cot quan ly Lo hang (Lot/Batch), bo VAT & dieu kien hang VIP
                st.execute("IF OBJECT_ID('dbo.goods_receipt_items', 'U') IS NOT NULL AND COL_LENGTH('dbo.goods_receipt_items', 'lot_code') IS NULL "
                        + "ALTER TABLE dbo.goods_receipt_items ADD lot_code NVARCHAR(60) NULL");
                st.execute("IF OBJECT_ID('dbo.goods_receipt_items', 'U') IS NOT NULL AND COL_LENGTH('dbo.goods_receipt_items', 'remaining_qty') IS NULL "
                        + "ALTER TABLE dbo.goods_receipt_items ADD remaining_qty INT NULL");
                st.execute("IF OBJECT_ID('dbo.inventories', 'U') IS NOT NULL AND COL_LENGTH('dbo.inventories', 'lot_code') IS NULL "
                        + "ALTER TABLE dbo.inventories ADD lot_code NVARCHAR(60) NULL");
                st.execute("IF OBJECT_ID('dbo.inventory_logs', 'U') IS NOT NULL AND COL_LENGTH('dbo.inventory_logs', 'lot_code') IS NULL "
                        + "ALTER TABLE dbo.inventory_logs ADD lot_code NVARCHAR(60) NULL");
                st.execute("IF OBJECT_ID('dbo.order_items', 'U') IS NOT NULL AND COL_LENGTH('dbo.order_items', 'lot_code') IS NULL "
                        + "ALTER TABLE dbo.order_items ADD lot_code NVARCHAR(120) NULL");
                st.execute("IF OBJECT_ID('dbo.membership_tiers', 'U') IS NOT NULL AND COL_LENGTH('dbo.membership_tiers', 'min_orders') IS NULL "
                        + "ALTER TABLE dbo.membership_tiers ADD min_orders INT NOT NULL CONSTRAINT DF_membership_tiers_min_orders DEFAULT 0");
                st.execute("IF OBJECT_ID('dbo.customers', 'U') IS NOT NULL AND COL_LENGTH('dbo.customers', 'birthday_voucher_year') IS NULL "
                        + "ALTER TABLE dbo.customers ADD birthday_voucher_year INT NULL");

                // 5. Dong bo du lieu lo hang ban dau & chuan hoa dieu kien don toi thieu theo hang
                st.execute("UPDATE dbo.goods_receipt_items SET lot_code = N'LOT-INIT-' + RIGHT('0000' + CAST(receipt_item_id AS VARCHAR(10)), 4) WHERE lot_code IS NULL");
                st.execute("UPDATE dbo.goods_receipt_items SET remaining_qty = quantity WHERE remaining_qty IS NULL");
                st.execute("UPDATE dbo.inventories SET lot_code = N'LOT-INIT-001' WHERE lot_code IS NULL AND stock_quantity > 0");
                st.execute("IF OBJECT_ID('dbo.membership_tiers', 'U') IS NOT NULL "
                        + "UPDATE dbo.membership_tiers SET min_orders = CASE "
                        + "WHEN tier_id = 1 OR min_spend <= 0 THEN 0 "
                        + "WHEN tier_id = 2 THEN 2 "
                        + "WHEN tier_id = 3 THEN 3 "
                        + "ELSE 5 END WHERE min_orders = 0");

                // 6. Tat VAT tren toan he thong (VAT_RATE = 0%) theo quy trinh ban le DUNA
                st.execute("IF OBJECT_ID('dbo.system_settings', 'U') IS NOT NULL "
                        + "BEGIN "
                        + "IF EXISTS (SELECT 1 FROM dbo.system_settings WHERE setting_key = 'VAT_RATE') "
                        + "  UPDATE dbo.system_settings SET setting_value = '0' WHERE setting_key = 'VAT_RATE'; "
                        + "ELSE "
                        + "  INSERT INTO dbo.system_settings (setting_key, setting_value, description) VALUES ('VAT_RATE', '0', N'Thuế VAT mặc định (%)'); "
                        + "END");

                // 7. Seed 1 don UNPAID + 1 giao dich PENDING neu DB chua co don nao chua thanh toan
                st.execute("IF NOT EXISTS (SELECT 1 FROM dbo.orders WHERE payment_status = 'UNPAID' AND status <> 'CANCELLED') "
                        + "BEGIN "
                        + "DECLARE @cid INT = (SELECT TOP 1 customer_id FROM dbo.customers ORDER BY customer_id ASC); "
                        + "DECLARE @uid INT = (SELECT TOP 1 user_id FROM dbo.customers WHERE customer_id = @cid); "
                        + "IF @cid IS NOT NULL AND @uid IS NOT NULL "
                        + "BEGIN "
                        + "INSERT INTO dbo.orders (order_code, customer_id, user_id, store_id, channel, status, payment_status, receiver_name, receiver_phone, shipping_address, subtotal, discount_amount, shipping_fee, tax_amount, total_amount, note) "
                        + "VALUES ('DN-WAIT-001', @cid, @uid, 1, 'POS', 'PENDING', 'UNPAID', N'Khách chờ thanh toán POS', '0912345678', N'Mua tại quầy DUNA', 700000, 0, 0, 0, 700000, N'Đơn mẫu chờ thu tiền tại quầy'); "
                        + "DECLARE @oid BIGINT = SCOPE_IDENTITY(); "
                        + "DECLARE @vid INT = (SELECT TOP 1 variant_id FROM dbo.product_variants WHERE is_active = 1 ORDER BY variant_id ASC); "
                        + "IF @vid IS NOT NULL INSERT INTO dbo.order_items (order_id, variant_id, product_name, sku, quantity, unit_price, discount_amount, line_total) SELECT @oid, pv.variant_id, p.product_name, pv.sku, 2, 350000, 0, 700000 FROM dbo.product_variants pv JOIN dbo.products p ON pv.product_id = p.product_id WHERE pv.variant_id = @vid; "
                        + "DECLARE @mid INT = ISNULL((SELECT TOP 1 method_id FROM dbo.payment_methods WHERE method_code = 'VIETQR'), (SELECT TOP 1 method_id FROM dbo.payment_methods ORDER BY method_id ASC)); "
                        + "IF @mid IS NOT NULL INSERT INTO dbo.payments (order_id, method_id, transaction_ref, amount, status, paid_at) VALUES (@oid, @mid, 'QR-WAIT-001', 700000, 'PENDING', NULL); "
                        + "END END");
            } catch (Exception ignored) {
            }
        }
    }
}
