package com.company.vacations.platform;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

public class PlatformEngineTest {

  @BeforeEach
  void setup() {
    PlatformEngine eng = PlatformEngine.getInstance();
    eng.resetForTests();
  }

  @Test
  void testHandleVacationRequestApprove() {
    VacationRequest req = new VacationRequest("E1", "soporte",
            LocalDate.of(2026, 5, 22), LocalDate.of(2026, 5, 23));
    PlatformEngine.Result res = PlatformEngine.getInstance().handleVacationRequest(req);
    assertNotNull(res);
    assertTrue(res.isApproved(), "Expected the vacation request to be approved");
  }

  @Test
  void testHistoryContainsEntryAfterRequest() {
    VacationRequest req = new VacationRequest("E1", "soporte",
            LocalDate.of(2026, 6, 1), LocalDate.of(2026, 6, 2));
    PlatformEngine.getInstance().handleVacationRequest(req);
    List<PlatformEngine.VacationLog> logs = PlatformEngine.getInstance().getHistory();
    assertNotNull(logs);
    assertFalse(logs.isEmpty());
    PlatformEngine.VacationLog last = logs.get(logs.size() - 1);
    assertEquals("APPROVED", last.status);
  }

  @Test
  void testSimulateProducesRecords() {
    List<PlatformEngine.SimulationRecord> sims = PlatformEngine.getInstance().simulate(1, List.of("soporte"), 1);
    assertNotNull(sims);
    assertTrue(sims.size() >= 1);
    PlatformEngine.SimulationRecord s = sims.get(0);
    assertNotNull(s.employeeId);
    assertNotNull(s.area);
  }

  @Test
  void testGetMetricsAfterRequest() {
    VacationRequest req = new VacationRequest("E2", "soporte",
            LocalDate.of(2026, 7, 1), LocalDate.of(2026, 7, 2));
    PlatformEngine.getInstance().handleVacationRequest(req);
    PlatformEngine.MetricsSnapshot ms = PlatformEngine.getInstance().getMetrics();
    assertNotNull(ms);
    assertTrue(ms.totalRequests >= 1);
  }
}