package com.company.vacations.gateway;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class VacationRequestControllerTest {
  @Test
  void testSubmitVacationReturnsMessage() {
    VacationRequestController controller = new VacationRequestController();
    VacationRequestController.VacationRequestDTO dto = new VacationRequestController.VacationRequestDTO();
    dto.employeeId = "E3";
    dto.area = "soporte";
    dto.startDate = "2026-08-01";
    dto.endDate = "2026-08-02";

    String result = controller.submitVacation(dto);
    assertNotNull(result);
    // Expect a message indicating the outcome contains "approved" in a deterministic run
    assertTrue(result.toLowerCase().contains("approved"));
  }
}
