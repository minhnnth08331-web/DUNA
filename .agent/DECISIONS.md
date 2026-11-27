# Nhật Ký Quyết Định Kỹ Thuật (Architecture Decision Records - ADR)
*Lưu trữ bởi Thư ký dự án (Claude Mem / Secretary Persona)*

---

## [ADR-001] Khóa Chuẩn Bytecode Java 8 (Bytecode Version 52.0)
- **Ngày ghi nhận:** 13/11/2026
- **Bối cảnh:** Khi khởi động `mvn tomcat7:run` trên môi trường Java 21, Tomcat 7 bị crash do lỗi `UnsupportedClassVersionError: Controller/AuthFilter has been compiled by a more recent version of the Java Runtime (class file version 69.0), this version of the Java Runtime only recognizes class file versions up to 65.0`.
- **Nguyên nhân:** Lệnh biên dịch trước đó sử dụng trình biên dịch Java 25 (version 69.0), không tương thích với JVM của Tomcat.
- **Quyết định:** 
  1. Khóa cứng cấu hình `maven-compiler-plugin` trong `pom.xml` ở `<source>1.8</source>` và `<target>1.8</target>`.
  2. Mọi lệnh biên dịch thủ công bắt buộc truyền cờ `--release 8`.
  3. Cả 15 Servlet/Controller đều được recompile về bytecode 52.0.

---

## [ADR-002] Vá Lỗ Hổng Mật Khẩu Cookie & Phân Quyền AuthFilter
- **Ngày ghi nhận:** 13/11/2026
- **Bối cảnh:** QA phát hiện lưu mật khẩu thô trong cookie `yn_pass` 30 ngày và `AuthFilter.java` bỏ sót các servlet quản trị (`ToggleEmployeeStatusServlet`, `AddEmployeeServlet`, `ChangeCredentialsServlet`).
- **Quyết định:**
  1. Xóa hoàn toàn cookie `yn_pass`. Chỉ lưu `yn_user` kèm `HttpOnly`.
  2. Mở rộng bộ lọc `AuthFilter` chặn triệt để nhân viên `EMPLOYEE` gửi request vào các servlet quản lý và admin-dashboard.

---

## [ADR-003] Bọc An Toàn Cho Các Tham Số Integer ID
- **Ngày ghi nhận:** 13/11/2026
- **Bối cảnh:** `OrderServlet.java` dòng 67 parse ID trực tiếp không bọc try-catch gây sập HTTP 500 khi ID rỗng.
- **Quyết định:** Mọi truy vấn ID từ `HttpServletRequest` phải kiểm tra `null/empty` và bọc trong `try-catch NumberFormatException`.

---

## [ADR-004] Chuyển Đổi Kiến Trúc Sang 100 Bảng / 300 UC (`DUNA_MensWear`) & 4 Tầng MVC
- **Ngày ghi nhận:** 17/11/2026
- **Quyết định:**
  1. CSDL chuẩn là `DUNA_MensWear` (**100 bảng**, `17` module `M01–M17`) tại `database/01_DUNA_Schema_100_Bang.sql`, đồng bộ `database/02_DUNA_300UC_SQL.sql` (`UC001–UC300`) và [Nhom6_300_usecase_CHUAN_HOA_DUNA.xlsx](file:///d:/fpt/DUNA/Nhom6_300_usecase_CHUAN_HOA_DUNA.xlsx) (UI chỉ gồm `Chuẩn` và `Trung bình`, `0` CRUD lệch).
  2. Tổ chức mã nguồn 4 tầng (`controller` -> `service` -> `dao` -> `model`) tách theo 4 package thành viên (`tv1_nguyen_ngoc_minh`, `tv2_nguyen_duc_anh`, `tv3_le_minh_bach`, `tv4_nguyen_kieu_an`) và tầng `com.duna.common.{filter,util}` (`DBConnection`, `BaseDAO`, `BaseServlet`, `AuthFilter`).
  3. Giữ nguyên giao diện quen thuộc của `DUNA` (`theme.css?v=duna_v4`, `style.css?v=duna_v4`, `login.jsp`, `footer.jsp`, `.navbar`) cho toàn bộ JSP dưới `WEB-INF/views/`.

---

## [ADR-005] Chuẩn Hóa Quy Mô Về Đúng 250 Use Case (`UC001–UC250`) Trên 17 Module & 100 Bảng
- **Ngày ghi nhận:** 27/11/2026
- **Bối cảnh:** Theo chuẩn kiểm định `Lab4.1` (giới hạn `250` Use Case cho Nhóm 6) và yêu cầu giữ nguyên 17 module (`M01–M17`), toàn bộ 100 bảng `DUNA_MensWear` và đồng bộ lại kịch bản SQL `database/DUNA_MensWear.sql`.
- **Quyết định:**
  1. Tinh giản 50 UC trùng lặp/quá chi li không gắn cứng vào giao diện chính và không làm bảng nào bị bỏ trống, giữ nguyên **100/100 bảng** được bao phủ và **250/250 UC** (`UC001–UC250`) chia đều cho 4 thành viên (`TV1: UC001–UC071 / 71 UC / 25.46%`, `TV2: UC072–UC125 / 54 UC / 25.10%`, `TV3: UC126–UC181 / 56 UC / 24.69%`, `TV4: UC182–UC250 / 69 UC / 24.74%`, tổng `958.2 giờ` / `5.99 MM`).
  2. Xuất file Excel chuẩn [Nhom6_250_usecase_CHUAN_HOA_DUNA.xlsx](file:///d:/fpt/DUNA/Nhom6_250_usecase_CHUAN_HOA_DUNA.xlsx) (`250/250 Đạt`, `0 CRUD Lệch`, `0 Thiếu SQL`, chỉ giữ nhãn UI `Chuẩn`/`Trung bình`) và xóa file `Nhom6_300_usecase_CHUAN_HOA_DUNA.xlsx`.
  3. Đồng bộ [DUNA_MensWear.sql](file:///d:/fpt/DUNA/database/DUNA_MensWear.sql) (header 250 UC, sửa SĐT `NV003` thành `0900000003`, bổ sung 4 danh mục con `11–14`, chuẩn hóa `SP001–SP100` và SKU `product_variants`/`order_items`), đồng thời refactor toàn bộ `UcRegistry`, `Tv1..Tv4UcDispatcher`, `UcWorkbenchServlet`, DAO/Service/Controller, JSP, `DunaArchitectureAndUcTest` và `DUNA_Slide_Thuyet_Trinh.html` về `UC001–UC250`.
