package com.duna.tv2_nguyen_duc_anh.service;

import com.duna.tv2_nguyen_duc_anh.dao.InventoryDAO;
import com.duna.tv2_nguyen_duc_anh.dao.PriceWarehouseDAO;
import com.duna.tv2_nguyen_duc_anh.dao.ProcurementDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M03 (Gia) & M04 (Kho, Nhap hang, Dieu chuyen, Kiem ke) (UC072 - UC093).
 * Tac gia: Nguyen Duc Anh - TH08308
 */
public class InventoryProcurementService {
    private final PriceWarehouseDAO priceWarehouseDAO = new PriceWarehouseDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final ProcurementDAO procurementDAO = new ProcurementDAO();

    public List<Map<String, Object>> listPriceHistories(int productId, String kw) {
        return priceWarehouseDAO.uc072_getPriceHistories(productId, kw);
    }

    public List<Map<String, Object>> listWarehouses(String kw) {
        return priceWarehouseDAO.uc073_listWarehousesWithStock(kw);
    }

    public int createWarehouse(String code, String name, String addr, String phone) {
        return priceWarehouseDAO.uc074_createWarehouse(code, name, addr, phone);
    }

    public int updateWarehouse(int id, String addr, boolean active) {
        return priceWarehouseDAO.uc075_updateWarehouse(id, addr, active);
    }

    public List<Map<String, Object>> listInventories(int warehouseId) {
        return inventoryDAO.uc076_listVariantInventories(warehouseId);
    }

    public List<Map<String, Object>> listInventoriesFiltered(int warehouseId, int productId, String keyword) {
        return inventoryDAO.listVariantInventoriesFiltered(warehouseId, productId, keyword);
    }

    public Map<String, Object> getInventorySummaryStats() {
        return inventoryDAO.getInventorySummaryStats();
    }

    public List<Map<String, Object>> searchInventoryBySku(String query) {
        return inventoryDAO.uc077_findInventoryBySkuOrBarcode(query);
    }

    public List<Map<String, Object>> listLowStock() {
        return inventoryDAO.uc078_listLowStockAlerts();
    }

    public int updateThreshold(int variantId, int whId, int threshold) {
        return inventoryDAO.helper_updateLowStockThreshold(variantId, whId, threshold);
    }

    public int restockInventory(int variantId, int whId, int addQty, String reason, int userId) {
        return inventoryDAO.restockInventory(variantId, whId, addQty, reason, userId);
    }

    public int restockInventory(int variantId, int whId, int addQty, String lotCode, String reason, int userId) {
        return inventoryDAO.restockInventory(variantId, whId, addQty, lotCode, reason, userId);
    }

    public int exportSampleOrDamage(int variantId, int whId, int qty, String changeType, String reason, int userId) {
        return inventoryDAO.exportInventorySampleOrDamage(variantId, whId, qty, changeType, reason, userId);
    }

    public int reserveStock(int variantId, int whId, int qty) {
        return inventoryDAO.uc079_reserveStock(variantId, whId, qty);
    }

    public int releaseStock(int variantId, int whId, int qty) {
        return inventoryDAO.helper_releaseReservedStock(variantId, whId, qty);
    }

    public List<Map<String, Object>> listInventoryLogs(String skuKw) {
        return inventoryDAO.uc080_listInventoryLogs(skuKw);
    }

    public List<Map<String, Object>> listInventoryLogsFiltered(String skuKw, String changeType, String fromDate, String toDate, int variantId) {
        return inventoryDAO.listInventoryLogsFiltered(skuKw, changeType, fromDate, toDate, variantId);
    }

    public List<Map<String, Object>> listParentProductStockSummary() {
        return inventoryDAO.listParentProductStockSummary();
    }

    public int syncParentProductStock(int productId) {
        return inventoryDAO.syncParentProductStock(productId);
    }

    public List<Map<String, Object>> filterLogs(String type, String from, String to) {
        return inventoryDAO.helper_filterLogsByTypeAndDate(type, from, to);
    }

    public int adjustStock(int variantId, int whId, int newQty, int delta, String reason, int userId) {
        return inventoryDAO.uc081_adjustStockManually(variantId, whId, newQty, delta, reason, userId);
    }

    public List<Map<String, Object>> listSuppliers(String kw) {
        return procurementDAO.uc082_listSuppliers(kw);
    }

    public int createSupplier(String code, String name, String contact, String phone, String email, String addr, String tax, String terms) {
        return procurementDAO.uc083_createSupplier(code, name, contact, phone, email, addr, tax, terms);
    }

    public int updateSupplier(int id, String phone, String terms) {
        return procurementDAO.uc084_updateSupplier(id, phone, terms);
    }

    public int deactivateSupplier(int id) {
        return procurementDAO.helper_deactivateSupplierIfIdle(id);
    }

    public long createPurchaseOrder(String code, int supId, int whId, String expDate, String note, int userId, int varId, int qty, double cost) {
        return procurementDAO.uc085_createPurchaseOrder(code, supId, whId, expDate, note, userId, varId, qty, cost);
    }

    public List<Map<String, Object>> listPurchaseOrders(String status, String poKw) {
        return procurementDAO.uc086_listPurchaseOrders(status, poKw);
    }

    public int confirmPurchaseOrder(int poId) {
        return procurementDAO.uc087_confirmPurchaseOrder(poId);
    }

    public int cancelPurchaseOrder(int poId) {
        return procurementDAO.helper_cancelPurchaseOrder(poId);
    }

    public long receiveGoodsAndRestock(String code, int poId, int whId, int userId, int varId, int qty, double cost, String note) {
        long rid = procurementDAO.uc088_createGoodsReceiptAndRestock(code, poId, whId, userId, varId, qty, cost, note);
        if (rid > 0) {
            procurementDAO.uc089_updatePurchaseOrderReceiptProgress(poId, varId, qty);
        }
        return rid;
    }

    public long createTransfer(String code, int fromWh, int toWh, int userId, int varId, int qty) {
        return procurementDAO.uc090_createStockTransfer(code, fromWh, toWh, userId, varId, qty);
    }

    public int completeTransfer(int transferId) {
        return procurementDAO.uc091_completeStockTransfer(transferId);
    }

    public List<Map<String, Object>> listStocktakes(String kw) {
        return procurementDAO.listStocktakes(kw);
    }

    public long createStocktake(String code, int whId, int userId) {
        return procurementDAO.uc092_createStocktake(code, whId, userId);
    }

    public int completeStocktake(int stocktakeId, int whId) {
        return procurementDAO.uc093_completeStocktake(stocktakeId, whId);
    }
}
