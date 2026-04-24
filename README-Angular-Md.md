# Plan de Presentación Agentica Vacation Platform

- Objetivo: presentar una solución multi-agente para gestión de vacaciones y turnos, enfatizando la arquitectura agentica, flujo de negociación distribuida y métricas.
- Componentes: gateway-service (API REST), agent-platform (motor de plataforma en memoria), base de datos en memoria (simulada) y Swagger UI para documentación de API.
- Cómo ejecutarlo: ver guía en README principal del repo. A continuación se resalta endpoints clave y pruebas básicas.

Propuesta de demos para la meeting
- UC01 Solicitud de Vacaciones: POST /vacations
- UC02 Ver historial: GET /vacations/history
- UC03 Métricas y estadísticas: GET /vacations/metrics, GET /vacations/stats/area/{area}, GET /vacations/stats/employee/{employeeId}
- UC04 Simulación de escenarios: GET /vacations/simulate?iterations=5&areas=soporte,ventas&employeesPerArea=3
- Swagger UI: http://localhost:8080/swagger-ui.html

Notas de implementación
- Número de escenarios simulados, rango de fechas, y etc. se pueden ajustar en el código para reproducibilidad.
- El sistema está diseñado para migrar de una simulación en memoria a JADE o arquitectura distribuida sin cambios en la API pública y en las interfaces de dominio.
