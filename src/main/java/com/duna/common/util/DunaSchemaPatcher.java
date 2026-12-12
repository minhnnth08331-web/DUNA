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
                // 1. Lam sach cac chuoi bi loi '?' hoac mojibake trong cac bang cot loi
                st.execute("UPDATE dbo.vouchers SET voucher_name = N'Giảm 50K đơn từ 500K' WHERE voucher_code = 'DUNA50K' AND (voucher_name COLLATE Latin1_General_BIN LIKE N'%Ä%' OR voucher_name COLLATE Latin1_General_BIN LIKE N'%áº%')");
                st.execute("UPDATE dbo.vouchers SET voucher_name = N'Ưu đãi thành viên VIP 15%' WHERE voucher_code = 'DUNAVIP15' AND (voucher_name COLLATE Latin1_General_BIN LIKE N'%Æ%' OR voucher_name COLLATE Latin1_General_BIN LIKE N'%Ã%')");

                st.execute("UPDATE dbo.payment_methods SET method_name = N'Tiền mặt tại quầy POS' WHERE method_code = 'CASH' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");
                st.execute("UPDATE dbo.payment_methods SET method_name = N'Chuyển khoản VietQR Napas 247' WHERE method_code = 'VIETQR' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");

                // 4. Bo sung dieu kien hang VIP & voucher sinh nhat
                st.execute("IF OBJECT_ID('dbo.membership_tiers', 'U') IS NOT NULL AND COL_LENGTH('dbo.membership_tiers', 'min_orders') IS NULL "
                        + "ALTER TABLE dbo.membership_tiers ADD min_orders INT NOT NULL CONSTRAINT DF_membership_tiers_min_orders DEFAULT 0");
                st.execute("IF OBJECT_ID('dbo.customers', 'U') IS NOT NULL AND COL_LENGTH('dbo.customers', 'birthday_voucher_year') IS NULL "
                        + "ALTER TABLE dbo.customers ADD birthday_voucher_year INT NULL");

                // 5. Chuan hoa dieu kien don toi thieu theo hang
                st.execute("IF OBJECT_ID('dbo.membership_tiers', 'U') IS NOT NULL "
                        + "UPDATE dbo.membership_tiers SET min_orders = CASE "
                        + "WHEN tier_id = 1 OR min_spend <= 0 THEN 0 "
                        + "WHEN tier_id = 2 THEN 2 "
                        + "WHEN tier_id = 3 THEN 3 "
                        + "ELSE 5 END WHERE min_orders = 0");

                // 6. VAT = 0% mặc định theo quy trình bán lẻ DUNA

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

            try (Statement st2 = conn.createStatement()) {
                // 8. Chuan hoa trang thai PACKING -> CONFIRMED & xoa toan bo Phu kien (DUNA chi ban quan ao)
                st2.execute("SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;");
                st2.execute("IF OBJECT_ID('dbo.orders', 'U') IS NOT NULL "
                        + "UPDATE dbo.orders SET status = 'CONFIRMED', updated_at = GETDATE() WHERE status = 'PACKING'");

                st2.execute("IF EXISTS (SELECT 1 FROM dbo.categories WHERE slug = 'phu-kien-nam' OR category_name LIKE N'%Phụ Kiện%' OR category_id = 10) "
                        + "OR EXISTS (SELECT 1 FROM dbo.products WHERE product_code IN ('SP035','SP096','SP097','SP098','SP099','SP100') OR category_id = 10) "
                        + "OR EXISTS (SELECT 1 FROM dbo.sizes WHERE category_type IN ('ACCESSORY','SHOES') OR size_code = 'FREE') "
                        + "BEGIN "
                        + "DECLARE @accCats TABLE (category_id INT PRIMARY KEY); "
                        + "INSERT INTO @accCats SELECT category_id FROM dbo.categories WHERE slug = 'phu-kien-nam' OR category_name LIKE N'%Phụ Kiện%' OR category_id = 10; "
                        + "DECLARE @accProds TABLE (product_id INT PRIMARY KEY); "
                        + "INSERT INTO @accProds SELECT product_id FROM dbo.products WHERE category_id IN (SELECT category_id FROM @accCats) OR product_code IN ('SP035','SP096','SP097','SP098','SP099','SP100'); "
                        + "DECLARE @accSizes TABLE (size_id INT PRIMARY KEY); "
                        + "INSERT INTO @accSizes SELECT size_id FROM dbo.sizes WHERE category_type IN ('ACCESSORY','SHOES') OR size_code = 'FREE'; "
                        + "DECLARE @accVars TABLE (variant_id INT PRIMARY KEY); "
                        + "INSERT INTO @accVars SELECT variant_id FROM dbo.product_variants WHERE product_id IN (SELECT product_id FROM @accProds) OR size_id IN (SELECT size_id FROM @accSizes); "
                        + "DECLARE @fbVid INT = NULL, @fbName NVARCHAR(200) = NULL, @fbSku VARCHAR(100) = NULL; "
                        + "SELECT TOP 1 @fbVid = pv.variant_id, @fbName = p.product_name, @fbSku = pv.sku "
                        + "FROM dbo.product_variants pv JOIN dbo.products p ON pv.product_id = p.product_id "
                        + "WHERE pv.variant_id NOT IN (SELECT variant_id FROM @accVars) AND p.product_id NOT IN (SELECT product_id FROM @accProds) AND pv.is_active = 1 AND p.is_active = 1 ORDER BY pv.variant_id ASC; "
                        + "IF @fbVid IS NOT NULL AND OBJECT_ID('dbo.order_items', 'U') IS NOT NULL UPDATE dbo.order_items SET variant_id = @fbVid, product_name = @fbName, sku = @fbSku WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.cart_items', 'U') IS NOT NULL DELETE FROM dbo.cart_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.flash_sale_items', 'U') IS NOT NULL DELETE FROM dbo.flash_sale_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.goods_receipt_items', 'U') IS NOT NULL DELETE FROM dbo.goods_receipt_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.inventory_logs', 'U') IS NOT NULL DELETE FROM dbo.inventory_logs WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.inventories', 'U') IS NOT NULL DELETE FROM dbo.inventories WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.purchase_order_items', 'U') IS NOT NULL DELETE FROM dbo.purchase_order_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.stock_transfer_items', 'U') IS NOT NULL DELETE FROM dbo.stock_transfer_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.stocktake_items', 'U') IS NOT NULL DELETE FROM dbo.stocktake_items WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.product_variants', 'U') IS NOT NULL DELETE FROM dbo.product_variants WHERE variant_id IN (SELECT variant_id FROM @accVars); "
                        + "IF OBJECT_ID('dbo.price_histories', 'U') IS NOT NULL DELETE FROM dbo.price_histories WHERE product_id IN (SELECT product_id FROM @accProds); "
                        + "IF OBJECT_ID('dbo.product_media', 'U') IS NOT NULL DELETE FROM dbo.product_media WHERE product_id IN (SELECT product_id FROM @accProds); "
                        + "IF OBJECT_ID('dbo.product_tag_map', 'U') IS NOT NULL DELETE FROM dbo.product_tag_map WHERE product_id IN (SELECT product_id FROM @accProds); "
                        + "IF OBJECT_ID('dbo.promotion_products', 'U') IS NOT NULL DELETE FROM dbo.promotion_products WHERE product_id IN (SELECT product_id FROM @accProds); "
                        + "IF OBJECT_ID('dbo.products', 'U') IS NOT NULL DELETE FROM dbo.products WHERE product_id IN (SELECT product_id FROM @accProds); "
                        + "IF OBJECT_ID('dbo.size_recommendation_rules', 'U') IS NOT NULL DELETE FROM dbo.size_recommendation_rules WHERE category_id IN (SELECT category_id FROM @accCats) OR recommended_size_id IN (SELECT size_id FROM @accSizes); "
                        + "IF OBJECT_ID('dbo.categories', 'U') IS NOT NULL DELETE FROM dbo.categories WHERE category_id IN (SELECT category_id FROM @accCats); "
                        + "IF OBJECT_ID('dbo.sizes', 'U') IS NOT NULL DELETE FROM dbo.sizes WHERE size_id IN (SELECT size_id FROM @accSizes); "
                        + "END");

                // 9. Seed du lieu mau cho Nha cung cap / Don nhap hang (PO) / Kiem ke kho neu con trong
                st2.execute("IF OBJECT_ID('dbo.suppliers', 'U') IS NOT NULL "
                        + "BEGIN "
                        + "IF NOT EXISTS (SELECT 1 FROM dbo.suppliers WHERE supplier_code = 'NCC-HN01') "
                        + "  INSERT INTO dbo.suppliers (supplier_code, supplier_name, contact_person, phone, email, address, tax_code, payment_terms) VALUES ('NCC-HN01', N'Xưởng May Việt Tiến Miền Bắc', N'Nguyễn Văn Hùng', '0912334455', 'kinhdoanh@viettienmb.vn', N'KCN Ninh Hiệp, Gia Lâm, Hà Nội', '0108123451', N'Công nợ 30 ngày'); "
                        + "IF NOT EXISTS (SELECT 1 FROM dbo.suppliers WHERE supplier_code = 'NCC-HN02') "
                        + "  INSERT INTO dbo.suppliers (supplier_code, supplier_name, contact_person, phone, email, address, tax_code, payment_terms) VALUES ('NCC-HN02', N'Công Ty Dệt May Hưng Yên', N'Trần Thị Lan', '0987665544', 'sales@detmayhungyen.vn', N'Phố Nối, Mỹ Hào, Hưng Yên', '0901234562', N'Công nợ 15 ngày'); "
                        + "IF NOT EXISTS (SELECT 1 FROM dbo.suppliers WHERE supplier_code = 'NCC-SG01') "
                        + "  INSERT INTO dbo.suppliers (supplier_code, supplier_name, contact_person, phone, email, address, tax_code, payment_terms) VALUES ('NCC-SG01', N'Xưởng May Quần Âu & Khaki Phương Nam', N'Lê Quốc Bảo', '0909887766', 'baolq@phuongnamgarment.vn', N'Q. Tân Phú, TP. Hồ Chí Minh', '0312345673', N'Thanh toán khi nhận hàng'); "
                        + "IF NOT EXISTS (SELECT 1 FROM dbo.suppliers WHERE supplier_code = 'NCC-DN01') "
                        + "  INSERT INTO dbo.suppliers (supplier_code, supplier_name, contact_person, phone, email, address, tax_code, payment_terms) VALUES ('NCC-DN01', N'Xưởng Dệt Kim Polo & Thun Đà Nẵng', N'Phạm Minh Đức', '0935112233', 'ducpm@detkimdn.vn', N'KCN Hòa Khánh, Đà Nẵng', '0401234564', N'Công nợ 30 ngày'); "
                        + "END");

                st2.execute("IF OBJECT_ID('dbo.purchase_orders', 'U') IS NOT NULL "
                        + "BEGIN "
                        + "DECLARE @whSeed INT = ISNULL((SELECT TOP 1 warehouse_id FROM dbo.warehouses ORDER BY warehouse_id ASC), 1); "
                        + "DECLARE @uSeed INT = ISNULL((SELECT TOP 1 user_id FROM dbo.users WHERE status = 'ACTIVE' ORDER BY user_id ASC), 1); "
                        + "DECLARE @v1 INT = (SELECT TOP 1 variant_id FROM dbo.product_variants WHERE is_active = 1 ORDER BY variant_id ASC); "
                        + "DECLARE @v2 INT = ISNULL((SELECT TOP 1 variant_id FROM dbo.product_variants WHERE is_active = 1 AND variant_id <> ISNULL(@v1, 0) ORDER BY variant_id ASC), @v1); "
                        + "DECLARE @sup1 INT = (SELECT TOP 1 supplier_id FROM dbo.suppliers WHERE supplier_code = 'NCC-HN01'); "
                        + "DECLARE @sup2 INT = ISNULL((SELECT TOP 1 supplier_id FROM dbo.suppliers WHERE supplier_code = 'NCC-HN02'), @sup1); "
                        + "IF @sup1 IS NOT NULL AND @v1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.purchase_orders WHERE po_code = 'PO-202612-01') "
                        + "BEGIN "
                        + "  INSERT INTO dbo.purchase_orders (po_code, supplier_id, warehouse_id, status, expected_date, total_amount, note, created_by) "
                        + "  VALUES ('PO-202612-01', @sup1, @whSeed, 'RECEIVED', '2026-12-05', 9000000, N'Nhập lô Áo Sơ Mi & Polo vụ Thu Đông', @uSeed); "
                        + "  DECLARE @po1 INT = SCOPE_IDENTITY(); "
                        + "  INSERT INTO dbo.purchase_order_items (po_id, variant_id, quantity, unit_cost, received_quantity) VALUES (@po1, @v1, 50, 180000, 50); "
                        + "END "
                        + "IF @sup2 IS NOT NULL AND @v2 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.purchase_orders WHERE po_code = 'PO-202612-02') "
                        + "BEGIN "
                        + "  INSERT INTO dbo.purchase_orders (po_code, supplier_id, warehouse_id, status, expected_date, total_amount, note, created_by) "
                        + "  VALUES ('PO-202612-02', @sup2, @whSeed, 'CONFIRMED', '2026-12-20', 8400000, N'Đơn đặt bổ sung Quần Âu & Khaki cuối năm', @uSeed); "
                        + "  DECLARE @po2 INT = SCOPE_IDENTITY(); "
                        + "  INSERT INTO dbo.purchase_order_items (po_id, variant_id, quantity, unit_cost, received_quantity) VALUES (@po2, @v2, 40, 210000, 0); "
                        + "END "
                        + "END");

                st2.execute("IF OBJECT_ID('dbo.stocktakes', 'U') IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.stocktakes WHERE stocktake_code = 'KK-202612-01') "
                        + "BEGIN "
                        + "DECLARE @whKk INT = ISNULL((SELECT TOP 1 warehouse_id FROM dbo.warehouses ORDER BY warehouse_id ASC), 1); "
                        + "DECLARE @uKk INT = ISNULL((SELECT TOP 1 user_id FROM dbo.users WHERE status = 'ACTIVE' ORDER BY user_id ASC), 1); "
                        + "INSERT INTO dbo.stocktakes (stocktake_code, warehouse_id, status, created_by, completed_at) VALUES ('KK-202612-01', @whKk, 'COMPLETED', @uKk, GETDATE()); "
                        + "DECLARE @stKk INT = SCOPE_IDENTITY(); "
                        + "INSERT INTO dbo.stocktake_items (stocktake_id, variant_id, system_quantity, counted_quantity) "
                        + "SELECT TOP 10 @stKk, variant_id, stock_quantity, stock_quantity FROM dbo.inventories WHERE warehouse_id = @whKk ORDER BY inventory_id ASC; "
                        + "END");

                // 10. Don sach 16 bang thua (Thanh toan & Doi tra, Van chuyen, Ca POS, Cham cong/Ca lam)
                st2.execute("IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_provinces_zone_id') ALTER TABLE dbo.provinces DROP CONSTRAINT FK_provinces_zone_id; "
                        + "IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_provinces_zone_id' AND object_id = OBJECT_ID('dbo.provinces')) DROP INDEX IX_provinces_zone_id ON dbo.provinces; "
                        + "IF OBJECT_ID('dbo.payment_transactions', 'U') IS NOT NULL DROP TABLE dbo.payment_transactions; "
                        + "IF OBJECT_ID('dbo.cod_reconciliations', 'U') IS NOT NULL DROP TABLE dbo.cod_reconciliations; "
                        + "IF OBJECT_ID('dbo.refunds', 'U') IS NOT NULL DROP TABLE dbo.refunds; "
                        + "IF OBJECT_ID('dbo.return_request_items', 'U') IS NOT NULL DROP TABLE dbo.return_request_items; "
                        + "IF OBJECT_ID('dbo.return_requests', 'U') IS NOT NULL DROP TABLE dbo.return_requests; "
                        + "IF OBJECT_ID('dbo.shipment_tracking_events', 'U') IS NOT NULL DROP TABLE dbo.shipment_tracking_events; "
                        + "IF OBJECT_ID('dbo.shipments', 'U') IS NOT NULL DROP TABLE dbo.shipments; "
                        + "IF OBJECT_ID('dbo.shipping_fees', 'U') IS NOT NULL DROP TABLE dbo.shipping_fees; "
                        + "IF OBJECT_ID('dbo.shipping_methods', 'U') IS NOT NULL DROP TABLE dbo.shipping_methods; "
                        + "IF OBJECT_ID('dbo.shipping_carriers', 'U') IS NOT NULL DROP TABLE dbo.shipping_carriers; "
                        + "IF OBJECT_ID('dbo.shipping_zones', 'U') IS NOT NULL DROP TABLE dbo.shipping_zones; "
                        + "IF OBJECT_ID('dbo.cash_drawer_transactions', 'U') IS NOT NULL DROP TABLE dbo.cash_drawer_transactions; "
                        + "IF OBJECT_ID('dbo.pos_sessions', 'U') IS NOT NULL DROP TABLE dbo.pos_sessions; "
                        + "IF OBJECT_ID('dbo.employee_shifts', 'U') IS NOT NULL DROP TABLE dbo.employee_shifts; "
                        + "IF OBJECT_ID('dbo.work_shifts', 'U') IS NOT NULL DROP TABLE dbo.work_shifts; "
                        + "IF OBJECT_ID('dbo.attendance_records', 'U') IS NOT NULL DROP TABLE dbo.attendance_records; "
                        + "IF OBJECT_ID('dbo.expenses', 'U') IS NOT NULL DROP TABLE dbo.expenses; "
                        + "IF OBJECT_ID('dbo.expense_categories', 'U') IS NOT NULL DROP TABLE dbo.expense_categories; "
                        + "IF OBJECT_ID('dbo.daily_sales_summaries', 'U') IS NOT NULL DROP TABLE dbo.daily_sales_summaries; "
                        + "IF OBJECT_ID('dbo.system_settings', 'U') IS NOT NULL DROP TABLE dbo.system_settings; "
                        + "IF OBJECT_ID('dbo.scheduled_jobs', 'U') IS NOT NULL DROP TABLE dbo.scheduled_jobs;");
            } catch (Exception ignored) {
            }
        }
    }
}
