package com.duna.common.uc;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Danh muc trung tam 250 Use Case (UC001 - UC250) cho 17 Module & 4 Thanh vien.
 */
public final class UcRegistry {

    public static final class ParamSpec {
        private final String name;
        private final String label;
        private final String type;
        private final String defaultValue;

        public ParamSpec(String name, String label, String type, String defaultValue) {
            this.name = name;
            this.label = label;
            this.type = type;
            this.defaultValue = defaultValue;
        }

        public String getName() { return name; }
        public String getLabel() { return label; }
        public String getType() { return type; }
        public String getDefaultValue() { return defaultValue; }
    }

    public static final class UcMeta {
        private final String code;
        private final String module;
        private final String owner;
        private final String route;
        private final String jspView;
        private final String title;
        private final String mode;
        private final List<ParamSpec> params;

        public UcMeta(String code, String module, String owner, String route, String jspView,
                      String title, String mode, List<ParamSpec> params) {
            this.code = code;
            this.module = module;
            this.owner = owner;
            this.route = route;
            this.jspView = jspView;
            this.title = title;
            this.mode = mode;
            this.params = params;
        }

        public String getCode() { return code; }
        public String getModule() { return module; }
        public String getOwner() { return owner; }
        public String getRoute() { return route; }
        public String getJspView() { return jspView; }
        public String getTitle() { return title; }
        public String getMode() { return mode; }
        public List<ParamSpec> getParams() { return params; }
    }

    private static final Map<String, UcMeta> REGISTRY = new LinkedHashMap<>();

