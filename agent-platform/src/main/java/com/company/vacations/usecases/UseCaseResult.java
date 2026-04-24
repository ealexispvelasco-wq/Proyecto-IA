package com.company.vacations.usecases;

public class UseCaseResult {
  public final boolean approved;
  public final String message;
  private UseCaseResult(boolean approved, String message) {
    this.approved = approved; this.message = message;
  }
  public static UseCaseResult approved(String msg) { return new UseCaseResult(true, msg); }
  public static UseCaseResult rejected(String msg) { return new UseCaseResult(false, msg); }
  public static UseCaseResult conflict(String msg) { return new UseCaseResult(false, msg); }
  public boolean isApproved() { return approved; }
  public String getMessage() { return message; }
}
