# Guía de Datos de Prueba - Plataforma Multi-Agente

Este documento proporciona todos los datos de prueba necesarios para validar cada endpoint del proyecto.

---

## Credenciales de Acceso

| Campo | Valor |
|-------|-------|
| **Usuario** | `employee` |
| **Contraseña** | `password` |
| **Tipo Auth** | Basic Authentication |
| **Base URL** | `http://localhost:8080` |

---

## Datos de Prueba por Endpoint

### UC01 - Crear Solicitud de Vacaciones

**Endpoint:** `POST /vacations`

#### Caso 1: Aprobación Directa
```json
{
  "employeeId": "E001",
  "area": "soporte",
  "startDate": "2026-06-10",
  "endDate": "2026-06-12"
}
```
**Respuesta esperada:** `"Vacation approved as requested"`

#### Caso 2: Rechazo por Fechas Inválidas
```json
{
  "employeeId": "E002",
  "area": "soporte",
  "startDate": "2026-06-15",
  "endDate": "2026-06-10"
}
```
**Respuesta esperada:** `"End date must be after start date"`

#### Caso 3: Aprobación con Alternativa
```json
{
  "employeeId": "E003",
  "area": "soporte",
  "startDate": "2026-07-05",
  "endDate": "2026-07-07"
}
```
**Respuesta esperada:** `"Vacation approved with alternative dates: ..."` (si hay conflicto)

#### Caso 4: Área Ventas
```json
{
  "employeeId": "E004",
  "area": "ventas",
  "startDate": "2026-08-01",
  "endDate": "2026-08-03"
}
```
**Respuesta esperada:** `"Vacation approved as requested"`

#### Caso 5: Vacaciones LargAS (7 días)
```json
{
  "employeeId": "E005",
  "area": "soporte",
  "startDate": "2026-09-01",
  "endDate": "2026-09-07"
}
```
**Respuesta esperada:** `"Vacation approved as requested"`

---

### UC02 - Historial de Solicitudes

**Endpoint:** `GET /vacations/history`

#### Caso 1: Historial Completo
```
GET /vacations/history
```
**Respuesta esperada:** Array con todas las solicitudes.

#### Caso 2: Filtrar por Empleado
```
GET /vacations/history?employeeId=E001
```

#### Caso 3: Filtrar por Área
```
GET /vacations/history?area=soporte
```

#### Caso 4: Filtrar por Estado
```
GET /vacations/history?status=APPROVED
GET /vacations/history?status=REJECTED
GET /vacations/history?status=CONFLICT
```

---

### UC03 - Estadísticas

#### Caso 1: Estadísticas por Área - Soporte
```
GET /vacations/stats/area/soporte
```
**Respuesta esperada:**
```json
{
  "area": "soporte",
  "total": 5,
  "approved": 4,
  "rejected": 1,
  "conflicts": 0
}
```

#### Caso 2: Estadísticas por Área - Ventas
```
GET /vacations/stats/area/ventas
```

#### Caso 3: Estadísticas por Empleado
```
GET /vacations/stats/employee/E001
```
**Respuesta esperada:**
```json
{
  "employeeId": "E001",
  "total": 2,
  "approved": 2,
  "rejected": 0,
  "conflicts": 0
}
```

---

### UC04 - Simulación de Escenarios

**Endpoint:** `GET /vacations/simulate`

#### Caso 1: Simulación Pequeña (6 registros)
```
GET /vacations/simulate?iterations=2&areas=soporte&employeesPerArea=3
```
**Registros esperados:** 6 (2 × 1 × 3)

#### Caso 2: Simulación Multi-área (12 registros)
```
GET /vacations/simulate?iterations=3&areas=soporte,ventas&employeesPerArea=2
```
**Registros esperados:** 12 (3 × 2 × 2)

#### Caso 3: Simulación Grande (50 registros)
```
GET /vacations/simulate?iterations=5&areas=soporte,ventas&employeesPerArea=5
```
**Registros esperados:** 50 (5 × 2 × 5)

---

### Métricas del Sistema

**Endpoint:** `GET /vacations/metrics`

