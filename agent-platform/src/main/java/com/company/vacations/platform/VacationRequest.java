package com.company.vacations.platform;

import java.time.LocalDate;

public class VacationRequest {
    private final String employeeId;
    private final String area;
    private final LocalDate startDate;
    private final LocalDate endDate;

    public VacationRequest(String employeeId, String area, LocalDate startDate, LocalDate endDate) {
        this.employeeId = employeeId;
        this.area = area;
        this.startDate = startDate;
        this.endDate = endDate;
    }

    public String getEmployeeId() { return employeeId; }
    public String getArea() { return area; }
    public LocalDate getStartDate() { return startDate; }
    public LocalDate getEndDate() { return endDate; }
}
