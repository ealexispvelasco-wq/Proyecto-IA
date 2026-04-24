package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class EmployeeStatsDTOTest {

    @Test
    void testConstructorAndFields() {
        EmployeeStatsDTO dto = new EmployeeStatsDTO(
            "E001",
            10L,     // total
            8L,      // approved
            1L,      // rejected
            1L       // conflicts
        );

        assertEquals("E001", dto.employeeId);
        assertEquals(10L, dto.total);
        assertEquals(8L, dto.approved);
        assertEquals(1L, dto.rejected);
        assertEquals(1L, dto.conflicts);
    }

    @Test
    void testZeroStats() {
        EmployeeStatsDTO dto = new EmployeeStatsDTO("E002", 0L, 0L, 0L, 0L);

        assertEquals("E002", dto.employeeId);
        assertEquals(0L, dto.total);
    }
}