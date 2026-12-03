-- ============================================================================
-- DUNA_Patch_Fix_Doc_Bugs.sql
-- Script cap nhat & lam sach CSDL theo cac bao cao loi trong thu muc doc/
-- Chay an toan nhieu lan (Idempotent) tren SQL Server DUNA_MensWear
-- ============================================================================
USE DUNA_MensWear;
GO

-- 1. Bo sung cot xac thuc SĐT cho bang users (UC071)
IF COL_LENGTH('dbo.users', 'is_phone_verified') IS NULL
BEGIN
    ALTER TABLE dbo.users
        ADD is_phone_verified BIT NOT NULL CONSTRAINT DF_users_phone_verified DEFAULT 0;
END
GO

-- 2. Bo sung bang/cot bo tro theo doi so lan xem / danh gia FAQ neu can (UC support/FAQ)
IF COL_LENGTH('dbo.faqs', 'view_count') IS NULL AND OBJECT_ID('dbo.faqs', 'U') IS NOT NULL
BEGIN
    ALTER TABLE dbo.faqs ADD view_count INT NOT NULL CONSTRAINT DF_faqs_view_count DEFAULT 0;
END
GO
IF COL_LENGTH('dbo.faqs', 'helpful_count') IS NULL AND OBJECT_ID('dbo.faqs', 'U') IS NOT NULL
BEGIN
    ALTER TABLE dbo.faqs ADD helpful_count INT NOT NULL CONSTRAINT DF_faqs_helpful_count DEFAULT 0;
END
GO

-- 3. Lam sach cac ban ghi bi loi font / mojibake trong occasions, body_shapes, outfits, color_matching_rules, colors
UPDATE dbo.occasions SET occasion_name = N'Đi làm Công sở hàng ngày', description = N'Thanh lịch, gọn gàng phù hợp môi trường văn phòng' WHERE occasion_code = 'OFFICE_WORK';
UPDATE dbo.occasions SET occasion_name = N'Dự tiệc & Sự kiện trang trọng', description = N'Lịch lãm với Blazer và quần âu cao cấp' WHERE occasion_code = 'GALA_PARTY';
UPDATE dbo.occasions SET occasion_name = N'Dạo phố & Cà phê cuối tuần', description = N'Trẻ trung, năng động với Polo hoặc Linen' WHERE occasion_code = 'WEEKEND_CAFE';
UPDATE dbo.occasions SET occasion_name = N'Gặp gỡ Đối tác & Thuyết trình', description = N'Chuyên nghiệp, tạo thiện cảm tin cậy' WHERE occasion_code = 'BUSINESS_MEETING';
UPDATE dbo.occasions SET occasion_name = N'Thể thao & Vận động nhẹ', description = N'Co giãn thoáng khí, thấm hút mồ hôi tốt' WHERE occasion_code = 'SPORT_ACTIVE';

UPDATE dbo.body_shapes SET shape_name = N'Thân hình Chữ Nhật (Cân đối)', description = N'Tỷ lệ vai, ngực và hông tương đối cân bằng.', styling_tip = N'Phù hợp hầu hết dáng Regular Fit và Slim Fit' WHERE shape_code = 'RECTANGLE';
UPDATE dbo.body_shapes SET shape_name = N'Thân hình Tam Giác Ngược (Vai rộng)', description = N'Phần vai và ngực nở rộng hơn so với vòng eo.', styling_tip = N'Ưu tiên áo Polo cổ đứng, quần âu dáng suông cân tỷ lệ' WHERE shape_code = 'INVERTED_TRIANGLE';
UPDATE dbo.body_shapes SET shape_name = N'Thân hình Đầy Đặn (Oval)', description = N'Vòng bụng lớn hơn vai và hông.', styling_tip = N'Chọn tông màu tối gọn dáng, sơ mi Regular Fit chất thoáng' WHERE shape_code = 'OVAL';
UPDATE dbo.body_shapes SET shape_name = N'Thân hình Hình Thang (Thể thao)', description = N'Vai hơi rộng, eo gọn, cơ bắp cân đối.', styling_tip = N'Mặc đẹp mọi kiểu Blazer 2 khuy và áo sơ mi Slim Fit' WHERE shape_code = 'TRAPEZOID';

-- Xoa sach cac dong mau loi mojibake neu con sot
DELETE FROM dbo.colors WHERE color_name LIKE N'%Ã%' OR color_name LIKE N'%?%';
GO

-- 4. Dam bao co it nhat 1 don hang UNPAID & 1 giao dich PENDING de kiem thu luong thanh toan (UC127-UC140)
IF NOT EXISTS (SELECT 1 FROM dbo.orders WHERE payment_status = 'UNPAID' AND status <> 'CANCELLED')
BEGIN
    DECLARE @custId INT = (SELECT TOP 1 customer_id FROM dbo.customers ORDER BY customer_id ASC);
    DECLARE @userId INT = (SELECT TOP 1 user_id FROM dbo.customers WHERE customer_id = @custId);
    IF @custId IS NOT NULL AND @userId IS NOT NULL
    BEGIN
        INSERT INTO dbo.orders (order_code, customer_id, user_id, store_id, channel, status, payment_status,
                                receiver_name, receiver_phone, shipping_address, subtotal, discount_amount, shipping_fee, tax_amount, total_amount, note)
        VALUES ('DN-WAIT-001', @custId, @userId, 1, 'POS', 'PENDING', 'UNPAID',
                N'Khách chờ thanh toán POS', '0912345678', N'Mua tại quầy DUNA', 700000, 0, 0, 56000, 756000, N'Đơn mẫu chờ thu tiền tại quầy');

        DECLARE @newOrderId BIGINT = SCOPE_IDENTITY();
        DECLARE @varId INT = (SELECT TOP 1 variant_id FROM dbo.product_variants WHERE is_active = 1 ORDER BY variant_id ASC);
        IF @varId IS NOT NULL
        BEGIN
            INSERT INTO dbo.order_items (order_id, variant_id, product_name, sku, quantity, unit_price, discount_amount, line_total)
            SELECT @newOrderId, pv.variant_id, p.product_name, pv.sku, 2, 350000, 0, 700000
            FROM dbo.product_variants pv JOIN dbo.products p ON pv.product_id = p.product_id
            WHERE pv.variant_id = @varId;
        END

        DECLARE @qrMethodId INT = (SELECT TOP 1 method_id FROM dbo.payment_methods WHERE method_code = 'VIETQR');
        IF @qrMethodId IS NULL SET @qrMethodId = (SELECT TOP 1 method_id FROM dbo.payment_methods ORDER BY method_id ASC);
        IF @qrMethodId IS NOT NULL
        BEGIN
            INSERT INTO dbo.payments (order_id, method_id, transaction_ref, amount, status, paid_at)
            VALUES (@newOrderId, @qrMethodId, 'QR-WAIT-001', 756000, 'PENDING', NULL);
        END
    END
END
GO
