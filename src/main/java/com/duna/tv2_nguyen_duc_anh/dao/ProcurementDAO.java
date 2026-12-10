package com.duna.tv2_nguyen_duc_anh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M04 - Nha cung cap, Don nhap PO, Phieu nhap, Dieu chuyen & Kiem ke (UC082 - UC093).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class ProcurementDAO extends BaseDAO {

    // UC082: Xem danh sach nha cung cap va xuong may
    /**
     * Lấy danh sách xưởng may / nhà cung cấp đang hợp tác theo từ khóa tìm kiếm.
     */
    public List<Map<String, Object>> uc082_listSuppliers(String keyword) {
        String sql = "SELECT supplier_id, supplier_code, supplier_name, contact_person, phone, email, payment_terms, is_active "
                + "FROM suppliers WHERE supplier_name LIKE ? OR supplier_code LIKE ? ORDER BY supplier_name";
        String pat = likePattern(keyword);
        return queryRows(sql, pat, pat);
    }

    // UC083: Them moi nha cung cap kem ma so thue
    public int uc083_createSupplier(String code, String name, String contact, String phone, String email,
                                    String address, String taxCode, String paymentTerms) {
        String sql = "IF NOT EXISTS (SELECT 1 FROM suppliers WHERE supplier_code = ?) "
                + "INSERT INTO suppliers (supplier_code, supplier_name, contact_person, phone, email, address, tax_code, payment_terms) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        return executeUpdate(sql, code, code, name, contact, phone, email, address, taxCode, paymentTerms);
    }

    // UC084: Cap nhat thong tin lien he va dieu khoan thanh toan nha cung cap
    public int uc084_updateSupplier(int supplierId, String phone, String paymentTerms) {
        return executeUpdate("UPDATE suppliers SET phone = ?, payment_terms = ?, updated_at = GETDATE() WHERE supplier_id = ?",
                phone, paymentTerms, supplierId);
    }

    // Helper: Ngung hop tac nha cung cap neu khong co PO dang mo
    public int helper_deactivateSupplierIfIdle(int supplierId) {
        String sql = "UPDATE suppliers SET is_active = 0, updated_at = GETDATE() "
                + "WHERE supplier_id = ? AND NOT EXISTS (SELECT 1 FROM purchase_orders WHERE supplier_id = ? AND status IN ('DRAFT', 'CONFIRMED', 'PARTIAL'))";
        return executeUpdate(sql, supplierId, supplierId);
    }

    // UC085: Tao don dat hang nha cung cap kem chi tiet bien the
    /**
     * Tạo đơn đặt hàng nhập kho (PO) mới trạng thái DRAFT, thêm dòng hàng và tính tổng tiền.
     */
    public long uc085_createPurchaseOrder(String poCode, int supplierId, int warehouseId, String expectedDate,
                                          String note, int userId, int variantId, int qty, double unitCost) {
        long poId = executeInsertGetId(
                "INSERT INTO purchase_orders (po_code, supplier_id, warehouse_id, status, expected_date, note, created_by) "
                        + "VALUES (?, ?, ?, 'DRAFT', ?, ?, ?)",
                poCode, supplierId, warehouseId, expectedDate, note, userId);
        if (poId > 0) {
            executeUpdate("INSERT INTO purchase_order_items (po_id, variant_id, quantity, unit_cost) VALUES (?, ?, ?, ?)",
                    poId, variantId, qty, unitCost);
            executeUpdate("UPDATE purchase_orders SET total_amount = (SELECT SUM(quantity * unit_cost) FROM purchase_order_items WHERE po_id = ?) WHERE po_id = ?",
                    poId, poId);
        }
        return poId;
    }

    // UC086: Xem danh sach don dat hang nha cung cap theo trang thai
    /**
     * Lấy danh sách đơn đặt hàng nhập (PO) kèm tên NCC, kho nhập và thông tin biến thể đầu tiên của đơn.
     */
    public List<Map<String, Object>> uc086_listPurchaseOrders(String status, String poKeyword) {
        String sql = "SELECT po.po_id, po.po_code, po.supplier_id, s.supplier_name, po.warehouse_id, w.warehouse_name, "
                + "po.status, po.total_amount, CONVERT(VARCHAR(10), po.expected_date, 120) AS expected_date, "
                + "ISNULL(po.note, N'') AS note, "
                + "ISNULL(it.variant_id, 0) AS variant_id, ISNULL(it.sku, '') AS sku, "
                + "ISNULL(it.quantity, 0) AS quantity, ISNULL(it.received_quantity, 0) AS received_quantity, "
                + "ISNULL(it.unit_cost, 0) AS unit_cost "
                + "FROM purchase_orders po "
                + "JOIN suppliers s ON po.supplier_id = s.supplier_id "
                + "JOIN warehouses w ON po.warehouse_id = w.warehouse_id "
                + "OUTER APPLY ( "
                + "    SELECT TOP 1 poi.variant_id, pv.sku, poi.quantity, poi.received_quantity, poi.unit_cost "
                + "    FROM purchase_order_items poi "
                + "    JOIN product_variants pv ON poi.variant_id = pv.variant_id "
                + "    WHERE poi.po_id = po.po_id ORDER BY poi.po_item_id ASC "
                + ") it "
                + "WHERE (? = '' OR po.status = ?) AND po.po_code LIKE ? ORDER BY po.po_id DESC";
        String st = status == null ? "" : status.trim();
        return queryRows(sql, st, st, likePattern(poKeyword));
    }

    // UC087: Xac nhan don dat hang gui nha cung cap
    public int uc087_confirmPurchaseOrder(int poId) {
        return executeUpdate("UPDATE purchase_orders SET status = 'CONFIRMED', updated_at = GETDATE() WHERE po_id = ? AND status = 'DRAFT'",
                poId);
    }

    // Helper: Huy don dat hang nha cung cap chua nhan hang
    public int helper_cancelPurchaseOrder(int poId) {
        String sql = "UPDATE purchase_orders SET status = 'CANCELLED', updated_at = GETDATE() "
                + "WHERE po_id = ? AND status IN ('DRAFT', 'CONFIRMED') AND NOT EXISTS (SELECT 1 FROM goods_receipts WHERE po_id = ?)";
        return executeUpdate(sql, poId, poId);
    }

    // UC088: Lap phieu nhap kho theo don dat hang va cong ton kho
    /**
     * Lập phiếu nhập kho (goods_receipts), cộng tồn kho và ghi log RESTOCK khi nhận hàng từ đơn PO.
     */
    public long uc088_createGoodsReceiptAndRestock(String receiptCode, int poId, int warehouseId, int userId,
                                                   int variantId, int qty, double unitCost, String note) {
        long receiptId = executeInsertGetId(
                "INSERT INTO goods_receipts (receipt_code, po_id, warehouse_id, received_by, note) VALUES (?, ?, ?, ?, ?)",
                receiptCode, poId > 0 ? poId : null, warehouseId, userId > 0 ? userId : null, note);
        if (receiptId > 0) {
            executeUpdate(
                    "INSERT INTO goods_receipt_items (receipt_id, variant_id, quantity, unit_cost) VALUES (?, ?, ?, ?)",
                    receiptId, variantId, qty, unitCost);
            int invUpd = executeUpdate(
                    "UPDATE inventories SET stock_quantity = stock_quantity + ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                    qty, variantId, warehouseId);
            if (invUpd == 0) {
                executeUpdate("INSERT INTO inventories (variant_id, warehouse_id, stock_quantity) VALUES (?, ?, ?)",
                        variantId, warehouseId, qty);
            }
            executeUpdate(
                    "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, reason, created_by) "
                            + "VALUES (?, ?, 'RESTOCK', ?, 'GOODS_RECEIPT', ?, ?, ?)",
                    variantId, warehouseId, qty, receiptId, note, userId > 0 ? userId : null);
        }
        return receiptId;
    }

    // UC089: Cap nhat so luong da nhan va trang thai don dat hang
    public int uc089_updatePurchaseOrderReceiptProgress(int poId, int variantId, int receivedQty) {
        executeUpdate("UPDATE purchase_order_items SET received_quantity = received_quantity + ? WHERE po_id = ? AND variant_id = ?",
                receivedQty, poId, variantId);
        String sql = "UPDATE purchase_orders SET status = CASE "
                + "WHEN (SELECT ISNULL(SUM(quantity - received_quantity), 0) FROM purchase_order_items WHERE po_id = ?) <= 0 THEN 'RECEIVED' "
                + "ELSE 'PARTIAL' END, updated_at = GETDATE() WHERE po_id = ?";
        return executeUpdate(sql, poId, poId);
    }

    // UC090: Tao phieu dieu chuyen hang giua cac kho
    public long uc090_createStockTransfer(String code, int fromWh, int toWh, int userId, int variantId, int qty) {
        long transferId = executeInsertGetId(
                "INSERT INTO stock_transfers (transfer_code, from_warehouse_id, to_warehouse_id, created_by) VALUES (?, ?, ?, ?)",
                code, fromWh, toWh, userId);
        if (transferId > 0) {
            executeUpdate("INSERT INTO stock_transfer_items (transfer_id, variant_id, quantity) VALUES (?, ?, ?)",
                    transferId, variantId, qty);
        }
        return transferId;
    }

    // UC091: Hoan tat dieu chuyen kho va cap nhat ton hai kho
    public int uc091_completeStockTransfer(int transferId) {
        List<Map<String, Object>> items = queryRows("SELECT variant_id, quantity FROM stock_transfer_items WHERE transfer_id = ?", transferId);
        Map<String, Object> header = queryFirstRow("SELECT from_warehouse_id, to_warehouse_id FROM stock_transfers WHERE transfer_id = ?", transferId);
        if (header == null) {
            return 0;
        }
        int fromWh = ((Number) header.get("from_warehouse_id")).intValue();
        int toWh = ((Number) header.get("to_warehouse_id")).intValue();
        for (Map<String, Object> it : items) {
            int vId = ((Number) it.get("variant_id")).intValue();
            int qty = ((Number) it.get("quantity")).intValue();
            executeUpdate("UPDATE inventories SET stock_quantity = stock_quantity - ? WHERE variant_id = ? AND warehouse_id = ? AND stock_quantity >= ?",
                    qty, vId, fromWh, qty);
            executeUpdate("UPDATE inventories SET stock_quantity = stock_quantity + ? WHERE variant_id = ? AND warehouse_id = ?",
                    qty, vId, toWh);
            executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'TRANSFER_OUT', ?, 'STOCK_TRANSFER', ?)",
                    vId, fromWh, -qty, transferId);
            executeUpdate("INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id) VALUES (?, ?, 'TRANSFER_IN', ?, 'STOCK_TRANSFER', ?)",
                    vId, toWh, qty, transferId);
        }
        return executeUpdate("UPDATE stock_transfers SET status = 'COMPLETED', completed_at = GETDATE() WHERE transfer_id = ?", transferId);
    }

    /**
     * Lấy danh sách lịch sử các đợt kiểm kê kho (tab UC091) kèm số lượng biến thể và người lập phiếu.
     */
    public List<Map<String, Object>> listStocktakes(String keyword) {
        String kw = keyword == null ? "" : keyword.trim();
        String pat = likePattern(kw);
        String sql = "SELECT st.stocktake_id, st.stocktake_code, st.warehouse_id, w.warehouse_name, st.status, "
                + "ISNULL(u.full_name, N'Hệ thống') AS created_by_name, "
                + "(SELECT COUNT(*) FROM stocktake_items si WHERE si.stocktake_id = st.stocktake_id) AS item_count, "
                + "CONVERT(VARCHAR(19), st.started_at, 120) AS started_at, "
                + "ISNULL(CONVERT(VARCHAR(19), st.completed_at, 120), '') AS completed_at "
                + "FROM stocktakes st "
                + "JOIN warehouses w ON st.warehouse_id = w.warehouse_id "
                + "LEFT JOIN users u ON st.created_by = u.user_id "
                + "WHERE (? = '' OR st.stocktake_code LIKE ? OR w.warehouse_name LIKE ?) "
                + "ORDER BY st.stocktake_id DESC";
        return queryRows(sql, kw, pat, pat);
    }

    // UC092: Mo phieu kiem ke va ghi nhan so luong dem thuc te
    /**
     * Mở phiếu kiểm kê mới và sao chép tồn kho hiện tại vào bảng stocktake_items để đối chiếu.
     */
    public long uc092_createStocktake(String code, int warehouseId, int userId) {
        long stId = executeInsertGetId(
                "INSERT INTO stocktakes (stocktake_code, warehouse_id, created_by) VALUES (?, ?, ?)",
                code, warehouseId, userId);
        if (stId > 0) {
            executeUpdate("INSERT INTO stocktake_items (stocktake_id, variant_id, system_quantity, counted_quantity) "
                    + "SELECT ?, variant_id, stock_quantity, stock_quantity FROM inventories WHERE warehouse_id = ?",
                    stId, warehouseId);
        }
        return stId;
    }

    // UC093: Chot kiem ke, doi chieu chenh lech va dieu chinh ton kho
    public int uc093_completeStocktake(int stocktakeId, int warehouseId) {
        executeUpdate("UPDATE inv SET stock_quantity = si.counted_quantity, updated_at = GETDATE() "
                + "FROM inventories inv JOIN stocktake_items si ON inv.variant_id = si.variant_id "
                + "WHERE si.stocktake_id = ? AND inv.warehouse_id = ?", stocktakeId, warehouseId);
        return executeUpdate("UPDATE stocktakes SET status = 'COMPLETED', completed_at = GETDATE() WHERE stocktake_id = ?", stocktakeId);
    }
}