    static {
        // ===== TV1: NGUYEN NGOC MINH - TH08331 (UC001 - UC071) =====
        String vRoles = "/WEB-INF/views/tv1_nguyen_ngoc_minh/roles.jsp";
        r("UC001", "M01", "TV1", "/roles", vRoles, "Xem danh sách vai trò hệ thống (Admin, Quản lý, Nhân viên, Khách hàng)", p("keyword", "Từ khóa", "text", ""));
        w("UC002", "M01", "TV1", "/roles", vRoles, "Thêm mới vai trò và mã vai trò duy nhất", p("roleCode", "Mã vai trò", "text", "SUPERVISOR"), p("roleName", "Tên vai trò", "text", "Giám sát cửa hàng"), p("description", "Mô tả", "text", "Giám sát vận hành"));
        w("UC003", "M01", "TV1", "/roles", vRoles, "Cập nhật tên hiển thị và mô tả vai trò", p("roleId", "ID vai trò", "number", "3"), p("roleName", "Tên mới", "text", "Nhân viên bán hàng POS"), p("description", "Mô tả mới", "text", "Thu ngân & tư vấn"));
        r("UC004", "M01", "TV1", "/roles", vRoles, "Xem danh sách quyền hạn theo từng module chức năng", p("keyword", "Từ khóa", "text", ""));
        w("UC005", "M01", "TV1", "/roles", vRoles, "Thêm mới quyền hạn truy cập chức năng", p("permissionCode", "Mã quyền", "text", "REPORT_EXPORT"), p("permissionName", "Tên quyền", "text", "Xuất báo cáo"), p("moduleName", "Module", "text", "M16"));
        w("UC006", "M01", "TV1", "/roles", vRoles, "Gán quyền hạn cho vai trò", p("roleId", "ID vai trò", "number", "2"), p("permissionId", "ID quyền", "number", "1"));
        w("UC007", "M01", "TV1", "/roles", vRoles, "Thu hồi quyền hạn khỏi vai trò", p("roleId", "ID vai trò", "number", "2"), p("permissionId", "ID quyền", "number", "1"));
        r("UC008", "M01", "TV1", "/roles", vRoles, "Xem ma trận phân quyền chi tiết của một vai trò", p("roleId", "ID vai trò", "number", "2"));
        r("UC009", "M01", "TV1", "/roles", vRoles, "Kiểm tra quyền của người dùng khi truy cập chức năng", p("userId", "ID tài khoản", "number", "1"), p("permissionCode", "Mã quyền", "text", "USER_VIEW"));

        String vUsers = "/WEB-INF/views/tv1_nguyen_ngoc_minh/users.jsp";
        r("UC010", "M01", "TV1", "/users", vUsers, "Xem danh sách tài khoản người dùng phân trang", p("keyword", "Từ khóa", "text", ""));
        r("UC011", "M01", "TV1", "/users", vUsers, "Tìm kiếm tài khoản theo email, số điện thoại hoặc họ tên", p("keyword", "Từ khóa tìm kiếm", "text", "admin"));
        r("UC012", "M01", "TV1", "/users", vUsers, "Lọc tài khoản theo vai trò và trạng thái hoạt động", p("roleCode", "Vai trò", "text", "STAFF"), p("status", "Trạng thái", "text", "ACTIVE"), p("keyword", "Từ khóa", "text", ""));
        w("UC013", "M01", "TV1", "/users", vUsers, "Đăng ký tài khoản khách hàng mới và tự tạo hồ sơ khách hàng", p("fullName", "Họ và tên", "text", "Nguyễn Văn Khách"), p("email", "Email", "text", "khachmoi@duna.vn"), p("phone", "SĐT", "text", "0988777666"), p("password", "Mật khẩu", "text", "Duna123"));
        r("UC014", "M01", "TV1", "/users", vUsers, "Đăng nhập & xem nhật ký lịch sử đăng nhập thiết bị", p("keyword", "Email / Tên", "text", ""));
        r("UC015", "M01", "TV1", "/users", vUsers, "Kiểm tra & khóa tự động khi đăng nhập sai quá 5 lần", p("keyword", "Email cần kiểm tra", "text", ""));
        w("UC016", "M01", "TV1", "/users", vUsers, "Cập nhật hồ sơ cá nhân và ảnh đại diện tài khoản", p("userId", "ID tài khoản", "number", "4"), p("fullName", "Họ tên mới", "text", "Trần Văn Nam"), p("phone", "SĐT", "text", "0912345678"), p("email", "Email", "text", "khach01@gmail.com"));
        w("UC017", "M01", "TV1", "/users", vUsers, "Đổi mật khẩu tài khoản sau khi xác thực mật khẩu cũ", p("userId", "ID tài khoản", "number", "4"), p("oldPassword", "Mật khẩu cũ", "text", "Khach123"), p("newPassword", "Mật khẩu mới", "text", "Khach123"));
        w("UC018", "M01", "TV1", "/users", vUsers, "Yêu cầu quên mật khẩu và tạo token đặt lại gửi qua email", p("email", "Email tài khoản", "text", "khach01@gmail.com"));
        w("UC019", "M01", "TV1", "/users", vUsers, "Đặt lại mật khẩu mới cho tài khoản bằng token / quản trị", p("userId", "ID tài khoản", "number", "4"), p("newPassword", "Mật khẩu mới", "text", "Khach123"));
        w("UC020", "M01", "TV1", "/users", vUsers, "Khóa hoặc mở khóa tài khoản người dùng (đồng bộ 2 chiều)", p("userId", "ID tài khoản", "number", "4"));
        r("UC021", "M01", "TV1", "/users", vUsers, "Xem sổ địa chỉ nhận hàng của người dùng", p("userId", "ID tài khoản (0=tất cả)", "number", "0"));
        w("UC022", "M01", "TV1", "/users", vUsers, "Thêm mới địa chỉ nhận hàng theo tỉnh và xã/phường", p("userId", "ID tài khoản", "number", "4"), p("receiverName", "Người nhận", "text", "Trần Văn Nam"), p("receiverPhone", "SĐT", "text", "0912345678"), p("provinceId", "ID Tỉnh", "number", "1"), p("wardId", "ID Phường", "number", "1"), p("addressLine", "Số nhà/Đường", "text", "Số 25 Xuân Thủy"));
        w("UC023", "M01", "TV1", "/users", vUsers, "Cập nhật địa chỉ và đặt địa chỉ nhận hàng mặc định", p("userId", "ID tài khoản", "number", "4"), p("addressId", "ID địa chỉ", "number", "1"), p("addressLine", "Địa chỉ mới", "text", "Số 25 Xuân Thủy, Cầu Giấy"));
        w("UC024", "M01", "TV1", "/users", vUsers, "Xóa địa chỉ nhận hàng khỏi sổ địa chỉ", p("addressId", "ID địa chỉ phụ", "number", "999"));
        r("UC025", "M01", "TV1", "/users", vUsers, "Xem nhật ký thao tác hệ thống theo người dùng và khoảng thời gian", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"), p("keyword", "Từ khóa hành động", "text", ""));

        String vCust = "/WEB-INF/views/tv1_nguyen_ngoc_minh/customers.jsp";
        r("UC026", "M02", "TV1", "/customers", vCust, "Xem danh sách khách hàng kèm hạng thành viên", p("keyword", "Từ khóa", "text", ""));
        r("UC027", "M02", "TV1", "/customers", vCust, "Tìm kiếm khách hàng theo mã, số điện thoại hoặc họ tên", p("keyword", "SĐT / Tên / Mã", "text", "0912"));
        r("UC028", "M02", "TV1", "/customers", vCust, "Xem hồ sơ chi tiết khách hàng và tổng chi tiêu tích lũy", p("customerId", "ID khách hàng", "number", "1"));
        w("UC029", "M02", "TV1", "/customers", vCust, "Thêm mới khách hàng vãng lai mua tại quầy", p("fullName", "Họ tên", "text", "Khách vãng lai mới"), p("phone", "SĐT", "text", "0909888111"), p("gender", "Giới tính", "text", "MALE"));
        w("UC030", "M02", "TV1", "/customers", vCust, "Cập nhật thông tin liên hệ và ngày sinh khách hàng", p("customerId", "ID KH", "number", "1"), p("phone", "SĐT", "text", "0912345678"), p("email", "Email", "text", "khach01@gmail.com"), p("birthDate", "Ngày sinh", "date", "1995-05-20"));
        r("UC031", "M02", "TV1", "/customers", vCust, "Xem danh sách hạng thành viên và quyền lợi ưu đãi", p("keyword", "Từ khóa", "text", ""));
        w("UC032", "M02", "TV1", "/customers", vCust, "Thêm mới hạng thành viên (Bạc, Vàng, Kim cương)", p("tierName", "Tên hạng", "text", "VIP Platinum"), p("minSpend", "Chi tiêu tối thiểu", "number", "50000000"), p("discountPercent", "Giảm giá (%)", "number", "12"), p("pointMultiplier", "Hệ số điểm", "number", "2"), p("benefits", "Quyền lợi", "text", "Miễn phí đổi trả & quà sinh nhật"));
        w("UC033", "M02", "TV1", "/customers", vCust, "Cập nhật ngưỡng chi tiêu và mức giảm giá của hạng thành viên", p("tierId", "ID hạng", "number", "1"), p("minSpend", "Chi tiêu tối thiểu", "number", "0"), p("discountPercent", "Giảm giá (%)", "number", "0"));
        w("UC034", "M02", "TV1", "/customers", vCust, "Tự động nâng hạng thành viên theo tổng chi tiêu tích lũy");
        r("UC035", "M02", "TV1", "/customers", vCust, "Xem danh sách nhóm khách hàng chăm sóc", p("keyword", "Từ khóa", "text", ""));
        w("UC036", "M02", "TV1", "/customers", vCust, "Thêm mới nhóm khách hàng (Khách VIP, Khách sỉ, Khách lâu không mua)", p("groupName", "Tên nhóm", "text", "Khách công sở Q3"), p("description", "Mô tả", "text", "Nhóm mua sơ mi định kỳ"));
        w("UC037", "M02", "TV1", "/customers", vCust, "Lưu số đo cơ thể của khách hàng phục vụ tư vấn size", p("customerId", "ID KH", "number", "1"), p("heightCm", "Chiều cao (cm)", "number", "172"), p("weightKg", "Cân nặng (kg)", "number", "66"), p("chestCm", "Ngực (cm)", "number", "94"), p("waistCm", "Eo (cm)", "number", "78"), p("hipCm", "Mông (cm)", "number", "96"), p("shoulderCm", "Vai (cm)", "number", "44"));
        r("UC038", "M02", "TV1", "/customers", vCust, "Xem số đo gần nhất của khách hàng để gợi ý size", p("customerId", "ID KH", "number", "1"));

        String vCat = "/WEB-INF/views/tv1_nguyen_ngoc_minh/categories.jsp";
        r("UC039", "M03", "TV1", "/categories", vCat, "Xem cây danh mục sản phẩm đa cấp (cha - con)");
        w("UC040", "M03", "TV1", "/categories", vCat, "Thêm mới danh mục sản phẩm kèm slug chuẩn SEO", p("categoryName", "Tên danh mục", "text", "Áo Sơ Mi Dài Tay"), p("slug", "Slug SEO", "text", "ao-so-mi-dai-tay"), p("parentId", "Mã DM cha (0=gốc)", "number", "1"), p("description", "Mô tả", "text", "Dòng sơ mi công sở"), p("displayOrder", "Thứ tự", "number", "1"));
        w("UC041", "M03", "TV1", "/categories", vCat, "Cập nhật tên, mô tả và ảnh đại diện danh mục", p("categoryId", "ID danh mục", "number", "1"), p("categoryName", "Tên danh mục", "text", "Áo Sơ Mi Nam"), p("description", "Mô tả", "text", "Sơ mi Oxford, Bamboo thanh lịch"));
        r("UC042", "M03", "TV1", "/categories", vCat, "Xem danh sách bộ sưu tập thời trang theo mùa", p("keyword", "Từ khóa", "text", ""));
        w("UC043", "M03", "TV1", "/categories", vCat, "Thêm mới bộ sưu tập Xuân Hè / Thu Đông kèm banner", p("collectionName", "Tên BST", "text", "BST Thu Đông DUNA 2026"), p("season", "Mùa (SPRING_SUMMER/FALL_WINTER/ALL_SEASON)", "text", "FALL_WINTER"), p("startDate", "Từ ngày", "date", "2026-10-01"), p("endDate", "Đến ngày", "date", "2027-02-28"));
        r("UC044", "M03", "TV1", "/categories", vCat, "Xem danh sách thương hiệu kèm số lượng sản phẩm", p("keyword", "Từ khóa", "text", ""));
        w("UC045", "M03", "TV1", "/categories", vCat, "Thêm mới thương hiệu hoặc dòng sản phẩm", p("brandName", "Tên thương hiệu", "text", "DUNA Smart Casual"), p("description", "Mô tả", "text", "Dòng thời trang nam hiện đại"));
        r("UC046", "M03", "TV1", "/categories", vCat, "Xem bảng màu sắc chuẩn kèm mã hiển thị hex");
        w("UC047", "M03", "TV1", "/categories", vCat, "Thêm mới màu sắc và mã hex trực quan", p("colorName", "Tên màu", "text", "Xanh Olive"), p("hexCode", "Mã Hex", "text", "#556B2F"), p("colorGroup", "Nhóm màu", "text", "GREEN"));
        r("UC048", "M03", "TV1", "/categories", vCat, "Xem danh sách kích cỡ theo loại trang phục (áo, quần, giày)", p("keyword", "Từ khóa", "text", ""));
        w("UC049", "M03", "TV1", "/categories", vCat, "Thêm mới kích cỡ (S, M, L, XL, 2XL, 29, 30, 31)", p("sizeCode", "Mã size", "text", "3XL"), p("categoryType", "Loại (SHIRT/PANTS/SHOES)", "text", "SHIRT"), p("displayOrder", "Thứ tự", "number", "12"));
        r("UC050", "M03", "TV1", "/categories", vCat, "Xem bảng thông số size chuẩn theo danh mục", p("categoryId", "ID danh mục", "number", "1"));
        r("UC051", "M03", "TV1", "/categories", vCat, "Tư vấn size tự động theo chiều cao và cân nặng khách nhập", p("categoryId", "ID danh mục", "number", "1"), p("formFit", "Form dáng", "text", "REGULAR_FIT"), p("heightCm", "Chiều cao (cm)", "number", "172"), p("weightKg", "Cân nặng (kg)", "number", "66"));
        w("UC052", "M03", "TV1", "/categories", vCat, "Thêm mới quy tắc tư vấn size cho form dáng Slim fit / Oversize", p("categoryId", "ID danh mục", "number", "1"), p("formFit", "Form", "text", "SLIM_FIT"), p("hMin", "Cao min", "number", "170"), p("hMax", "Cao max", "number", "176"), p("wMin", "Nặng min", "number", "62"), p("wMax", "Nặng max", "number", "68"), p("sizeId", "ID size gợi ý", "number", "1"));

        String vProd = "/WEB-INF/views/tv1_nguyen_ngoc_minh/products.jsp";
        r("UC053", "M03", "TV1", "/products", vProd, "Xem danh sách sản phẩm phân trang và sắp xếp mới nhất", p("keyword", "Từ khóa", "text", ""));
        r("UC054", "M03", "TV1", "/products", vProd, "Tìm kiếm sản phẩm theo mã sản phẩm hoặc tên", p("keyword", "Mã/Tên SP", "text", "SP001"));
        r("UC055", "M03", "TV1", "/products", vProd, "Lọc sản phẩm theo danh mục, bộ sưu tập và khoảng giá", p("categoryId", "ID danh mục (0=tất cả)", "number", "1"), p("minPrice", "Giá từ", "number", "100000"), p("maxPrice", "Giá đến", "number", "1000000"), p("keyword", "Từ khóa", "text", ""));
        r("UC056", "M03", "TV1", "/products", vProd, "Xem chi tiết sản phẩm kèm danh mục, thương hiệu và bộ sưu tập", p("productId", "ID sản phẩm", "number", "1"));
        w("UC057", "M03", "TV1", "/products", vProd, "Thêm mới sản phẩm thời trang nam với mã sản phẩm duy nhất", p("productCode", "Mã SP", "text", "SP101"), p("productName", "Tên SP", "text", "Áo Sơ Mi Bamboo DUNA"), p("categoryId", "ID DM", "number", "1"), p("basePrice", "Giá bán", "number", "420000"), p("costPrice", "Giá vốn", "number", "210000"), p("materialInfo", "Chất liệu", "text", "60% Bamboo, 40% Cotton"), p("formFit", "Form", "text", "REGULAR_FIT"));
        w("UC058", "M03", "TV1", "/products", vProd, "Cập nhật thông tin, chất liệu, form dáng và hướng dẫn giặt ủi", p("productId", "ID SP", "number", "1"), p("materialInfo", "Chất liệu", "text", "100% Cotton Oxford cao cấp"), p("formFit", "Form", "text", "REGULAR_FIT"), p("careInstructions", "Bảo quản", "text", "Giặt nhẹ 30 độ C"));
        w("UC059", "M03", "TV1", "/products", vProd, "Cập nhật giá bán niêm yết và lưu lịch sử thay đổi giá", p("productId", "ID SP", "number", "1"), p("newPrice", "Giá mới (đ)", "number", "390000"), p("reason", "Lý do", "text", "Cập nhật bảng giá niêm yết"));
        w("UC060", "M03", "TV1", "/products", vProd, "Ngừng kinh doanh sản phẩm (xóa mềm) và ẩn toàn bộ biến thể", p("productId", "ID SP", "number", "9999"));
        r("UC061", "M03", "TV1", "/products", vProd, "Xem top sản phẩm bán chạy theo số lượng đã bán", p("topN", "Top N", "number", "10"));

        String vVar = "/WEB-INF/views/tv1_nguyen_ngoc_minh/variants.jsp";
        r("UC062", "M03", "TV1", "/variants", vVar, "Xem danh sách biến thể màu và size kèm tồn kho", p("productId", "ID SP", "number", "1"), p("keyword", "SKU", "text", ""));
        w("UC063", "M03", "TV1", "/variants", vVar, "Thêm mới biến thể sản phẩm ràng buộc duy nhất màu - size", p("productId", "ID SP", "number", "1"), p("colorId", "ID Màu", "number", "1"), p("sizeId", "ID Size", "number", "1"), p("price", "Giá riêng", "number", "390000"));
        w("UC064", "M03", "TV1", "/variants", vVar, "Tự động sinh mã SKU và barcode cho biến thể mới", p("productId", "ID SP", "number", "1"), p("colorId", "ID Màu", "number", "1"), p("sizeId", "ID Size", "number", "1"));
        w("UC065", "M03", "TV1", "/variants", vVar, "Cập nhật giá bán riêng cho biến thể size lớn (2XL, 3XL)", p("variantId", "ID biến thể", "number", "1"), p("price", "Giá mới", "number", "390000"));
        w("UC066", "M03", "TV1", "/variants", vVar, "Xóa biến thể chưa có tồn kho và chưa phát sinh đơn hàng", p("variantId", "ID biến thể", "number", "9999"));
        r("UC067", "M03", "TV1", "/variants", vVar, "Xem thư viện ảnh và video của sản phẩm theo màu sắc", p("productId", "ID SP", "number", "1"));
        w("UC068", "M03", "TV1", "/variants", vVar, "Tải lên ảnh sản phẩm gắn với từng màu sắc", p("productId", "ID SP", "number", "1"), p("mediaUrl", "URL Ảnh", "text", "img/duna-logo.png"), p("displayOrder", "Thứ tự", "number", "2"));
        r("UC069", "M03", "TV1", "/variants", vVar, "Xem danh sách thẻ sản phẩm kèm số sản phẩm được gắn");
        w("UC070", "M03", "TV1", "/variants", vVar, "Gắn thẻ cho sản phẩm (Đi làm, Dạo phố, Mùa hè)", p("productId", "ID SP", "number", "1"), p("tagId", "ID thẻ", "number", "1"));
        w("UC071", "M03", "TV1", "/variants", vVar, "Gỡ thẻ khỏi sản phẩm", p("productId", "ID SP", "number", "1"), p("tagId", "ID thẻ", "number", "999"));

        // ===== TV2: NGUYEN DUC ANH - TH08308 (UC072 - UC125) =====
        String vWh = "/WEB-INF/views/tv2_nguyen_duc_anh/warehouses.jsp";
        r("UC072", "M04", "TV2", "/warehouses", vWh, "Xem lịch sử thay đổi giá của sản phẩm", p("productId", "ID SP (0=tất cả)", "number", "0"), p("keyword", "Từ khóa", "text", ""));
        r("UC073", "M04", "TV2", "/warehouses", vWh, "Xem danh sách kho hàng kèm tổng số lượng tồn từng kho", p("keyword", "Từ khóa", "text", ""));
        w("UC074", "M04", "TV2", "/warehouses", vWh, "Thêm mới kho hàng (kho tổng, kho cửa hàng)", p("warehouseCode", "Mã kho", "text", "KHO-HCM02"), p("warehouseName", "Tên kho", "text", "Kho Quận 1 TP.HCM"), p("address", "Địa chỉ", "text", "Quận 1, TP.HCM"), p("phone", "SĐT", "text", "02838221100"));
        w("UC075", "M04", "TV2", "/warehouses", vWh, "Cập nhật thông tin hoặc ngừng hoạt động kho hàng", p("warehouseId", "ID Kho", "number", "1"), p("address", "Địa chỉ mới", "text", "Kho Tổng DUNA Hà Nội"), p("active", "Hoạt động (true/false)", "text", "true"));

        String vInv = "/WEB-INF/views/tv2_nguyen_duc_anh/inventory.jsp";
        r("UC076", "M04", "TV2", "/inventory", vInv, "Xem tồn kho theo từng biến thể size màu và từng kho", p("warehouseId", "ID Kho (0=tất cả)", "number", "0"));
        r("UC077", "M04", "TV2", "/inventory", vInv, "Tra cứu tồn kho theo SKU hoặc mã vạch", p("keyword", "SKU / Barcode", "text", "SP001"));
        r("UC078", "M04", "TV2", "/inventory", vInv, "Cảnh báo tồn kho dưới ngưỡng an toàn");
        w("UC079", "M04", "TV2", "/inventory", vInv, "Giữ chỗ tồn kho khi khách đặt hàng online", p("variantId", "ID biến thể", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("qty", "Số lượng giữ", "number", "1"));
        r("UC080", "M04", "TV2", "/inventory", vInv, "Xem nhật ký xuất nhập tồn kho chi tiết", p("keyword", "Từ khóa SKU", "text", ""));
        w("UC081", "M04", "TV2", "/inventory", vInv, "Điều chỉnh tồn kho thủ công kèm lý do và ghi nhật ký", p("variantId", "ID biến thể", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("newQty", "Tồn mới", "number", "50"), p("delta", "Chênh lệch", "number", "0"), p("reason", "Lý do", "text", "Kiểm kê định kỳ"));

        String vProc = "/WEB-INF/views/tv2_nguyen_duc_anh/procurement.jsp";
        r("UC082", "M04", "TV2", "/procurement", vProc, "Xem danh sách nhà cung cấp và xưởng may", p("keyword", "Từ khóa", "text", ""));
        w("UC083", "M04", "TV2", "/procurement", vProc, "Thêm mới nhà cung cấp kèm mã số thuế", p("supplierCode", "Mã NCC", "text", "NCC-HN05"), p("supplierName", "Tên NCC", "text", "Xưởng May Dệt Kim Thăng Long"), p("contactPerson", "Liên hệ", "text", "Anh Hùng"), p("phone", "SĐT", "text", "0911223344"), p("taxCode", "MST", "text", "0109988776"));
        w("UC084", "M04", "TV2", "/procurement", vProc, "Cập nhật thông tin liên hệ và điều khoản thanh toán nhà cung cấp", p("supplierId", "ID NCC", "number", "1"), p("phone", "SĐT mới", "text", "0912000111"), p("paymentTerms", "Điều khoản", "text", "Công nợ 30 ngày"));
        w("UC085", "M04", "TV2", "/procurement", vProc, "Tạo đơn đặt hàng nhà cung cấp kèm chi tiết biến thể", p("supplierId", "ID NCC", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("qty", "Số lượng đặt", "number", "20"), p("costPrice", "Giá nhập", "number", "190000"));
        r("UC086", "M04", "TV2", "/procurement", vProc, "Xem danh sách đơn đặt hàng nhà cung cấp theo trạng thái", p("status", "Trạng thái", "text", ""), p("keyword", "Mã PO", "text", ""));
        w("UC087", "M04", "TV2", "/procurement", vProc, "Xác nhận đơn đặt hàng gửi nhà cung cấp", p("poId", "ID Đơn PO", "number", "1"));
        w("UC088", "M04", "TV2", "/procurement", vProc, "Lập phiếu nhập kho theo đơn đặt hàng và cộng tồn kho", p("poId", "ID Đơn PO", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("receivedQty", "SL thực nhận", "number", "10"), p("costPrice", "Giá nhập", "number", "190000"));
        w("UC089", "M04", "TV2", "/procurement", vProc, "Cập nhật số lượng đã nhận và trạng thái đơn đặt hàng (nhận một phần / đủ)", p("poId", "ID Đơn PO", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("receivedQty", "SL nhận thêm", "number", "5"));
        w("UC090", "M04", "TV2", "/procurement", vProc, "Tạo phiếu điều chuyển hàng giữa các kho", p("fromWh", "Từ Kho ID", "number", "1"), p("toWh", "Đến Kho ID", "number", "2"), p("variantId", "ID biến thể", "number", "1"), p("qty", "Số lượng", "number", "2"));
        w("UC091", "M04", "TV2", "/procurement", vProc, "Hoàn tất điều chuyển kho và cập nhật tồn hai kho", p("transferId", "ID Phiếu chuyển", "number", "1"));
        w("UC092", "M04", "TV2", "/procurement", vProc, "Mở phiếu kiểm kê và ghi nhận số lượng đếm thực tế", p("warehouseId", "ID Kho", "number", "1"));
        w("UC093", "M04", "TV2", "/procurement", vProc, "Chốt kiểm kê, đối chiếu chênh lệch và điều chỉnh tồn kho", p("stocktakeId", "ID Kiểm kê", "number", "1"), p("warehouseId", "ID Kho", "number", "1"));

        String vCart = "/WEB-INF/views/tv2_nguyen_duc_anh/cart.jsp";
        r("UC094", "M05", "TV2", "/cart", vCart, "Xem giỏ hàng hiện tại kèm hình ảnh, màu sắc và size", p("userId", "ID tài khoản", "number", "4"));
        w("UC095", "M05", "TV2", "/cart", vCart, "Thêm sản phẩm vào giỏ hàng và cộng dồn số lượng nếu đã tồn tại", p("cartId", "ID Giỏ hàng", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("qty", "Số lượng", "number", "1"));
        w("UC096", "M05", "TV2", "/cart", vCart, "Cập nhật số lượng sản phẩm trong giỏ có kiểm tra tồn kho", p("cartId", "ID Giỏ hàng", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("qty", "SL mới", "number", "2"));
        w("UC097", "M05", "TV2", "/cart", vCart, "Áp dụng mã voucher vào giỏ hàng sau khi kiểm tra điều kiện", p("cartId", "ID Giỏ hàng", "number", "1"), p("voucherCode", "Mã Voucher", "text", "DUNA100"));
        r("UC098", "M05", "TV2", "/cart", vCart, "Tính tổng tiền tạm tính và số lượng sản phẩm của giỏ hàng", p("cartId", "ID Giỏ hàng", "number", "1"));
        w("UC099", "M05", "TV2", "/cart", vCart, "Đánh dấu giỏ hàng bị bỏ quên sau 24 giờ không hoạt động");
        r("UC100", "M05", "TV2", "/cart", vCart, "Lấy danh sách giỏ hàng bỏ quên để gửi email nhắc mua", p("minValue", "Giá trị tối thiểu", "number", "0"));
        r("UC101", "M05", "TV2", "/cart", vCart, "Xem danh sách sản phẩm yêu thích của khách hàng", p("userId", "ID tài khoản", "number", "4"), p("keyword", "Từ khóa", "text", ""));
        w("UC102", "M05", "TV2", "/cart", vCart, "Thêm sản phẩm vào danh sách yêu thích", p("userId", "ID tài khoản", "number", "4"), p("productId", "ID SP", "number", "1"));
        w("UC103", "M05", "TV2", "/cart", vCart, "Bỏ sản phẩm khỏi danh sách yêu thích", p("userId", "ID tài khoản", "number", "4"), p("productId", "ID SP", "number", "1"));

        String vOrd = "/WEB-INF/views/tv2_nguyen_duc_anh/orders.jsp";
        r("UC104", "M06", "TV2", "/orders", vOrd, "Xem danh sách đơn hàng phân trang dành cho quản trị", p("keyword", "Từ khóa", "text", ""));
        r("UC105", "M06", "TV2", "/orders", vOrd, "Tìm kiếm đơn hàng theo mã đơn, số điện thoại hoặc tên người nhận", p("keyword", "Mã đơn / SĐT", "text", "DN"));
        r("UC106", "M06", "TV2", "/orders", vOrd, "Lọc đơn hàng theo trạng thái, kênh bán và khoảng ngày đặt", p("status", "Trạng thái", "text", ""), p("channel", "Kênh (POS/WEB)", "text", ""), p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        r("UC107", "M06", "TV2", "/orders", vOrd, "Xem chi tiết đơn hàng kèm danh sách sản phẩm đã mua", p("orderId", "ID Đơn hàng", "number", "7"));
        r("UC108", "M06", "TV2", "/orders", vOrd, "Xem lịch sử mua hàng của một khách hàng", p("customerId", "ID Khách hàng", "number", "1"), p("keyword", "Từ khóa", "text", ""));
        r("UC109", "M06", "TV2", "/orders", vOrd, "Tạo mã đơn hàng tự động theo ngày (DNyyMMdd-số thứ tự)");
        w("UC110", "M06", "TV2", "/orders", vOrd, "Đặt hàng online từ giỏ hàng: tạo đơn, chi tiết đơn và giữ chỗ tồn kho", p("customerId", "ID KH", "number", "1"), p("cartId", "ID Giỏ hàng", "number", "1"), p("receiverName", "Người nhận", "text", "Trần Văn Nam"), p("receiverPhone", "SĐT", "text", "0912345678"), p("shippingAddress", "Địa chỉ", "text", "Hà Nội"));
        w("UC111", "M06", "TV2", "/orders", vOrd, "Nhân viên tạo đơn hàng hộ khách qua điện thoại", p("customerId", "ID KH", "number", "1"), p("receiverName", "Người nhận", "text", "Khách gọi hotline"), p("receiverPhone", "SĐT", "text", "0912345678"), p("shippingAddress", "Địa chỉ giao", "text", "12 Nguyễn Trãi, Hà Nội"), p("subtotal", "Tiền hàng", "number", "390000"), p("shipFee", "Phí ship", "number", "30000"));
        w("UC112", "M06", "TV2", "/orders", vOrd, "Xác nhận đơn hàng và ghi nhận lịch sử trạng thái", p("orderId", "ID Đơn hàng", "number", "7"));
        w("UC113", "M06", "TV2", "/orders", vOrd, "Chuyển đơn hàng sang trạng thái đang giao cho đơn vị vận chuyển", p("orderId", "ID Đơn hàng", "number", "7"));
        w("UC114", "M06", "TV2", "/orders", vOrd, "Xác nhận giao hàng thành công và cập nhật thanh toán COD", p("orderId", "ID Đơn hàng", "number", "7"));
        w("UC115", "M06", "TV2", "/orders", vOrd, "Hoàn tất đơn hàng, trừ tồn thực tế và cộng chi tiêu tích lũy cho khách", p("orderId", "ID Đơn hàng", "number", "7"));
        w("UC116", "M06", "TV2", "/orders", vOrd, "Hủy đơn hàng, ghi lý do và hoàn trả tồn kho giữ chỗ", p("orderId", "ID Đơn hàng", "number", "999"), p("reasonCode", "Mã lý do", "text", "CUSTOMER_REQUEST"), p("reasonDetail", "Chi tiết", "text", "Khách đổi ý"));
        w("UC117", "M06", "TV2", "/orders", vOrd, "Thêm ghi chú nội bộ cho đơn hàng", p("orderId", "ID Đơn hàng", "number", "7"), p("content", "Nội dung ghi chú", "text", "Giao giờ hành chính"), p("internal", "Nội bộ (true/false)", "text", "true"));
        r("UC118", "M06", "TV2", "/orders", vOrd, "Xem lịch sử thay đổi trạng thái của đơn hàng", p("orderId", "ID Đơn hàng", "number", "7"), p("statusFilter", "Lọc trạng thái", "text", ""));
        w("UC119", "M06", "TV2", "/orders", vOrd, "Xuất hóa đơn bán hàng cho đơn đã hoàn tất", p("orderId", "ID Đơn hàng", "number", "7"), p("buyerName", "Tên người mua", "text", "Trần Văn Nam"), p("companyName", "Công ty", "text", "DUNA Client"), p("taxCode", "MST", "text", "0101234567"));
        r("UC120", "M06", "TV2", "/orders", vOrd, "Tra cứu hóa đơn theo mã đơn hàng hoặc mã số thuế", p("keyword", "Mã hóa đơn / MST", "text", ""));
        w("UC121", "M06", "TV2", "/orders", vOrd, "Hủy hóa đơn đã xuất do sai thông tin", p("invoiceId", "ID Hóa đơn", "number", "999"));

        String vRet = "/WEB-INF/views/tv2_nguyen_duc_anh/returns.jsp";
        w("UC122", "M06", "TV2", "/returns", vRet, "Khách tạo yêu cầu đổi trả hàng kèm sản phẩm cần đổi trả", p("orderId", "ID Đơn hàng", "number", "7"), p("customerId", "ID KH", "number", "1"), p("requestType", "Loại (RETURN/EXCHANGE)", "text", "EXCHANGE"), p("reason", "Lý do", "text", "Chật vai, đổi sang size lớn hơn"));
        r("UC123", "M06", "TV2", "/returns", vRet, "Xem danh sách yêu cầu đổi trả đang chờ xử lý", p("status", "Trạng thái", "text", ""), p("keyword", "Từ khóa", "text", ""));
        w("UC124", "M06", "TV2", "/returns", vRet, "Duyệt yêu cầu đổi trả hàng của khách", p("returnId", "ID Yêu cầu đổi trả", "number", "1"));
        w("UC125", "M06", "TV2", "/returns", vRet, "Nhận hàng trả về và nhập lại kho", p("returnId", "ID Yêu cầu", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("qty", "SL nhập lại", "number", "1"));

        // ===== TV3: LE MINH BACH - TH08442 (UC126 - UC181) =====
        String vPay = "/WEB-INF/views/tv3_le_minh_bach/payments.jsp";
        w("UC126", "M06", "TV3", "/payments", vPay, "Tạo yêu cầu hoàn tiền sau khi nhận hàng trả", p("orderId", "ID Đơn hàng", "number", "7"), p("amount", "Số tiền hoàn", "number", "390000"), p("method", "Phương thức", "text", "BANK"));
        w("UC127", "M06", "TV3", "/payments", vPay, "Hoàn tất hoàn tiền và cập nhật trạng thái thanh toán đơn hàng", p("refundId", "ID Phiếu hoàn", "number", "1"));
        w("UC128", "M06", "TV3", "/returns", vRet, "Xử lý đổi hàng sang size khác: trừ kho size mới và cộng kho size cũ", p("returnId", "ID Yêu cầu đổi", "number", "1"), p("warehouseId", "ID Kho", "number", "1"));
        w("UC129", "M06", "TV3", "/orders", vOrd, "Tự động hủy đơn hàng quá hạn chưa thanh toán online");
        r("UC130", "M06", "TV3", "/payments", vPay, "Thống kê số lượng và giá trị đơn hàng theo trạng thái");
        r("UC131", "M06", "TV3", "/orders", vOrd, "Xuất danh sách đơn hàng ra file Excel để đối soát", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        r("UC132", "M07", "TV3", "/payments", vPay, "Xem danh sách phương thức thanh toán (COD, VNPay, MoMo, chuyển khoản)", p("keyword", "Từ khóa", "text", ""));
        w("UC133", "M07", "TV3", "/payments", vPay, "Thêm mới phương thức thanh toán", p("methodCode", "Mã PT", "text", "VIETQR"), p("methodName", "Tên PT", "text", "Chuyển khoản VietQR Napas"), p("isOnline", "Online (true/false)", "text", "true"), p("displayOrder", "Thứ tự", "number", "4"));
        w("UC134", "M07", "TV3", "/payments", vPay, "Tạo bản ghi thanh toán khi khách chọn thanh toán COD", p("orderId", "ID Đơn hàng", "number", "7"), p("amount", "Số tiền", "number", "500000"));
        w("UC135", "M07", "TV3", "/payments", vPay, "Tạo yêu cầu thanh toán VNPay và lưu giao dịch chờ xử lý", p("orderId", "ID Đơn hàng", "number", "7"), p("amount", "Số tiền", "number", "500000"));
        w("UC136", "M07", "TV3", "/payments", vPay, "Xử lý kết quả thanh toán VNPay thành công (IPN callback)", p("txnRef", "Mã giao dịch", "text", "TXN-DN20261106"), p("gateway", "Cổng", "text", "VNPAY"), p("gatewayTxnNo", "Mã cổng TT", "text", "VNP999888"), p("amount", "Số tiền", "number", "500000"));
        w("UC137", "M07", "TV3", "/payments", vPay, "Tạo yêu cầu thanh toán qua ví MoMo", p("orderId", "ID Đơn hàng", "number", "7"), p("amount", "Số tiền", "number", "500000"));
        r("UC138", "M07", "TV3", "/payments", vPay, "Xem lịch sử các giao dịch thanh toán của một đơn hàng", p("orderId", "ID Đơn hàng (0=tất cả)", "number", "0"), p("keyword", "Từ khóa", "text", ""));
        w("UC139", "M07", "TV3", "/payments", vPay, "Tạo phiên đối soát COD với đơn vị vận chuyển theo kỳ", p("carrierId", "ID ĐVVC", "number", "1"), p("periodFrom", "Từ ngày", "date", "2026-11-01"), p("periodTo", "Đến ngày", "date", "2026-11-30"));
        w("UC140", "M07", "TV3", "/payments", vPay, "Xác nhận hoàn tất đối soát COD và ghi nhận tiền về", p("reconciliationId", "ID Phiên đối soát", "number", "1"));
        w("UC141", "M07", "TV3", "/payments", vPay, "Hoàn tiền qua cổng thanh toán cho đơn đã thanh toán online", p("paymentId", "ID Thanh toán", "number", "1"), p("gateway", "Cổng", "text", "VNPAY"), p("amount", "Số tiền hoàn", "number", "100000"));

        String vShip = "/WEB-INF/views/tv3_le_minh_bach/shipping.jsp";
        r("UC142", "M08", "TV3", "/shipping", vShip, "Xem danh sách tỉnh thành (34 đơn vị cấp tỉnh) kèm vùng giao hàng", p("keyword", "Tên tỉnh", "text", ""));
        w("UC143", "M08", "TV3", "/shipping", vShip, "Gán tỉnh thành vào vùng giao hàng để tính phí vận chuyển", p("provinceId", "ID Tỉnh", "number", "1"), p("zoneId", "ID Vùng", "number", "1"));
        r("UC144", "M08", "TV3", "/shipping", vShip, "Xem danh sách xã, phường, đặc khu theo tỉnh thành", p("provinceId", "ID Tỉnh", "number", "1"), p("keyword", "Từ khóa", "text", ""));
        r("UC145", "M08", "TV3", "/shipping", vShip, "Tìm kiếm xã phường theo tên gợi ý khi nhập địa chỉ", p("keyword", "Tên phường/xã", "text", "Láng"));
        w("UC146", "M08", "TV3", "/shipping", vShip, "Thêm mới xã phường đặc khu sau khi sắp xếp đơn vị hành chính", p("provinceId", "ID Tỉnh", "number", "1"), p("wardCode", "Mã phường", "text", "00999"), p("wardName", "Tên phường/xã", "text", "Phường Mới"), p("wardType", "Loại (WARD/COMMUNE)", "text", "WARD"));
        r("UC147", "M08", "TV3", "/shipping", vShip, "Xem danh sách vùng giao hàng kèm số tỉnh thành", p("keyword", "Từ khóa", "text", ""));
        r("UC148", "M08", "TV3", "/shipping", vShip, "Xem danh sách đơn vị vận chuyển đang hợp tác", p("keyword", "Từ khóa", "text", ""));
        w("UC149", "M08", "TV3", "/shipping", vShip, "Thêm mới đơn vị vận chuyển kèm địa chỉ API tích hợp", p("carrierCode", "Mã ĐVVC", "text", "JNT"), p("carrierName", "Tên ĐVVC", "text", "J&T Express"), p("apiEndpoint", "API URL", "text", "https://api.jtexpress.vn"), p("phone", "Hotline", "text", "19001088"));
        r("UC150", "M08", "TV3", "/shipping", vShip, "Xem danh sách dịch vụ vận chuyển theo từng đơn vị", p("keyword", "Từ khóa", "text", ""));
        r("UC151", "M08", "TV3", "/shipping", vShip, "Xem bảng phí vận chuyển theo vùng và khối lượng");
        w("UC152", "M08", "TV3", "/shipping", vShip, "Cập nhật phí vận chuyển và ngưỡng miễn phí giao hàng", p("feeId", "ID Biểu phí", "number", "1"), p("baseFee", "Phí cơ bản (đ)", "number", "25000"), p("freeShipThreshold", "Ngưỡng freeship (đ)", "number", "500000"));
        r("UC153", "M08", "TV3", "/shipping", vShip, "Tính phí vận chuyển cho đơn hàng theo tỉnh nhận và khối lượng", p("provinceId", "ID Tỉnh", "number", "1"), p("shippingMethodId", "ID Dịch vụ", "number", "1"), p("weightGram", "Khối lượng (g)", "number", "500"), p("orderAmount", "Giá trị đơn (đ)", "number", "390000"));
        w("UC154", "M08", "TV3", "/shipping", vShip, "Tạo vận đơn gửi đơn vị vận chuyển cho đơn hàng", p("orderId", "ID Đơn hàng", "number", "7"), p("carrierId", "ID ĐVVC", "number", "1"), p("shippingMethodId", "ID Dịch vụ", "number", "1"), p("trackingCode", "Mã vận đơn", "text", "VD-DN202601"), p("shippingFee", "Phí ship", "number", "25000"), p("codAmount", "Tiền thu hộ COD", "number", "0"));
        w("UC155", "M08", "TV3", "/shipping", vShip, "Cập nhật trạng thái vận đơn theo webhook của đơn vị vận chuyển", p("trackingCode", "Mã vận đơn", "text", "VD-DN202601"), p("newStatus", "Trạng thái", "text", "IN_TRANSIT"), p("location", "Vị trí", "text", "Kho trung chuyển Hà Nội"), p("note", "Ghi chú", "text", "Đang giao"));
        r("UC156", "M08", "TV3", "/shipping", vShip, "Tra cứu hành trình vận đơn theo mã vận đơn", p("trackingCode", "Mã vận đơn", "text", "VD"));
        r("UC157", "M08", "TV3", "/shipping", vShip, "Xem danh sách vận đơn giao trễ hoặc giao thất bại cần xử lý", p("keyword", "Từ khóa", "text", ""));

        String vPromo = "/WEB-INF/views/tv3_le_minh_bach/promotions.jsp";
        r("UC158", "M09", "TV3", "/promotions", vPromo, "Xem danh sách voucher kèm trạng thái hiệu lực và lượt dùng", p("keyword", "Mã/Tên voucher", "text", ""));
        w("UC159", "M09", "TV3", "/promotions", vPromo, "Thêm mới voucher giảm theo phần trăm, số tiền hoặc miễn phí vận chuyển", p("voucherCode", "Mã Voucher", "text", "DUNA15"), p("voucherName", "Tên CT", "text", "Ưu đãi DUNA 15%"), p("discountType", "Loại (PERCENT/FIXED)", "text", "PERCENT"), p("discountValue", "Giá trị", "number", "15"), p("maxDiscountAmount", "Giảm tối đa", "number", "200000"), p("minOrderValue", "Đơn tối thiểu", "number", "500000"), p("usageLimit", "Số lượt", "number", "100"), p("perUserLimit", "Lượt/người", "number", "1"), p("startDate", "Từ ngày", "date", "2026-01-01"), p("endDate", "Đến ngày", "date", "2027-06-30"));
        w("UC160", "M09", "TV3", "/promotions", vPromo, "Cập nhật điều kiện áp dụng và thời gian hiệu lực voucher", p("voucherId", "ID Voucher", "number", "1"), p("minOrderValue", "Đơn tối thiểu", "number", "500000"), p("endDate", "Hết hạn", "date", "2027-06-30"), p("usageLimit", "Số lượt", "number", "100"));
        w("UC161", "M09", "TV3", "/promotions", vPromo, "Bật tắt trạng thái voucher", p("voucherId", "ID Voucher", "number", "1"));
        r("UC162", "M09", "TV3", "/promotions", vPromo, "Kiểm tra mã voucher hợp lệ khi khách nhập tại bước thanh toán", p("keyword", "Mã Voucher", "text", "DUNA100"), p("orderAmount", "Giá trị đơn", "number", "600000"));
        w("UC163", "M09", "TV3", "/promotions", vPromo, "Ghi nhận lượt sử dụng voucher khi đặt hàng thành công", p("voucherId", "ID Voucher", "number", "1"), p("userId", "ID TK", "number", "4"), p("orderId", "ID Đơn", "number", "7"), p("discountAmount", "Tiền giảm", "number", "100000"));
        r("UC164", "M09", "TV3", "/promotions", vPromo, "Thống kê hiệu quả voucher theo số lượt dùng và tổng tiền giảm");
        r("UC165", "M09", "TV3", "/promotions", vPromo, "Xem danh sách chương trình khuyến mãi đang diễn ra", p("keyword", "Từ khóa", "text", ""));
        w("UC166", "M09", "TV3", "/promotions", vPromo, "Thêm mới chương trình khuyến mãi theo sự kiện (Black Friday, 11.11)", p("promotionName", "Tên CT", "text", "DUNA Smart Casual Week"), p("promoType", "Loại (PERCENT/FIXED)", "text", "PERCENT"), p("discountValue", "Mức giảm", "number", "15"), p("startDate", "Từ ngày", "date", "2026-11-01"), p("endDate", "Đến ngày", "date", "2027-01-31"));
        w("UC167", "M09", "TV3", "/promotions", vPromo, "Gán sản phẩm vào chương trình khuyến mãi", p("promotionId", "ID KM", "number", "1"), p("productId", "ID SP", "number", "1"));
        r("UC168", "M09", "TV3", "/promotions", vPromo, "Tính giá bán sau khuyến mãi của sản phẩm", p("productId", "ID SP", "number", "1"));
        r("UC169", "M09", "TV3", "/promotions", vPromo, "Xem danh sách các đợt flash sale và trạng thái", p("keyword", "Từ khóa", "text", ""));
        w("UC170", "M09", "TV3", "/promotions", vPromo, "Tạo mới đợt flash sale theo khung giờ vàng", p("title", "Tên đợt Flash Sale", "text", "Flash Sale Cuối Tuần DUNA"), p("startTime", "Bắt đầu", "text", "2026-11-27 20:00"), p("endTime", "Kết thúc", "text", "2026-11-27 22:00"));
        w("UC171", "M09", "TV3", "/promotions", vPromo, "Thêm biến thể sản phẩm vào flash sale kèm giá và giới hạn số lượng", p("flashSaleId", "ID Flash Sale", "number", "1"), p("variantId", "ID biến thể", "number", "1"), p("salePrice", "Giá sale", "number", "299000"), p("qtyLimit", "Giới hạn SL", "number", "20"));
        w("UC172", "M09", "TV3", "/promotions", vPromo, "Tự động cập nhật trạng thái flash sale theo khung giờ");
        w("UC173", "M09", "TV3", "/promotions", vPromo, "Ghi nhận bán hàng flash sale và kiểm tra giới hạn số lượng", p("flashItemId", "ID Flash Item", "number", "1"));
        r("UC174", "M09", "TV3", "/promotions", vPromo, "Xem sản phẩm flash sale đang diễn ra kèm phần trăm giảm");

        String vLoy = "/WEB-INF/views/tv3_le_minh_bach/loyalty.jsp";
        w("UC175", "M10", "TV3", "/loyalty", vLoy, "Tạo tài khoản tích điểm cho khách hàng mới", p("customerId", "ID Khách hàng", "number", "1"));
        r("UC176", "M10", "TV3", "/loyalty", vLoy, "Xem số dư điểm và hạng thành viên của khách hàng", p("customerId", "ID Khách hàng", "number", "2"));
        w("UC177", "M10", "TV3", "/loyalty", vLoy, "Cộng điểm thưởng khi đơn hàng hoàn tất theo hệ số hạng thành viên", p("accountId", "ID Ví điểm", "number", "1"), p("orderId", "ID Đơn", "number", "7"), p("points", "Số điểm cộng", "number", "50"), p("description", "Nội dung", "text", "Tích điểm đơn hoàn tất"));
        w("UC178", "M10", "TV3", "/loyalty", vLoy, "Trừ điểm khi khách dùng điểm để thanh toán đơn hàng", p("accountId", "ID Ví điểm", "number", "2"), p("orderId", "ID Đơn", "number", "7"), p("points", "Số điểm trừ", "number", "10"), p("description", "Nội dung", "text", "Đổi điểm giảm giá đơn"));
        w("UC179", "M10", "TV3", "/loyalty", vLoy, "Điều chỉnh điểm thủ công kèm lý do", p("accountId", "ID Ví điểm", "number", "1"), p("deltaPoints", "Điểm +/-", "number", "20"), p("reason", "Lý do", "text", "Thưởng sinh nhật hội viên"));
        r("UC180", "M10", "TV3", "/loyalty", vLoy, "Xem lịch sử giao dịch điểm thưởng của khách hàng", p("customerId", "ID KH (0=tất cả)", "number", "0"), p("txnType", "Loại (EARN/REDEEM/ADJUST)", "text", ""));
        r("UC181", "M10", "TV3", "/loyalty", vLoy, "Xem danh sách quà đổi điểm đang áp dụng", p("keyword", "Từ khóa", "text", ""));

        // ===== TV4: NGUYEN KIEU AN - TH08490 (UC182 - UC250) =====
        w("UC182", "M10", "TV4", "/loyalty", vLoy, "Thêm mới quà đổi điểm gắn với voucher", p("rewardName", "Tên quà", "text", "Voucher DUNA 100K"), p("pointsRequired", "Điểm đổi", "number", "200"), p("stockQuantity", "Số lượng kho", "number", "50"));
        w("UC183", "M10", "TV4", "/loyalty", vLoy, "Khách hàng đổi quà bằng điểm thưởng", p("accountId", "ID Ví điểm", "number", "3"), p("rewardId", "ID Quà", "number", "1"), p("pointsCost", "Điểm trừ", "number", "100"));

        String vRev = "/WEB-INF/views/tv4_nguyen_kieu_an/reviews.jsp";
        r("UC184", "M11", "TV4", "/reviews", vRev, "Xem đánh giá đã duyệt của sản phẩm kèm ảnh khách hàng", p("productId", "ID SP", "number", "1"));
        w("UC185", "M11", "TV4", "/reviews", vRev, "Gửi đánh giá sản phẩm sau khi mua hàng thành công", p("productId", "ID SP", "number", "1"), p("rating", "Số sao (1-5)", "number", "5"), p("fitFeedback", "Form (TOO_SMALL/TRUE_TO_SIZE/TOO_LARGE)", "text", "TRUE_TO_SIZE"), p("content", "Nhận xét", "text", "Vải mát, đứng form rất đẹp"));
        r("UC186", "M11", "TV4", "/reviews", vRev, "Xem danh sách đánh giá chờ kiểm duyệt", p("keyword", "Từ khóa", "text", ""));
        w("UC187", "M11", "TV4", "/reviews", vRev, "Duyệt đánh giá để hiển thị công khai", p("reviewId", "ID Đánh giá", "number", "1"));
        w("UC188", "M11", "TV4", "/reviews", vRev, "Shop phản hồi đánh giá của khách hàng", p("reviewId", "ID Đánh giá", "number", "1"), p("content", "Nội dung trả lời", "text", "DUNA cảm ơn quý khách đã tin tưởng!"));
        r("UC189", "M11", "TV4", "/reviews", vRev, "Thống kê điểm đánh giá trung bình và phản hồi về size của sản phẩm");

        String vSup = "/WEB-INF/views/tv4_nguyen_kieu_an/support.jsp";
        w("UC190", "M11", "TV4", "/support", vSup, "Khách hàng tạo yêu cầu hỗ trợ gắn với đơn hàng", p("customerId", "ID KH", "number", "1"), p("orderId", "ID Đơn", "number", "7"), p("category", "Phân loại (SIZE_ADVICE/ORDER/RETURN)", "text", "SIZE_ADVICE"), p("subject", "Tiêu đề", "text", "Hỗ trợ chọn size sơ mi"), p("priority", "Ưu tiên (LOW/NORMAL/HIGH/URGENT)", "text", "NORMAL"));
        r("UC191", "M11", "TV4", "/support", vSup, "Xem danh sách yêu cầu hỗ trợ theo trạng thái và mức ưu tiên", p("keyword", "Mã Ticket", "text", ""));
        w("UC192", "M11", "TV4", "/support", vSup, "Phân công nhân viên chăm sóc xử lý yêu cầu hỗ trợ", p("ticketId", "ID Ticket", "number", "1"), p("staffUserId", "ID Nhân viên", "number", "3"));
        w("UC193", "M11", "TV4", "/support", vSup, "Gửi tin nhắn phản hồi trong yêu cầu hỗ trợ", p("ticketId", "ID Ticket", "number", "1"), p("content", "Nội dung tin nhắn", "text", "DUNA đã tiếp nhận và tư vấn size phù hợp cho anh."));
        r("UC194", "M11", "TV4", "/support", vSup, "Xem toàn bộ hội thoại của một yêu cầu hỗ trợ", p("ticketId", "ID Ticket", "number", "1"), p("keyword", "Từ khóa", "text", ""));
        r("UC195", "M11", "TV4", "/support", vSup, "Xem danh sách câu hỏi thường gặp theo nhóm", p("keyword", "Từ khóa", "text", ""));
        w("UC196", "M11", "TV4", "/support", vSup, "Thêm mới câu hỏi thường gặp (chính sách đổi trả, hướng dẫn chọn size)", p("faqGroup", "Nhóm FAQ", "text", "Đổi trả"), p("question", "Câu hỏi", "text", "DUNA hỗ trợ đổi size trong bao lâu?"), p("answer", "Trả lời", "text", "Hỗ trợ đổi size trong 15 ngày trên toàn hệ thống."));

        String vMkt = "/WEB-INF/views/tv4_nguyen_kieu_an/marketing.jsp";
        r("UC197", "M12", "TV4", "/marketing", vMkt, "Xem danh sách banner theo vị trí hiển thị trên website", p("keyword", "Vị trí", "text", ""));
        w("UC198", "M12", "TV4", "/marketing", vMkt, "Thêm mới banner quảng cáo kèm ảnh và liên kết", p("title", "Tiêu đề Banner", "text", "BST Công Sở DUNA 2026"), p("imageUrl", "URL Ảnh", "text", "img/duna-logo.png"), p("linkUrl", "Liên kết", "text", "/ProductServlet"), p("position", "Vị trí (HOME_HERO/SIDEBAR)", "text", "HOME_HERO"), p("startDate", "Từ ngày", "date", "2026-11-01"), p("endDate", "Đến ngày", "date", "2027-03-31"));
        r("UC199", "M12", "TV4", "/marketing", vMkt, "Xem danh sách bài viết phối đồ theo chuyên mục", p("keyword", "Từ khóa", "text", ""));
        w("UC200", "M12", "TV4", "/marketing", vMkt, "Soạn bài viết mới ở trạng thái nháp", p("title", "Tiêu đề bài", "text", "Cách phối Áo Polo & Quần Âu"), p("slug", "Slug", "text", "cach-phoi-ao-polo-quan-au"), p("summary", "Tóm tắt", "text", "Gợi ý phong cách lịch lãm mỗi ngày"), p("content", "Nội dung", "text", "Chọn màu trung tính kết hợp thắt lưng da."));
        w("UC201", "M12", "TV4", "/marketing", vMkt, "Xuất bản bài viết lên website", p("postId", "ID Bài viết", "number", "1"));
        r("UC202", "M12", "TV4", "/marketing", vMkt, "Xem bài viết theo đường dẫn và tăng lượt xem", p("slug", "Slug bài viết", "text", "cach-phoi-ao-polo-quan-au"));
        w("UC203", "M12", "TV4", "/marketing", vMkt, "Thêm mới chuyên mục bài viết", p("name", "Tên chuyên mục", "text", "Phối đồ công sở"), p("slug", "Slug", "text", "phoi-do-cong-so"));
        w("UC204", "M12", "TV4", "/marketing", vMkt, "Đăng ký nhận bản tin khuyến mãi qua email", p("email", "Email đăng ký", "text", "subscriber@duna.vn"));

        String vNot = "/WEB-INF/views/tv4_nguyen_kieu_an/notifications.jsp";
        r("UC205", "M13", "TV4", "/notifications", vNot, "Xem danh sách mẫu thông báo theo kênh gửi", p("channel", "Kênh (EMAIL/SMS/INAPP)", "text", ""), p("keyword", "Mã mẫu", "text", ""));
        w("UC206", "M13", "TV4", "/notifications", vNot, "Thêm mới mẫu email xác nhận đơn hàng", p("templateCode", "Mã mẫu", "text", "ORDER_CONFIRMED_V2"), p("channel", "Kênh", "text", "EMAIL"), p("subject", "Tiêu đề", "text", "DUNA xác nhận đơn hàng"), p("body", "Nội dung", "text", "Cảm ơn quý khách đã mua sắm tại DUNA."));
        w("UC207", "M13", "TV4", "/notifications", vNot, "Tạo thông báo trong ứng dụng khi đơn hàng đổi trạng thái", p("orderId", "ID Đơn", "number", "7"), p("templateId", "ID Mẫu", "number", "1"), p("title", "Tiêu đề TB", "text", "Đơn hàng đã xác nhận"));
        r("UC208", "M13", "TV4", "/notifications", vNot, "Xem danh sách thông báo chưa đọc của người dùng", p("userId", "ID TK", "number", "1"), p("keyword", "Từ khóa", "text", ""));
        w("UC209", "M13", "TV4", "/notifications", vNot, "Đánh dấu thông báo đã đọc", p("notificationId", "ID Thông báo", "number", "1"));
        w("UC210", "M13", "TV4", "/notifications", vNot, "Tạo chiến dịch email marketing gửi theo nhóm khách hàng", p("campaignName", "Tên chiến dịch", "text", "Tri ân Hội viên VIP Tháng 11"), p("templateId", "ID Mẫu", "number", "1"), p("targetGroupId", "ID Nhóm KH", "number", "1"));
        w("UC211", "M13", "TV4", "/notifications", vNot, "Lên lịch gửi chiến dịch email và cập nhật trạng thái sau khi gửi", p("campaignId", "ID Chiến dịch", "number", "1"), p("scheduledAt", "Thời gian gửi", "text", "2026-11-20 09:00"));
        r("UC212", "M13", "TV4", "/notifications", vNot, "Xem nhật ký gửi email và SMS thất bại để gửi lại", p("keyword", "Email/SĐT nhận", "text", ""));

        String vPos = "/WEB-INF/views/tv4_nguyen_kieu_an/pos.jsp";
        r("UC213", "M14", "TV4", "/pos", vPos, "Xem danh sách cửa hàng và kho liên kết", p("keyword", "Từ khóa", "text", ""));
        w("UC214", "M14", "TV4", "/pos", vPos, "Thêm mới cửa hàng bán lẻ", p("storeCode", "Mã CH", "text", "DUNA-HP01"), p("storeName", "Tên cửa hàng", "text", "DUNA Hải Phòng"), p("address", "Địa chỉ", "text", "Lê Lợi, Hải Phòng"), p("phone", "SĐT", "text", "02253888999"));
        w("UC215", "M14", "TV4", "/pos", vPos, "Mở ca bán hàng tại quầy và nhập tiền đầu ca", p("storeId", "ID CH", "number", "1"), p("openingCash", "Tiền đầu ca (đ)", "number", "2000000"));
        r("UC216", "M14", "TV4", "/pos", vPos, "Tra cứu sản phẩm tại quầy bằng quét mã vạch", p("keyword", "Barcode / SKU", "text", "8936"), p("warehouseId", "ID Kho", "number", "1"));
        w("UC217", "M14", "TV4", "/pos", vPos, "Bán hàng tại quầy: tạo đơn POS, trừ tồn kho và ghi nhận tiền mặt", p("storeId", "ID CH", "number", "1"), p("warehouseId", "ID Kho", "number", "1"), p("sessionId", "ID Ca POS", "number", "1"), p("variantId", "ID Biến thể", "number", "1"), p("quantity", "SL", "number", "1"));
        w("UC218", "M14", "TV4", "/pos", vPos, "Đóng ca bán hàng và đối chiếu tiền mặt thực tế", p("sessionId", "ID Ca POS", "number", "999"), p("closingCash", "Tiền chốt két", "number", "2000000"));
        r("UC219", "M14", "TV4", "/pos", vPos, "Báo cáo doanh thu theo ca bán hàng", p("storeId", "ID CH (0=tất cả)", "number", "0"));
        r("UC220", "M14", "TV4", "/pos", vPos, "Xem lịch sử ca bán hàng theo thu ngân", p("cashierId", "ID Thu ngân (0=tất cả)", "number", "0"), p("statusFilter", "Trạng thái (OPEN/CLOSED)", "text", ""));

        String vHr = "/WEB-INF/views/tv4_nguyen_kieu_an/hr.jsp";
        r("UC221", "M15", "TV4", "/hr", vHr, "Xem danh sách nhân viên theo cửa hàng và phòng ban", p("keyword", "Tên / Mã NV", "text", ""));
        w("UC222", "M15", "TV4", "/hr", vHr, "Thêm mới nhân viên và liên kết tài khoản đăng nhập", p("employeeCode", "Mã NV", "text", "NV-TEST01"), p("fullName", "Họ tên", "text", "Phạm Minh Tuấn"), p("phone", "SĐT", "text", "0977665544"), p("email", "Email", "text", "tuan.nv@duna.vn"), p("birthDate", "Ngày sinh", "date", "1999-04-12"), p("storeId", "ID CH", "number", "1"));
        w("UC223", "M15", "TV4", "/hr", vHr, "Cho nhân viên nghỉ việc và khóa tài khoản đăng nhập", p("employeeId", "ID NV", "number", "999"));
        r("UC224", "M15", "TV4", "/hr", vHr, "Xem danh sách phòng ban và chức vụ kèm lương cơ bản", p("keyword", "Từ khóa", "text", ""));
        w("UC225", "M15", "TV4", "/hr", vHr, "Thêm mới ca làm việc (ca sáng, ca chiều, ca tối)", p("shiftName", "Tên ca", "text", "Ca Tối Cuối Tuần"), p("startTime", "Bắt đầu", "text", "18:00"), p("endTime", "Kết thúc", "text", "22:00"));
        w("UC226", "M15", "TV4", "/hr", vHr, "Phân ca làm việc cho nhân viên theo ngày", p("employeeId", "ID NV", "number", "1"), p("shiftId", "ID Ca", "number", "1"), p("storeId", "ID CH", "number", "1"), p("workDate", "Ngày làm", "date", "2026-11-18"));
        r("UC227", "M15", "TV4", "/hr", vHr, "Xem lịch phân ca của cửa hàng theo tuần", p("storeId", "ID CH (0=tất cả)", "number", "0"), p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        w("UC228", "M15", "TV4", "/hr", vHr, "Chấm công vào ca và đánh dấu đi trễ", p("employeeId", "ID NV", "number", "1"), p("workDate", "Ngày làm", "date", "2026-11-17"));
        w("UC229", "M15", "TV4", "/hr", vHr, "Chấm công ra ca và ghi nhận giờ kết thúc", p("employeeId", "ID NV", "number", "1"), p("workDate", "Ngày làm", "date", "2026-11-17"));
        r("UC230", "M15", "TV4", "/hr", vHr, "Báo cáo chấm công tháng: số ngày đi làm, đi trễ và vắng mặt", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));

        String vFin = "/WEB-INF/views/tv4_nguyen_kieu_an/finance.jsp";
        r("UC231", "M16", "TV4", "/finance", vFin, "Xem danh sách chi phí vận hành theo khoảng ngày", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"), p("keyword", "Loại chi phí", "text", ""));
        w("UC232", "M16", "TV4", "/finance", vFin, "Thêm mới loại chi phí (thuê mặt bằng, marketing, lương)", p("categoryName", "Tên loại chi phí", "text", "Chi phí quảng cáo TikTok"));
        w("UC233", "M16", "TV4", "/finance", vFin, "Ghi nhận khoản chi phí phát sinh", p("categoryId", "ID Loại CP", "number", "1"), p("storeId", "ID CH", "number", "1"), p("amount", "Số tiền", "number", "1500000"), p("expenseDate", "Ngày chi", "date", "2026-11-17"), p("description", "Nội dung", "text", "Chi phí điện nước cửa hàng"));
        w("UC234", "M16", "TV4", "/finance", vFin, "Tự động tổng hợp doanh thu ngày hôm trước vào bảng báo cáo");
        r("UC235", "M16", "TV4", "/finance", vFin, "Xem bảng tổng hợp doanh thu theo ngày và kênh bán", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        r("UC236", "M16", "TV4", "/finance", vFin, "Báo cáo doanh thu theo tháng trong năm", p("year", "Năm", "number", "2026"));
        r("UC237", "M16", "TV4", "/finance", vFin, "Báo cáo doanh thu theo danh mục sản phẩm");
        r("UC238", "M16", "TV4", "/finance", vFin, "Báo cáo doanh thu theo kênh bán và theo cửa hàng");
        r("UC239", "M16", "TV4", "/finance", vFin, "Top 10 sản phẩm bán chạy theo doanh thu trong kỳ", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        r("UC240", "M16", "TV4", "/finance", vFin, "Báo cáo lợi nhuận gộp theo sản phẩm (doanh thu trừ giá vốn)");
        r("UC241", "M16", "TV4", "/finance", vFin, "Báo cáo giá trị tồn kho theo từng kho hàng");
        r("UC242", "M16", "TV4", "/finance", vFin, "Danh sách top khách hàng VIP chi tiêu cao nhất");
        r("UC243", "M16", "TV4", "/finance", vFin, "Báo cáo tỷ lệ hủy đơn và đổi trả theo tháng", p("year", "Năm", "number", "2026"));
        r("UC244", "M16", "TV4", "/finance", vFin, "Thống kê khách hàng mới theo tháng");
        r("UC245", "M16", "TV4", "/finance", vFin, "Báo cáo lợi nhuận ròng tháng (doanh thu trừ giá vốn và chi phí vận hành)", p("fromDate", "Từ ngày", "date", "2026-01-01"), p("toDate", "Đến ngày", "date", "2027-12-31"));
        r("UC246", "M16", "TV4", "/finance", vFin, "Bảng điều khiển tổng quan: đơn hôm nay, doanh thu, tồn thấp, hỗ trợ và đổi trả chờ xử lý");

        String vSys = "/WEB-INF/views/tv4_nguyen_kieu_an/system.jsp";
        r("UC247", "M17", "TV4", "/system", vSys, "Xem danh sách cấu hình hệ thống", p("keyword", "Từ khóa", "text", ""));
        w("UC248", "M17", "TV4", "/system", vSys, "Cập nhật giá trị cấu hình (VAT, ngưỡng miễn phí vận chuyển, thời gian giữ hàng)", p("settingKey", "Khóa cấu hình", "text", "VAT_RATE"), p("settingValue", "Giá trị", "text", "8"));
        r("UC249", "M17", "TV4", "/system", vSys, "Xem danh sách công việc chạy ngầm và kết quả lần chạy gần nhất", p("keyword", "Từ khóa", "text", ""));
        w("UC250", "M17", "TV4", "/system", vSys, "Bật tắt và đổi lịch chạy của công việc chạy ngầm", p("jobName", "Tên Job", "text", "DAILY_REVENUE_JOB"), p("enabled", "Bật (true/false)", "text", "true"), p("cronExpression", "Lịch Cron", "text", "0 0 2 * * ?"));
    }

    private UcRegistry() {
    }

    private static ParamSpec p(String name, String label, String type, String def) {
        return new ParamSpec(name, label, type, def);
    }

    private static void r(String code, String mod, String ownerCode, String route, String jspView, String title, ParamSpec... params) {
        REGISTRY.put(code, new UcMeta(code, mod, ownerLabel(ownerCode), route, jspView, title, "READ",
                params == null ? Collections.<ParamSpec>emptyList() : Arrays.asList(params)));
    }

    private static void w(String code, String mod, String ownerCode, String route, String jspView, String title, ParamSpec... params) {
        REGISTRY.put(code, new UcMeta(code, mod, ownerLabel(ownerCode), route, jspView, title, "WRITE",
                params == null ? Collections.<ParamSpec>emptyList() : Arrays.asList(params)));
    }

    private static String ownerLabel(String ownerCode) {
        if ("TV1".equals(ownerCode)) return "TV1 • Nguyễn Ngọc Minh";
        if ("TV2".equals(ownerCode)) return "TV2 • Nguyễn Đức Anh";
        if ("TV3".equals(ownerCode)) return "TV3 • Lê Minh Bách";
        return "TV4 • Nguyễn Kiều An";
    }

    public static UcMeta findByCode(String code) {
        return code == null ? null : REGISTRY.get(code.toUpperCase());
    }

    public static List<UcMeta> findAll() {
        return new ArrayList<>(REGISTRY.values());
    }

    public static List<UcMeta> findByRoute(String route) {
        List<UcMeta> list = new ArrayList<>();
        if (route == null) return list;
        String normalized = "/stores".equals(route) ? "/pos" : route;
        for (UcMeta m : REGISTRY.values()) {
            if (normalized.equals(m.getRoute())) {
                list.add(m);
            }
        }
        return list;
    }

    public static List<UcMeta> filter(String module, String owner, String keyword) {
        String mod = module == null ? "" : module.trim().toUpperCase();
        String own = owner == null ? "" : owner.trim().toUpperCase();
        String kw = keyword == null ? "" : keyword.trim().toLowerCase();
        List<UcMeta> list = new ArrayList<>();
        for (UcMeta m : REGISTRY.values()) {
            if (!mod.isEmpty() && !mod.equals(m.getModule())) continue;
            if (!own.isEmpty() && !m.getOwner().toUpperCase().startsWith(own)) continue;
            if (!kw.isEmpty() && !m.getCode().toLowerCase().contains(kw) && !m.getTitle().toLowerCase().contains(kw)) continue;
            list.add(m);
        }
        return list;
    }
}
