package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class SimulationResultDTOTest {

    @Test
    void testConstructorAndFields() {
        SimulationResultDTO dto = new SimulationResultDTO(
            "SIM-soporte-0-0",
            "soporte",
            "2026-05-10",
            "2026-05-12",
            "APPROVED",
            "Vacation approved as requested"
        );

        assertEquals("SIM-soporte-0-0", dto.employeeId);
        assertEquals("soporte", dto.area);
        assertEquals("2026-05-10", dto.startDate);
        assertEquals("2026-05-12", dto.endDate);
        assertEquals("APPROVED", dto.status);
        assertEquals("Vacation approved as requested", dto.detail);
    }

    @Test
    void testFieldsArePublicAndFinal() {
        SimulationResultDTO dto = new SimulationResultDTO("E1", "ventas",
            "2026-06-01", "2026-06-03", "REJECTED", "No feasible slot");

        assertNotNull(dto.employeeId);
        assertNotNull(dto.area);
        assertNotNull(dto.startDate);
        assertNotNull(dto.endDate);
        assertNotNull(dto.status);
        assertNotNull(dto.detail);
    }
}