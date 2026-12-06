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

                // 3. Lam sach toan bo cac chuoi bi loi '?' hoac mojibake trong CSDL
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Đi làm Công sở hàng ngày', description = N'Thanh lịch, gọn gàng phù hợp môi trường văn phòng' WHERE occasion_code = 'OFFICE_WORK'");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Dự tiệc & Sự kiện trang trọng', description = N'Lịch lãm với Blazer và quần âu cao cấp' WHERE occasion_code = 'GALA_PARTY'");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Dạo phố & Cà phê cuối tuần', description = N'Trẻ trung, năng động với Polo hoặc Linen' WHERE occasion_code = 'WEEKEND_CAFE'");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Gặp gỡ Đối tác & Thuyết trình', description = N'Chuyên nghiệp, tạo thiện cảm tin cậy' WHERE occasion_code = 'BUSINESS_MEETING'");
                st.execute("UPDATE dbo.occasions SET occasion_name = N'Thể thao & Vận động nhẹ', description = N'Co giãn thoáng khí, thấm hút mồ hôi tốt' WHERE occasion_code = 'SPORT_ACTIVE'");

                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Chữ Nhật (Cân đối)', description = N'Tỷ lệ vai, ngực và hông tương đối cân bằng.', styling_tip = N'Phù hợp hầu hết dáng Regular Fit và Slim Fit' WHERE shape_code = 'RECTANGLE'");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Tam Giác Ngược (Vai rộng)', description = N'Phần vai và ngực nở rộng hơn so với vòng eo.', styling_tip = N'Ưu tiên áo Polo cổ đứng, quần âu dáng suông cân tỷ lệ' WHERE shape_code = 'INVERTED_TRIANGLE'");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Đầy Đặn (Oval)', description = N'Vòng bụng lớn hơn vai và hông.', styling_tip = N'Chọn tông màu tối gọn dáng, sơ mi Regular Fit chất thoáng' WHERE shape_code = 'OVAL'");
                st.execute("UPDATE dbo.body_shapes SET shape_name = N'Thân hình Hình Thang (Thể thao)', description = N'Vai hơi rộng, eo gọn, cơ bắp cân đối.', styling_tip = N'Mặc đẹp mọi kiểu Blazer 2 khuy và áo sơ mi Slim Fit' WHERE shape_code = 'TRAPEZOID'");

                st.execute("UPDATE dbo.outfits SET outfit_name = N'Lịch Lãm Công Sở Oxford & Quần Âu', description = N'Set đồ tiêu chuẩn cho dân văn phòng nam DUNA' WHERE outfit_code = 'OUTFIT-001' AND (outfit_name COLLATE Latin1_General_BIN LIKE N'%Ã%' OR outfit_name COLLATE Latin1_General_BIN LIKE N'%á»%')");
                st.execute("UPDATE dbo.outfits SET outfit_name = N'Quý Ông Dự Tiệc Blazer Navy', description = N'Phối Blazer 2 khuy với sơ mi trắng tinh tế' WHERE outfit_code = 'OUTFIT-002' AND (outfit_name COLLATE Latin1_General_BIN LIKE N'%Ã%' OR outfit_name COLLATE Latin1_General_BIN LIKE N'%á»%')");
                st.execute("UPDATE dbo.outfits SET outfit_name = N'Cuối Tuần Trẻ Trung Polo Pima & Khaki', description = N'Thoải mái dạo phố, hẹn hò mà vẫn chỉn chu' WHERE outfit_code = 'OUTFIT-003' AND (outfit_name COLLATE Latin1_General_BIN LIKE N'%Ã%' OR outfit_name COLLATE Latin1_General_BIN LIKE N'%áº%')");
                st.execute("UPDATE dbo.outfits SET outfit_name = N'Doanh Nhân Gặp Đối Tác Đen Tuyền', description = N'Phong thái đĩnh đạc, sang trọng tầm trung chuẩn mực' WHERE outfit_code = 'OUTFIT-004' AND (outfit_name COLLATE Latin1_General_BIN LIKE N'%Ã%' OR outfit_name COLLATE Latin1_General_BIN LIKE N'%Ä%')");

                st.execute("UPDATE dbo.color_matching_rules SET style_note = N'Trắng phối Đen là bộ đôi kinh điển, hợp mọi dáng người' WHERE rule_id = 1 AND style_note COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.color_matching_rules SET style_note = N'Trắng phối Xanh Navy tạo vẻ thanh lịch công sở' WHERE rule_id = 2 AND style_note COLLATE Latin1_General_BIN LIKE N'%áº%'");
                st.execute("UPDATE dbo.color_matching_rules SET style_note = N'Xanh Navy kết hợp Xám ghi mang lại nét hiện đại tinh tế' WHERE rule_id = 3 AND style_note COLLATE Latin1_General_BIN LIKE N'%áº%'");
                st.execute("UPDATE dbo.color_matching_rules SET style_note = N'Xám tro phối Đen dễ mặc hàng ngày, tôn da nam giới' WHERE rule_id = 4 AND style_note COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.color_matching_rules SET style_note = N'Trắng phối Be/Kaki nhẹ nhàng, phù hợp đi chơi và gặp gỡ' WHERE rule_id = 5 AND style_note COLLATE Latin1_General_BIN LIKE N'%áº%'");

                st.execute("UPDATE dbo.blog_posts SET title = N'Bí quyết chọn áo sơ mi Oxford tôn dáng nam giới', summary = N'Hướng dẫn chọn form dáng và chất liệu thoáng mát', content = N'Chi tiết cách chọn áo sơ mi DUNA phù hợp vóc dáng và hoàn cảnh công sở.' WHERE post_id = 1 AND title COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.blog_posts SET title = N'Cách phối màu quần âu & áo polo công sở thanh lịch', summary = N'Các cặp màu Navy, Trắng, Xám ghi dễ ứng dụng', content = N'Nguyên tắc tương phản nhẹ giúp quý ông mặc đẹp mỗi ngày.' WHERE post_id = 2 AND title COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.blog_posts SET title = N'Bảo quản quần áo cotton & linen bền màu', summary = N'Mẹo giặt ủi giữ form dáng lâu dài', content = N'Giặt nước lạnh, lộn trái và phơi râm để bảo vệ sợi vải tự nhiên.' WHERE post_id = 3 AND title COLLATE Latin1_General_BIN LIKE N'%áº%'");

                st.execute("UPDATE dbo.vouchers SET voucher_name = N'Giảm 50K đơn từ 500K' WHERE voucher_code = 'DUNA50K' AND (voucher_name COLLATE Latin1_General_BIN LIKE N'%Ä%' OR voucher_name COLLATE Latin1_General_BIN LIKE N'%áº%')");
                st.execute("UPDATE dbo.vouchers SET voucher_name = N'Ưu đãi thành viên VIP 15%' WHERE voucher_code = 'DUNAVIP15' AND (voucher_name COLLATE Latin1_General_BIN LIKE N'%Æ%' OR voucher_name COLLATE Latin1_General_BIN LIKE N'%Ã%')");

                st.execute("UPDATE dbo.return_requests SET reason = N'Khách muốn đổi sang size L rộng hơn' WHERE return_code = 'RET-202611-01' AND reason COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.return_requests SET reason = N'Áo bị lỗi chỉ vai nhẹ khi nhận hàng' WHERE return_code = 'RET-202611-02' AND reason COLLATE Latin1_General_BIN LIKE N'%Ã%'");
                st.execute("UPDATE dbo.return_request_items SET condition_note = N'Còn nguyên tem mác DUNA' WHERE return_item_id = 1 AND condition_note COLLATE Latin1_General_BIN LIKE N'%Ã%'");

                st.execute("UPDATE dbo.payment_methods SET method_name = N'Tiền mặt tại quầy POS' WHERE method_code = 'CASH' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");
                st.execute("UPDATE dbo.payment_methods SET method_name = N'Chuyển khoản VietQR Napas 247' WHERE method_code = 'VIETQR' AND method_name COLLATE Latin1_General_BIN LIKE N'%á»%'");
                st.execute("UPDATE dbo.payment_methods SET method_name = N'Thẻ tín dụng / POS' WHERE method_code = 'CREDIT_CARD' AND method_name COLLATE Latin1_General_BIN LIKE N'%áº%'");

                st.execute("UPDATE dbo.shipping_zones SET zone_name = N'Ngoại thành', description = N'Các tỉnh thành toàn quốc ngoài Hà Nội & TP.HCM' WHERE zone_id = 2 AND zone_name COLLATE Latin1_General_BIN LIKE N'%Ã%'");

                st.execute("UPDATE dbo.outfit_items SET item_role = CASE outfit_item_id "
                        + "WHEN 1 THEN N'Áo chính' WHEN 2 THEN N'Quần' WHEN 3 THEN N'Áo trong' "
                        + "WHEN 4 THEN N'Quần âu' WHEN 5 THEN N'Áo polo' WHEN 6 THEN N'Quần khaki' "
                        + "WHEN 7 THEN N'Áo sơ mi' ELSE item_role END "
                        + "WHERE item_role COLLATE Latin1_General_BIN LIKE N'%Ã%' OR item_role COLLATE Latin1_General_BIN LIKE N'%áº%'");
                st.execute("UPDATE dbo.user_saved_outfits SET outfit_name = N'Set đồ đi làm thứ Hai' WHERE saved_outfit_id = 1 AND outfit_name COLLATE Latin1_General_BIN LIKE N'%Ä%'");
                st.execute("UPDATE dbo.user_saved_outfits SET outfit_name = N'Set cà phê cuối tuần' WHERE saved_outfit_id = 2 AND outfit_name COLLATE Latin1_General_BIN LIKE N'%Ã%'");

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