```
GET /vacations/metrics
```
**Respuesta esperada:**
```json
{
  "totalRequests": 10,
  "approved": 8,
  "rejected": 1,
  "conflicts": 1,
  "averageProcessingMs": 0.5,
  "percentile50Ms": 0.4,
  "percentile90Ms": 0.8,
  "percentile95Ms": 1.0
}
```

---

## Escenarios de Prueba Completos

### Escenario 1: Flujo Básico de Aprobación

```bash
# 1. Crear solicitud
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{"employeeId": "TEST001", "area": "soporte", "startDate": "2026-10-01", "endDate": "2026-10-03"}'

# 2. Verificar historial
curl -X GET http://localhost:8080/vacations/history \
  -u "employee:password"

# 3. Ver métricas
curl -X GET http://localhost:8080/vacations/metrics \
  -u "employee:password"
```

### Escenario 2: Prueba de Múltiples Empleados

```bash
# Crear solicitudes para múltiples empleados en el mismo período
for i in {1..5}; do
  curl -X POST http://localhost:8080/vacations \
    -H "Content-Type: application/json" \
    -u "employee:password" \
    -d "{\"employeeId\": \"EMP$i\", \"area\": \"soporte\", \"startDate\": \"2026-11-01\", \"endDate\": \"2026-11-03\"}"
  echo ""
done

# Ver estadísticas
curl -X GET http://localhost:8080/vacations/stats/area/soporte \
  -u "employee:password"
```

### Escenario 3: Prueba de Simulación Completa

```bash
# Ejecutar simulación
curl -X GET "http://localhost:8080/vacations/simulate?iterations=5&areas=soporte,ventas&employeesPerArea=3" \
  -u "employee:password"

# Ver métricas después de simulación
curl -X GET http://localhost:8080/vacations/metrics \
  -u "employee:password"
```

---

## Matriz de Prueba

| UC | Endpoint | Método | Datos de Prueba | Resultado Esperado |
|----|----------|--------|-----------------|-------------------|
| UC01 | `/vacations` | POST | E001, soporte, fechas válidas | APPROVED |
| UC01 | `/vacations` | POST | E002, soporte, fechas inválidas | REJECTED |
| UC01 | `/vacations` | POST | E003, ventas, fechas válidas | APPROVED |
| UC02 | `/vacations/history` | GET | Sin filtros | Array completo |
| UC02 | `/vacations/history` | GET | employeeId=E001 | Filtrado por empleado |
| UC02 | `/vacations/history` | GET | area=soporte | Filtrado por área |
| UC02 | `/vacations/history` | GET | status=APPROVED | Solo aprobadas |
| UC03 | `/vacations/stats/area/{area}` | GET | area=soporte | Estadísticas soporte |
| UC03 | `/vacations/stats/area/{area}` | GET | area=ventas | Estadísticas ventas |
| UC03 | `/vacations/stats/employee/{id}` | GET | employeeId=E001 | Estadísticas empleado |
| UC04 | `/vacations/simulate` | GET | iterations=2, areas=soporte, empPerArea=3 | 6 registros |
| UC04 | `/vacations/simulate` | GET | iterations=3, areas=soporte,ventas, empPerArea=2 | 12 registros |
| - | `/vacations/metrics` | GET | Sin parámetros | Métricas del sistema |
| - | `/vacations` | GET | Sin parámetros | Info de API |

---

## Notas Importantes

1. **Estado del Motor**: El `PlatformEngine` es un singleton. Los datos persisten en memoria durante la ejecución del servidor. Para reiniciar con estado limpio, reinicia el servidor.

2. **Áreas Disponibles**: Actualmente solo existen `soporte` y `ventas` en el sistema.

3. **Reglas de Cobertura**:
   - `soporte`: Mínimo 2 empleados requeridos
   - `ventas`: Mínimo 1 empleado requerido

4. **Simulación**: La simulación ejecuta `iterations × areas × employeesPerArea` solicitudes y afecta las métricas globales.

5. **Fechas**: Usar formato `YYYY-MM-DD` para todas las fechas.