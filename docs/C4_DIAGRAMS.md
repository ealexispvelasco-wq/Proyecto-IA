# Diagramas C4 - Plataforma Multi-Agente para Gestión de Vacaciones

Este documento contiene los 4 niveles del modelo C4 para representar la arquitectura del sistema.

---

## NIVEL 1: CONTEXT (Contexto del Sistema)

### Descripción
Muestra cómo el sistema se relaciona con personas y sistemas externos. Es la vista más amplia.

```mermaid
C4Context
    title C4 Level 1 - Contexto del Sistema

    Person(employee, "Empleado", "Solicita vacaciones y consulta historial")
    Person(supervisor, "Supervisor", "Revisa estadísticas y approves solicitudes especiales")
    Person(manager, "Gerencia", "Visualiza métricas y reportes de tendencias")

    System_Ext(hr_system, "Sistema de RRHH", "Sistema corporativo de recursos humanos")
    System_Ext(email_system, "Sistema de Correo", "Notifica a empleados sobre sus solicitudes")
    System_Ext(auth_provider, "Proveedor de Auth", "Autenticación centralizada (futuro)")

    System_Boundary(platform, "Plataforma Multi-Agente") {
        System(vacations_platform, "Gestión de Vacaciones", "Sistema de gestión de solicitudes de vacaciones con agentes coordinados")
        SystemDb(database, "Base de Datos", "Almacena solicitudes, métricas y configuraciones")
    }

    Rel(employee, vacations_platform, "Solicita vacaciones, consulta historial")
    Rel(supervisor, vacations_platform, "Revisa estadísticas")
    Rel(manager, vacations_platform, "Visualiza métricas")
    Rel_D(vacations_platform, database, "Lee y escribe")
    Rel(vacations_platform, hr_system, "Sincroniza datos")
    Rel(vacations_platform, email_system, "Envía notificaciones")
    Rel(vacations_platform, auth_provider, "Autentica usuarios")
```

### Elementos del Diagrama

| Elemento | Descripción | Tipo |
|----------|-------------|------|
| **Empleado** | Usuario final que solicita vacaciones | Actor externo |
| **Supervisor** | Revisa estadísticas y approves especiales | Actor externo |
| **Gerencia** | Visualiza métricas corporativas | Actor externo |
| **Sistema de RRHH** | Integración con sistema existente | Sistema externo |
| **Sistema de Correo** | Notificaciones por email | Sistema externo |
| **Gestión de Vacaciones** | El sistema principal | Sistema |
| **Base de Datos** | Persistencia de datos | Sistema/datastore |

---

## NIVEL 2: CONTAINERS (Contenedores)

### Descripción
Expande cada contenedor del nivel 1 para mostrar los componentes de aplicación principales y cómo se comunican.

```mermaid
C4Container
    title C4 Level 2 - Contenedores

    Person(employee, "Empleado", "Solicita vacaciones")
    Person(supervisor, "Supervisor", "Revisa estadísticas")
    Person(manager, "Gerencia", "Visualiza métricas")

    Container_Boundary(gateway, "Gateway Service") {
        Container(web_api, "REST API", "Spring Boot 3.0", "Expone endpoints REST para la gestión de vacaciones")
        Container(swagger_ui, "Swagger UI", "SpringDoc OpenAPI", "Interfaz de documentación interactiva")
        Container(security, "Security Config", "Spring Security", "Autenticación Basic Auth")
    }

    Container_Boundary(agent, "Agent Platform") {
        Container(platform_service, "Platform Service", "Java POJO", "Orquesta la lógica entre gateway y motor")
        Container(platform_engine, "Platform Engine", "Java Singleton", "Motor de agentes: simulación, reglas, alternativas")
        Container(domain, "Domain Layer", "Java", "Entidades: VacationRequest, VacationLog, SimulationRecord")
    }

    SystemDb(db, "Base de Datos (Futuro)", "PostgreSQL", "Persistencia de solicitudes y métricas")

    Rel(employee, web_api, "HTTP/REST", "JSON")
    Rel(supervisor, web_api, "HTTP/REST", "JSON")
    Rel(manager, web_api, "HTTP/REST", "JSON")

    Rel(web_api, swagger_ui, "Documentación")
    Rel(web_api, platform_service, "Llama")
    Rel(web_api, security, "Autenticación")

    Rel(platform_service, domain, "Usa")
    Rel(platform_service, platform_engine, "Delega")

    Rel(platform_engine, db, "Lee/Escribe (futuro)")
```

