package com.company.vacations.usecases;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class UseCaseResultTest {

    @Test
    void testApprovedResult() {
        UseCaseResult result = UseCaseResult.approved("Vacation approved");

        assertTrue(result.isApproved());
        assertEquals("Vacation approved", result.getMessage());
        assertTrue(result.approved);
    }

    @Test
    void testRejectedResult() {
        UseCaseResult result = UseCaseResult.rejected("Invalid dates");

        assertFalse(result.isApproved());
        assertEquals("Invalid dates", result.getMessage());
        assertFalse(result.approved);
    }

    @Test
    void testConflictResult() {
        UseCaseResult result = UseCaseResult.conflict("Coverage rules violated");

        assertFalse(result.isApproved());
        assertEquals("Coverage rules violated", result.getMessage());
    }

    @Test
    void testGetMessage() {
        UseCaseResult result = UseCaseResult.approved("Test message");
        assertEquals("Test message", result.getMessage());
    }
}