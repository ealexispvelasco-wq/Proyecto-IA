# Plataforma Multi-Agente para Gestión de Vacaciones

## Descripción General

Este proyecto es una solución modular que simula la gestión de vacaciones en una organización utilizando una **Plataforma Multi-Agente**. Combina un motor de plataforma (`PlatformEngine`) responsable de la simulación y gestión de datos, con una API Gateway (`gateway-service`) que expone un conjunto de casos de uso en forma de endpoints REST.

La arquitectura sigue principios de **Arquitectura Limpia** (Clean Architecture), facilitando migraciones, pruebas y despliegues.

---

## Objetivo

- Proveer una arquitectura organizada que permita simular procesos de vacaciones y generar métricas e historial de solicitudes.
- Mantener límites claros entre dominio, casos de uso y mecanismos de integración.
- Facilitar pruebas automatizadas y proporcionar una ruta clara para presentar resultados.

---

## Arquitectura

### Estructura de Capas

```
┌─────────────────────────────────────────────────────────────┐
│                    gateway-service                          │
│  (REST API - Controllers, DTOs, Security)                   │
├─────────────────────────────────────────────────────────────┤
│              PlatformServiceImpl (Use Case)                 │
│  (Coordinación entre dominio y motor de plataforma)        │
├─────────────────────────────────────────────────────────────┤
│                    agent-platform                           │
│  ┌──────────────────┐  ┌─────────────────────────────────┐ │
│  │      Domain      │  │      PlatformEngine              │ │
│  │  (Entidades de   │  │  (Motor de simulación y lógica   │ │
│  │   negocio)       │  │   de agentes)                   │ │
│  └──────────────────┘  └─────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

### Módulos del Proyecto

| Módulo | Descripción |
|--------|-------------|
| `agent-platform` | Motor de plataforma, dominio y casos de uso |
| `gateway-service` | API REST, seguridad y configuración |

---

## Estructura de Carpetas

```
F:\Nisum\Proyecto-IA\
├── agent-platform/
│   ├── src/
│   │   ├── main/java/com/company/vacations/
│   │   │   ├── domain/           # Entidades de negocio
│   │   │   │   ├── VacationRequest.java
│   │   │   │   ├── VacationLog.java
│   │   │   │   ├── SimulationRecord.java
│   │   │   │   └── MetricsSnapshot.java
│   │   │   ├── platform/         # Motor de plataforma
│   │   │   │   └── PlatformEngine.java
│   │   │   └── usecases/         # Casos de uso
│   │   │       ├── PlatformService.java
│   │   │       ├── PlatformServiceImpl.java
│   │   │       └── UseCaseResult.java
│   │   └── test/java/            # Pruebas unitarias
│   └── build.gradle
├── gateway-service/
│   ├── src/
│   │   ├── main/java/com/company/vacations/gateway/
│   │   │   ├── Application.java
│   │   │   ├── SecurityConfig.java
│   │   │   ├── VacationRequestController.java
│   │   │   └── dto/              # DTOs de API
│   │   └── test/java/           # Pruebas
│   └── build.gradle
├── docs/                        # Documentación técnica
├── scripts/                     # Scripts de automatización
└── build.gradle                 # Configuración raíz
```

---

## Tecnologías y Dependencias

| Componente | Tecnología |
|------------|------------|
| Lenguaje | Java 17 |
| Build Tool | Gradle 7.6+ |
| Framework Web | Spring Boot 3.0.0 |
| Documentación API | SpringDoc OpenAPI 2.2.0 |
| Seguridad | Spring Security (Basic Auth) |
| Pruebas | JUnit 5, Mockito |
| Patrón | Clean Architecture |

---

## Endpoints de la API

### Casos de Uso Principales

| UC | Método | Endpoint | Descripción |
|----|--------|----------|-------------|
| UC01 | POST | `/vacations` | Crear solicitud de vacaciones |
| UC02 | GET | `/vacations/history` | Listar historial de solicitudes |
| UC03 | GET | `/vacations/stats/area/{area}` | Estadísticas por área |
| UC03 | GET | `/vacations/stats/employee/{employeeId}` | Estadísticas por empleado |
| UC04 | GET | `/vacations/simulate` | Simular escenarios |
| - | GET | `/vacations/metrics` | Obtener métricas del sistema |
| - | GET | `/vacations` | Información de la API |

### Ejemplo de Solicitud

```json
POST /vacations
{
  "employeeId": "E001",
  "area": "soporte",
  "startDate": "2026-05-10",
  "endDate": "2026-05-12"
}
```

### Respuesta de Ejemplo

```json
{
  "employeeId": "E001",
  "area": "soporte",
  "startDate": "2026-05-10",
  "endDate": "2026-05-12",
  "status": "APPROVED",
  "timestamp": 1716400000000
}
```

---

## Requisitos Previos

- **Java Development Kit (JDK) 17** o superior
- **Gradle Wrapper** incluido en el proyecto
- **Git** para control de versiones
- Acceso a **GitHub** (token) para automatización de PRs

---

## Cómo Ejecutar el Proyecto

### 1. Clonar el Repositorio

```bash
git clone <URL_DEL_REPOSITORIO>
cd F:\Nisum\Proyecto-IA
```

### 2. Construir el Proyecto

```bash
# Windows
.\gradlew.bat clean build