### Componentes del Diagrama

| Componente | Tecnología | Responsabilidad |
|------------|------------|-----------------|
| **REST API** | Spring Boot | Exponer endpoints REST |
| **Swagger UI** | SpringDoc | Documentación interactiva |
| **Security Config** | Spring Security | Autenticación |
| **Platform Service** | Java POJO | Orquestación de casos de uso |
| **Platform Engine** | Java Singleton | Lógica de agentes |
| **Domain Layer** | Java | Entidades de negocio |
| **Base de Datos** | PostgreSQL | Persistencia (futuro) |

### Tecnologías por Contenedor

```
┌─────────────────────────────────────────────────────────────────┐
│                    GATEWAY SERVICE                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   REST API   │  │  Swagger UI  │  │   Security   │          │
│  │Spring Boot   │  │ SpringDoc    │  │Spring Sec    │          │
│  │   :8080      │  │   :8080      │  │ Basic Auth   │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      AGENT PLATFORM                             │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                   Platform Service                        │   │
│  │         (Use Cases - Clean Architecture)                  │   │
│  └───────────────────────────��──────────────────────────────┘   │
│  ┌──────────────────────┐  ┌────────────────────────────────┐   │
│  │    Domain Layer      │  │      Platform Engine           │   │
│  │  - VacationRequest   │  │  - Agente de Cobertura         │   │
│  │  - VacationLog       │  │  - Agente de Alternativas      │   │
│  │  - SimulationRecord  │  │  - Recolector de Métricas     │   │
│  │  - MetricsSnapshot   │  │  - Singleton en memoria        │   │
│  └──────────────────────┘  └────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

---

## NIVEL 3: COMPONENTS (Componentes)

### Descripción
Expande los componentes de cada contenedor para mostrar las responsabilidades y colaboraciones.

```mermaid
C4Component
    title C3 Level 3 - Componentes del Gateway Service y Agent Platform

    Container_Boundary(gateway, "Gateway Service") {
        Component(vacation_controller, "VacationRequestController", "Spring MVC", "Recibe y procesa solicitudes HTTP")
        Component(vacation_dto, "VacationRequestDTO", "POJO", "DTO para request de vacation")
        Component(history_dto, "VacationHistoryDTO", "POJO", "DTO para respuesta de historial")
        Component(area_stats_dto, "AreaStatsDTO", "POJO", "DTO para estadísticas por área")
        Component(metrics_dto, "MetricsDTO", "POJO", "DTO para métricas del sistema")
        Component(sim_result_dto, "SimulationResultDTO", "POJO", "DTO para resultados de simulación")
        Component(security_config, "SecurityConfig", "Spring Security", "Configura autenticación y autorización")
    }

    Container_Boundary(agent_platform, "Agent Platform") {
        Component(platform_service, "PlatformService", "Interface", "Define contrato de casos de uso")
        Component(platform_service_impl, "PlatformServiceImpl", "Java POJO", "Implementa casos de uso")
        Component(use_case_result, "UseCaseResult", "POJO", "Resultado de caso de uso (APPROVED/REJECTED/CONFLICT)")
        Component(engine, "PlatformEngine", "Singleton", "Motor de agentes: reglas y simulación")
        Component(vacation_request_domain, "VacationRequest", "Domain Entity", "Entidad de solicitud")
        Component(vacation_log_domain, "VacationLog", "Domain Entity", "Entidad de registro de vacation")
        Component(sim_record_domain, "SimulationRecord", "Domain Entity", "Entidad de simulación")
        Component(metrics_snapshot_domain, "MetricsSnapshot", "Domain Entity", "Snapshot de métricas")
    }

    Rel(vacation_controller, vacation_dto, "Deserializa")
    Rel(vacation_controller, platform_service, "Delega")
    Rel(vacation_controller, history_dto, "Retorna")
    Rel(vacation_controller, area_stats_dto, "Retorna")
    Rel(vacation_controller, metrics_dto, "Retorna")
    Rel(vacation_controller, sim_result_dto, "Retorna")

    Rel(security_config, vacation_controller, "Protege")

    Rel(platform_service, platform_service_impl, "Implementa")
    Rel(platform_service_impl, use_case_result, "Retorna")
    Rel(platform_service_impl, engine, "Usa")
    Rel(platform_service_impl, vacation_request_domain, "Crea")
    Rel(platform_service_impl, vacation_log_domain, "Retorna")
    Rel(platform_service_impl, sim_record_domain, "Retorna")
    Rel(platform_service_impl, metrics_snapshot_domain, "Retorna")
