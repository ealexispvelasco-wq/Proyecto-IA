# GUÍA DE ESTUDIO: Plataforma Multi-Agente para Gestión de Vacaciones

## Documento de Contexto y Aprendizaje

---

## Tabla de Contenidos

1. [Visión General del Proyecto](#1-visión-general-del-proyecto)
2. [Arquitectura del Sistema](#2-arquitectura-del-sistema)
3. [Componentes Principales](#3-componentes-principales)
4. [Flujo de Datos](#4-flujo-de-datos)
5. [Casos de Uso](#5-casos-de-uso)
6. [Decisiones Técnicas](#6-decisiones-técnicas)
7. [Modelo de Dominio](#7-modelo-de-dominio)
8. [API y Endpoints](#8-api-y-endpoints)
9. [Pruebas y Validación](#9-pruebas-y-validación)
10. [Aspectos de Seguridad](#10-aspectos-de-seguridad)
11. [Roadmap y Próximos Pasos](#11-roadmap-y-próximos-pasos)
12. [Glosario](#12-glosario)

---

## 1. Visión General del Proyecto

### 1.1 ¿Qué es?

La **Plataforma Multi-Agente para Gestión de Vacaciones** es un sistema de software que simula la gestión automatizada de solicitudes de vacaciones en una organización. Utiliza un enfoque de arquitectura multi-agente para coordinar decisiones sobre approvals, conflictos y alternativas deScheduling.

### 1.2 Objetivos

| Objetivo | Descripción |
|----------|-------------|
| **Automatización** | Reducir la intervención manual en la aprobación de vacaciones |
| **Cobertura** | Mantener niveles mínimos de personal por área |
| **Transparencia** | Proveer historial y métricas detalladas |
| **Escalabilidad** | Preparar arquitectura para migración a JADE |
| **Simulación** | Permitir pruebas de escenarios sin afectar operaciones reales |

### 1.3 Problema que Resuelve

Las organizaciones enfrentan desafíos al gestionar vacaciones:
- Verificar disponibilidad de personal por área
- Evitar conflictos de cobertura
- Proponer alternativas automáticas
- Mantener visibilidad de métricas y tendencias

---

## 2. Arquitectura del Sistema

### 2.1 Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           CLIENTE EXTERNO                               │
│                    (Swagger UI / Postman / curl)                        │
└─────────────────────────────┬───────────────────────────────────────────┘
                              │
                              │ HTTP + Basic Auth
                              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                           GATEWAY SERVICE                                │
│                         (Spring Boot 3.0.0)                              │
│  ┌─────────────────────────────────────────────────────────────────┐     │
│  │                   VacationRequestController                       │     │
│  │  - POST /vacations         (Crear solicitud)                    │     │
│  │  - GET /vacations/history  (Historial)                          │     │
│  │  - GET /vacations/stats/*  (Estadísticas)                       │     │
│  │  - GET /vacations/simulate (Simulación)                        │     │
│  │  - GET /vacations/metrics  (Métricas)                           │     │
│  └─────────────────────────────────────────────────────────────────┘     │
│  ┌─────────────────────────────────────────────────────────────────┐     │
│  │                        SecurityConfig                           │     │
│  │  - HTTP Basic Authentication                                    │     │
│  │  - Roles: USER, SUPERVISOR                                      │     │
│  └─────────────────────────────────────────────────────────────────┘     │
└─────────────────────────────┬───────────────────────────────────────────┘
                              │
                              │ Clean Architecture Boundary
                              ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                       AGENT PLATFORM                                     │
│  ┌──────────────────────┐        ┌──────────────────────────────────┐    │
│  │    USE CASES         │        │         DOMAIN                    │    │
│  │  PlatformService     │◄──────►│  - VacationRequest               │    │
│  │  PlatformServiceImpl │        │  - VacationLog                   │    │
│  │  UseCaseResult       │        │  - SimulationRecord              │    │
│  └──────────────────────┘        │  - MetricsSnapshot               │    │
│                                  └──────────────────────────────────┘    │
│  ┌──────────────────────────────────────────────────────────────────┐    │
│  │                     PLATFORM ENGINE                              │    │
│  │  - Singleton para estado persistente                             │    │
│  │  - Lógica de negocio y simulación                                │    │
│  │  - Reglas de cobertura por área                                  │    │
│  │  - Generación de alternativas                                    │    │
│  └──────────────────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Patrón Arquitectónico

**Clean Architecture (Arquitectura Limpia)** con las siguientes capas:

| Capa | Responsabilidad | Ejemplo |
|------|----------------|---------|
| **Domain** | Entidades de negocio puras | VacationRequest, VacationLog |
| **Use Cases** | Lógica de aplicación | PlatformServiceImpl |
| **Gateway** | Adaptadores de entrada | Controllers REST |
| **Platform** | Infraestructura técnica | PlatformEngine |

### 2.3 Principios Aplicados

- **Separación de Concerns**: Cada capa tiene responsabilidad clara
- **Inversión de Dependencias**: Módulos de alto nivel no dependen de bajo nivel
- **Single Responsibility**: Cada clase tiene una razón para cambiar
- **Testabilidad**: Capas aisladas facilitan pruebas unitarias

---

## 3. Componentes Principales

### 3.1 Gateway Service

**Ubicación**: `gateway-service/src/main/java/com/company/vacations/gateway/`

| Componente | Propósito |
|------------|-----------|
| `Application.java` | Punto de entrada Spring Boot |
| `VacationRequestController.java` | Controlador REST principal |
| `SecurityConfig.java` | Configuración de autenticación |
| `VacationHistoryDTO.java` | DTO para respuestas de historial |
| `AreaStatsDTO.java` | DTO para estadísticas por área |
| `MetricsDTO.java` | DTO para métricas del sistema |

### 3.2 Agent Platform

**Ubicación**: `agent-platform/src/main/java/com/company/vacations/`

```
agent-platform/
├── domain/                    # Entidades de negocio
│   ├── VacationRequest.java
│   ├── VacationLog.java
│   ├── SimulationRecord.java
│   └── MetricsSnapshot.java
├── platform/                  # Motor de plataforma
│   ├── PlatformEngine.java
│   └── VacationRequest.java  # DTO del motor
└── usecases/                  # Casos de uso
    ├── PlatformService.java
    ├── PlatformServiceImpl.java
    └── UseCaseResult.java
```

### 3.3 PlatformEngine

El `PlatformEngine` es el componente central que:

1. **Gestiona Estado**: Mantiene calendario en memoria y historial de solicitudes
2. **Aplica Reglas de Negocio**: Verifica cobertura mínima por área
3. **Genera Alternativas**: Busca fechas alternativas cuando hay conflictos
4. **Recolecta Métricas**: Registra tiempos de procesamiento y resultados

---

## 4. Flujo de Datos

### 4.1 Flujo de Creación de Solicitud

```
1. Cliente                    2. Controller              3. PlatformService
┌───────────────┐            ┌───────────────┐        ┌───────────────┐
│ POST /vacations│            │ submitVacation│        │handleVacation │
│ {employeeId,   │───────────►│ @RequestBody  │───────►│Request        │
│  area,         │            │ VacationDTO   │        │Domain.Vacation│
│  startDate,    │            │               │        │Request        │
│  endDate}      │            └───────────────┘        └───────┬───────┘
└───────────────┘                                              │
                                                              │
                                                              ▼
4. PlatformEngine           5. PlatformEngine        6. UseCaseResult
┌───────────────┐            ┌───────────────┐        ┌───────────────┐
│ handleVacation│            │ isAreaAvailable│       │approved()     │
│ Request       │◄───────────│ passesCoverage │◄──────│rejected()     │
│               │            │ Rules         │        │conflict()     │
└───────┬───────┘            └───────────────┘        └───────────────┘
        │
        ▼
┌───────────────┐
│ VacationLog   │
│ History.add() │
│ Metrics.update│
└───────────────┘
```

### 4.2 Tipos de Decisiones del Motor

| Tipo de Resultado | Condición | Mensaje Típico |
|-------------------|-----------|----------------|
| **APPROVED** | Fechas válidas y cobertura OK | "Vacation approved as requested" |
| **APPROVED-ALT** | Fechas originales no disponibles | "Vacation approved with alternative dates: ..." |
| **REJECTED** | Fechas inválidas o sin alternativas | "End date must be after start date" |
| **CONFLICT** | Reglas de cobertura violadas | "Coverage rules violated for requested dates" |

---

## 5. Casos de Uso

### 5.1 UC01: Crear Solicitud de Vacaciones

```
Actor: Empleado
Precondiciones: Ninguna
Flujo Básico:
  1. Empleado envía POST /vacations con datos
  2. Sistema valida formato de fechas
  3. Sistema verifica disponibilidad de área
  4. Sistema aplica reglas de cobertura
  5. Sistema aprueba, rechaza o propone alternativa
  6. Sistema registra en historial
  7. Sistema actualiza métricas
Postcondiciones:
  - Solicitud procesada
  - Historial actualizado
  - Métricas actualizadas
```

### 5.2 UC02: Consultar Historial

```
Actor: Empleado, Supervisor
Precondiciones: Al menos una solicitud procesada
Flujo Básico:
  1. Actor solicita GET /vacations/history
  2. Sistema devuelve lista de solicitudes
  3. Opcionalmente filtra por empleado, área, estado
Postcondiciones:
  - Lista de solicitudes devuelta
```

### 5.3 UC03: Ver Estadísticas

```
Actor: Supervisor, Gerencia
Precondiciones: Al menos una solicitud procesada
Flujo Básico:
  1. Actor solicita GET /vacations/stats/area/{area}
  2. Sistema cuenta solicitudes por estado
  3. Sistema devuelve estadísticas
Postcondiciones:
  - Estadísticas por área devueltas
```

### 5.4 UC04: Simular Escenarios

```
Actor: Supervisor, Planificador
Precondiciones: Ninguna
Flujo Básico:
  1. Actor especifica parámetros de simulación
  2. Sistema ejecuta N simulaciones
  3. Sistema devuelve registros simulados
  4. Sistema actualiza métricas globales
Postcondiciones:
  - Registros simulados devueltos
  - Métricas actualizadas
```

---

## 6. Decisiones Técnicas

### 6.1 Selección de Tecnologías

| Tecnología | Justificación |
|------------|---------------|
| **Java 17** | LTS, features modernos, estabilidad |
| **Spring Boot 3.0** | Ecosistema maduro, productividad |
| **Gradle** | Build tool flexible, multi-módulo nativo |
| **JUnit 5** | Estándar para pruebas en Java |
| **Mockito** | Framework de mocking flexible |
| **SpringDoc OpenAPI** | Documentación automática de API |

### 6.2 Arquitectura de Módulos

```
vacations-platform (root)
├── agent-platform/        # Núcleo de negocio
│   ├── domain/          # Entidades puras
│   ├── platform/        # Motor de plataforma
│   └── usecases/        # Casos de uso
└── gateway-service/     # Capa de API
    └── controller/      # Endpoints REST
```

**Razón**: Separación clara entre lógica de negocio (agent-platform) y adaptadores de entrada (gateway-service).

### 6.3 Estado en Memoria vs Persistencia

**Decisión**: Estado en memoria (PlatformEngine es Singleton)

| Ventajas | Desventajas |
|----------|-------------|
| Simplicidad | No sobrevive a reinicios |
| Performance | No escalable horizontalmente |
| Ideal para demos | Sin persistencia de datos |

**Para Producción**: Requiere PostgreSQL o similar.

### 6.4 Por qué PlatformServiceImpl es un POJO

- **Sin Spring annotations**: No hay `@Service` ni `@Component`
- **Instanciación manual**: Gateway crea la instancia directamente
- **Razón**: Mantener límites de arquitectura limpia entre módulos

---

## 7. Modelo de Dominio

### 7.1 Diagrama de Entidades

```mermaid
classDiagram
    class VacationRequest {
        +String employeeId
        +String area
        +LocalDate startDate
        +LocalDate endDate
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

    VacationRequest --> VacationLog : genera
    VacationRequest --> SimulationRecord : simulado
```

### 7.2 Estados de Solicitud

```mermaid
stateDiagram-v2
    [*] --> Nueva
    Nueva --> Validando: Recibir
    Validando --> Rechazada: Fechas inválidas
    Validando --> VerificandoCobertura: OK
    VerificandoCobertura --> Rechazada: Sin cobertura
    VerificandoCobertura --> BuscandoAlternativa: No disponible
    BuscandoAlternativa --> AprobadaAlternativa: Encontrada
    BuscandoAlternativa --> Rechazada: No encontrada
    VerificandoCobertura --> Aprobada: Disponible
    Aprobada --> [*]
    AprobadaAlternativa --> [*]
    Rechazada --> [*]
```

### 7.3 Reglas de Cobertura

| Área | Mínimo Personal |
|------|-----------------|
| soporte | 2 |
| ventas | 1 |

---

## 8. API y Endpoints

### 8.1 Endpoints Disponibles

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `POST` | `/vacations` | Crear solicitud |
| `GET` | `/vacations` | Info de API |
| `GET` | `/vacations/history` | Historial completo |
| `GET` | `/vacations/history?employeeId=X` | Filtrar por empleado |
| `GET` | `/vacations/history?area=X` | Filtrar por área |
| `GET` | `/vacations/history?status=X` | Filtrar por estado |
| `GET` | `/vacations/stats/area/{area}` | Estadísticas por área |
| `GET` | `/vacations/stats/employee/{id}` | Estadísticas por empleado |
| `GET` | `/vacations/simulate` | Ejecutar simulación |
| `GET` | `/vacations/metrics` | Métricas del sistema |

### 8.2 Formato de Solicitud

```json
POST /vacations
{
  "employeeId": "E001",
  "area": "soporte",
  "startDate": "2026-05-10",
  "endDate": "2026-05-12"
}
```

### 8.3 Formato de Respuesta de Historial

```json
[
  {
    "employeeId": "E001",
    "area": "soporte",
    "startDate": "2026-05-10",
    "endDate": "2026-05-12",
    "status": "APPROVED",
    "timestamp": 1716400000000
  }
]
```

### 8.4 Formato de Métricas

```json
{
  "totalRequests": 100,
  "approved": 85,
  "rejected": 10,
  "conflicts": 5,
  "averageProcessingMs": 0.5,
  "percentile50Ms": 0.4,
  "percentile90Ms": 0.8,
  "percentile95Ms": 1.0
}
```

---

## 9. Pruebas y Validación

### 9.1 Estrategia de Pruebas

```
┌───��─────────────────────────────────────────┐
│              PIRÁMIDE DE PRUEBAS             │
└─────────────────────────────────────────────┘
                    ▲
                   /█\
                  /███\
                 /█████\
                /███████\
               /█████████\
              /███████████\
             /█████████████\
            /███████████████\
           └─────────────────┘
        Unit     Integration    E2E
        Tests      Tests       Tests
```

### 9.2 Archivos de Pruebas

| Módulo | Archivo | Cobertura |
|--------|---------|-----------|
| Domain | `VacationRequestTest.java` | Constructor, getters |
| Domain | `VacationLogTest.java` | Constructor, campos |
| Domain | `SimulationRecordTest.java` | Constructor, campos |
| Domain | `MetricsSnapshotTest.java` | Constructor, campos |
| Platform | `PlatformEngineTest.java` | Motor, simulaciones |
| Use Cases | `UseCaseResultTest.java` | Factory methods |
| Use Cases | `PlatformServiceImplTest.java` | Lógica de negocio |
| Gateway | `VacationRequestControllerTest.java` | Controlador |
| Gateway | `VacationRequestControllerTestWithMock.java` | Mocks |

### 9.3 Ejecución de Pruebas

```bash
# Todas las pruebas
.\gradlew.bat test

# Solo agent-platform
.\gradlew.bat :agent-platform:test

# Solo gateway-service
.\gradlew.bat :gateway-service:test
```

---

## 10. Aspectos de Seguridad

### 10.1 Autenticación

- **Tipo**: HTTP Basic Authentication
- **Usuario Demo**: `employee`
- **Contraseña Demo**: `password`

### 10.2 Configuración de Seguridad

```java
@Configuration
public class SecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) {
        http.csrf().disable()
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/swagger-ui/**", "/v3/api-docs/**").permitAll()
                .requestMatchers("/vacations/**").authenticated()
            )
            .httpBasic();
        return http.build();
    }
}
```

### 10.3 Consideraciones para Producción

| Aspecto | Actual | Producción |
|---------|--------|-------------|
| Autenticación | Basic Auth | JWT/OAuth2 |
| Contraseñas | Demo | Hash seguro |
| HTTPS | No | Requerido |
| Rate Limiting | No | Implementar |

---

## 11. Roadmap y Próximos Pasos

### 11.1 Estado Actual

| Funcionalidad | Estado |
|---------------|--------|
| Creación de solicitudes | ✅ Completo |
| Historial y filtros | ✅ Completo |
| Estadísticas | ✅ Completo |
| Simulación | ✅ Completo |
| Métricas | ✅ Completo |
| Pruebas unitarias | ✅ Completo |
| Documentación | ✅ Completo |

### 11.2 Próximos Pasos

| Prioridad | Funcionalidad | Descripción |
|-----------|---------------|-------------|
| Alta | Persistencia | PostgreSQL para historial y métricas |
| Alta | Migración JADE | Implementación con framework JADE |
| Media | JWT Auth | Autenticación moderna |
| Media | CI/CD | Pipeline de integración continua |
| Baja | Frontend | Interfaz web con Angular/React |
| Baja | Docker | Contenedores para despliegue |

---

## 12. Glosario

| Término | Definición |
|---------|------------|
| **Agent** | Software que actúa de forma autónoma para lograr objetivos |
| **Clean Architecture** | Patrón arquitectónico con capas independentes |
| **DTO** | Data Transfer Object - objeto para transferir datos entre capas |
| **Gateway** | Punto de entrada a un sistema o servicio |
| **JADE** | Java Agent DEvelopment Framework |
| **Platform Engine** | Motor que coordina agentes y lógica de negocio |
| **POJO** | Plain Old Java Object - clase simple sin frameworks |
| **Singleton** | Patrón de diseño con una sola instancia |
| **Use Case** | Caso de uso - descripción de una funcionalidad |
| **Webhook** | Método de comunicación automática entre sistemas |

---

## Recursos Adicionales

### Código Fuente
- Repositorio principal: `F:\Nisum\Proyecto-IA`

### Documentación
- `README.md` - Documentación general
- `docs/architecture_diagrams.md` - Diagramas de arquitectura
- `docs/test_data_guide.md` - Guía de datos de prueba
- `scripts/README_POPULATE.md` - Scripts de poblado

### Scripts de Prueba
- `scripts/populate_data.ps1` - PowerShell para Windows
- `scripts/populate_data.sh` - Bash para Linux/macOS
- `docs/postman/vacations_platform_complete.postman_collection.json` - Colección Postman

---

**Versión del Documento**: 1.0  
**Última Actualización**: 24 de abril de 2026  
**Autores**: Equipo de Desarrollo