package com.duna.tv3_le_minh_bach.service;

import com.duna.tv3_le_minh_bach.dao.GeographyShippingDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M08 - Dia ly, Phi van chuyen & Theo doi van don (UC142 - UC157).
 * Tac gia: Le Minh Bach - TH08442
 */
public class ShippingGeoService {
    private final GeographyShippingDAO shippingDAO = new GeographyShippingDAO();

    public List<Map<String, Object>> listProvinces(String kw) {
        return shippingDAO.uc142_listProvinces(kw);
    }

    public int addProvince(String code, String name, Integer zoneId) {
        return shippingDAO.helper_addProvince(code, name, zoneId);
    }

    public int assignZone(int provinceId, int zoneId) {
        return shippingDAO.uc143_assignProvinceZone(provinceId, zoneId);
    }

    public List<Map<String, Object>> listWards(int provinceId, String kw) {
        return shippingDAO.uc144_listWardsByProvince(provinceId, kw);
    }

    public List<Map<String, Object>> searchWards(String kw) {
        return shippingDAO.uc145_searchWards(kw);
    }

    public int addWard(int provinceId, String code, String name, String type) {
        return shippingDAO.uc146_addWard(provinceId, code, name, type);
    }

    public int deleteWard(int wardId) {
        return shippingDAO.helper_deleteWardIfUnused(wardId);
    }

    public List<Map<String, Object>> listZones(String kw) {
        return shippingDAO.uc147_listZones(kw);
    }

    public int addZone(String name, String desc) {
        return shippingDAO.helper_addZone(name, desc);
    }

    public List<Map<String, Object>> listCarriers(String kw) {
        return shippingDAO.uc148_listCarriers(kw);
    }

    public int addCarrier(String code, String name, String endpoint, String phone) {
        return shippingDAO.uc149_addCarrier(code.toUpperCase(), name, endpoint, phone);
    }

    public List<Map<String, Object>> listMethods(String kw) {
        return shippingDAO.uc150_listShippingMethods(kw);
    }

    public int addMethod(int carrierId, String name, int minD, int maxD) {
        return shippingDAO.helper_addShippingMethod(carrierId, name, minD, maxD);
    }

    public List<Map<String, Object>> listFees() {
        return shippingDAO.uc151_listShippingFees();
    }

    public int updateFee(int feeId, double baseFee, double freeThreshold) {
        return shippingDAO.uc152_updateShippingFee(feeId, baseFee, freeThreshold);
    }

    public double calculateFee(int provinceId, int methodId, int weightGram, double orderAmount) {
        return shippingDAO.uc153_calculateShippingFee(provinceId, methodId, weightGram, orderAmount);
    }

    public int createShipment(long orderId, int carrierId, int methodId, String trackingCode, double fee, double cod, int weight) {
        return shippingDAO.uc154_createShipment(orderId, carrierId, methodId, trackingCode, fee, cod, weight);
    }

    public int updateTracking(String trackingCode, String status, String loc, String note) {
        return shippingDAO.uc155_updateShipmentTracking(trackingCode, status, loc, note);
    }

    public List<Map<String, Object>> trackShipment(String trackingCode) {
        return shippingDAO.uc156_trackShipment(trackingCode);
    }

    public List<Map<String, Object>> listDelayedOrFailed(String kw) {
        return shippingDAO.uc157_listDelayedOrFailedShipments(kw);
    }
}
