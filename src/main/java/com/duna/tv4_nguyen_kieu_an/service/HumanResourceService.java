package com.duna.tv4_nguyen_kieu_an.service;

import com.duna.common.util.RequestUtil;
import com.duna.tv4_nguyen_kieu_an.dao.HumanResourceDAO;

import java.util.List;
import java.util.Map;

/**
 * Service phan he M15 - Nhan su, Phong ban, Phan ca & Cham cong (UC221 - UC230).
 * Tac gia: Nguyen Kieu An - TH08490
 */
public class HumanResourceService {
    private final HumanResourceDAO hrDAO = new HumanResourceDAO();

    public List<Map<String, Object>> listEmployees(String kw) {
        return hrDAO.uc221_listEmployees(kw);
    }

    public int addEmployee(String code, Integer userId, String name, String phone, String email,
                           String birth, String hire, Integer deptId, Integer posId, Integer storeId) {
        return hrDAO.uc222_addEmployee(code.toUpperCase(), userId, name, RequestUtil.normalizePhone(phone),
                email, birth, hire, deptId, posId, storeId);
    }

    public int updatePositionAndStore(int empId, int posId, int storeId) {
        return hrDAO.helper_updateEmployeePositionAndStore(empId, posId, storeId);
    }

    public int resignEmployee(int empId) {
        return hrDAO.uc223_resignEmployeeAndLockUser(empId);
    }

    public List<Map<String, Object>> listDepartmentsAndPositions(String kw) {
        return hrDAO.uc224_listDepartmentsAndPositions(kw);
    }

    public int addPosition(String name, double salary) {
        return hrDAO.helper_addPosition(name, salary);
    }

    public int addWorkShift(String name, String start, String end) {
        return hrDAO.uc225_addWorkShift(name, start, end);
    }

    public int assignShift(int empId, int shiftId, int storeId, String date) {
        return hrDAO.uc226_assignEmployeeShift(empId, shiftId, storeId, date);
    }

    public List<Map<String, Object>> getWeeklySchedule(int storeId, String from, String to) {
        return hrDAO.uc227_getWeeklyShiftSchedule(storeId, from, to);
    }

    public int checkIn(int empId, String date) {
        return hrDAO.uc228_checkIn(empId, date);
    }

    public int checkOut(int empId, String date) {
        return hrDAO.uc229_checkOut(empId, date);
    }

    public List<Map<String, Object>> monthlyAttendance(String from, String to) {
        return hrDAO.uc230_monthlyAttendanceReport(from, to);
    }
}
