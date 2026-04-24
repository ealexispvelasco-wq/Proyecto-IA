# Demo Guide

This document provides quick-start instructions and example payloads for demonstrating the agentic vacation platform to senior engineers.

1) Prerequisites
- Gradle Wrapper included in the repo. Start the gateway service via:
  - Windows: gradlew.bat :gateway-service:bootRun
  - Linux/macOS: ./gradlew :gateway-service:bootRun
- Access the Swagger UI at: http://localhost:8080/swagger-ui.html

2) Example payloads
- POST /vacations
  Payload example:
  {
    "employeeId": "E100",
    "area": "soporte",
    "startDate": "2026-05-10",
    "endDate": "2026-05-12"
  }

- GET /vacations/history?employeeId=E100&area=soporte&status=APPROVED&startDateFrom=2026-05-01&startDateTo=2026-05-31

- GET /vacations/metrics

- GET /vacations/simulate?iterations=3&areas=soporte,ventas&employeesPerArea=2

3) Expected outputs (illustrative)
- Aprobado: status APPORVED and a log entry in history
- Rechazado: status REJECTED with a reason message
- Conflicto: status CONFLICT with a proposed alternative in the response

Notes
- The simulation in this prototype uses an in-memory engine and is designed to demonstrate agentic reasoning, not to be a production-grade system.
- For the demo, you can reset the engine state between runs using the resetForTests() method in PlatformEngine (used in unit tests).