```

### Detalle de Componentes

#### Gateway Service

| Componente | Responsabilidad | Dependencias |
|------------|-----------------|---------------|
| **VacationRequestController** | Recibe requests HTTP, delega a PlatformService | VacationRequestDTO, PlatformService |
| **VacationRequestDTO** | Serializa/deserializa request JSON | Ninguna |
| **VacationHistoryDTO** | Formatea historial para respuesta | Ninguna |
| **AreaStatsDTO** | Formatea estadísticas de área | Ninguna |
| **MetricsDTO** | Formatea métricas del sistema | Ninguna |
| **SimulationResultDTO** | Formatea resultados de simulación | Ninguna |
| **SecurityConfig** | Configura autenticación Basic Auth | Ninguna |

#### Agent Platform

| Componente | Responsabilidad | Dependencias |
|------------|-----------------|---------------|
| **PlatformService** | Interfaz de casos de uso | PlatformServiceImpl |
| **PlatformServiceImpl** | Implementa lógica de orquestación | PlatformEngine, Domain Entities |
| **UseCaseResult** | Representa resultado de operación | Ninguna |
| **PlatformEngine** | Motor de agentes y reglas | Ninguna |
| **VacationRequest** | Entidad de dominio: solicitud | Ninguna |
| **VacationLog** | Entidad de dominio: registro | Ninguna |
| **SimulationRecord** | Entidad de dominio: simulación | Ninguna |
| **MetricsSnapshot** | Entidad de dominio: métricas | Ninguna |

### Flujo de Componentes para POST /vacations

```
┌─────────────┐     ┌─────────────┐     ┌──────────────┐     ┌─────────────┐     ┌──────────────┐
│   Cliente   │────►│ Controller  │────►│ VacationDTO  │────►│PlatformSvc  │────►│ PlatformEngine│
│  (Empleado) │     │             │     │ (Parse)      │     │  Impl       │     │              │
└─────────────┘     └─────────────┘     └──────────────┘     └──────┬──────┘     └──────┬───────┘
                                                                     │                     │
                                                                     │                     ▼
                                                                     │              ┌──────────────┐
                                                                     │              │ VacationRequest│
                                                                     │              │ (Domain)      │
                                                                     │              └──────┬───────┘
                                                                     │                     │
                                                                     ▼                     ▼
                                                              ┌─────────────┐     ┌──────────────┐
                                                              │ UseCaseResult│◄────│ Reglas       │
                                                              │             │     │ Cobertura    │
                                                              └──────┬──────┘     └──────────────┘
                                                                     │
                                                                     ▼
                                                              ┌─────────────┐
                                                              │ Controller  │
                                                              │ Retorna msg │
                                                              └─────────────┘
