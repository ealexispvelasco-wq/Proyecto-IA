package com.company.vacations.platform;

import java.time.LocalDate;
import java.util.*;

/**
 * Simplified in-process platform engine that coordinates a minimal set of agents
 * to implement the workflow described in the document.
 * Singleton to allow accumulating metrics across requests.
 */
public class PlatformEngine {
    private static final PlatformEngine INSTANCE = new PlatformEngine();
    public static PlatformEngine getInstance() { return INSTANCE; }
    private PlatformEngine() {
        initSeedData();
    }

    private void initSeedData() {
        calendar.clear();
        acceptedVacations.clear();
        history.clear();
        areaMinStaff.clear();
        areaMinStaff.put("soporte", 2);
        areaMinStaff.put("ventas", 1);
        calendar.put("soporte", new HashMap<>());
        calendar.put("ventas", new HashMap<>());
    }
    // Simple in-memory calendar: area -> date -> count
    private final Map<String, Map<LocalDate, Integer>> calendar = new HashMap<>();
    // Minimum staff per area required for coverage
    private final Map<String, Integer> areaMinStaff = new HashMap<>();
    // Seed data: areas and their minimum staff requirements
    {
        areaMinStaff.put("soporte", 2);
        areaMinStaff.put("ventas", 1);
    }

    // Simple storage of accepted vacations
    private final List<VacationRequest> acceptedVacations = new ArrayList<>();
    // History of all requests with outcome (for UI/history endpoints)
    private final List<VacationLog> history = new ArrayList<>();
    // Simple logging wrapper for outcomes
    public static class VacationLog {
        public final String employeeId;
        public final String area;
        public final LocalDate startDate;
        public final LocalDate endDate;
        public final String status;
        public final long timestamp;
        public VacationLog(String employeeId, String area, LocalDate startDate, LocalDate endDate, String status, long timestamp) {
            this.employeeId = employeeId;
            this.area = area;
            this.startDate = startDate;
            this.endDate = endDate;
            this.status = status;
            this.timestamp = timestamp;
        }
    }

    // Metrics container
    private final Metrics metrics = new Metrics();

    // Public reset for tests to initialize a clean state
    public void resetForTests() {
        initSeedData();
        history.clear();
        acceptedVacations.clear();
        metrics.totalRequests = 0;
        metrics.approved = 0;
        metrics.rejected = 0;
        metrics.conflicts = 0;
        metrics.totalProcessingNanos = 0;
        metrics.durationsNanos.clear();
    }

    // (private) constructor for singleton initialization is above

    // Entry point: employee submits a vacation request
    public synchronized Result handleVacationRequest(VacationRequest req) {
        // 1) Check basic validity (dates)
        long t0 = System.nanoTime();
        if (req.getEndDate().isBefore(req.getStartDate())) {
        long dur = System.nanoTime() - t0;
        updateMetrics(false, false, dur);
        history.add(new VacationLog(req.getEmployeeId(), req.getArea(), req.getStartDate(), req.getEndDate(), "REJECTED", System.currentTimeMillis()));
        return Result.rejected("End date must be after start date");
        }
        // 2) Check calendar availability for the requested days in the area
        boolean available = isAreaAvailable(req.getArea(), req.getStartDate(), req.getEndDate());
        if (available) {
            // 3) Check area coverage rules (simulate AreaAgent)
            if (passesCoverageRules(req)) {
                // 4) Approve
                acceptVacation(req);
                long dur = System.nanoTime() - t0;
                updateMetrics(true, false, dur);
                history.add(new VacationLog(req.getEmployeeId(), req.getArea(), req.getStartDate(), req.getEndDate(), "APPROVED", System.currentTimeMillis()));
                return Result.approved("Vacation approved as requested");
            } else {
                // coverage rule violation (simulate AreaAgent block)
                long dur = System.nanoTime() - t0;
                updateMetrics(false, true, dur);
                history.add(new VacationLog(req.getEmployeeId(), req.getArea(), req.getStartDate(), req.getEndDate(), "CONFLICT", System.currentTimeMillis()));
                return Result.conflict("Coverage rules violated for requested dates");
            }
        }

        // 5) Try to optimize: find alternatives within +/- 7 days
        List<Alternative> alternatives = generateAlternatives(req, 7);
        if (!alternatives.isEmpty()) {
            // pick the top-scoring alternative
            alternatives.sort((a, b) -> Integer.compare(b.score, a.score));
            Alternative top = alternatives.get(0);
            acceptVacation(top.req);
        long dur = System.nanoTime() - t0;
        updateMetrics(true, false, dur);
        history.add(new VacationLog(top.req.getEmployeeId(), top.req.getArea(), top.req.getStartDate(), top.req.getEndDate(), "APPROVED-ALT", System.currentTimeMillis()));
        return Result.approved("Vacation approved with alternative dates: " + top.req.getStartDate() + " to " + top.req.getEndDate());
        }

        // 6) If no alternative, reject
        long dur = System.nanoTime() - t0;
        updateMetrics(false, false, dur);
        history.add(new VacationLog(req.getEmployeeId(), req.getArea(), req.getStartDate(), req.getEndDate(), "REJECTED", System.currentTimeMillis()));
        return Result.rejected("No feasible vacation slot found within +/-7 days");
    }

