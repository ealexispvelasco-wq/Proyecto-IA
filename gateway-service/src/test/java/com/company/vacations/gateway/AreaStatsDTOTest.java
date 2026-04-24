package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class AreaStatsDTOTest {

    @Test
    void testConstructorAndFields() {
        AreaStatsDTO dto = new AreaStatsDTO(
            "soporte",
            50L,     // total
            40L,     // approved
            5L,      // rejected
            5L       // conflicts
        );

        assertEquals("soporte", dto.area);
        assertEquals(50L, dto.total);
        assertEquals(40L, dto.approved);
        assertEquals(5L, dto.rejected);
        assertEquals(5L, dto.conflicts);
    }
}