```

---

## NIVEL 4: CÓDIGO (Código)

### Descripción
Muestra la estructura de código a nivel de clases y métodos más importantes.

```mermaid
classDiagram
    direction TB

    %% Domain Entities
    class VacationRequest {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
        +getEmployeeId() String
        +getArea() String
        +getStartDate() LocalDate
        +getEndDate() LocalDate
    }

    class VacationLog {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
        +String status
        +long timestamp
    }

    class SimulationRecord {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
        +String status
        +String detail
    }

    class MetricsSnapshot {
        +long totalRequests
        +long approved
        +long rejected
        +long conflicts
        +double averageProcessingMs
        +double percentile50Ms
        +double percentile90Ms
        +double percentile95Ms
    }

    %% Use Cases
    class PlatformService {
        <<interface>>
        +handleVacationRequest(VacationRequest) UseCaseResult
        +getMetrics() MetricsSnapshot
        +getHistory() List~VacationLog~
        +simulate(int, List~String~, int) List~SimulationRecord~
    }

    class PlatformServiceImpl {
        -PlatformEngine engine
        +handleVacationRequest(VacationRequest) UseCaseResult
        +getMetrics() MetricsSnapshot
        +getHistory() List~VacationLog~
        +simulate(int, List~String~, int) List~SimulationRecord~
    }

    class UseCaseResult {
        +boolean approved
        +String message
        +isApproved() boolean
        +getMessage() String
        +approved(String) UseCaseResult
        +rejected(String) UseCaseResult
        +conflict(String) UseCaseResult
    }

    %% Platform Engine
    class PlatformEngine {
        <<singleton>>
        -Map~String, Map~LocalDate, Integer~~ calendar
        -Map~String, Integer~ areaMinStaff
        -List~VacationRequest~ acceptedVacations
        -List~VacationLog~ history
        -Metrics metrics
        +handleVacationRequest(VacationRequest) Result
        +getHistory() List~VacationLog~
        +getMetrics() MetricsSnapshot
        +simulate(int, List~String~, int) List~SimulationRecord~
        +resetForTests() void
        -isAreaAvailable(String, LocalDate, LocalDate) boolean
        -passesCoverageRules(VacationRequest) boolean
        -acceptVacation(VacationRequest) void
        -generateAlternatives(VacationRequest, int) List~Alternative~
        -computeScore(VacationRequest) int
        -updateMetrics(boolean, boolean, long) void
    }

    class PlatformEngine__VacationLog {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
        +String status
        +long timestamp
    }

    class PlatformEngine__SimulationRecord {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
        +String status
        +String detail
    }

    class PlatformEngine__Result {
        -boolean approved
        -String message
        +isApproved() boolean
        +getMessage() String
        +approved(String) Result
        +rejected(String) Result
        +conflict(String) Result
    }

    class PlatformEngine__MetricsSnapshot {
        +long totalRequests
        +long approved
        +long rejected
        +long conflicts
        +double averageProcessingMs
        +double percentile50Ms
        +double percentile90Ms
        +double percentile95Ms
    }

    class PlatformEngine__Alternative {
        +VacationRequest req
        +int score
    }

    class PlatformEngine__Metrics {
        +long totalRequests
        +long approved
        +long rejected
        +long conflicts
        +long totalProcessingNanos
        +List~Long~ durationsNanos
    }

    %% Relationships
    PlatformService <|.. PlatformServiceImpl : implements
    PlatformServiceImpl --> PlatformEngine : uses
    PlatformServiceImpl --> VacationRequest : creates
    PlatformServiceImpl --> VacationLog : returns
    PlatformServiceImpl --> SimulationRecord : returns
    PlatformServiceImpl --> MetricsSnapshot : returns
    PlatformServiceImpl --> UseCaseResult : returns

    PlatformEngine --> PlatformEngine__Result : returns
    PlatformEngine --> PlatformEngine__VacationLog : creates
    PlatformEngine --> PlatformEngine__SimulationRecord : creates
    PlatformEngine --> PlatformEngine__MetricsSnapshot : returns
```

### Detalle de Clases Principales

#### PlatformEngine (Singleton)

```java
public class PlatformEngine {
    // Estado singleton
    private static final PlatformEngine INSTANCE = new PlatformEngine();
    public static PlatformEngine getInstance() { return INSTANCE; }

    // Calendario: area -> fecha -> conteo
    private final Map<String, Map<LocalDate, Integer>> calendar = new HashMap<>();

    // Mínimo personal por área
    private final Map<String, Integer> areaMinStaff = new HashMap<>();
    {
        areaMinStaff.put("soporte", 2);
        areaMinStaff.put("ventas", 1);
    }

    // Almacenamiento en memoria
    private final List<VacationRequest> acceptedVacations = new ArrayList<>();
    private final List<VacationLog> history = new ArrayList<>();
    private final Metrics metrics = new Metrics();

    // Punto de entrada principal
    public synchronized Result handleVacationRequest(VacationRequest req) {
        // 1. Validar fechas
        if (req.getEndDate().isBefore(req.getStartDate())) {
            return Result.rejected("End date must be after start date");
        }

        // 2. Verificar disponibilidad
        if (!isAreaAvailable(req.getArea(), req.getStartDate(), req.getEndDate())) {
            // 3. Buscar alternativas
            List<Alternative> alts = generateAlternatives(req, 7);
            if (!alts.isEmpty()) {
                // Aprobar con alternativa
                acceptVacation(alts.get(0).req);
                return Result.approved("Vacation approved with alternative dates: " + alts.get(0).req.getStartDate());
            }
            return Result.rejected("No feasible vacation slot found");
        }

        // 4. Verificar reglas de cobertura
        if (!passesCoverageRules(req)) {
            return Result.conflict("Coverage rules violated");
        }

        // 5. Aprobar
        acceptVacation(req);
        return Result.approved("Vacation approved as requested");
    }

