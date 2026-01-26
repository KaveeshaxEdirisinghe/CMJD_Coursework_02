package com.gearrentpro.service;

import com.gearrentpro.dao.CategoryDao;
import com.gearrentpro.dao.EquipmentDao;
import com.gearrentpro.dao.RentalDao;
import com.gearrentpro.dao.ReturnDao;
import com.gearrentpro.entity.Category;
import com.gearrentpro.entity.Enums;
import com.gearrentpro.entity.Equipment;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public class ReturnService {
    private final RentalDao rentalDao = new RentalDao();
    private final EquipmentDao equipmentDao = new EquipmentDao();
    private final CategoryDao categoryDao = new CategoryDao();
    private final ReturnDao returnDao = new ReturnDao();

    public Settlement processReturn(java.sql.Connection con, int rentalId, LocalDate actualReturnDate,
                                    String damageDesc, BigDecimal damageCharge) throws Exception {

        Validation.require(actualReturnDate != null, "Actual return date required");
        if (damageCharge == null) damageCharge = BigDecimal.ZERO;

        var r = rentalDao.findRental(con, rentalId);
        Validation.require(r != null, "Invalid rental");
        Validation.require(r.status() == Enums.RentalStatus.ACTIVE || r.status() == Enums.RentalStatus.OVERDUE,
                "Rental is not active/overdue");

        Equipment eq = equipmentDao.findById(con, r.equipmentId());
        Validation.require(eq != null, "Equipment not found");
        Category cat = categoryDao.findById(con, eq.categoryId());
        Validation.require(cat != null, "Category not found");

        int lateDays = 0;
        if (actualReturnDate.isAfter(r.end())) {
            lateDays = (int) ChronoUnit.DAYS.between(r.end(), actualReturnDate);
        }

        BigDecimal lateFee = cat.lateFeePerDay().multiply(new BigDecimal(lateDays)).setScale(2, RoundingMode.HALF_UP);
        BigDecimal totalCharges = lateFee.add(damageCharge).setScale(2, RoundingMode.HALF_UP);

        BigDecimal deposit = r.deposit();
        BigDecimal refund = BigDecimal.ZERO;
        BigDecimal addPay = BigDecimal.ZERO;

        int cmp = deposit.compareTo(totalCharges);
        if (cmp > 0) refund = deposit.subtract(totalCharges).setScale(2, RoundingMode.HALF_UP);
        else if (cmp < 0) addPay = totalCharges.subtract(deposit).setScale(2, RoundingMode.HALF_UP);

        // save return row
        returnDao.insertReturn(con, rentalId, actualReturnDate, damageDesc, damageCharge, lateDays, lateFee, totalCharges, refund, addPay);

        // update rental status
        rentalDao.updateStatus(con, rentalId, Enums.RentalStatus.RETURNED);

        // update equipment status
        if (damageCharge.compareTo(BigDecimal.ZERO) > 0) {
            equipmentDao.updateStatus(con, eq.equipmentId(), Enums.EquipmentStatus.MAINTENANCE);
        } else {
            equipmentDao.updateStatus(con, eq.equipmentId(), Enums.EquipmentStatus.AVAILABLE);
        }

        return new Settlement(lateDays, lateFee, totalCharges, refund, addPay);
    }

    public record Settlement(int lateDays, BigDecimal lateFee, BigDecimal totalCharges, BigDecimal refund, BigDecimal additionalPay) {}
}
