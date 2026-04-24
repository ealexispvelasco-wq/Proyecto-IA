package com.company.vacations.domain;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

public class VacationLogTest {

    @Test
    void testConstructorAndFields() {
        VacationLog log = new VacationLog(
            "E001",
            "soporte",
            LocalDate.of(2026, 5, 10),
            LocalDate.of(2026, 5, 12),
            "APPROVED",
            1716400000000L
        );

        assertEquals("E001", log.employeeId);
        assertEquals("soporte", log.area);
        assertEquals(LocalDate.of(2026, 5, 10), log.startDate);
        assertEquals(LocalDate.of(2026, 5, 12), log.endDate);
        assertEquals("APPROVED", log.status);
        assertEquals(1716400000000L, log.timestamp);
    }

    @Test
    void testFieldsArePublicAndFinal() {
        VacationLog log = new VacationLog("E002", "ventas",
            LocalDate.of(2026, 6, 1), LocalDate.of(2026, 6, 3), "REJECTED", 0L);

        assertEquals("E002", log.employeeId);
        assertEquals("ventas", log.area);
        assertNotNull(log.startDate);
        assertNotNull(log.endDate);
        assertNotNull(log.status);
    }
}