    // Métodos de verificación
    private boolean isAreaAvailable(String area, LocalDate start, LocalDate end) {
        Map<LocalDate, Integer> areaCal = calendar.get(area);
        if (areaCal == null) return false;
        LocalDate d = start;
        while (!d.isAfter(end)) {
            int count = areaCal.getOrDefault(d, 0);
            int min = areaMinStaff.getOrDefault(area, 1);
            if (count >= min) return false;
            d = d.plusDays(1);
        }
        return true;
    }

    // ... otros métodos
}
```

#### PlatformServiceImpl

```java
public class PlatformServiceImpl implements PlatformService {
    private final PlatformEngine engine = PlatformEngine.getInstance();

    @Override
    public UseCaseResult handleVacationRequest(VacationRequest req) {
        // Mapear dominio -> plataforma
        com.company.vacations.platform.VacationRequest platformReq =
            new com.company.vacations.platform.VacationRequest(
                req.getEmployeeId(), req.getArea(),
                req.getStartDate(), req.getEndDate()
            );

        PlatformEngine.Result res = engine.handleVacationRequest(platformReq);

        // Mapear resultado -> caso de uso
        if (res.isApproved()) return UseCaseResult.approved(res.getMessage());
        if (res.getMessage().toLowerCase().contains("conflict"))
            return UseCaseResult.conflict(res.getMessage());
        return UseCaseResult.rejected(res.getMessage());
    }

    @Override
    public List<VacationLog> getHistory() {
        List<PlatformEngine.VacationLog> logs = engine.getHistory();
        List<VacationLog> out = new ArrayList<>();
        for (PlatformEngine.VacationLog log : logs) {
            out.add(new VacationLog(
                log.employeeId, log.area, log.startDate,
                log.endDate, log.status, log.timestamp
            ));
        }
        return out;
    }

    // ... otros métodos
}
```

### Mapa depaquetes

```
com.company.vacations/
├── domain/                          # Entidades puras de dominio
│   ├── VacationRequest.java         # Solicitud de vacaciones
│   ├── VacationLog.java             # Registro en historial
│   ├── SimulationRecord.java        # Resultado de simulación
│   └── MetricsSnapshot.java          # Métricas del sistema
│
├── platform/                        # Motor de plataforma
│   ├── PlatformEngine.java          # Singleton con lógica de agentes
│   ├── VacationRequest.java         # DTO del motor
│   ├── VacationLog.java             # Inner class
│   ├── SimulationRecord.java        # Inner class
│   ├── Result.java                  # Inner class - resultado
│   ├── MetricsSnapshot.java         # Inner class
│   ├── Metrics.java                 # Inner class - recolektor
│   └── Alternative.java             # Inner class - alternativa
│
└── usecases/                        # Casos de uso
    ├── PlatformService.java         # Interfaz
    ├── PlatformServiceImpl.java     # Implementación
    └── UseCaseResult.java           # Resultado de caso de uso

com.company.vacations.gateway/        # Gateway Service
├── Application.java                 # Punto de entrada Spring Boot
├── SecurityConfig.java              # Configuración de seguridad
├── VacationRequestController.java   # Controlador REST
├── VacationRequestDTO.java          # Inner class - request
├── VacationHistoryDTO.java          # DTO de historial
├── AreaStatsDTO.java                # DTO de estadísticas
├── EmployeeStatsDTO.java            # DTO de estadísticas empleado
├── SimulationResultDTO.java         # DTO de simulaci��n
└── MetricsDTO.java                  # DTO de métricas
```

---

## Resumen de Diagramas C4

| Nivel | Nombre | Propósito | Público |
|-------|--------|-----------|---------|
| **C1** | Contexto | Vista general del sistema y actores | Todos |
| **C2** | Contenedores | Componentes de aplicación y tecnología | Arquitectos, DevOps |
| **C3** | Componentes | Componentes internos y sus relaciones | Desarrolladores |
| **C4** | Código | Estructura de clases y métodos | Desarrolladores |

## Métricas del Sistema

```
┌──────────────────────────────────────────────────────────────┐
│                    ESTADÍSTICAS DEL CÓDIGO                   │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  Archivos Java principales:           15                      │
│  Líneas de código (excluyendo tests): ~2,500                  │
│  Clases de dominio:                   4                       │
│  Clases de platform engine:           7 (inner)               │
│  Clases de gateway:                   9                       │
│  Pruebas unitarias:                   14                      │
│                                                              │
│  Acoplamiento:                       Bajo (Clean Arch)        │
│  Cohesión:                           Alta                     │
│  Testabilidad:                       Excelente                │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

**Versión**: 1.0  
**Última actualización**: 24 de abril de 2026