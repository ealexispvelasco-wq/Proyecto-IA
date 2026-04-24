package com.company.vacations.usecases;

import com.company.vacations.domain.VacationRequest;
import com.company.vacations.domain.MetricsSnapshot;
import com.company.vacations.domain.VacationLog;
import com.company.vacations.domain.SimulationRecord;

import java.util.List;

public interface PlatformService {
    UseCaseResult handleVacationRequest(VacationRequest req);
    MetricsSnapshot getMetrics();
    List<VacationLog> getHistory();
    List<SimulationRecord> simulate(int iterations, List<String> areas, int employeesPerArea);
}
