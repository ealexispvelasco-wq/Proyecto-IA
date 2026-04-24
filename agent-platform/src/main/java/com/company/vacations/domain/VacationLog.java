package com.company.vacations.domain;

import java.time.LocalDate;

public class VacationLog {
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
