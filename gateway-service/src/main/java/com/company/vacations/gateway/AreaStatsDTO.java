package com.company.vacations.gateway;

public class AreaStatsDTO {
    public final String area;
    public final long total;
    public final long approved;
    public final long rejected;
    public final long conflicts;

    public AreaStatsDTO(String area, long total, long approved, long rejected, long conflicts) {
        this.area = area;
        this.total = total;
        this.approved = approved;
        this.rejected = rejected;
        this.conflicts = conflicts;
    }
}
