package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class MetricsDTOTest {

    @Test
    void testConstructorAndFields() {
        MetricsDTO dto = new MetricsDTO(
            100L,     // totalRequests
            80L,      // approved
            15L,      // rejected
            5L,       // conflicts
            2.5,      // averageProcessingMs
            2.0,      // percentile50Ms
            3.5,      // percentile90Ms
            4.0       // percentile95Ms
        );

        assertEquals(100L, dto.totalRequests);
        assertEquals(80L, dto.approved);
        assertEquals(15L, dto.rejected);
        assertEquals(5L, dto.conflicts);
        assertEquals(2.5, dto.averageProcessingMs);
        assertEquals(2.0, dto.percentile50Ms);
        assertEquals(3.5, dto.percentile90Ms);
        assertEquals(4.0, dto.percentile95Ms);
    }
}