    private boolean isAreaAvailable(String area, LocalDate start, LocalDate end) {
        Map<LocalDate, Integer> areaCal = calendar.get(area);
        if (areaCal == null) return false;
        LocalDate d = start;
        while (!d.isAfter(end)) {
            int count = areaCal.getOrDefault(d, 0);
            int min = areaMinStaff.getOrDefault(area, 1);
            if (count >= min) {
                return false;
            }
            d = d.plusDays(1);
        }
        return true;
    }

    private boolean passesCoverageRules(VacationRequest req) {
        // Simple check: for each date, ensure that current assignments do not exceed min; already checked in isAreaAvailable
        // Could add more complex rules here.
        return true;
    }

    private void acceptVacation(VacationRequest req) {
        acceptedVacations.add(req);
        // update calendar counts
        Map<LocalDate, Integer> areaCal = calendar.computeIfAbsent(req.getArea(), k -> new HashMap<>());
        LocalDate d = req.getStartDate();
        while (!d.isAfter(req.getEndDate())) {
            areaCal.put(d, areaCal.getOrDefault(d, 0) + 1);
            d = d.plusDays(1);
        }
    }

    private List<Alternative> generateAlternatives(VacationRequest req, int daysWindow) {
        List<Alternative> list = new ArrayList<>();
        for (int delta = -daysWindow; delta <= daysWindow; delta++) {
            if (delta == 0) continue;
            LocalDate newStart = req.getStartDate().plusDays(delta);
            LocalDate newEnd = req.getEndDate().plusDays(delta);
            VacationRequest alt = new VacationRequest(req.getEmployeeId(), req.getArea(), newStart, newEnd);
            if (isAreaAvailable(alt.getArea(), alt.getStartDate(), alt.getEndDate())) {
                Alternative altObj = new Alternative(alt, computeScore(alt));
                list.add(altObj);
            }
            if (list.size() >= 3) break; // limit alternatives
        }
        return list;
    }

    // Metrics handling
    public static class MetricsSnapshot {
        public final long totalRequests;
        public final long approved;
        public final long rejected;
        public final long conflicts;
        public final double averageProcessingMs;
        public final double percentile50Ms;
        public final double percentile90Ms;
        public final double percentile95Ms;
        public MetricsSnapshot(long totalRequests, long approved, long rejected, long conflicts, double averageProcessingMs, double percentile50Ms, double percentile90Ms, double percentile95Ms) {
            this.totalRequests = totalRequests;
            this.approved = approved;
            this.rejected = rejected;
            this.conflicts = conflicts;
            this.averageProcessingMs = averageProcessingMs;
            this.percentile50Ms = percentile50Ms;
            this.percentile90Ms = percentile90Ms;
            this.percentile95Ms = percentile95Ms;
        }
    }

    private static class Metrics {
        long totalRequests = 0;
        long approved = 0;
        long rejected = 0;
        long conflicts = 0;
        long totalProcessingNanos = 0;
        List<Long> durationsNanos = new ArrayList<>();
    }

    //private final Metrics metrics = new Metrics();

