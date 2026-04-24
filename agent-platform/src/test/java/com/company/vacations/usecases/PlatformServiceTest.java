package com.company.vacations.usecases;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class PlatformServiceTest {

    @Test
    void testUseCaseResultApprovedFactory() {
        UseCaseResult result = UseCaseResult.approved("Test approved");

        assertTrue(result.isApproved());
        assertEquals("Test approved", result.getMessage());
        assertTrue(result.approved);
    }

    @Test
    void testUseCaseResultRejectedFactory() {
        UseCaseResult result = UseCaseResult.rejected("Test rejected");

        assertFalse(result.isApproved());
        assertEquals("Test rejected", result.getMessage());
        assertFalse(result.approved);
    }

    @Test
    void testUseCaseResultConflictFactory() {
        UseCaseResult result = UseCaseResult.conflict("Test conflict");

        assertFalse(result.isApproved());
        assertEquals("Test conflict", result.getMessage());
        assertFalse(result.approved);
    }

    @Test
    void testUseCaseResultMessageIsNonNull() {
        UseCaseResult result = UseCaseResult.approved("Non-null message");
        assertNotNull(result.getMessage());
    }

    @Test
    void testUseCaseResultApprovedIsFalseForRejected() {
        UseCaseResult result = UseCaseResult.rejected("Rejected");
        assertFalse(result.isApproved());
    }

    @Test
    void testUseCaseResultApprovedIsFalseForConflict() {
        UseCaseResult result = UseCaseResult.conflict("Conflict");
        assertFalse(result.isApproved());
    }
}