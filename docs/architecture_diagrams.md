# Diagrama de Arquitectura - Plataforma Multi-Agente

## Arquitectura General

```mermaid
graph TB
    subgraph "Gateway Service (API REST)"
        A[VacationRequestController]
        B[SecurityConfig]
        C[DTOs: VacationHistoryDTO, AreaStatsDTO, etc.]
    end

    subgraph "Platform Service (Use Cases)"
        D[PlatformServiceImpl]
        E[UseCaseResult]
    end

    subgraph "Domain (Business Logic)"
        F[VacationRequest]
        G[VacationLog]
        H[SimulationRecord]
        I[MetricsSnapshot]
    end

    subgraph "Platform Engine (Simulation)"
        J[PlatformEngine]
        K[VacationRequest platform]
        L[VacationLog platform]
        M[SimulationRecord platform]
    end

    A --> D
    D --> F
    D --> E
    E --> A
    D --> J
    J --> K
    J --> L
    J --> M
    F --> G
    F --> H
```

## Flujo de Solicitud de Vacaciones

```mermaid
sequenceDiagram
    participant Client
    participant Gateway as Gateway Service
    participant Service as PlatformServiceImpl
    participant Engine as PlatformEngine
    participant Domain as Domain Models

    Client->>Gateway: POST /vacations {employeeId, area, startDate, endDate}
    Gateway->>Service: handleVacationRequest(VacationRequest)
    Service->>Engine: handleVacationRequest(platform.VacationRequest)
    Engine->>Engine: Validar fechas y disponibilidad
    alt Fechas inválidas
        Engine-->>Service: Result.rejected("End date must be after start date")
    else Disponible
        Engine->>Engine: Verificar reglas de cobertura
        Engine->>Engine: Aprobar o rechazar
    end
    Engine-->>Service: Result (approved/rejected/conflict)
    Service-->>Gateway: UseCaseResult
    Gateway-->>Client: Mensaje de respuesta
```

## Estructura de Módulos

```mermaid
classDiagram
    class PlatformEngine {
        <<Singleton>>
        -calendar: Map
        -acceptedVacations: List
        -history: List
        +handleVacationRequest(req): Result
        +getHistory(): List~VacationLog~
        +getMetrics(): MetricsSnapshot
        +simulate(iterations, areas, empPerArea): List~SimulationRecord~
        +resetForTests()
    }

    class PlatformServiceImpl {
        -engine: PlatformEngine
        +handleVacationRequest(req): UseCaseResult
        +getMetrics(): MetricsSnapshot
        +getHistory(): List~VacationLog~
        +simulate(): List~SimulationRecord~
    }

    class VacationRequestController {
        -platformService: PlatformService
        +submitVacation(dto): String
        +getHistory(): List~VacationHistoryDTO~
        +getMetrics(): MetricsDTO
        +simulate(): List~SimulationResultDTO~
    }

    PlatformServiceImpl --> PlatformEngine
    VacationRequestController --> PlatformServiceImpl
```

## Casos de Uso

```mermaid
graph LR
    subgraph "UC01: Solicitud"
        A1[Empleado] -->|POST /vacations| B1[Gateway]
        B1 --> C1[PlatformService]
        C1 --> D1[PlatformEngine]
        D1 --> E1[Respuesta]
    end

    subgraph "UC02: Historial"
        A2[Empleado] -->|GET /vacations/history| B2[Gateway]
        B2 --> C2[PlatformService]
        C2 --> D2[PlatformEngine]
        D2 --> E2[Lista de solicitudes]
    end

    subgraph "UC04: Simulación"
        A3[Empleado] -->|GET /vacations/simulate| B3[Gateway]
        B3 --> C3[PlatformService]
        C3 --> D3[PlatformEngine]
        D3 --> E3[Registros simulados]
    end
```

## Estados de Solicitud

```mermaid
stateDiagram-v2
    [*] --> Nueva
    Nueva --> Validando: Recibir solicitud
    Validando --> Rechazada: Fechas inválidas
    Validando --> VerificandoCobertura: Fechas válidas
    VerificandoCobertura --> Rechazada: Reglas violadas
    VerificandoCobertura --> BuscandoAlternativas: No disponible
    BuscandoAlternativas --> AprobadaAlternativa: Alternativa encontrada
    BuscandoAlternativas --> Rechazada: Sin alternativa
    VerificandoCobertura --> Aprobada: Cubre reglas
    Aprobada --> [*]
    AprobadaAlternativa --> [*]
    Rechazada --> [*]
```

## Modelo de Datos

```mermaid
erDiagram
    VACATION_REQUEST ||--o{ VACATION_LOG : genera
    VACATION_REQUEST {
        string employeeId
        string area
        date startDate
        date endDate
    }
    VACATION_LOG {
        string employeeId
        string area
        date startDate
        date endDate
        string status
        timestamp timestamp
    }
    SIMULATION_RECORD {
        string employeeId
        string area
        date startDate
        date endDate
        string status
        string detail
    }
    METRICS_SNAPSHOT {
        long totalRequests
        long approved
        long rejected
        long conflicts
        double averageProcessingMs
        double percentile50Ms
        double percentile90Ms
        double percentile95Ms
    }
```

## Áreas y Cobertura

```mermaid
graph LR
    subgraph "Soporte"
        S1[Empleado 1]
        S2[Empleado 2]
        S3[Empleado 3]
    end

    subgraph "Ventas"
        V1[Empleado 1]
        V2[Empleado 2]
    end

    subgraph "Reglas de Cobertura"
        RC1[Mínimo 2 en Soporte]
        RC2[Mínimo 1 en Ventas]
    end

    S1 --> RC1
    S2 --> RC1
    S3 --> RC1
    V1 --> RC2
    V2 --> RC2
```