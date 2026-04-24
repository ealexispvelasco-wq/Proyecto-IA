package com.company.vacations.gateway;

public class EmployeeStatsDTO {
    public final String employeeId;
    public final long total;
    public final long approved;
    public final long rejected;
    public final long conflicts;

    public EmployeeStatsDTO(String employeeId, long total, long approved, long rejected, long conflicts) {
        this.employeeId = employeeId;
        this.total = total;
        this.approved = approved;
        this.rejected = rejected;
        this.conflicts = conflicts;
    }
}
