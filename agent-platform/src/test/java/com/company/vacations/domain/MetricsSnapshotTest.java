package com.company.vacations.domain;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class MetricsSnapshotTest {

    @Test
    void testConstructorAndFields() {
        MetricsSnapshot metrics = new MetricsSnapshot(
            100L,     // totalRequests
            80L,      // approved
            15L,      // rejected
            5L,       // conflicts
            2.5,      // averageProcessingMs
            2.0,      // percentile50Ms
            3.5,      // percentile90Ms
            4.0       // percentile95Ms
        );

        assertEquals(100L, metrics.totalRequests);
        assertEquals(80L, metrics.approved);
        assertEquals(15L, metrics.rejected);
        assertEquals(5L, metrics.conflicts);
        assertEquals(2.5, metrics.averageProcessingMs);
        assertEquals(2.0, metrics.percentile50Ms);
        assertEquals(3.5, metrics.percentile90Ms);
        assertEquals(4.0, metrics.percentile95Ms);
    }

    @Test
    void testZeroMetrics() {
        MetricsSnapshot metrics = new MetricsSnapshot(
            0L, 0L, 0L, 0L, 0.0, 0.0, 0.0, 0.0
        );

        assertEquals(0L, metrics.totalRequests);
        assertEquals(0L, metrics.approved);
    }
}