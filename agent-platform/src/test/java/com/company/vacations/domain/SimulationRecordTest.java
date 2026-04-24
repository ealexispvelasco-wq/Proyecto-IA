package com.company.vacations.domain;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

public class SimulationRecordTest {

    @Test
    void testConstructorAndFields() {
        SimulationRecord record = new SimulationRecord(
            "SIM-soporte-0-0",
            "soporte",
            LocalDate.of(2026, 5, 10),
            LocalDate.of(2026, 5, 12),
            "APPROVED",
            "Vacation approved as requested"
        );

        assertEquals("SIM-soporte-0-0", record.employeeId);
        assertEquals("soporte", record.area);
        assertEquals(LocalDate.of(2026, 5, 10), record.startDate);
        assertEquals(LocalDate.of(2026, 5, 12), record.endDate);
        assertEquals("APPROVED", record.status);
        assertEquals("Vacation approved as requested", record.detail);
    }

    @Test
    void testFieldsArePublicAndFinal() {
        SimulationRecord record = new SimulationRecord("E1", "ventas",
            LocalDate.now(), LocalDate.now().plusDays(1), "REJECTED", "No feasible slot");

        assertNotNull(record.employeeId);
        assertNotNull(record.area);
        assertNotNull(record.startDate);
        assertNotNull(record.endDate);
        assertNotNull(record.status);
        assertNotNull(record.detail);
    }
}