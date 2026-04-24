package com.company.vacations.gateway;

public class SimulationResultDTO {
    public final String employeeId;
    public final String area;
    public final String startDate;
    public final String endDate;
    public final String status;
    public final String detail;

    public SimulationResultDTO(String employeeId, String area, String startDate, String endDate, String status, String detail) {
        this.employeeId = employeeId;
        this.area = area;
        this.startDate = startDate;
        this.endDate = endDate;
        this.status = status;
        this.detail = detail;
    }
}
