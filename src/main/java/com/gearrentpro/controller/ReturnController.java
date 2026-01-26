package com.gearrentpro.controller;

import com.gearrentpro.db.Tx;
import com.gearrentpro.service.ReturnService;

import java.math.BigDecimal;
import java.time.LocalDate;

public class ReturnController {
    private final ReturnService returnService = new ReturnService();

    public ReturnService.Settlement processReturn(int rentalId, LocalDate actualReturnDate, String damageDesc, BigDecimal damageCharge) {
        return Tx.inTx(con -> returnService.processReturn(con, rentalId, actualReturnDate, damageDesc, damageCharge));
    }
}
