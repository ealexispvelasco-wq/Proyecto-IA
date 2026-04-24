Presentación de la Plataforma Multi-Agente: Gestión de Vacaciones

Resumen
- Solución modular (gateway-service + agent-platform) con un motor de simulación en memoria, API REST enriquecida, seguridad básica para demo, y documentación IEEE con diagramas Mermaid. Diseñada para demostrar negociación distribuida y resolución de conflictos en un entorno corporativo, prepárada para migrar a JADE sin romper interfaces de dominio.

Cambios principales (scope de la PR)
- Gradle Wrapper completo con bootstrap automático para ejecución reproducible
- Implementación de endpoints REST: /vacations/history, /vacations/metrics, /vacations/stats/area/{area}, /vacations/stats/employee/{employeeId}, /vacations/simulate
- Seguridad mínima para demo (HTTP Basic, perfiles de dev/debug para desactivar)
- Tests: pruebas unitarias e integración (PlatformEngine y Gateway)
- Swagger/OpenAPI UI para exploración de endpoints
- Documentación IEEE ampliada y diagramas Mermaid (clase, secuencia UC01, arquitectura C4 N1/N2)
- Postman collection y scripts de demo
- Scripts de demo (15 minutos) y guía de pruebas

Guía de ejecución (resumen)
- Arranque: ./gradlew :gateway-service:bootRun
- Endpoints de prueba (curl o Postman): /vacations, /vacations/history, /vacations/metrics, /vacations/simulate
- UI: http://localhost:8080/swagger-ui.html

Notas para revisores (criterios de aceptación)
- Arquitectura modular clara y extensible para migrar a JADE
- API REST funcional con filtros y métricas detalladas
- Demostración de negociación distribuida simulada y resolución de conflictos
- Cobertura de pruebas y repos para pilotaje de QA

Plan de migración a siguiente versión (JADE + DB)
- Sustituir la simulación por JADE con contenedores
- Añadir PostgreSQL para historial y métricas persistentes
- Integrar pipelines CI/CD para despliegue en staging/production

## Archivos de soporte para slides
- SlidesMermaid_PowerPoint.md: diagramas Mermaid adaptados para diapositivas de PowerPoint
- SlidesPowerPoint_Deck.md: (plantilla sugerida para estructurar las diapositivas)
- README_DEMO_15MIN.md: guion detallado para demostración de 15 minutos
