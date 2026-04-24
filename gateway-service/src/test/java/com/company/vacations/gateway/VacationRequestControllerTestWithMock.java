package com.company.vacations.gateway;

import com.company.vacations.domain.VacationRequest;
import com.company.vacations.usecases.PlatformService;
import com.company.vacations.usecases.UseCaseResult;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

import java.time.LocalDate;

public class VacationRequestControllerTestWithMock {
  @Test
  void testSubmitVacationReturnsMessageUsingMock() {
    PlatformService mockService = mock(PlatformService.class);
    when(mockService.handleVacationRequest(any(VacationRequest.class))).thenReturn(UseCaseResult.approved("Vacation approved"));
    VacationRequestController controller = new VacationRequestController(mockService);

    VacationRequestController.VacationRequestDTO dto = new VacationRequestController.VacationRequestDTO();
    dto.employeeId = "EMock";
    dto.area = "soporte";
    dto.startDate = "2026-08-01";
    dto.endDate = "2026-08-02";

    String result = controller.submitVacation(dto);
    assertNotNull(result);
    assertTrue(result.toLowerCase().contains("approved"));
  }
}
