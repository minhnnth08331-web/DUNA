package com.duna.tv1_nguyen_ngoc_minh.controller;

import com.duna.common.uc.Tv1UcDispatcher;
import com.duna.common.uc.UcRegistry;
import com.duna.common.util.BaseServlet;
import com.duna.common.util.ExcelExportUtil;
import com.duna.common.util.RequestUtil;
import com.duna.tv1_nguyen_ngoc_minh.dao.CustomerDAO;
import com.duna.tv1_nguyen_ngoc_minh.service.CustomerService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller M02 - Khach hang, Hang thanh vien & Ho so CRM (UC026 - UC038) + TV4 Ho so hinh the, So thich, Wishlist, Size, Loyalty & Review.
 * Tac gia: Nguyen Ngoc Minh - TH08331 & Nguyen Kieu An - TH08490
 */
@WebServlet(name = "CustomerServlet", urlPatterns = {"/customers", "/CustomerServlet"})
public class CustomerServlet extends BaseServlet {
    private final CustomerService customerService = new CustomerService();
    private final CustomerDAO customerDAO = new CustomerDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String uc = RequestUtil.getString(req, "uc", "");
        String tab = RequestUtil.getString(req, "tab", "");
        String action = RequestUtil.getString(req, "action", "");
        String search = RequestUtil.getString(req, "search", RequestUtil.getString(req, "keyword", ""));
        String rank = RequestUtil.getString(req, "rank", "");
        String status = RequestUtil.getString(req, "status", "");
        int customerId = RequestUtil.getInt(req, "customerId", 0);
        int page = Math.max(1, RequestUtil.getInt(req, "page", 1));
        int pageSize = 1000;

