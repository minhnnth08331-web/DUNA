package com.duna.common.uc;

import com.duna.common.util.PasswordUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.CustomerDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.ProductDAO;
import com.duna.tv1_nguyen_ngoc_minh.dao.UserDAO;
import com.duna.tv1_nguyen_ngoc_minh.service.AuthAccountService;
import com.duna.tv1_nguyen_ngoc_minh.service.CatalogProductService;
import com.duna.tv1_nguyen_ngoc_minh.service.CustomerService;

import javax.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

import static com.duna.common.uc.UcDispatchSupport.*;

/**
 * Dieu phoi day du UC001 - UC071 (Thanh vien 1: Nguyen Ngoc Minh - TH08331).
 */
public final class Tv1UcDispatcher {
    private static final AuthAccountService authSvc = new AuthAccountService();
    private static final CustomerService custSvc = new CustomerService();
    private static final CatalogProductService prodSvc = new CatalogProductService();
    private static final UserDAO userDao = new UserDAO();
    private static final CustomerDAO custDao = new CustomerDAO();
    private static final ProductDAO prodDao = new ProductDAO();

    private Tv1UcDispatcher() {}

    public static List<Map<String, Object>> execute(String uc, HttpServletRequest req) {
        String kw = str(req, "keyword", "");
        int uid = sessionUser(req);
        switch (uc) {
            case "UC001": return authSvc.listRoles(kw);
            case "UC002": return wrapAffected(uc, authSvc.createRole(str(req, "roleCode", "SUPERVISOR"), str(req, "roleName", "Giám sát"), str(req, "description", "Giám sát cửa hàng")), "Đã tạo vai trò mới", "Mã vai trò đã tồn tại");
            case "UC003": return wrapAffected(uc, authSvc.updateRole(numInt(req, "roleId", 3), str(req, "roleName", "Nhân viên bán hàng"), str(req, "description", "Thu ngân & tư vấn")), "Đã cập nhật vai trò", "Không tìm thấy vai trò");
            case "UC004": return authSvc.listPermissions(kw);
            case "UC005": return wrapAffected(uc, authSvc.createPermission(str(req, "permissionCode", "REPORT_EXPORT"), str(req, "permissionName", "Xuất báo cáo"), str(req, "moduleName", "M16")), "Đã thêm quyền mới", "Mã quyền đã tồn tại");
            case "UC006": return wrapAffected(uc, authSvc.grantPermission(numInt(req, "roleId", 2), numInt(req, "permissionId", 1)), "Đã gán quyền cho vai trò", "Quyền đã tồn tại ở vai trò này");
            case "UC007": return wrapAffected(uc, authSvc.revokePermission(numInt(req, "roleId", 2), numInt(req, "permissionId", 1)), "Đã thu hồi quyền", "Không có liên kết quyền cần thu hồi");
            case "UC008": return authSvc.getRoleMatrix(numInt(req, "roleId", 2));
            case "UC009": return wrapScalar(uc, authSvc.hasPermission(numInt(req, "userId", 1), str(req, "permissionCode", "USER_VIEW")), "Kiểm tra phân quyền RBAC");

            case "UC010": return authSvc.listUsers(kw, 0, 30);
            case "UC011": return authSvc.searchUsers(kw);
            case "UC012": return authSvc.filterUsersPaged(str(req, "roleCode", "STAFF"), str(req, "status", "ACTIVE"), kw, 0, 50);
            case "UC013": return wrapAffected(uc, authSvc.registerCustomer(str(req, "email", "khachmoi@duna.vn"), str(req, "phone", "0988777666"), str(req, "password", "Duna123"), str(req, "fullName", "Khách DUNA Mới")), "Đã đăng ký tài khoản & hồ sơ khách hàng", "Email/SĐT đã tồn tại hoặc mật khẩu chưa đủ mạnh");
            case "UC014": return authSvc.listLoginHistories(kw, false);
            case "UC015": return authSvc.listLoginHistories(kw, true);
            case "UC016": return wrapAffected(uc, authSvc.updateProfileAndSync(numInt(req, "userId", 4), str(req, "fullName", "Trần Văn Nam"), str(req, "phone", "0912345678"), str(req, "email", "khach01@gmail.com")), "Đã cập nhật hồ sơ & đồng bộ", "Không tìm thấy tài khoản");
            case "UC017": return wrapAffected(uc, authSvc.changePassword(numInt(req, "userId", 4), str(req, "oldPassword", "Khach123"), str(req, "newPassword", "Khach123")), "Đã đổi mật khẩu", "Mật khẩu cũ sai hoặc mật khẩu mới chưa đạt chuẩn (>=6 ký tự, có chữ & số)");
            case "UC018": {
                String tok = authSvc.createResetToken(str(req, "email", "khach01@gmail.com"));
                return wrapScalar(uc, tok != null ? tok : "Không tìm thấy email", tok != null ? "Đã sinh token đặt lại mật khẩu (30 phút)" : "Email không tồn tại");
            }
            case "UC019": return wrapAffected(uc, authSvc.adminResetPassword(numInt(req, "userId", 4), str(req, "newPassword", "Khach123"), uid), "Đã đặt lại mật khẩu", "Mật khẩu chưa đạt chuẩn hoặc sai ID");
            case "UC020": return wrapAffected(uc, authSvc.toggleUserStatus(numInt(req, "userId", 4)), "Đã đảo trạng thái khóa/mở (đồng bộ 2 chiều)", "Không tìm thấy tài khoản");
            case "UC021": return authSvc.listAddresses(numInt(req, "userId", 0));
            case "UC022": return wrapAffected(uc, authSvc.addAddress(numInt(req, "userId", 4), str(req, "receiverName", "Trần Văn Nam"), str(req, "receiverPhone", "0912345678"), numInt(req, "provinceId", 1), numInt(req, "wardId", 1), str(req, "addressLine", "Số 25 Xuân Thủy"), true), "Đã thêm địa chỉ mới", "Không thể thêm địa chỉ");
            case "UC023": return wrapAffected(uc, authSvc.setDefaultAddress(numInt(req, "userId", 4), numInt(req, "addressId", 1), str(req, "addressLine", "Số 25 Xuân Thủy, Cầu Giấy")), "Đã cập nhật & đặt địa chỉ mặc định", "Không tìm thấy địa chỉ thuộc tài khoản");
            case "UC024": return wrapAffected(uc, authSvc.deleteAddress(numInt(req, "addressId", 999)), "Đã xóa địa chỉ phụ", "Không xóa được địa chỉ mặc định hoặc không tồn tại");
            case "UC025": return authSvc.listAuditLogs(safeDate(req, "fromDate", "2026-01-01"), safeDate(req, "toDate", "2027-12-31"), kw);

            case "UC026": return custSvc.listCustomers(kw, 0, 50);
            case "UC027": return custSvc.searchCustomers(kw);
            case "UC028": return wrapMap(custSvc.getCustomerDetail(numInt(req, "customerId", 1)), uc, "Chi tiết khách hàng");
            case "UC029": return wrapAffected(uc, custSvc.addWalkInCustomer(str(req, "fullName", "Khách vãng lai mới"), str(req, "phone", "0909888111"), str(req, "gender", "MALE")), "Đã thêm khách vãng lai & tài khoản liên kết", "SĐT không hợp lệ (phải bắt đầu bằng số 0, đủ 10 chữ số) hoặc đã tồn tại");
            case "UC030": return wrapAffected(uc, custSvc.updateCustomer(numInt(req, "customerId", 1), str(req, "phone", "0912345678"), str(req, "email", "khach01@gmail.com"), str(req, "birthDate", "1995-05-20")), "Đã cập nhật thông tin khách hàng", "SĐT không hợp lệ/đã tồn tại hoặc không tìm thấy khách hàng");
            case "UC031": return custSvc.listTiers(kw);
            case "UC032": return wrapAffected(uc, custSvc.addTier(str(req, "tierName", "VIP Platinum"), numDouble(req, "minSpend", 50000000), numDouble(req, "discountPercent", 12), numDouble(req, "pointMultiplier", 2), str(req, "benefits", "Ưu đãi cao cấp")), "Đã thêm hạng thành viên", "Hạng đã tồn tại");
            case "UC033": return wrapAffected(uc, custSvc.updateTier(numInt(req, "tierId", 1), numDouble(req, "minSpend", 0), numDouble(req, "discountPercent", 0)), "Đã cập nhật hạng thành viên", "Không tìm thấy hạng");
            case "UC034": return wrapAffected(uc, custSvc.autoUpgradeTiers(), "Đã chạy thăng hạng tự động toàn bộ khách hàng", "Không có bản ghi cập nhật");
            case "UC035": return custSvc.listGroups(kw);
            case "UC036": return wrapAffected(uc, custSvc.addGroup(str(req, "groupName", "Khách công sở Q3"), str(req, "description", "Nhóm mua sơ mi")), "Đã thêm nhóm khách hàng", "Nhóm đã tồn tại");
            case "UC037": return wrapAffected(uc, custSvc.saveMeasurement(numInt(req, "customerId", 1), numDouble(req, "heightCm", 172), numDouble(req, "weightKg", 66), numDouble(req, "chestCm", 94), numDouble(req, "waistCm", 78), numDouble(req, "hipCm", 96), numDouble(req, "shoulderCm", 44)), "Đã lưu số đo khách hàng", "Không lưu được số đo");
            case "UC038": return wrapMap(custSvc.getLatestMeasurement(numInt(req, "customerId", 1)), uc, "Số đo gần nhất");

            case "UC039": return prodSvc.listCategoryTree();
            case "UC040": {
                int pId = numInt(req, "parentId", 0);
                return wrapAffected(uc, prodSvc.createCategory(str(req, "categoryName", "Áo Sơ Mi Dài Tay"), str(req, "slug", "ao-so-mi-dai-tay"), pId > 0 ? pId : null, str(req, "description", "Sơ mi công sở"), numInt(req, "displayOrder", 11)), "Đã tạo danh mục mới", "Danh mục đã tồn tại");
            }
            case "UC041": return wrapAffected(uc, prodSvc.updateCategory(numInt(req, "categoryId", 1), str(req, "categoryName", "Áo Sơ Mi Nam"), str(req, "description", "Sơ mi Oxford, Bamboo thanh lịch"), str(req, "imageUrl", "")), "Đã cập nhật danh mục", "Không tìm thấy danh mục");
            case "UC042": return prodSvc.listCollections(kw);
            case "UC043": return wrapAffected(uc, prodSvc.createCollection(str(req, "collectionName", "BST Thu Đông 2026"), str(req, "season", "FALL_WINTER"), "", "", safeDate(req, "startDate", "2026-10-01"), safeDate(req, "endDate", "2027-02-28")), "Đã thêm bộ sưu tập", "Không thêm được bộ sưu tập");
            case "UC044": return prodSvc.listBrands(kw);
            case "UC045": return wrapAffected(uc, prodSvc.createBrand(str(req, "brandName", "DUNA Smart Casual"), "", str(req, "description", "Thời trang nam tầm trung")), "Đã thêm thương hiệu", "Thương hiệu đã tồn tại");
            case "UC046": return prodSvc.listColors();
            case "UC047": return wrapAffected(uc, prodSvc.createColor(str(req, "colorName", "Xanh Olive"), str(req, "hexCode", "#556B2F"), str(req, "colorGroup", "GREEN")), "Đã thêm màu sắc", "Màu đã tồn tại");
            case "UC048": return prodSvc.listSizes(kw);
            case "UC049": return wrapAffected(uc, prodSvc.createSize(str(req, "sizeCode", "3XL"), str(req, "categoryType", "SHIRT"), numInt(req, "displayOrder", 12)), "Đã thêm kích cỡ", "Size đã tồn tại");
            case "UC050": return prodSvc.getSizeChart(numInt(req, "categoryId", 1));
            case "UC051": return wrapMap(prodSvc.recommendSize(numInt(req, "categoryId", 1), str(req, "formFit", "REGULAR_FIT"), numDouble(req, "heightCm", 172), numDouble(req, "weightKg", 66)), uc, "Kết quả tư vấn size");
            case "UC052": return wrapAffected(uc, prodSvc.addSizeRule(numInt(req, "categoryId", 1), str(req, "formFit", "SLIM_FIT"), numDouble(req, "hMin", 170), numDouble(req, "hMax", 176), numDouble(req, "wMin", 62), numDouble(req, "wMax", 68), numInt(req, "sizeId", 1)), "Đã thêm quy tắc tư vấn size", "Không thêm được quy tắc");

            case "UC053": {
                int page = Math.max(1, numInt(req, "page", 1));
                int limit = Math.max(1, numInt(req, "limit", 20));
                return prodSvc.listProducts(kw, (page - 1) * limit, limit);
            }
            case "UC054": return prodSvc.searchProducts(kw);
            case "UC055": {
                int cid = numInt(req, "categoryId", 0);
                return prodSvc.filterProducts(cid > 0 ? cid : null, null, numDouble(req, "minPrice", 0), numDouble(req, "maxPrice", 99999999), kw);
            }
            case "UC056": return wrapMap(prodDao.uc056_getProductDetail(numInt(req, "productId", 1)), uc, "Chi tiết sản phẩm");
            case "UC057": {
                String code = str(req, "productCode", "SP" + (System.currentTimeMillis() % 10000));
                return wrapAffected(uc, prodSvc.createProduct(code, str(req, "productName", "Áo Sơ Mi DUNA Mới"), code.toLowerCase(), numInt(req, "categoryId", 1), null, 1, numDouble(req, "basePrice", 420000), numDouble(req, "costPrice", 210000), str(req, "materialInfo", "Cotton"), str(req, "formFit", "REGULAR_FIT"), "", "Giặt máy nhẹ"), "Đã tạo sản phẩm mới", "Mã sản phẩm đã tồn tại");
            }
            case "UC058": return wrapAffected(uc, prodSvc.updateProductInfo(numInt(req, "productId", 1), str(req, "materialInfo", "100% Cotton Oxford"), str(req, "formFit", "REGULAR_FIT"), str(req, "careInstructions", "Giặt nhẹ 30 độ C")), "Đã cập nhật chất liệu & hướng dẫn bảo quản", "Không tìm thấy sản phẩm");
            case "UC059": return wrapAffected(uc, prodSvc.updatePrice(numInt(req, "productId", 1), numDouble(req, "newPrice", 390000), uid, str(req, "reason", "Cập nhật giá niêm yết")), "Đã cập nhật giá bán & lưu lịch sử", "Không tìm thấy sản phẩm");
            case "UC060": return wrapAffected(uc, prodSvc.softDeleteProduct(numInt(req, "productId", 9999)), "Đã ngừng kinh doanh sản phẩm", "Không tìm thấy sản phẩm");
            case "UC061": return prodSvc.getTopSelling(numInt(req, "topN", 10));
            case "UC062": return prodSvc.listVariants(numInt(req, "productId", 1), kw);
            case "UC063": return wrapAffected(uc, prodSvc.addUniqueVariant(numInt(req, "productId", 1), numInt(req, "colorId", 1), numInt(req, "sizeId", 1), "", "", numDouble(req, "price", 390000)), "Đã thêm biến thể duy nhất", "Biến thể màu-size đã tồn tại");
            case "UC064": return wrapScalar(uc, prodSvc.generateSkuAndBackfill(numInt(req, "productId", 1), numInt(req, "colorId", 1), numInt(req, "sizeId", 1)), "Đã chuẩn hóa SKU & Barcode");
            case "UC065": return wrapAffected(uc, prodSvc.updateVariantPrice(numInt(req, "variantId", 1), numDouble(req, "price", 390000)), "Đã cập nhật giá riêng cho biến thể", "Không tìm thấy biến thể");
            case "UC066": return wrapAffected(uc, prodSvc.deleteVariant(numInt(req, "variantId", 9999)), "Đã xóa biến thể chưa phát sinh đơn", "Biến thể đang có đơn/tồn kho hoặc không tồn tại");
            case "UC067": return prodSvc.listMedia(numInt(req, "productId", 1));
            case "UC068": return wrapAffected(uc, prodSvc.addMedia(numInt(req, "productId", 1), null, str(req, "mediaUrl", "img/duna-logo.png"), false, numInt(req, "displayOrder", 2)), "Đã thêm media cho sản phẩm", "Không thêm được media");
            case "UC069": return prodSvc.listTags(kw);
            case "UC070": return wrapAffected(uc, prodSvc.assignTag(numInt(req, "productId", 1), numInt(req, "tagId", 1)), "Đã gắn thẻ cho sản phẩm", "Thẻ đã được gắn trước đó");
            case "UC071": return wrapAffected(uc, prodSvc.removeTag(numInt(req, "productId", 1), numInt(req, "tagId", 999)), "Đã gỡ thẻ khỏi sản phẩm", "Không có liên kết thẻ để gỡ");
            default: return wrapScalar(uc, "N/A", "Chưa hỗ trợ");
        }
    }
}
