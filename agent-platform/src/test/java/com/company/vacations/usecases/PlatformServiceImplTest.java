package com.company.vacations.usecases;

import com.company.vacations.domain.MetricsSnapshot;
import com.company.vacations.domain.SimulationRecord;
import com.company.vacations.domain.VacationLog;
import com.company.vacations.domain.VacationRequest;
import com.company.vacations.platform.PlatformEngine;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

public class PlatformServiceImplTest {
  private final PlatformServiceImpl service = new PlatformServiceImpl();

  @BeforeEach
  void setup() {
    // Reset engine state before each test to ensure determinism
    PlatformEngine eng = PlatformEngine.getInstance();
    eng.resetForTests();
  }

  @Test
  void testHandleVacationRequestApprove() {
    VacationRequest req = new VacationRequest("E1", "soporte",
            LocalDate.of(2026, 5, 22), LocalDate.of(2026, 5, 23));
    UseCaseResult res = service.handleVacationRequest(req);
    assertTrue(res.isApproved(), "Expected the vacation request to be approved");
  }

  @Test
  void testHandleVacationRequestRejectInvalidDates() {
    VacationRequest req = new VacationRequest("E1", "soporte",
            LocalDate.of(2026, 5, 25), LocalDate.of(2026, 5, 24));
    UseCaseResult res = service.handleVacationRequest(req);
    assertFalse(res.isApproved(), "Expected the vacation request to be rejected due to invalid dates");
    assertTrue(res.getMessage().toLowerCase().contains("end date"));
  }

  @Test
  void testHistoryAfterRequest() {
    VacationRequest req = new VacationRequest("E2", "soporte",
            LocalDate.of(2026, 6, 1), LocalDate.of(2026, 6, 2));
    service.handleVacationRequest(req);
    List<VacationLog> logs = service.getHistory();
    assertNotNull(logs);
    assertFalse(logs.isEmpty());
  }

  @Test
  void testSimulateReturnsExpectedSize() {
    List<SimulationRecord> sims = service.simulate(2, List.of("soporte"), 2);
    assertNotNull(sims);
    // iterations * areas * employeesPerArea
    assertEquals(2 * 1 * 2, sims.size());
  }

  @Test
  void testMetricsAfterRequests() {
    VacationRequest req = new VacationRequest("E3", "soporte",
            LocalDate.of(2026, 5, 22), LocalDate.of(2026, 5, 23));
    service.handleVacationRequest(req);
    MetricsSnapshot ms = service.getMetrics();
    assertNotNull(ms);
    assertTrue(ms.totalRequests >= 1);
  }
}
