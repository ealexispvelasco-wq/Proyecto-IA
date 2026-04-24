Presentación: Plataforma Multi-Agente para Gestión de Vacaciones

Objetivo
- Demostrar una solución agentica escalable para gestión de vacaciones y turnos, con negociación distribuida simulada, métricas detalladas, API REST enriquecida y un plan de migración hacia JADE.

Audiencia
- Ingenieros senior, TLs, arquitectos de software, especialistas en IA/AGENTS.

Duración de la demo
- 15 minutos

Requisitos previos
- JDK 17
- Gradle Wrapper (./gradlew) disponible
- Servidor local levantado: ./gradlew :gateway-service:bootRun
- Swagger UI disponible en http://localhost:8080/swagger-ui.html

Resumen de la demo
- UC01: Solicitud de vacaciones (POST /vacations)
- UC02: Historial y filtros (GET /vacations/history)
- UC03: Métricas (GET /vacations/metrics) con percentiles
- UC04: Simulación de escenarios (GET /vacations/simulate)
- Presentar outputs simulados y logs en tiempo real

Escenarios de demostración (3 casos)
Caso 1 — Flujo directo y aprobación
- Payload de ejemplo:
  {
    "employeeId": "E001",
    "area": "soporte",
    "startDate": "2026-05-10",
    "endDate": "2026-05-12"
  }
- Salida esperada: APROBADA; registro en historial con status APPORVED

Caso 2 — Conflicto y alternativa
- Payload de ejemplo:
  {
    "employeeId": "E002",
    "area": "soporte",
    "startDate": "2026-05-10",
    "endDate": "2026-05-12"
  }
- Salida esperada: APROBADA-ALT con fechas alternativas (p.ej. 2026-05-13 a 2026-05-15)

Caso 3 — Simulación de rendimiento y métricas
- Ejecutar GET /vacations/simulate?iterations=5&areas=soporte,ventas&employeesPerArea=3
- Mostrar salida JSON con 15-20 registros simulados y métricas agregadas (promedio, p25, p50, p75, p90, p95)

Payloads y salidas de ejemplo (resumen)
- Nota: los valores pueden variar según la semilla de la simulación; se documenta el formato de salida y el detalle de cada registro.

Diapositivas y contenido para presentaciones
- Diagrama de Clase: VacationRequest, PlatformEngine, VacationLog, SimulationRecord
- Secuencia UC01: Empleado -> Gateway -> PlatformEngine -> Empleado
- Arquitectura: C4 Context y C4 Container

Roadmap y próximos pasos
- Persistencia en PostgreSQL (historial y métricas)
- Migración a JADE con contenedores
- Seguridad avanzada (JWT/OAuth2) para producción

Notas finales
- Este README sirve como guía para la demo y no es producto final; está diseñado para demostrar la viabilidad de una solución agentica y dar un plan de migración.
