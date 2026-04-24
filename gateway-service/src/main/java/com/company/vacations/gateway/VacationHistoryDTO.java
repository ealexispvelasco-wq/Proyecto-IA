package com.company.vacations.gateway;

public class VacationHistoryDTO {
    public final String employeeId;
    public final String area;
    public final String startDate;
    public final String endDate;
    public final String status;
    public final long timestamp;

    public VacationHistoryDTO(String employeeId, String area, String startDate, String endDate, String status, long timestamp) {
        this.employeeId = employeeId;
        this.area = area;
        this.startDate = startDate;
        this.endDate = endDate;
        this.status = status;
        this.timestamp = timestamp;
    }
}