    private void updateMetrics(boolean approved, boolean conflict, long durationNanos) {
        metrics.totalRequests += 1;
        if (approved) metrics.approved += 1; else if (conflict) metrics.conflicts += 1; else metrics.rejected += 1;
        metrics.totalProcessingNanos += durationNanos;
        metrics.durationsNanos.add(durationNanos);
    }

    public MetricsSnapshot getMetrics() {
        long avgNanos = metrics.totalRequests > 0 ? metrics.totalProcessingNanos / metrics.totalRequests : 0;
        double avgMs = avgNanos / 1_000_000.0;
        // percentiles from durations
        List<Long> ds = new ArrayList<>(metrics.durationsNanos);
        if (!ds.isEmpty()) {
            Collections.sort(ds);
        }
        int size = ds.size();
        long p50 = size > 0 ? ds.get(size / 2) : 0;
        int idx90 = Math.max(0, (int)Math.ceil(size * 0.9) - 1);
        long p90 = size > 0 ? ds.get(idx90) : 0;
        int idx95 = Math.max(0, (int)Math.ceil(size * 0.95) - 1);
        long p95 = size > 0 ? ds.get(idx95) : 0;
        double p50Ms = p50 / 1_000_000.0;
        double p90Ms = p90 / 1_000_000.0;
        double p95Ms = p95 / 1_000_000.0;
        return new MetricsSnapshot(metrics.totalRequests, metrics.approved, metrics.rejected, metrics.conflicts, avgMs, p50Ms, p90Ms, p95Ms);
    }

    // History accessor for REST endpoints
    public List<VacationLog> getHistory() {
        return new ArrayList<>(history);
    }

    // Simulation endpoint (simplified) returns simple results
    public List<SimulationRecord> simulate(int iterations, List<String> areas, int employeesPerArea) {
        List<SimulationRecord> results = new ArrayList<>();
        Random rnd = new Random(42);
        LocalDate base = LocalDate.now();
        for (int it = 0; it < iterations; it++) {
            for (String area : areas) {
                for (int ei = 0; ei < employeesPerArea; ei++) {
                    String employeeId = "SIM-" + area + "-" + it + "-" + ei;
                    LocalDate start = base.plusDays(rnd.nextInt(14));
                    LocalDate end = start.plusDays(1 + rnd.nextInt(5));
                    VacationRequest req = new VacationRequest(employeeId, area, start, end);
                    Result res = handleVacationRequest(req);
                    String status = res.isApproved() ? "APPROVED" : (res.getMessage().contains("No feasible") ? "REJECTED" : "CONFLICT");
                    results.add(new SimulationRecord(employeeId, area, start, end, status, res.getMessage()));
                }
            }
        }
        return results;
    }

    public static class SimulationRecord {
        public final String employeeId;
        public final String area;
        public final LocalDate startDate;
        public final LocalDate endDate;
        public final String status;
        public final String detail;
        SimulationRecord(String employeeId, String area, LocalDate startDate, LocalDate endDate, String status, String detail) {
            this.employeeId = employeeId;
            this.area = area;
            this.startDate = startDate;
            this.endDate = endDate;
            this.status = status;
            this.detail = detail;
        }
    }

    // Simple DTO for result
    public static class Result {
        private final boolean approved;
        private final String message;

        private Result(boolean approved, String message) {
            this.approved = approved;
            this.message = message;
        }

        public static Result approved(String msg) { return new Result(true, msg); }
        public static Result rejected(String msg) { return new Result(false, msg); }
        public static Result conflict(String msg) { return new Result(false, msg); }

        public boolean isApproved() { return approved; }
        public String getMessage() { return message; }
    }

    // Lightweight wrapper to hold an alternative vacation request and its score
    public static class Alternative {
        VacationRequest req;
        int score;
        Alternative(VacationRequest req, int score) {
            this.req = req;
            this.score = score;
        }
    }

    private int computeScore(VacationRequest r) {
        Map<LocalDate, Integer> cal = calendar.getOrDefault(r.getArea(), new HashMap<>());
        int score = 0;
        int min = areaMinStaff.getOrDefault(r.getArea(), 1);
        LocalDate d = r.getStartDate();
        while (!d.isAfter(r.getEndDate())) {
            int count = cal.getOrDefault(d, 0);
            score += Math.max(0, min - count);
            d = d.plusDays(1);
        }
        return score;
    }
    
}
