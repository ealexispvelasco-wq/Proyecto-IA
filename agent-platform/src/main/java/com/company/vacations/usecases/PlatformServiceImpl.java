package com.company.vacations.usecases;

import com.company.vacations.domain.MetricsSnapshot;
import com.company.vacations.domain.VacationLog;
import com.company.vacations.domain.VacationRequest;
import com.company.vacations.domain.SimulationRecord;
import com.company.vacations.platform.PlatformEngine;
import java.util.List;
import java.util.ArrayList;

// Clean architecture boundary: simple POJO implementation (no Spring annotations)
public class PlatformServiceImpl implements PlatformService {
    private final PlatformEngine engine = PlatformEngine.getInstance();

    @Override
    public UseCaseResult handleVacationRequest(VacationRequest req) {
        // Map domain to platform object
        com.company.vacations.platform.VacationRequest platformReq = new com.company.vacations.platform.VacationRequest(
                req.getEmployeeId(), req.getArea(), req.getStartDate(), req.getEndDate());
        PlatformEngine.Result res = engine.handleVacationRequest(platformReq);
        if (res.isApproved()) return UseCaseResult.approved(res.getMessage());
        if (res.getMessage() != null && res.getMessage().toLowerCase().contains("conflict")) return UseCaseResult.conflict(res.getMessage());
        return UseCaseResult.rejected(res.getMessage());
    }

    @Override
    public MetricsSnapshot getMetrics() {
        PlatformEngine.MetricsSnapshot ms = engine.getMetrics();
        return new MetricsSnapshot(ms.totalRequests, ms.approved, ms.rejected, ms.conflicts, ms.averageProcessingMs, ms.percentile50Ms, ms.percentile90Ms, ms.percentile95Ms);
    }

    @Override
    public List<VacationLog> getHistory() {
        List<PlatformEngine.VacationLog> logs = engine.getHistory();
        List<VacationLog> out = new ArrayList<>();
        if (logs != null) {
            for (PlatformEngine.VacationLog log : logs) {
                out.add(new VacationLog(log.employeeId, log.area, log.startDate, log.endDate, log.status, log.timestamp));
            }
        }
        return out;
    }

    @Override
    public List<SimulationRecord> simulate(int iterations, List<String> areas, int employeesPerArea) {
        List<PlatformEngine.SimulationRecord> sims = engine.simulate(iterations, areas, employeesPerArea);
        List<SimulationRecord> out = new ArrayList<>();
        if (sims != null) {
            for (PlatformEngine.SimulationRecord s : sims) {
                out.add(new SimulationRecord(s.employeeId, s.area, s.startDate, s.endDate, s.status, s.detail));
            }
        }
        return out;
    }
}