# Linux/macOS
./gradlew clean build
```

### 3. Ejecutar las Pruebas

```bash
# Todas las pruebas
.\gradlew.bat test

# Pruebas por módulo
.\gradlew.bat :gateway-service:test
.\gradlew.bat :agent-platform:test
```

### 4. Iniciar el Servicio

```bash
.\gradlew.bat :gateway-service:bootRun
```

### 5. Acceder a la API

- **Swagger UI**: http://localhost:8080/swagger-ui.html
- **Credenciales**: `employee` / `password`

---

## Pruebas Unitarias

### Cobertura de Pruebas

| Módulo | Clase de Prueba | Descripción |
|--------|-----------------|-------------|
| Domain | `VacationRequestTest` | Verificación de getters e inmutabilidad |
| Platform | `PlatformEngineTest` | Comportamiento del motor de plataforma |
| Use Cases | `PlatformServiceImplTest` | Lógica de casos de uso |
| Gateway | `VacationRequestControllerTest` |Pruebas básicas del controlador |
| Gateway | `VacationRequestControllerTestWithMock` | Pruebas aisladas con mocks |
| Integration | `GatewayIntegrationTest` | Pruebas de integración completas |

### Ejecutar Pruebas Específicas

```bash
# Pruebas del motor de plataforma
.\gradlew.bat :agent-platform:test --tests "*PlatformEngineTest"

# Pruebas del gateway con mocks
.\gradlew.bat :gateway-service:test --tests "*WithMock"
```

---

## Seguridad

El proyecto utiliza **HTTP Basic Authentication** para demostración:

- **Usuario**: `employee`
- **Contraseña**: `password`

> **Nota**: Esta configuración es solo para demostración. En producción, se debe implementar JWT/OAuth2.

---

## Decisiones de Diseño

### Arquitectura Limpia
- **Dominio**: Entidades de negocio puras sin dependencias externas
- **Casos de Uso**: Coordinan la lógica entre gateway y motor de plataforma
- **Gateway**: Expone endpoints REST y maneja la conversión entre DTOs

### Separación de Responsabilidades
- `PlatformEngine` se encarga de la lógica de simulación
- `PlatformServiceImpl` actúa como boundary entre tecnología y dominio
- No hay dependencias de Spring DI en `PlatformServiceImpl` (POJO puro)

### Mapeo Explícito
- Traducción entre DTOs del motor (`PlatformEngine.VacationLog`) y entidades de dominio (`com.company.vacations.domain.VacationLog`)

---

## Roadmap

- [ ] Persistencia en PostgreSQL (historial y métricas)
- [ ] Migración a JADE con contenedores
- [ ] Seguridad avanzada (JWT/OAuth2) para producción
- [ ] Implementación de更多的 casos de uso
- [ ] Integración con sistemas externos

---

## Contribución

1. Crear una rama feature: `git checkout -b feature/nueva-funcionalidad`
2. Realizar cambios y agregar pruebas
3. Ejecutar `.\gradlew.bat test` para verificar
4. Crear Pull Request con descripción detallada

---

## Licencia

Este proyecto es para propósitos de demostración y desarrollo.

---

## Autores

- Plataforma Multi-Agente - Gestión de Vacaciones
- Proyecto de Arquitectura de Software

---

## Referencias

- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Clean Architecture - Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [JADE Framework](https://jade.tilab.com/)
- [OpenAPI Specification](https://www.openapis.org/)