# ARQUITECTURA Y ESTRUCTURA DEL PROYECTO

## Plataforma Multi-Agente para Gestión de Vacaciones

---

## TABLA DE CONTENIDOS

1. [Visión General de la Arquitectura](#1-visión-general-de-la-arquitectura)
2. [Principios de Diseño](#2-principios-de-diseño)
3. [Estructura de Carpetas](#3-estructura-de-carpetas)
4. [Capas de la Arquitectura](#4-capas-de-la-arquitectura)
5. [Componentes Principales](#5-componentes-principales)
6. [Flujo de Datos](#6-flujo-de-datos)
7. [Decisiones Técnicas](#7-decisiones-técnicas)
8. [Patrones Utilizados](#8-patrones-utilizados)
9. [Dependencias entre Módulos](#9-dependencias-entre-módulos)

---

## 1. VISIÓN GENERAL DE LA ARQUITECTURA

### 1.1 Diagrama de Alto Nivel

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              USUARIOS Y CLIENTES                            │
│                    (Swagger UI, Postman, curl, Aplicaciones)               │
└─────────────────────────────────────┬───────────────────────────────────────┘
                                      │ HTTP/REST + Basic Auth
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              GATEWAY SERVICE                                 │
│                          (Puerto 8080 - Spring Boot)                         │
│                                                                             │
│  ┌─────────────────────────────────────��───────────────────────────────┐    │
│  │                    VACATION REQUEST CONTROLLER                        │    │
│  │                    (Punto de entrada REST)                            │    │
│  │                                                                      │    │
│  │  POST /vacations        - Crear solicitud                             │    │
│  │  GET  /vacations/history - Consultar historial                        │    │
│  │  GET  /vacations/stats/* - Estadísticas                               │    │
│  │  GET  /vacations/simulate - Ejecutar simulación                       │    │
│  │  GET  /vacations/metrics - Ver métricas                               │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                         SECURITY CONFIG                               │    │
│  │                    (HTTP Basic Authentication)                        │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                              DTOs                                     │    │
│  │  VacationHistoryDTO | AreaStatsDTO | MetricsDTO | SimulationResultDTO │    │
│  └──────────────────────────────────────────────────���──────────────────┘    │
└─────────────────────────────────────┬───────────────────────────────────────┘
                                      │ Clean Architecture Boundary
                                      ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                              AGENT PLATFORM                                  │
│                     (Lógica de Negocio - Java Puro)                        │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                         USE CASES LAYER                               │    │
│  │                                                                       │    │
│  │  ┌─────────────────────┐  ┌─────────────────────────────────────┐   │    │
│  │  │  PlatformService   │  │       PlatformServiceImpl            │   │    │
│  │  │  (Interface)        │  │       (Implementación POJO)           │   │    │
│  │  └─────────────────────┘  └─────────────────────────────────────┘   │    │
│  │                                                                       │    │
│  │  ┌─────────────────────────────────────────────────────────────────┐│    │
│  │  │                      UseCaseResult                               ││    │
│  │  │         (APPROVED | REJECTED | CONFLICT)                        │���    │
│  │  └─────────────────────────────────────────────────────────────────┘│    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌─────────────────────────────────────────────────────────────────────┐    │
│  │                          DOMAIN LAYER                                 │    │
│  │                                                                       │    │
│  │  ┌──────────────────┐  ┌──────────────────┐  ┌────────────────────┐  │    │
│  │  │ VacationRequest  │  │   VacationLog    │  │ SimulationRecord  │  │    │
│  │  └──────────────────┘  └──────────────────┘  └────────────────────┘  │    │
│  │                                                                       │    │
│  │  ┌──────────────────┐                                               │    │
│  │  │ MetricsSnapshot   │                                               │    │
│  │  └──────────────────┘                                               │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
│                                                                             │
│  ┌────────────────────────────────────────────────────────────────���────┐    │
│  │                       PLATFORM ENGINE                                 │    │
│  │                                                                       │    │
│  │  Singleton: PlatformEngine                                            │    │
│  │  ├── Motor de agentes en memoria                                      │    │
│  │  ├── Reglas de cobertura por área                                     │    │
│  │  ├── Generación de alternativas (±7 días)                            │    │
│  │  └── Recolección de métricas                                          │    │
│  └─────────────────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────────────────┘
```

### 1.2 Filosofía de Diseño

La arquitectura sigue el principio de **"Dependency Inversion"** (Inversión de Dependencias) de SOLID:

```
┌─────────────────────────────────────────────────────────────────┐
│                    DEPENDENCY RULE                               │
│                                                                 │
│     ┌─────────────────────────────────────────────────────┐     │
│     │                  USE CASES LAYER                    │     │
│     │              ( Alto nivel de abstracción )          │     │
│     └───────────────────────┬─────────────────────────────┘     │
│                             │                                    │
│                             │ Depende de abstracciones           │
│                             │                                    │
│                             ▼                                    │
│     ┌───────────────────────┴─────────────────────────────┐     │
│     │                   DOMAIN LAYER                       │     │
│     │              ( Abstracciones puras )                  │     │
│     └───────────────────────┬─────────────────────────────┘     │
│                             │                                    │
│                             │ No depende de nadie               │
│                             │                                    │
│                             ▼                                    │
│     ┌───────────────────────┴─────────────────────────────┐     │
│     │               INFRASTRUCTURE LAYER                   │     │
│     │            ( Detalles de implementación )             │     │
│     │      PlatformEngine - Motor de agentes               │     │
│     └─────────────────────────────────────────────────────┘     │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## 2. PRINCIPIOS DE DISEÑO

### 2.1 Clean Architecture (Robert C. Martin)

```
┌─────────────────────────────────────────────────────────────────┐
│                    CAPAS DE CLEAN ARCHITECTURE                  │
└─────────────────────────────────────────────────────────────────┘

         FRAMEWORKS/TOOLS          ◄── Outer Layer (Details)
               │
               │
         ┌─────┴─────┐
         │   DRIVERS   │          ◄── Controllers, Gateways
         └─────┬─────┘
               │
         ┌─────┴─────┐
         │INTERFACES  │          ◄── Presenter, Gateway interfaces
         │   (ADAPTERS)│
         └─────┬─────┘
               │
         ┌─────┴─────┐
         │  USE CASES │          ◄── Application Business Rules
         └─────┬─────┘
               │
         ┌─────┴─────┐
         │   ENTITIES │          ◄── Domain (Business Rules)
         └───────────┘              Inner Layer (Enterprise)

         │                           │
         │   ◄── Dependencias apuntan hacia adentro
         ▼
```

| Principio | Aplicación en el Proyecto |
|-----------|---------------------------|
| **Independent of Frameworks** | La lógica de negocio no depende de Spring |
| **Testable** | Domain y UseCases se prueban sin frameworks |
| **Independent of UI** | La API REST es un adapter |
| **Independent of Database** | PlatformEngine usa memoria, listo para PostgreSQL |
| **Independent of any external agency** | Todas las dependencias son interfaces |

### 2.2 SOLID Principles Aplicados

| Principio | Implementación |
|-----------|---------------|
| **S**ingle Responsibility | Cada clase tiene una responsabilidad única |
| **O**pen/Closed | Extensible sin modificar código existente |
| **L**iskov Substitution | DTOs y domain objects son intercambiables |
| **I**nterface Segregation | PlatformService define contratos claros |
| **D**ependency Inversion | Gateway depende de abstracciones |

---

## 3. ESTRUCTURA DE CARPETAS

### 3.1 Vista General del Proyecto

```
F:\Nisum\Proyecto-IA\
│
├── 📂 agent-platform/              # Módulo de lógica de negocio
│   ├── 📂 src/
│   │   ├── 📂 main/java/com/company/vacations/
│   │   │   ├── 📂 domain/           # Entidades puras
│   │   │   ├── 📂 platform/         # Motor de plataforma
│   │   │   └── 📂 usecases/         # Casos de uso
│   │   └── 📂 test/java/            # Pruebas unitarias
│   └── 📄 build.gradle              # Configuración del módulo
│
├── 📂 gateway-service/              # Módulo de API REST
│   ├── 📂 src/
│   │   ├── 📂 main/
│   │   │   ├── 📂 java/com/company/vacations/gateway/
│   │   │   │   ├── 📄 Application.java
│   │   │   │   ├── 📄 SecurityConfig.java
│   │   │   │   ├── 📄 VacationRequestController.java
│   │   │   │   └── 📂 dto/          # Data Transfer Objects
│   │   │   └── 📂 resources/
│   │   │       └── 📄 application.properties
│   │   └── 📂 test/java/            # Pruebas
│   └── 📄 build.gradle              # Configuración del módulo
│
├── 📂 docs/                        # Documentación técnica
│   ├── 📄 C4_DIAGRAMS.md
│   ├── 📄 GUIA_ESTUDIO.md
│   ├── 📄 PRESENTACION_EJECUTIVA.md
│   └── 📂 postman/                 # Colecciones Postman
│
├── 📂 scripts/                      # Scripts de automatización
│   ├── 📄 populate_data.ps1
│   ├── 📄 populate_data.sh
│   └── 📄 populate_data.bat
│
├── 📄 build.gradle                  # Configuración raíz
├── 📄 settings.gradle               # Definición de módulos
└── 📄 README.md                     # Documentación principal
```

### 3.2 Estructura Detallada - Agent Platform

```
agent-platform/
│
├── build.gradle                     # Configuración del módulo
│   ├── plugins: java
│   ├── dependencies: JUnit 5
│   └── java: version 17
│
├── src/
│   ├── main/
│   │   └── java/com/company/vacations/
│   │       │
│   │       ├── 📂 domain/           # ◄── ENTIDADES PURAS DE DOMINIO
│   │       │   │                     # Sin dependencias de frameworks
│   │       │   │
│   │       │   ├── VacationRequest.java
│   │       │   │   ├── employeeId: String
│   │       │   │   ├── area: String
│   │       │   │   ├── startDate: LocalDate
│   │       │   │   └── endDate: LocalDate
│   │       │   │
│   │       │   ├── VacationLog.java
│   │       │   │   ├── employeeId: String
│   │       │   │   ├── area: String
│   │       │   │   ├── startDate: LocalDate
│   │       │   │   ├── endDate: LocalDate
│   │       │   │   ├── status: String (APPROVED/REJECTED/CONFLICT)
│   │       │   │   └── timestamp: long
│   │       │   │
│   │       │   ├── SimulationRecord.java
│   │       │   │   ├── employeeId: String
│   │       │   │   ├── area: String
│   │       │   │   ├── startDate: LocalDate
│   │       │   │   ├── endDate: LocalDate
│   │       │   │   ├── status: String
│   │       │   │   └── detail: String
│   │       │   │
│   │       │   └── MetricsSnapshot.java
│   │       │       ├── totalRequests: long
│   │       │       ├── approved: long
│   │       │       ├── rejected: long
│   │       │       ├── conflicts: long
│   │       │       └── percentiles: double[]
���   │       │
│   │       ├── 📂 platform/          # ◄── MOTOR DE PLATAFORMA
│   │       │   │                     # Implementación técnica
│   │       │   │
│   │       │   └── PlatformEngine.java
│   │       │       ├── Singleton pattern
│   │       │       ├── Lógica de agentes
│   │       │       ├── Estado en memoria
│   │       │       └── Inner classes (DTOs del motor)
│   │       │
│   │       └── 📂 usecases/          # ◄── CASOS DE USO
│   │           │                     # Orquestación de la lógica
│   │           │
│   │           ├── PlatformService.java
│   │           │   └── Interface con métodos:
│   │           │       ├── handleVacationRequest()
│   │           │       ├── getHistory()
│   │           │       ├── getMetrics()
│   │           │       └── simulate()
│   │           │
│   │           ├── PlatformServiceImpl.java
│   │           │   ├── Implementa PlatformService
│   │           │   ├── Es un POJO (sin Spring annotations)
│   │           │   ├── Traduce entre dominio y motor
│   │           │   └── Delega a PlatformEngine
│   │           │
│   │           └── UseCaseResult.java
│   │               └── Factory methods:
│   │                   ├── approved(message)
│   │                   ├── rejected(message)
│   │                   └── conflict(message)
│   │
│   └── test/
│       └── java/com/company/vacations/
│           ├── 📂 domain/
│           │   ├── VacationRequestTest.java
│           │   ├── VacationLogTest.java
│           │   ├── SimulationRecordTest.java
│           │   └── MetricsSnapshotTest.java
│           ├── 📂 platform/
│           │   └── PlatformEngineTest.java
│           └── 📂 usecases/
│               ├── PlatformServiceImplTest.java
│               ├── PlatformServiceTest.java
│               └── UseCaseResultTest.java
```

### 3.3 Estructura Detallada - Gateway Service

```
gateway-service/
│
├── build.gradle                     # Configuración del módulo
│   ├── plugins: spring-boot, java
│   ├── dependencies:
│   │   ├── spring-boot-starter-web
│   │   ├── springdoc-openapi
│   │   ├── spring-boot-starter-security
│   │   └── testImplementation: mockito
│   └── bootJar: gateway-service-0.1.0.jar
│
├── src/
│   ├── main/
│   │   ├── java/com/company/vacations/gateway/
│   │   │   │
│   │   │   ├── Application.java      # ◄── PUNTO DE ENTRADA
│   │   │   │   └── @SpringBootApplication
│   │   │   │
│   │   │   ├── SecurityConfig.java   # ◄── SEGURIDAD
│   │   │   │   ├── @Configuration
│   │   │   │   ├── Basic Auth
│   │   │   │   └── Roles: USER, SUPERVISOR
│   │   │   │
│   │   │   ├── VacationRequestController.java  # ◄── CONTROLADOR REST
│   │   │   │   ├── @RestController
│   │   │   │   ├── @RequestMapping("/vacations")
│   │   │   │   ├── Inyecta PlatformService
│   │   │   │   └── Endpoints:
│   │   │   │       ├── POST /vacations
│   │   │   │       ├── GET /vacations
│   │   │   │       ├── GET /vacations/history
│   │   │   │       ├── GET /vacations/stats/area/{area}
│   │   │   │       ├── GET /vacations/stats/employee/{id}
│   │   │   │       ├── GET /vacations/simulate
│   │   │   │       └── GET /vacations/metrics
│   │   │   │
│   │   │   └── 📂 dto/                # ◄── DTOs (Data Transfer Objects)
│   │   │       │                       # Adaptan datos entre capas
│   │   │       │
│   │   │       ├── VacationHistoryDTO.java
│   │   │       │   └── Campos en formato String
│   │   │       │
│   │   │       ├── AreaStatsDTO.java
│   │   │       │   └── Estadísticas por área
│   │   │       │
│   │   │       ├── EmployeeStatsDTO.java
│   │   │       │   └── Estadísticas por empleado
│   │   │       │
│   │   │       ├── SimulationResultDTO.java
│   │   │       │   └── Resultado de simulación
│   │   │       │
│   │   │       └── MetricsDTO.java
│   │   │           └── Métricas del sistema
│   │   │
│   │   └── resources/
│   │       └── application.properties
│   │           ├── server.port=8080
│   │           ├── security.enabled=true
│   │           └── logging.config
│   │
│   └── test/
│       └── java/com/company/vacations/gateway/
│           ├── VacationRequestControllerTest.java
│           ├── VacationRequestControllerTestWithMock.java
│           ├── VacationHistoryDTOTest.java
│           ├── AreaStatsDTOTest.java
│           ├── EmployeeStatsDTOTest.java
│           ├── SimulationResultDTOTest.java
│           ├── MetricsDTOTest.java
│           └── GatewayIntegrationTest.java
```

---

## 4. CAPAS DE LA ARQUITECTURA

### 4.1 Capa de Dominio (Domain Layer)

**Ubicación**: `agent-platform/src/main/java/com/company/vacations/domain/`

```
┌────────────────────���────────────────────────────────────────────┐
│                        DOMAIN LAYER                              │
│                                                                 │
│  CARACTERÍSTICAS:                                               │
│  • Sin dependencias de frameworks                               │
│  • POJOs simples con estado inmutable                          │
│  • Representan conceptos del negocio                           │
│  • Testables sin mocks                                          │
│                                                                 │
│  ENTIDADES:                                                     │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │ Vacation    │  │ Vacation    │  │ Simulation  │             │
│  │ Request     │  │ Log         │  │ Record      │             │
│  └─────────────┘  └────────��────┘  └─────────────┘             │
│                                                                 │
│  ┌─────────────┐                                                │
│  │ Metrics     │                                                │
│  │ Snapshot    │                                                │
│  └─────────────┘                                                │
└─────────────────────────────────────────────────────────────────┘
```

**Propósito**: Representar las reglas de negocio puras, sin dependencias tecnológicas.

### 4.2 Capa de Casos de Uso (Use Cases Layer)

**Ubicación**: `agent-platform/src/main/java/com/company/vacations/usecases/`

```
┌─────────────────────────────────────────────────────────────────┐
│                       USE CASES LAYER                            │
│                                                                 │
│  CARACTERÍSTICAS:                                               │
│  • Orquestan la lógica entre dominio y plataforma               │
│  • No contienen lógica de negocio directamente                   │
│  • Traducen entre formatos de diferentes capas                  │
│  • Implementan el patrón Service Layer                          │
│                                                                 │
│  COMPONENTES:                                                   │
│  ┌─────────────────┐  ┌─────────────────────────────────────┐  │
│  │ PlatformService │  │         PlatformServiceImpl          │  │
│  │ (Interface)     │──►│         (POJO Implementation)        │  │
│  └─────────────────┘  └─────────────────────────────────────┘  │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │                      UseCaseResult                          ││
│  │         Factory para resultados de operaciones               ││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

**Propósito**: Mediar entre el gateway (presentación) y el motor de plataforma (infraestructura).

### 4.3 Capa de Plataforma (Platform Layer)

**Ubicación**: `agent-platform/src/main/java/com/company/vacations/platform/`

```
┌───────────────────────────────────────────────────────────────��─┐
│                      PLATFORM LAYER                              │
│                                                                 │
│  CARACTERÍSTICAS:                                               │
│  • Implementa la lógica de agentes                              │
│  • Gestiona estado en memoria                                   │
│  • Aplica reglas de cobertura                                   │
│  • Genera alternativas automáticas                             │
│                                                                 │
│  MOTOR:                                                         │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │                    PLATFORM ENGINE                          ││
│  │                     (Singleton)                              ││
│  │                                                              ││
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  ││
│  │  │  Calendar   │  │   Rules    │  │     Alternative     │  ││
│  │  │  Manager    │  │   Engine   │  │      Finder        │  ││
│  │  └─────────────┘  └─────────────┘  └─────────────────────┘  ││
│  │                                                              ││
│  │  ┌─────────────────────────────────────────────────────────┐││
│  │  │                    Metrics Collector                    │││
│  │  └─────────────────────────────────────────────────────────┘││
│  └─────────────────────────────────────────────────────────────┘│
└──────────��──────────────────────────────────────────────────────┘
```

**Propósito**: Encapsular la lógica técnica de los "agentes" que gestionan las solicitudes.

### 4.4 Capa de Gateway (Gateway Layer)

**Ubicación**: `gateway-service/src/main/java/com/company/vacations/gateway/`

```
┌─────────────────────────────────────────────────────────────────┐
│                       GATEWAY LAYER                              │
│                                                                 │
│  CARACTERÍSTICAS:                                               │
│  • Expone la funcionalidad como REST API                        │
│  • Maneja protocolos HTTP                                       │
│  • Transforma DTOs entre request/response                      │
│  • Gestiona autenticación                                       │
│                                                                 │
│  COMPONENTES:                                                   │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │   Controller    │  │    Security     │  │      DTOs      │  │
│  │   (REST API)     │  │    (Auth)       │  │  (Transform)   │  │
│  └────────┬────────┘  └─────────────────┘  └─────────────────┘  │
│           │                                                         │
│           ▼                                                         │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │                    Platform Service                          ││
│  │                    (Boundary)                                ││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

**Propósito**: Ser el punto de entrada al sistema, adaptando el mundo externo a la lógica de negocio.

---

## 5. COMPONENTES PRINCIPALES

### 5.1 PlatformEngine

```java
public class PlatformEngine {
    // PATRÓN: Singleton
    private static final PlatformEngine INSTANCE = new PlatformEngine();
    public static PlatformEngine getInstance() { return INSTANCE; }

    // ESTADO:
    private final Map<String, Map<LocalDate, Integer>> calendar;      // Área -> Fecha -> Conteo
    private final Map<String, Integer> areaMinStaff;                  // Área -> Mínimo
    private final List<VacationRequest> acceptedVacations;           // Sol. aceptadas
    private final List<VacationLog> history;                          // Historial completo
    private final Metrics metrics;                                    // Métricas

    // MÉTODOS PRINCIPALES:
    public synchronized Result handleVacationRequest(VacationRequest req) { ... }
    public List<VacationLog> getHistory() { ... }
    public MetricsSnapshot getMetrics() { ... }
    public List<SimulationRecord> simulate(int i, List<String> a, int e) { ... }
}
```

### 5.2 PlatformServiceImpl

```java
public class PlatformServiceImpl implements PlatformService {
    // DEPENDENCIA: Delega al motor de plataforma
    private final PlatformEngine engine = PlatformEngine.getInstance();

    // TRADUCCIÓN: Domínio ↔ Plataforma
    public UseCaseResult handleVacationRequest(VacationRequest req) {
        // 1. Mapear de dominio a plataforma
        platform.VacationRequest platformReq = new platform.VacationRequest(...);

        // 2. Delegar al motor
        Result res = engine.handleVacationRequest(platformReq);

        // 3. Mapear resultado a caso de uso
        if (res.isApproved()) return UseCaseResult.approved(res.getMessage());
        // ...
    }
}
```

### 5.3 VacationRequestController

```java
@RestController
@RequestMapping("/vacations")
public class VacationRequestController {
    // DEPENDENCIA: Inyección del boundary
    private final PlatformService platformService;

    @PostMapping
    public String submitVacation(@RequestBody VacationRequestDTO dto) {
        // 1. Mapear DTO a dominio
        VacationRequest req = new VacationRequest(...);

        // 2. Delegar al caso de uso
        UseCaseResult res = platformService.handleVacationRequest(req);

        // 3. Retornar respuesta
        return res.getMessage();
    }
}
```

---

## 6. FLUJO DE DATOS

### 6.1 Flujo Completo de una Solicitud

```
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│  Cliente │────►│Controller│────►│    DTO   │────►│PlatformSvc│────►│PlatformSvc│────►│ Platform │
│  (POST)  │     │         │     │  (Parse) │     │  Impl     │     │ (Domain)  │     │ Engine   │
└──────────┘     └──────────┘     └──────────┘     └───���──────┘     └──────────┘     └────┬─────┘
                                                                                          │
                                                                                          ▼
┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│  Cliente │◄────│Controller│◄────│  DTO     │◄────│UseCase   │◄────│PlatformSvc│◄────│ Platform │
│  (Resp)  │     │         │     │(Response)│     │ Result   │     │ (Domain)  │     │ Engine   │
└──────────┘     └──────────┘     └──────────┘     └──────────┘     └──────────┘     └──────────┘
```

### 6.2 Traducción de Datos entre Capas

```
┌─────────────────────────��───────────────────────────────────────────────┐
│                    TRADUCCIÓN DE DATOS                                  │
└─────────────────────────────────────────────────────────────────────────┘

CLIENTE (JSON)
    │
    │ { "employeeId": "E001", "area": "soporte",
    │   "startDate": "2026-05-10", "endDate": "2026-05-12" }
    ▼
GATEWAY (DTO)
    │
    │ VacationRequestDTO: employeeId="E001", area="soporte", ...
    ▼
DOMAIN (Entity)
    │
    │ VacationRequest: employeeId="E001", area="soporte",
    │                   startDate=LocalDate(2026,5,10), endDate=LocalDate(2026,5,12)
    ▼
PLATFORM (Engine DTO)
    │
    │ platform.VacationRequest: employeeId="E001", area="soporte", ...
    ▼
PLATFORM ENGINE (Lógica)
    │
    │ Result: approved=true, message="Vacation approved as requested"
    ▼
USE CASE RESULT
    │
    │ UseCaseResult: approved=true, message="..."
    ▼
RESPONSE AL CLIENTE
    │
    │ "Vacation approved as requested"
    ▼
```

---

## 7. DECISIONES TÉCNICAS

### 7.1 Selección de Tecnologías

| Tecnología | Decisión | Justificación |
|------------|----------|----------------|
| **Java 17** | ✅ Elegida | LTS, records, pattern matching, sealed classes |
| **Spring Boot 3.0** | ✅ Elegida | Productividad, ecosistema maduro |
| **Gradle** | ✅ Elegido | Multi-módulo nativo, flexibilidad |
| **JUnit 5** | ✅ Elegido | Estándar moderno para Java |
| **Mockito** | ✅ Elegido | Mocking flexible y expresivo |
| **SpringDoc OpenAPI** | ✅ Elegido | Documentación automática |

### 7.2 ¿Por qué no otras tecnologías?

| Tecnología Alternativa | Razón de Descartar |
|------------------------|---------------------|
| **Kotlin** | Curva de aprendizaje para el equipo |
| **Micronaut/Quarkus** | Sobrecarga para demo/prototipo |
| **Maven** | Gradle tiene mejor soporte multi-módulo |
| **Spring Data JPA** | Aún no se necesita persistencia |
| **GraphQL** | API REST es suficiente para el alcance |

### 7.3 Estado en Memoria vs Persistencia

| Aspecto | Estado Actual | Futuro (Producción) |
|--------|--------------|---------------------|
| **Almacenamiento** | Memoria (HashMap, ArrayList) | PostgreSQL |
| **Transacciones** | No aplica | Sí (ACID) |
| **Escalabilidad** | Una instancia | Múltiples instancias |
| **Reinicio** | Datos se pierden | Datos persisten |
| **Complejidad** | Mínima | Media |

**Decisión actual**: Estado en memoria para simplicidad y velocidad de desarrollo.

### 7.4 ¿Por qué PlatformServiceImpl es un POJO?

```
┌─────────────────────────────────────────────────────────────────┐
│              ¿POR QUÉ NO USAR @Service?                          │
└─────────────────────────────────────────────────────────────────┘

     ┌──────────────────────────────────────────────────────────┐
     │  CON @Service (Spring DI)                                  │
     │  ┌─────────────────────────────────────────────────────┐   │
     │  │  @Service                                           │   │
     │  │  public class PlatformServiceImpl {                 │   │
     │  │      @Autowired PlatformEngine engine;               │   │
     │  │  }                                                  │   │
     │  └─────────────────────────────────────────────────────┘   │
     │  Problema: Acoplamiento con Spring                        │
     │  Problema: Difícil de probar sin Spring Test context      │
     └──────────────────────────────────────────────────────────┘
                                  │
                                  ▼
     ┌──────────────────────────────────────────────────────────┐
     │  SIN @Service (POJO)                                      │
     │  ┌─────────────────────────────────────────────────────┐   │
     │  │  public class PlatformServiceImpl                  │   │
     │  │      implements PlatformService {                  │   │
     │  │      private final PlatformEngine engine =          │   │
     │  │          PlatformEngine.getInstance();              │   │
     │  │  }                                                  │   │
     │  └─────────────────────────────────────────────────────┘   │
     │  Beneficio: Testable sin contexto Spring                   │
     │  Beneficio: Arquitectura más limpia                        │
     │  Beneficio: Listo para migración a otros frameworks        │
     └──────────────────────────────────────────────────────────┘
```

---

## 8. PATRONES UTILIZADOS

### 8.1 Patrones por Capa

| Capa | Patrón | Aplicación |
|------|--------|------------|
| **Domain** | Entity | VacationRequest, VacationLog |
| **Domain** | Value Object | MetricsSnapshot (inmutable) |
| **Use Cases** | Service Layer | PlatformServiceImpl |
| **Platform** | Singleton | PlatformEngine |
| **Platform** | Factory | Result.approved(), Result.rejected() |
| **Gateway** | DTO | VacationHistoryDTO, MetricsDTO |
| **Gateway** | Controller | VacationRequestController |
| **Gateway** | Strategy | SecurityConfig |

### 8.2 Diagrama de Patrones

```
┌─────────────────────────────────────────────────────────────────┐
│                    PATTERNS IMPLEMENTED                          │
└─────────────────────────────────────────────────────────────────┘

     ┌─────────────────────────────────────────────────────────┐
     │  SINGLETON (PlatformEngine)                              │
     │  ┌─────────────────────────────────────────────────────┐  │
     │  │  private static final INSTANCE = new Engine();      │  │
     │  │  public static getInstance() { return INSTANCE; }    │  │
     │  └─────────────────────────────────────────────────────┘  │
     └─────────────────────────────────────────────────────────┘
                                  │
                                  ▼
     ┌─────────────────────────────────────────────────────────┐
     │  SERVICE LAYER (PlatformServiceImpl)                    │
     │  ┌─────────────────────────────────────────────────────┐  │
     │  │  • Orquesta lógica                                   │  │
     │  │  • Traduce entre capas                              │  │
     │  │  • Delega a componentes                              │  │
     │  └─────────────────────────────────────────────────────┘  │
     └─────────────────────────────────────────────────────────┘
                                  │
                                  ▼
     ┌─────────────────────────────────────────────────────────��
     │  FACTORY METHOD (UseCaseResult, Result)                   │
     │  ┌─────────────────────────────────────────────────────┐  │
     │  │  UseCaseResult.approved(message)                   │  │
     │  │  UseCaseResult.rejected(message)                   │  │
     │  │  UseCaseResult.conflict(message)                   │  │
     │  └─────────────────────────────────────────────────────┘  │
     └─────────────────────────────────────────────────────────┘
                                  │
                                  ▼
     ┌─────────────────────────────────────────────────────────┐
     │  DATA TRANSFER OBJECT (DTOs)                              │
     │  ┌─────────────────────────────────────────────────────┐  │
     │  │  •VacationHistoryDTO                               │  │
     │  │  •MetricsDTO                                        │  │
     │  │  •AreaStatsDTO                                      │  │
     │  └─────────────────────────────────────────────────────┘  │
     └─────────────────────────────────────────────────────────┘
```

---

## 9. DEPENDENCIAS ENTRE MÓDULOS

### 9.1 Mapa de Dependencias

```
┌─────────────────────────────────────────────────────────────────┐
│                    GATEWAY SERVICE                               │
│                                                                 │
│  dependencies:                                                   │
│  ├── spring-boot-starter-web                                    │
│  ├── spring-boot-starter-security                               │
│  ├── springdoc-openapi-starter-webmvc-ui                         │
│  ├── project(:agent-platform) ◄─────────────┐                  │
│  └── testImplementation: mockito                   │             │
│                                                │             │
│                                                ▼             │
│  ┌───────────────────────────────────────────────────────┐    │
│  │                   AGENT PLATFORM                       │    │
│  │                                                        │    │
│  │  No dependencies (pure Java)                           │    │
│  │                                                        │    │
│  │  classes used by gateway:                              │    │
│  │  ├── PlatformService (interface)                      │    │
│  │  ├── PlatformServiceImpl (POJO)                       │    │
│  │  ├── UseCaseResult                                      │    │
│  │  ├── VacationRequest (domain)                           │    │
│  │  ├── VacationLog (domain)                               │    │
│  │  ├── SimulationRecord (domain)                          │    │
│  │  └── MetricsSnapshot (domain)                           │    │
│  │                                                        │    │
│  └───────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

### 9.2 Reglas de Dependencia

```
┌──────────────────────────────────────────────────��──────────────┐
│                     _dependency_rules.txt                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  1. Gateway puede depender de Agent Platform                     │
│     NO viceversa                                                 │
│                                                                  │
│  2. Domain no depende de nadie                                  │
│                                                                  │
│  3. Use Cases depende de Domain y Platform (abstracciones)       │
│                                                                  │
│  4. Platform (Engine) es el detalle de implementación           │
│                                                                  │
│  5. Ninguna capa debe conocer detalles de Spring                 │
│                                                                  │
│  ┌───────────────────────────────────────────────────────────┐  │
│  │  PERMITTED DEPENDENCIES:                                   │  │
│  │                                                            │  │
│  │  Gateway ──────► Agent Platform                            │  │
│  │     │                                                      │  │
│  │     └──► PlatformService (interface)                      │  │
│  │     └──► UseCaseResult                                     │  │
│  │     └──► Domain entities                                   │  │
│  │                                                            │  │
│  │  Use Cases ─────► Domain                                    │  │
│  │     └──► Platform (abstraction)                           │  │
│  │                                                            │  │
│  │  Platform ─────► Domain (used by)                         │  │
│  │                                                            │  │
│  └───────────────────────────────────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## RESUMEN EJECUTIVO

### Arquitectura en una Imagen

```
┌─────────────────────────────────────────────────────────────────┐
│                        PROYECTO COMPLETO                        │
└─────────────────────────────────────────────────────────────────┘

    ┌─────────────────────────────────────────────────────────┐
    │                   GATEWAY SERVICE                         │
    │           (Spring Boot - Puerto 8080)                    │
    │                                                          │
    │   ┌────────────┐  ┌────────────┐  ┌────────────────┐     │
    │   │Controller │  │ Security   │  │      DTOs      │     │
    │   └─────┬──────┘  └────────────┘  └────────────────┘     │
    └─────────┼─────────────────────────────────────────────────┘
              │
              │ Clean Architecture Boundary
              │
    ┌─────────┴─────────────────────────────────────────────────┐
    │                      AGENT PLATFORM                        │
    │                     (Pure Java)                            │
    │                                                          │
    │   ┌─────────────────┐        ┌────────────────────────┐   │
    │   │    USE CASES   │◄──────►│       DOMAIN           │   │
    │   │  PlatformSvc   │        │  VacationRequest      │   │
    │   │  PlatformSvcImpl│        │  VacationLog           │   │
    │   │  UseCaseResult  │        │  SimulationRecord     │   │
    │   └────────┬────────┘        │  MetricsSnapshot       │   │
    │            │                 └────────────────────────┘   │
    │            │                                             │
    │   ┌────────┴────────┐                                   │
    │   │   PLATFORM      │                                   │
    │   │   Engine        │                                   │
    │   │   (Singleton)   │                                   │
    │   └─────────────────┘                                   │
    └─────────────────────────────────────────────────────────┘
```

### Beneficios de esta Arquitectura

| Beneficio | Descripción |
|-----------|-------------|
| **Testabilidad** | Cada capa se prueba de forma independiente |
| **Mantenibilidad** | Cambios aislados por capa |
| **Escalabilidad** | Listo para migrar a JADE |
| **Claridad** | Estructura predecible y documentada |
| **Flexibilidad** | Easy de cambiar implementaciones |

---

**Versión del Documento**: 1.0  
**Última Actualización**: 24 de abril de 2026  
**Autores**: Equipo de Desarrollo - Nisum