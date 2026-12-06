package com.duna.tv2_nguyen_duc_anh.dao;

import com.duna.common.util.BaseDAO;

import java.util.List;
import java.util.Map;

/**
 * DAO phan he M04 - Ton kho, Giu cho & Nhat ky xuat nhap ton (UC076 - UC081).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class InventoryDAO extends BaseDAO {

    // UC076 / UC052: Xem ton kho theo tung bien the size mau va tung kho (co bo loc)
    public List<Map<String, Object>> uc076_listVariantInventories(int warehouseId) {
        return listVariantInventoriesFiltered(warehouseId, 0, "");
    }

    public List<Map<String, Object>> listVariantInventoriesFiltered(int warehouseId, int productId, String keyword) {
        String kw = keyword == null ? "" : keyword.trim();
        String pat = likePattern(kw);
        String sql = "SELECT TOP 300 inv.inventory_id, inv.variant_id, inv.warehouse_id, w.warehouse_name, "
                + "p.product_id, p.product_code, p.product_name, CAST(p.cost_price AS BIGINT) AS cost_price, "
                + "c.color_name, s.size_code, pv.sku, ISNULL(pv.barcode, '') AS barcode, "
                + "inv.stock_quantity, inv.reserved_quantity, "
                + "(inv.stock_quantity - inv.reserved_quantity) AS available_qty, inv.low_stock_threshold, "
                + "ISNULL(inv.lot_code, '') AS lot_code, "
                + "ISNULL(NULLIF(inv.lot_code, ''), '-') AS active_lots "
                + "FROM inventories inv JOIN warehouses w ON inv.warehouse_id = w.warehouse_id "
                + "JOIN product_variants pv ON inv.variant_id = pv.variant_id "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "WHERE (? <= 0 OR inv.warehouse_id = ?) AND (? <= 0 OR p.product_id = ?) "
                + "AND (? = '' OR pv.sku LIKE ? OR ISNULL(pv.barcode, '') LIKE ? OR p.product_name LIKE ? OR p.product_code LIKE ?) "
                + "ORDER BY inv.inventory_id DESC";
        List<Map<String, Object>> rows = queryRows(sql, warehouseId, warehouseId, productId, productId, kw, pat, pat, pat, pat);
        if (!rows.isEmpty()) {
            List<Map<String, Object>> lotRows = queryRows(
                    "SELECT gri.variant_id, gr.warehouse_id, ISNULL(gri.lot_code, '') AS lot_code, ISNULL(gri.remaining_qty, 0) AS remaining_qty "
                            + "FROM goods_receipt_items gri JOIN goods_receipts gr ON gri.receipt_id = gr.receipt_id "
                            + "WHERE ISNULL(gri.remaining_qty, 0) > 0 ORDER BY gri.receipt_item_id ASC");
            java.util.Map<String, StringBuilder> lotsByKey = new java.util.HashMap<>();
            for (Map<String, Object> lr : lotRows) {
                String k = lr.get("variant_id") + "_" + lr.get("warehouse_id");
                StringBuilder sb = lotsByKey.computeIfAbsent(k, x -> new StringBuilder());
                if (sb.length() > 0) sb.append(", ");
                sb.append(lr.get("lot_code")).append(" (").append(lr.get("remaining_qty")).append(")");
            }
            for (Map<String, Object> r : rows) {
                String k = r.get("variant_id") + "_" + r.get("warehouse_id");
                StringBuilder sb = lotsByKey.get(k);
                if (sb != null && sb.length() > 0) {
                    r.put("active_lots", sb.toString());
                }
            }
        }
        return rows;
    }

    // UC077: Tra cuu ton kho theo SKU hoac ma vach
    public List<Map<String, Object>> uc077_findInventoryBySkuOrBarcode(String query) {
        return listVariantInventoriesFiltered(0, 0, query);
    }

    // UC078 / UC053: Canh bao ton kho duoi nguong an toan
    public List<Map<String, Object>> uc078_listLowStockAlerts() {
        String sql = "SELECT inv.inventory_id, inv.variant_id, inv.warehouse_id, p.product_code, p.product_name, "
                + "c.color_name, s.size_code, pv.sku, w.warehouse_name, "
                + "inv.stock_quantity, inv.reserved_quantity, inv.low_stock_threshold "
                + "FROM inventories inv JOIN product_variants pv ON inv.variant_id = pv.variant_id "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "JOIN colors c ON pv.color_id = c.color_id "
                + "JOIN sizes s ON pv.size_id = s.size_id "
                + "JOIN warehouses w ON inv.warehouse_id = w.warehouse_id "
                + "WHERE inv.stock_quantity <= inv.low_stock_threshold ORDER BY inv.stock_quantity ASC";
        return queryRows(sql);
    }

    // Helper / UC054: Cap nhat nguong canh bao het hang cho bien the
    public int helper_updateLowStockThreshold(int variantId, int warehouseId, int threshold) {
        return executeUpdate(
                "UPDATE inventories SET low_stock_threshold = ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                Math.max(0, threshold), variantId, warehouseId);
    }

    // UC055: Nhap kho bo sung so luong bien the kem ma lo (Lot/Batch) & ghi nhat ky RESTOCK
    public int restockInventory(int variantId, int warehouseId, int addQty, String reason, int userId) {
        return restockInventory(variantId, warehouseId, addQty, "", reason, userId);
    }

    public int restockInventory(int variantId, int warehouseId, int addQty, String lotCode, String reason, int userId) {
        if (addQty <= 0) return 0;
        String cleanLot = (lotCode == null || lotCode.trim().isEmpty())
                ? ("LOT-" + java.time.LocalDate.now().format(java.time.format.DateTimeFormatter.ofPattern("yyMMdd"))
                + "-V" + variantId + "-" + (System.currentTimeMillis() % 1000))
                : lotCode.trim().toUpperCase().replaceAll("[^A-Z0-9_-]", "");
        if (cleanLot.isEmpty()) {
            cleanLot = "LOT-" + System.currentTimeMillis();
        }
        String safeReason = (reason == null || reason.trim().isEmpty()) ? "Nhập bổ sung kho" : reason.trim();
        int updated = executeUpdate(
                "UPDATE inventories SET stock_quantity = stock_quantity + ?, lot_code = ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?",
                addQty, cleanLot, variantId, warehouseId);
        if (updated == 0) {
            updated = executeUpdate(
                    "INSERT INTO inventories (variant_id, warehouse_id, stock_quantity, lot_code) VALUES (?, ?, ?, ?)",
                    variantId, warehouseId, addQty, cleanLot);
        }
        if (updated > 0) {
            String rcCode = "GR" + (System.currentTimeMillis() % 100000000L) + "V" + variantId;
            if (rcCode.length() > 20) {
                rcCode = rcCode.substring(0, 20);
            }
            long receiptId = executeInsertGetId(
                    "INSERT INTO goods_receipts (receipt_code, po_id, warehouse_id, received_by, note) VALUES (?, NULL, ?, ?, ?)",
                    rcCode, warehouseId, userId > 0 ? userId : null, safeReason);
            if (receiptId > 0) {
                executeUpdate(
                        "INSERT INTO goods_receipt_items (receipt_id, variant_id, quantity, remaining_qty, unit_cost, lot_code) "
                                + "VALUES (?, ?, ?, ?, ISNULL((SELECT TOP 1 p.cost_price FROM product_variants pv JOIN products p ON pv.product_id = p.product_id WHERE pv.variant_id = ?), 0), ?)",
                        receiptId, variantId, addQty, addQty, variantId, cleanLot);
            }
            executeUpdate(
                    "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reference_type, reference_id, lot_code, reason, created_by) "
                            + "VALUES (?, ?, 'RESTOCK', ?, 'GOODS_RECEIPT', ?, ?, ?, ?)",
                    variantId, warehouseId, addQty, receiptId > 0 ? receiptId : null, cleanLot, safeReason + " [Lô: " + cleanLot + "]", userId > 0 ? userId : null);
        }
        return updated;
    }

    // UC056: Xuat kho dieu chuyen hang mau / thanh ly hang loi (DAMAGE / TRANSFER_OUT)
    public int exportInventorySampleOrDamage(int variantId, int warehouseId, int qty, String changeType, String reason, int userId) {
        if (qty <= 0) return 0;
        String safeType = "TRANSFER_OUT".equalsIgnoreCase(changeType) ? "TRANSFER_OUT" : "DAMAGE";
        int updated = executeUpdate(
                "UPDATE inventories SET stock_quantity = stock_quantity - ?, updated_at = GETDATE() "
                        + "WHERE variant_id = ? AND warehouse_id = ? AND (stock_quantity - reserved_quantity) >= ?",
                qty, variantId, warehouseId, qty);
        if (updated > 0) {
            executeUpdate(
                    "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reason, created_by) "
                            + "VALUES (?, ?, ?, ?, ?, ?)",
                    variantId, warehouseId, safeType, -qty, (reason == null || reason.trim().isEmpty()) ? "Xuất kho hàng mẫu / hàng lỗi" : reason.trim(), userId);
        }
        return updated;
    }

    // UC079 / UC057: Giu cho ton kho khi khach dat hang online
    public int uc079_reserveStock(int variantId, int warehouseId, int qty) {
        if (qty <= 0) return 0;
        String sql = "UPDATE inventories SET reserved_quantity = reserved_quantity + ?, updated_at = GETDATE() "
                + "WHERE variant_id = ? AND warehouse_id = ? AND (stock_quantity - reserved_quantity) >= ?";
        return executeUpdate(sql, qty, variantId, warehouseId, qty);
    }

    // Helper / UC058: Giai phong so luong giu cho khi don hang bi huy
    public int helper_releaseReservedStock(int variantId, int warehouseId, int qty) {
        if (qty <= 0) return 0;
        String sql = "UPDATE inventories SET reserved_quantity = CASE WHEN reserved_quantity >= ? THEN reserved_quantity - ? ELSE 0 END, "
                + "updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ?";
        return executeUpdate(sql, qty, qty, variantId, warehouseId);
    }

    // UC080 / UC060 / UC061: Xem & loc nhat ky xuat nhap ton kho chi tiet
    public List<Map<String, Object>> uc080_listInventoryLogs(String skuKeyword) {
        return listInventoryLogsFiltered(skuKeyword, "", "", "", 0);
    }

    public List<Map<String, Object>> listInventoryLogsFiltered(String skuKeyword, String changeType, String fromDate, String toDate, int variantId) {
        String kw = skuKeyword == null ? "" : skuKeyword.trim();
        String ct = changeType == null ? "" : changeType.trim().toUpperCase();
        String fd = (fromDate == null || fromDate.trim().isEmpty()) ? "" : fromDate.trim();
        String td = (toDate == null || toDate.trim().isEmpty()) ? "" : toDate.trim() + " 23:59:59";
        String sql = "SELECT TOP 200 l.log_id, l.variant_id, pv.sku, p.product_name, w.warehouse_name, l.change_type, l.quantity_changed, "
                + "ISNULL(l.lot_code, '') AS lot_code, l.reason, ISNULL(u.full_name, N'Hệ thống') AS full_name, CONVERT(VARCHAR(19), l.created_at, 120) AS created_at "
                + "FROM inventory_logs l JOIN product_variants pv ON l.variant_id = pv.variant_id "
                + "JOIN products p ON pv.product_id = p.product_id "
                + "LEFT JOIN warehouses w ON l.warehouse_id = w.warehouse_id "
                + "LEFT JOIN users u ON l.created_by = u.user_id "
                + "WHERE (? <= 0 OR l.variant_id = ?) "
                + "AND (? = '' OR pv.sku LIKE ? OR p.product_name LIKE ?) "
                + "AND (? = '' OR l.change_type = ?) "
                + "AND (? = '' OR l.created_at >= ?) "
                + "AND (? = '' OR l.created_at <= ?) "
                + "ORDER BY l.log_id DESC";
        String pat = likePattern(kw);
        return queryRows(sql, variantId, variantId, kw, pat, pat, ct, ct, fd, fd, td, td);
    }

    // Helper: Loc nhat ky ton kho theo loai thay doi va khoang ngay
    public List<Map<String, Object>> helper_filterLogsByTypeAndDate(String changeType, String fromDate, String toDate) {
        return listInventoryLogsFiltered("", changeType, fromDate, toDate, 0);
    }

    // UC081 / UC059: Dieu chinh ton kho thu cong (tinh delta tu dong) kem ly do va ghi nhat ky
    public int uc081_adjustStockManually(int variantId, int warehouseId, int newQty, int delta, String reason, int userId) {
        if (newQty < 0) return 0;
        Integer curQty = queryOne("SELECT stock_quantity FROM inventories WHERE variant_id = ? AND warehouse_id = ?",
                rs -> rs.getInt(1), variantId, warehouseId);
        int realDelta = curQty != null ? (newQty - curQty) : delta;
        int updated = executeUpdate(
                "UPDATE inventories SET stock_quantity = ?, updated_at = GETDATE() WHERE variant_id = ? AND warehouse_id = ? AND ? >= reserved_quantity",
                newQty, variantId, warehouseId, newQty);
        if (updated > 0) {
            executeUpdate(
                    "INSERT INTO inventory_logs (variant_id, warehouse_id, change_type, quantity_changed, reason, created_by) "
                            + "VALUES (?, ?, 'ADJUSTMENT', ?, ?, ?)",
                    variantId, warehouseId, realDelta, (reason == null || reason.trim().isEmpty()) ? "Kiểm kê điều chỉnh tồn thực tế" : reason.trim(), userId);
        }
        return updated;
    }

    // UC062: Dong bo & tong hop ton kho san pham cha tu cac bien the
    public List<Map<String, Object>> listParentProductStockSummary() {
        String sql = "SELECT p.product_id, p.product_code, p.product_name, COUNT(DISTINCT pv.variant_id) AS variant_count, "
                + "ISNULL(SUM(inv.stock_quantity), 0) AS total_stock, "
                + "ISNULL(SUM(inv.reserved_quantity), 0) AS total_reserved, "
                + "ISNULL(SUM(inv.stock_quantity - inv.reserved_quantity), 0) AS total_available "
                + "FROM products p LEFT JOIN product_variants pv ON p.product_id = pv.product_id "
                + "LEFT JOIN inventories inv ON pv.variant_id = inv.variant_id "
                + "GROUP BY p.product_id, p.product_code, p.product_name ORDER BY p.product_id DESC";
        return queryRows(sql);
    }

    public int syncParentProductStock(int productId) {
        String sql = productId > 0
                ? "UPDATE inv SET inv.updated_at = GETDATE() FROM inventories inv JOIN product_variants pv ON inv.variant_id = pv.variant_id WHERE pv.product_id = ?"
                : "UPDATE inventories SET updated_at = GETDATE()";
        int updated = productId > 0 ? executeUpdate(sql, productId) : executeUpdate(sql);
        if (productId > 0) {
            executeUpdate("UPDATE products SET updated_at = GETDATE() WHERE product_id = ?", productId);
        } else {
            executeUpdate("UPDATE products SET updated_at = GETDATE()");
        }
        return updated;
    }
}
