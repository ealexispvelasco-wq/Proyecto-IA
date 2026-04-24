package com.company.vacations.gateway;

import com.company.vacations.usecases.PlatformService;
import com.company.vacations.usecases.PlatformServiceImpl;
import com.company.vacations.usecases.UseCaseResult;
import com.company.vacations.domain.VacationRequest;
import com.company.vacations.domain.VacationLog;
import com.company.vacations.domain.SimulationRecord;
import com.company.vacations.gateway.VacationHistoryDTO;
import com.company.vacations.platform.PlatformEngine;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@RestController
@RequestMapping("/vacations")
@Tag(name = "Vacations Platform", description = "UCs de Gestión de Vacaciones")
public class VacationRequestController {

    // Use the Clean Architecture boundary. Allow injection for easier testing.
    private PlatformService platformService;
    public VacationRequestController() {
        this.platformService = new PlatformServiceImpl();
    }
    public VacationRequestController(PlatformService platformService) {
        this.platformService = platformService;
    }
    @PostMapping
    public String submitVacation(@RequestBody VacationRequestDTO dto) {
        VacationRequest req = new VacationRequest(dto.employeeId, dto.area,
                LocalDate.parse(dto.startDate), LocalDate.parse(dto.endDate));
        UseCaseResult res = platformService.handleVacationRequest(req);
        return res.getMessage();
    }

    @GetMapping
    @Operation(summary = "UC01: Solicitud", description = "Proporciona la solicitud de vacaciones a la plataforma")
    public String info() {
        return "VACATIONS API: Use POST /vacations with JSON body { \"employeeId\": ..., \"area\": ..., \"startDate\": \"YYYY-MM-DD\", \"endDate\": \"YYYY-MM-DD\" }";
    }

    @GetMapping("/history")
    @Operation(summary = "UC02: Historial", description = "Listar historial de solicitudes con filtros opcionales")
    public java.util.List<VacationHistoryDTO> getHistory(
        @Parameter(description = "Filter by employeeId") @RequestParam(required = false) String employeeId,
        @Parameter(description = "Filter by area") @RequestParam(required = false) String area,
        @Parameter(description = "Filter by status: APPROVED, REJECTED, CONFLICT") @RequestParam(required = false) String status,
        @Parameter(description = "Start date from (inclusive) YYYY-MM-DD") @RequestParam(required = false) String startDateFrom,
        @Parameter(description = "Start date to (inclusive) YYYY-MM-DD") @RequestParam(required = false) String startDateTo,
        @Parameter(description = "End date from (inclusive) YYYY-MM-DD") @RequestParam(required = false) String endDateFrom,
        @Parameter(description = "Filter by end date (YYYY-MM-DD) - optional") @RequestParam(required = false) String endDateTo) {
        // Use PlatformService history and map to DTOs
        List<VacationLog> logs = platformService.getHistory();
        List<VacationHistoryDTO> out = new ArrayList<>();
        if (logs != null) {
            for (VacationLog log : logs) {
                long ts = log.timestamp;
                out.add(new VacationHistoryDTO(log.employeeId, log.area, log.startDate.toString(), log.endDate.toString(), log.status, ts));
            }
        }
        return out;
    }

    @GetMapping("/stats/area/{area}")
    @Operation(summary = "UC03: Estadísticas por Área", description = "Contabiliza solicitudes y estados por área")
    public AreaStatsDTO areaStats(@PathVariable String area) {
        java.util.List<com.company.vacations.domain.VacationLog> logs = platformService.getHistory();
        long total = logs.stream().filter(l -> area.equals(l.area)).count();
        long approved = logs.stream().filter(l -> area.equals(l.area) && "APPROVED".equals(l.status)).count();
        long rejected = logs.stream().filter(l -> area.equals(l.area) && "REJECTED".equals(l.status)).count();
        long conflicts = logs.stream().filter(l -> area.equals(l.area) && "CONFLICT".equals(l.status)).count();
        return new AreaStatsDTO(area, total, approved, rejected, conflicts);
    }

    @GetMapping("/stats/employee/{employeeId}")
    @Operation(summary = "UC03: Estadísticas por Empleado", description = "Contabiliza solicitudes y estados por empleado")
    public EmployeeStatsDTO employeeStats(@PathVariable String employeeId) {
        java.util.List<com.company.vacations.domain.VacationLog> logs = platformService.getHistory();
        long total = logs.stream().filter(l -> employeeId.equals(l.employeeId)).count();
        long approved = logs.stream().filter(l -> employeeId.equals(l.employeeId) && "APPROVED".equals(l.status)).count();
        long rejected = logs.stream().filter(l -> employeeId.equals(l.employeeId) && "REJECTED".equals(l.status)).count();
        long conflicts = logs.stream().filter(l -> employeeId.equals(l.employeeId) && "CONFLICT".equals(l.status)).count();
        return new EmployeeStatsDTO(employeeId, total, approved, rejected, conflicts);
    }

    @GetMapping("/simulate")
    @Operation(summary = "UC04: Simulación de Escenarios", description = "Ejecuta simulación de escenarios y devuelve resultados en JSON")
    public java.util.List<SimulationResultDTO> simulate(@RequestParam int iterations, @RequestParam String areas, @RequestParam int employeesPerArea) {
        java.util.List<String> areaList = java.util.Arrays.asList(areas.split(","));
        java.util.List<SimulationRecord> sims = platformService.simulate(iterations, areaList, employeesPerArea);
        java.util.List<SimulationResultDTO> out = new java.util.ArrayList<>();
        for (SimulationRecord s : sims) {
            out.add(new SimulationResultDTO(s.employeeId, s.area, s.startDate.toString(), s.endDate.toString(), s.status, s.detail));
        }
        return out;
    }

    // DTO for request payload
    public static class VacationRequestDTO {
        public String employeeId;
        public String area;
        public String startDate;
        public String endDate;
    }

    @GetMapping("/metrics")
    public MetricsDTO getMetrics() {
        var ms = platformService.getMetrics();
        return new MetricsDTO(ms.totalRequests, ms.approved, ms.rejected, ms.conflicts, ms.averageProcessingMs, ms.percentile50Ms, ms.percentile90Ms, ms.percentile95Ms);
    }
}
