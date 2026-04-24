package com.company.vacations.gateway;

public class MetricsDTO {
    public final long totalRequests;
    public final long approved;
    public final long rejected;
    public final long conflicts;
    public final double averageProcessingMs;
    public final double percentile50Ms;
    public final double percentile90Ms;
    public final double percentile95Ms;

    public MetricsDTO(long totalRequests, long approved, long rejected, long conflicts, double averageProcessingMs, double percentile50Ms, double percentile90Ms, double percentile95Ms) {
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