        if ("exportSizeLogs".equalsIgnoreCase(action)) {
            List<Map<String, Object>> logs = customerService.listSizeConsultationLogs(customerId);
            List<Map<String, Object>> out = new ArrayList<>();
            for (Map<String, Object> r : logs) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("ID", r.get("consultation_id"));
                m.put("Khách hàng", r.get("full_name"));
                m.put("Mã SP", r.get("product_code"));
                m.put("Sản phẩm", r.get("product_name"));
                m.put("Chiều cao (cm)", r.get("input_height_cm"));
                m.put("Cân nặng (kg)", r.get("input_weight_kg"));
                m.put("Size gợi ý", r.get("size_code"));
                m.put("Thời gian tư vấn", r.get("consulted_at"));
                out.add(m);
            }
            ExcelExportUtil.writeExcel(resp, "DUNA_LichSuTuVanSize.xlsx", "TuVanSize", out);
            return;
        }

        if ("/customers".equals(req.getServletPath())) {
            String activeUc = uc.isEmpty() ? "UC026" : uc.toUpperCase();
            String activeTab = resolveTab(tab, activeUc);
            UcRegistry.UcMeta meta = UcRegistry.findByCode(activeUc);
            List<Map<String, Object>> rows = Tv1UcDispatcher.execute(activeUc, req);
            if (wantsJson(req)) {
                writeOkJson(resp, activeUc, "Thanh cong", rows);
                return;
            }
            req.setAttribute("activeTab", activeTab);
            req.setAttribute("selectedCustomerId", customerId);
            req.setAttribute("keyword", search);
            req.setAttribute("customerList", customerService.listCustomerDropdown());

            if ("body".equals(activeTab)) {
                req.setAttribute("bodyShapes", customerService.listBodyShapes());
                req.setAttribute("measurements", customerService.listMeasurements(customerId));
                req.setAttribute("weightHistories", customerService.listWeightHistories(customerId));
            } else if ("style".equals(activeTab)) {
                int targetCid = customerId > 0 ? customerId : 1;
                req.setAttribute("selectedCustomerId", targetCid);
                req.setAttribute("stylePref", customerService.getStylePreference(targetCid));
                req.setAttribute("productWishlist", customerService.listProductWishlist(customerId));
                req.setAttribute("outfitWishlist", customerService.listOutfitWishlist(customerId));
                req.setAttribute("productOptions", customerService.listSimpleProducts());
                req.setAttribute("outfitOptions", customerService.listSimpleOutfits());
            } else if ("size".equals(activeTab)) {
                req.setAttribute("favoriteSizes", customerService.listFavoriteSizes(customerId));
                req.setAttribute("consultationLogs", customerService.listSizeConsultationLogs(customerId));
                req.setAttribute("productOptions", customerService.listSimpleProducts());
                req.setAttribute("sizeOptions", customerService.listSimpleSizes());
            } else if ("loyalty".equals(activeTab)) {
                req.setAttribute("loyaltyAccounts", customerService.listLoyaltyAccounts(search));
                req.setAttribute("loyaltyTxns", customerService.listLoyaltyTransactions(customerId));
            } else if ("reviews".equals(activeTab)) {
                String fitFilter = RequestUtil.getString(req, "fitFilter", "");
                String sortBy = RequestUtil.getString(req, "sortBy", "rating_desc");
                req.setAttribute("fitFilter", fitFilter);
                req.setAttribute("sortBy", sortBy);
                req.setAttribute("fitSummary", customerService.listFitFeedbackSummary());
                req.setAttribute("materialStats", customerService.listMaterialReviewStats());
                req.setAttribute("filteredReviews", customerService.listCustomerReviewsFiltered(search, fitFilter, sortBy));
                req.setAttribute("variantOptions", customerService.listVariantOptionsForFeedback());
            }

            setResultRows(req, activeUc, meta != null ? activeUc + " — " + meta.getTitle() : "Hồ sơ Khách hàng & Hạng VIP M02", rows);
            forwardView(req, resp, "/WEB-INF/views/tv1_nguyen_ngoc_minh/customers.jsp");
            return;
        }

        if ("UC031".equalsIgnoreCase(uc) || "UC035".equalsIgnoreCase(uc)) {
            List<Map<String, Object>> rows = "UC031".equalsIgnoreCase(uc)
                    ? customerService.listTiers(search)
                    : customerService.listGroups(search);
            writeOkJson(resp, uc, "Thanh cong", rows);
            return;
        }

        String searchType = RequestUtil.getString(req, "searchType", "");
        String expiring = RequestUtil.getString(req, "expiring", "");

        List<Map<String, Object>> listKH = customerDAO.listClassicCustomers(search, searchType, rank, status, expiring, (page - 1) * pageSize, pageSize);
        int total = customerDAO.countClassicCustomers(search, searchType, rank, status, expiring);
        int totalPages = Math.max(1, (int) Math.ceil(total / (double) pageSize));

        if (wantsJson(req)) {
            writeOkJson(resp, "UC026", "Thanh cong", listKH);
            return;
        }
        req.setAttribute("listKH", listKH);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.setAttribute("search", search);
        req.setAttribute("p_search", search);
        req.setAttribute("p_searchType", searchType);
        req.setAttribute("rank", rank);
        req.setAttribute("p_rank", rank);
        req.setAttribute("status", status);
        req.setAttribute("p_status", status);
        req.setAttribute("p_expiring", expiring);
        req.setAttribute("upcomingBirthdayCount", customerService.countUpcomingBirthdayCustomers(7));
        forwardView(req, resp, "/quan-ly-khach-hang.jsp");
    }

    private String resolveTab(String tab, String uc) {
        if (tab != null && !tab.isEmpty()) return tab;
        if (uc.matches("UC189|UC190|UC191|UC192|UC193|UC194")) return "body";
        if (uc.matches("UC195|UC196|UC197|UC198|UC232|UC233|UC234|UC235")) return "style";
        if (uc.matches("UC199|UC200|UC201|UC202|UC204|UC207|UC208")) return "size";
        if (uc.matches("UC209|UC210|UC211|UC212|UC213|UC214|UC215")) return "loyalty";
        if (uc.matches("UC205|UC206|UC229|UC230|UC231")) return "reviews";
        return "list";
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String action = RequestUtil.getString(req, "action", "");
        String tab = RequestUtil.getString(req, "tab", "");
        int cid = RequestUtil.getInt(req, "customerId", 1);
        String baseTarget = "/customers".equals(req.getServletPath()) ? "/customers" : "/CustomerServlet";
        int affected = 0;
        String errorMsg = null;
        String successMsg = "Thao tác thành công";

        if ("add".equals(action) || "addCustomer".equals(action)) {
            String fullName = RequestUtil.getString(req, "hoTen", RequestUtil.getString(req, "fullName", ""));
            String rawPhone = RequestUtil.getString(req, "sdt", RequestUtil.getString(req, "phone", ""));
            String email = RequestUtil.getString(req, "email", "");
            String gender = "Nữ".equalsIgnoreCase(RequestUtil.getString(req, "gioiTinh", RequestUtil.getString(req, "gender", "Nam")))
                    || "FEMALE".equalsIgnoreCase(RequestUtil.getString(req, "gender", "")) ? "FEMALE" : "MALE";
            String birthDate = RequestUtil.getString(req, "ngaySinh", RequestUtil.getString(req, "birthDate", ""));
            String address = RequestUtil.getString(req, "diaChi", "");

            if (fullName.isEmpty()) {
                errorMsg = "Vui lòng nhập họ và tên khách hàng!";
            } else if (!RequestUtil.isValidVnPhone(rawPhone)) {
                errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
            } else {
                affected = customerService.addCustomerFull(fullName, rawPhone, email, gender, birthDate, address);
                if (affected == -2) {
                    errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
                } else if (affected <= 0) {
                    errorMsg = "Số điện thoại " + RequestUtil.normalizePhone(rawPhone) + " đã tồn tại trong hệ thống!";
                } else {
                    successMsg = "added";
                }
            }
        } else if ("edit".equals(action) || "update".equals(action)) {
            int id = RequestUtil.getInt(req, "id", RequestUtil.getInt(req, "customerId", 0));
            String fullName = RequestUtil.getString(req, "hoTen", "");
            String rawPhone = RequestUtil.getString(req, "sdt", RequestUtil.getString(req, "phone", ""));
            if (!RequestUtil.isValidVnPhone(rawPhone)) {
                errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số (đầu số 03, 05, 07, 08, 09).";
            } else {
                affected = customerDAO.updateClassicCustomerFull(id, fullName, rawPhone,
                        RequestUtil.getString(req, "email", ""),
                        RequestUtil.getString(req, "gioiTinh", "Nam"),
                        RequestUtil.getString(req, "ngaySinh", RequestUtil.getString(req, "birthDate", "")));
                if (affected == -2) {
                    errorMsg = "Số điện thoại không hợp lệ! Phải bắt đầu bằng số 0 và gồm đúng 10 chữ số.";
                } else if (affected == -4) {
                    errorMsg = "Số điện thoại " + RequestUtil.normalizePhone(rawPhone) + " đã thuộc về khách hàng khác!";
                } else if (affected > 0) {
                    successMsg = "updated";
                }
            }
        } else if ("lock".equals(action)) {
            int id = RequestUtil.getInt(req, "id", 0);
            Map<String, Object> cur = customerService.getCustomerDetail(id);
            boolean activeNow = cur != null && Boolean.TRUE.equals(cur.get("is_active"));
            affected = customerService.setCustomerActive(id, !activeNow);
            successMsg = "locked";
        } else if ("autoUpgrade".equals(action)) {
            affected = customerService.autoUpgradeTiers();
            successMsg = "Đã đồng bộ nâng hạng VIP cho " + affected + " khách hàng";
        } else if ("resetExpiredTiers".equals(action)) {
            affected = customerService.resetExpiredCustomerTiers(3);
            successMsg = affected > 0
                    ? "Đã reset " + affected + " hội viên quá chu kỳ 3 tháng không phát sinh đơn về hạng Thành Viên!"
                    : "Không có hội viên nào quá hạn chu kỳ 3 tháng cần reset.";
        } else if ("sendBirthdayVouchers".equals(action)) {
            affected = customerService.issueBirthdayVouchers(7);
            successMsg = affected > 0
                    ? "Đã phát hành & gửi thông báo voucher sinh nhật cho " + affected + " khách hàng sắp sinh nhật!"
                    : "Không có khách hàng nào sắp sinh nhật (7 ngày tới) chưa nhận voucher năm nay.";
        } else if ("saveBody".equals(action)) {
            tab = "body";
            int shapeId = RequestUtil.getInt(req, "bodyShapeId", 0);
            affected = customerService.saveBodyMeasurement(cid,
                    RequestUtil.getDouble(req, "heightCm", 172),
                    RequestUtil.getDouble(req, "weightKg", 65),
                    RequestUtil.getDouble(req, "chestCm", 94),
                    RequestUtil.getDouble(req, "waistCm", 78),
                    RequestUtil.getDouble(req, "hipCm", 94),
                    RequestUtil.getDouble(req, "shoulderCm", 44),
                    shapeId > 0 ? shapeId : null);
            successMsg = affected > 0 ? "Đã lưu số đo hình thể & cập nhật nhật ký cân nặng" : "Không thể lưu số đo";
            if (affected <= 0) errorMsg = successMsg;
        } else if ("autoShape".equals(action)) {
            tab = "body";
            affected = customerService.autoClassifyBodyShape(cid);
            successMsg = "Đã tự động phân loại vóc dáng cho khách #" + cid;
        } else if ("addWeight".equals(action)) {
            tab = "body";
            affected = customerService.addWeightHistory(cid,
                    RequestUtil.getDouble(req, "weightKg", 66),
                    RequestUtil.getDouble(req, "heightCm", 173));
            if (affected <= 0) errorMsg = "Khách hàng chưa liên kết tài khoản users để lưu cân nặng";
            else successMsg = "Đã ghi nhận biến động cân nặng";
        } else if ("saveStyle".equals(action)) {
            tab = "style";
            affected = customerService.saveStylePreference(cid,
                    RequestUtil.getString(req, "preferredStyle", "SMART_CASUAL"),
                    RequestUtil.getString(req, "preferredColors", "[\"NAVY\",\"WHITE\"]"),
                    RequestUtil.getString(req, "dislikedColors", "[\"PINK\"]"));
            if (affected <= 0) errorMsg = "Khách hàng chưa liên kết users";
            else successMsg = "Đã lưu sở thích phong cách & bảng màu";
        } else if ("addWishlistProduct".equals(action)) {
            tab = "style";
            affected = customerService.addProductWishlist(cid, RequestUtil.getInt(req, "productId", 0));
            successMsg = affected > 0 ? "Đã thêm sản phẩm vào Wishlist" : "Sản phẩm đã có trong Wishlist hoặc không hợp lệ";
        } else if ("delWishlistProduct".equals(action)) {
            tab = "style";
            affected = customerService.removeProductWishlist(RequestUtil.getInt(req, "wishlistId", 0));
            successMsg = "Đã xóa sản phẩm khỏi Wishlist";
        } else if ("addWishlistOutfit".equals(action)) {
            tab = "style";
            affected = customerService.addOutfitWishlist(cid, RequestUtil.getInt(req, "outfitId", 0));
            successMsg = affected > 0 ? "Đã thêm Outfit vào Wishlist" : "Outfit đã có trong Wishlist hoặc không hợp lệ";
        } else if ("delWishlistOutfit".equals(action)) {
            tab = "style";
            affected = customerService.removeOutfitWishlist(RequestUtil.getInt(req, "wishlistId", 0));
            successMsg = "Đã xóa Outfit khỏi Wishlist";
        } else if ("addFavSize".equals(action)) {
            tab = "size";
            affected = customerService.addFavoriteSize(cid,
                    RequestUtil.getString(req, "categoryType", "SHIRT"),
                    RequestUtil.getString(req, "sizeCode", "L"),
                    RequestUtil.getString(req, "fitForm", "REGULAR_FIT"));
            if (affected <= 0) errorMsg = "Không thể lưu kích cỡ yêu thích";
            else successMsg = "Đã lưu kích cỡ & form dáng ưu tiên";
        } else if ("delFavSize".equals(action)) {
            tab = "size";
            affected = customerService.deleteFavoriteSize(RequestUtil.getInt(req, "favSizeId", 0));
            successMsg = "Đã xóa kích cỡ yêu thích";
        } else if ("addSizeConsultation".equals(action)) {
            tab = "size";
            int consultCid = RequestUtil.getInt(req, "customerId", 0);
            int pid = RequestUtil.getInt(req, "productId", 0);
            double hCm = RequestUtil.getDouble(req, "heightCm", 0);
            double wKg = RequestUtil.getDouble(req, "weightKg", 0);
            int sid = RequestUtil.getInt(req, "sizeId", 0);
            String sCode = RequestUtil.getString(req, "sizeCode", "");
            affected = customerService.addSizeConsultationLog(consultCid, getSessionUserId(req, 1), pid, hCm, wKg, sid, sCode);
            if (affected > 0) {
                successMsg = "Đã ghi nhận nhật ký tư vấn Size vào hệ thống";
            } else {
                errorMsg = "Thông số chiều cao (100–230cm) hoặc cân nặng (30–200kg) không hợp lệ";
            }
        } else if ("earnPoints".equals(action)) {
            tab = "loyalty";
            long orderAmt = (long) RequestUtil.getDouble(req, "orderAmount", 500000);
            if (orderAmt < 10000) {
                errorMsg = "Giá trị đơn hàng tối thiểu 10.000đ để tích điểm (10K = 1 điểm)";
            } else {
                affected = customerService.earnLoyaltyByOrderAmount(cid, orderAmt, RequestUtil.getString(req, "note", ""));
                successMsg = "Đã cộng +" + affected + " điểm (10K = 1 điểm) & tự động kiểm tra thăng hạng VIP";
            }
        } else if ("redeemPoints".equals(action)) {
            tab = "loyalty";
            int pts = RequestUtil.getInt(req, "points", 100);
            String resCode = customerService.redeemPointsToVoucher(cid, pts);
            if ("INSUFFICIENT".equals(resCode)) {
                errorMsg = "Số điểm hiện tại không đủ để đổi " + pts + " điểm";
            } else if ("INVALID".equals(resCode) || "NO_ACCOUNT".equals(resCode)) {
                errorMsg = "Tài khoản điểm thưởng chưa hợp lệ";
            } else {
                affected = 1;
                successMsg = "Đổi điểm thành công! Mã Voucher mới: " + resCode;
            }
        } else if ("adjustPoints".equals(action)) {
            tab = "loyalty";
            int delta = RequestUtil.getInt(req, "delta", 0);
            int r = customerService.adjustLoyaltyPoints(cid, delta, RequestUtil.getString(req, "reason", ""));
            if (r == -1) errorMsg = "Không được trừ vượt quá số điểm hiện có";
            else if (r <= 0) errorMsg = "Số điểm điều chỉnh phải khác 0";
            else {
                affected = r;
                successMsg = "Đã điều chỉnh điểm thưởng (" + (delta > 0 ? "+" : "") + delta + " điểm)";
            }
        } else if ("addSizeFeedback".equals(action)) {
            tab = "reviews";
            affected = customerService.addSizeFeedback(cid,
                    RequestUtil.getInt(req, "variantId", 1),
                    RequestUtil.getString(req, "fitResult", "FIT_PERFECTLY"),
                    RequestUtil.getString(req, "comment", "Mặc vừa vặn"));
            successMsg = affected > 0 ? "Đã lưu phản hồi độ vừa vặn Size (UC205)" : "Không thể lưu phản hồi";
        } else if ("moderateReview".equals(action)) {
            tab = "reviews";
            String st = RequestUtil.getString(req, "newStatus", "APPROVED");
            affected = customerService.setReviewStatus(RequestUtil.getInt(req, "reviewId", 0), st);
            successMsg = "REJECTED".equalsIgnoreCase(st) ? "Đã ẩn bình luận vi phạm" : "Đã khôi phục hiển thị bình luận";
        }

        if (wantsJson(req)) {
            if (errorMsg != null) writeErrJson(resp, 400, errorMsg);
            else writeOkJson(resp, action, successMsg, affected);
        } else if ("/customers".equals(req.getServletPath())) {
            StringBuilder url = new StringBuilder(req.getContextPath()).append("/customers?");
            if (tab != null && !tab.isEmpty()) url.append("tab=").append(tab).append("&");
            if (cid > 0 && !"list".equals(tab) && !tab.isEmpty()) url.append("customerId=").append(cid).append("&");
            if (errorMsg != null) {
                url.append("flashType=error&flashMessage=").append(URLEncoder.encode(errorMsg, StandardCharsets.UTF_8.name()));
            } else {
                url.append("flashType=success&flashMessage=").append(URLEncoder.encode(successMsg, StandardCharsets.UTF_8.name()));
            }
            resp.sendRedirect(url.toString());
        } else {
            if (errorMsg != null) {
                resp.sendRedirect(req.getContextPath() + baseTarget + "?error=" + URLEncoder.encode(errorMsg, "UTF-8"));
            } else {
                resp.sendRedirect(req.getContextPath() + baseTarget + "?success=" + URLEncoder.encode(successMsg, "UTF-8"));
            }
        }
    }
}
