package com.company.vacations.domain;

import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

public class VacationRequestTest {
  @Test
  void testImmutabilityGetters() {
    VacationRequest req = new VacationRequest("E1", "soporte", LocalDate.of(2026, 5, 1), LocalDate.of(2026, 5, 2));
    assertEquals("E1", req.getEmployeeId());
    assertEquals("soporte", req.getArea());
    assertEquals(LocalDate.of(2026, 5, 1), req.getStartDate());
    assertEquals(LocalDate.of(2026, 5, 2), req.getEndDate());
  }
}
