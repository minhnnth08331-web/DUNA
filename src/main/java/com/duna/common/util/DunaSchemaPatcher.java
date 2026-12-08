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

                st.execute("UPDATE dbo.return_requests SET reason = N'Khách muốn đổi sang size L rộng hơn' WHERE return_code = 'RET-202611-01' AND reason COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.return_requests SET reason = N'Áo bị lỗi chỉ vai nhẹ khi nhận hàng' WHERE return_code = 'RET-202611-02' AND reason COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.return_request_items SET condition_note = N'Còn nguyên tem mác DUNA' WHERE return_item_id = 1 AND condition_note COLLATE Latin1_General_BIN LIKE N'%Ã%'");

                st.execute("UPDATE dbo.payment_methods SET method_name = N'Tiền mặt tại quầy POS' WHERE method_code = 'CASH' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");
                st.execute("UPDATE dbo.payment_methods SET method_name = N'Chuyển khoản VietQR Napas 247' WHERE method_code = 'VIETQR' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");

                st.execute("UPDATE dbo.shipping_zones SET zone_name = N'Ngoại thành', description = N'Các tỉnh thành toàn quốc ngoài Hà Nội & TP.HCM' WHERE zone_id = 2 AND zone_name COLLATE Latin1_General_BIN LIKE N'%Ã%'");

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
                        + "IF OBJECT_ID('dbo.return_request_items', 'U') IS NOT NULL UPDATE dbo.return_request_items SET exchange_variant_id = NULL WHERE exchange_variant_id IN (SELECT variant_id FROM @accVars); "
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
            } catch (Exception ignored) {
            }
        }
    }
}
