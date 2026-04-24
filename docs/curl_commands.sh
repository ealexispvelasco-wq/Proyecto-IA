# ============================================================================
# Plataforma Multi-Agente - Comandos curl para probar todos los endpoints
# ============================================================================
#用法: Ejecute cada comando en una terminal (Linux/macOS) o PowerShell (Windows)
#Base URL: http://localhost:8080
#Autenticación: employee / password (Basic Auth)
# ============================================================================

# ============================================================================
# UC01 - CREAR SOLICITUD DE VACACIONES
# ============================================================================

# 1. Solicitud de vacaciones - Aprobación directa
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{
    "employeeId": "E001",
    "area": "soporte",
    "startDate": "2026-06-10",
    "endDate": "2026-06-12"
  }'

# 2. Solicitud con fechas inválidas (fin antes que inicio)
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{
    "employeeId": "E002",
    "area": "soporte",
    "startDate": "2026-06-15",
    "endDate": "2026-06-10"
  }'

# 3. Solicitud para área de ventas
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{
    "employeeId": "E003",
    "area": "ventas",
    "startDate": "2026-07-01",
    "endDate": "2026-07-03"
  }'

# 4. Segunda solicitud para el mismo período (múltiples empleados)
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{
    "employeeId": "E004",
    "area": "soporte",
    "startDate": "2026-06-10",
    "endDate": "2026-06-12"
  }'

# 5. Solicitud de vacaciones - Vacaciones de una semana
curl -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{
    "employeeId": "E005",
    "area": "soporte",
    "startDate": "2026-08-01",
    "endDate": "2026-08-07"
  }'

# ============================================================================
# UC02 - OBTENER HISTORIAL
# ============================================================================

# 1. Historial completo
curl -X GET http://localhost:8080/vacations/history \
  -u "employee:password"

# 2. Historial filtrado por empleado
curl -X GET "http://localhost:8080/vacations/history?employeeId=E001" \
  -u "employee:password"

# 3. Historial filtrado por área
curl -X GET "http://localhost:8080/vacations/history?area=soporte" \
  -u "employee:password"

# 4. Historial filtrado por estado
curl -X GET "http://localhost:8080/vacations/history?status=APPROVED" \
  -u "employee:password"

# 5. Historial filtrado por empleado y área
curl -X GET "http://localhost:8080/vacations/history?employeeId=E001&area=soporte" \
  -u "employee:password"

# ============================================================================
# UC03 - ESTADÍSTICAS
# ============================================================================

# 1. Estadísticas por área - Soporte
curl -X GET http://localhost:8080/vacations/stats/area/soporte \
  -u "employee:password"

# 2. Estadísticas por área - Ventas
curl -X GET http://localhost:8080/vacations/stats/area/ventas \
  -u "employee:password"

# 3. Estadísticas por empleado
curl -X GET http://localhost:8080/vacations/stats/employee/E001 \
  -u "employee:password"

# ============================================================================
# UC04 - SIMULACIÓN DE ESCENARIOS
# ============================================================================

# 1. Simulación pequeña (6 registros)
curl -X GET "http://localhost:8080/vacations/simulate?iterations=2&areas=soporte&employeesPerArea=3" \
  -u "employee:password"

# 2. Simulación con múltiples áreas (12 registros)
curl -X GET "http://localhost:8080/vacations/simulate?iterations=3&areas=soporte,ventas&employeesPerArea=2" \
  -u "employee:password"

# 3. Simulación grande (50 registros)
curl -X GET "http://localhost:8080/vacations/simulate?iterations=5&areas=soporte,ventas&employeesPerArea=5" \
  -u "employee:password"

# ============================================================================
# MÉTRICAS
# ============================================================================

# Obtener métricas del sistema
curl -X GET http://localhost:8080/vacations/metrics \
  -u "employee:password"

# ============================================================================
# INFORMACIÓN DE LA API
# ============================================================================

# Obtener información de la API
curl -X GET http://localhost:8080/vacations \
  -u "employee:password"

# ============================================================================
# ESCENARIO COMPLETO DE PRUEBA
# ============================================================================

# Paso 1: Crear varias solicitudes
echo "Creando solicitudes de prueba..."
curl -s -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{"employeeId": "E100", "area": "soporte", "startDate": "2026-11-01", "endDate": "2026-11-03"}' | head -c 200

curl -s -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{"employeeId": "E101", "area": "soporte", "startDate": "2026-11-01", "endDate": "2026-11-03"}' | head -c 200

curl -s -X POST http://localhost:8080/vacations \
  -H "Content-Type: application/json" \
  -u "employee:password" \
  -d '{"employeeId": "E102", "area": "ventas", "startDate": "2026-11-10", "endDate": "2026-11-12"}' | head -c 200

echo ""
echo "Solicitudes creadas. Verificando historial..."

# Paso 2: Verificar historial
curl -s -X GET http://localhost:8080/vacations/history \
  -u "employee:password" | head -c 500

echo ""
echo "Verificando estadísticas..."

# Paso 3: Verificar estadísticas
curl -s -X GET http://localhost:8080/vacations/stats/area/soporte \
  -u "employee:password"

echo ""
echo "Verificando métricas finales..."

# Paso 4: Verificar métricas
curl -s -X GET http://localhost:8080/vacations/metrics \
  -u "employee:password"