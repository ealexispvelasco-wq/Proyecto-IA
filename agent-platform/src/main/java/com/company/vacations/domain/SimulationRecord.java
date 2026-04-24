package com.company.vacations.domain;

import java.time.LocalDate;

public class SimulationRecord {
  public final String employeeId;
  public final String area;
  public final LocalDate startDate;
  public final LocalDate endDate;
  public final String status;
  public final String detail;

  public SimulationRecord(String employeeId, String area, LocalDate startDate, LocalDate endDate, String status, String detail) {
    this.employeeId = employeeId;
    this.area = area;
    this.startDate = startDate;
    this.endDate = endDate;
    this.status = status;
    this.detail = detail;
  }
}
