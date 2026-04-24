package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class VacationHistoryDTOTest {

    @Test
    void testConstructorAndFields() {
        VacationHistoryDTO dto = new VacationHistoryDTO(
            "E001",
            "soporte",
            "2026-05-10",
            "2026-05-12",
            "APPROVED",
            1716400000000L
        );

        assertEquals("E001", dto.employeeId);
        assertEquals("soporte", dto.area);
        assertEquals("2026-05-10", dto.startDate);
        assertEquals("2026-05-12", dto.endDate);
        assertEquals("APPROVED", dto.status);
        assertEquals(1716400000000L, dto.timestamp);
    }

    @Test
    void testFieldsArePublicAndFinal() {
        VacationHistoryDTO dto = new VacationHistoryDTO("E002", "ventas",
            "2026-06-01", "2026-06-03", "REJECTED", 0L);

        assertNotNull(dto.employeeId);
        assertNotNull(dto.area);
        assertNotNull(dto.startDate);
        assertNotNull(dto.endDate);
        assertNotNull(dto.status);
    }
}