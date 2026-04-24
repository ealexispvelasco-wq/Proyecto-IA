#!/bin/bash
# ============================================================================
# Script Bash para poblar el sistema con datos de prueba
# Plataforma Multi-Agente - Vacaciones
# ============================================================================
# Uso: ./populate_data.sh [opciones]
# Asegúrate de que el servidor esté corriendo en http://localhost:8080
# ============================================================================

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

# Configuración
BASE_URL="http://localhost:8080"
USERNAME="employee"
PASSWORD="password"

# Funciones
print_step() {
    echo -e "\n${CYAN}========================================${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${CYAN}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}$1${NC}"
}

print_error() {
    echo -e "${RED}ERROR: $1${NC}"
}

print_info() {
    echo -e "${YELLOW}$1${NC}"
}

test_connection() {
    if curl -s -u "$USERNAME:$PASSWORD" "$BASE_URL/vacations" > /dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

create_vacation() {
    local emp_id=$1
    local area=$2
    local start_date=$3
    local end_date=$4

    response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/vacations" \
        -H "Content-Type: application/json" \
        -u "$USERNAME:$PASSWORD" \
        -d "{
            \"employeeId\": \"$emp_id\",
            \"area\": \"$area\",
            \"startDate\": \"$start_date\",
            \"endDate\": \"$end_date\"
        }" 2>/dev/null)

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n -1)

    if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
        echo -e "  [$emp_id] $area ($start_date - $end_date) -> $body" | head -c 80
        print_success " OK"
    else
        print_error "[$emp_id] Falló (HTTP $http_code)"
    fi
}

get_history_count() {
    curl -s -u "$USERNAME:$PASSWORD" "$BASE_URL/vacations/history" | grep -o '"employeeId"' | wc -l
}

get_stats() {
    local area=$1
    curl -s -u "$USERNAME:$PASSWORD" "$BASE_URL/vacations/stats/area/$area"
}

get_metrics() {
    curl -s -u "$USERNAME:$PASSWORD" "$BASE_URL/vacations/metrics"
}

run_simulation() {
    local iterations=$1
    local areas=$2
    local employees=$3

    count=$(curl -s -u "$USERNAME:$PASSWORD" \
        "$BASE_URL/vacations/simulate?iterations=$iterations&areas=$areas&employeesPerArea=$employees" | \
        grep -o '"employeeId"' | wc -l)

    echo -e "  Simulación completada: $count registros generados"
}

# ============================================================================
# INICIO DEL SCRIPT
# ============================================================================

clear

echo -e "${MAGENTA}"
echo "╔══════════════════════════════════════════════════════════════════════════╗"
echo "║          PLATAFORMA MULTI-AGENTE - POBLADO DE DATOS DE PRUEBA         ║"
echo "╚══════════════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Verificar conexión
print_step "Verificando conexión al servidor..."

if ! test_connection; then
    print_error "No se puede conectar al servidor en $BASE_URL"
    print_info "Asegúrate de que el servidor esté corriendo: ./gradlew :gateway-service:bootRun"
    exit 1
fi

print_success "Conexión exitosa al servidor"

# ============================================================================
# COLECCIÓN 1: Solicitudes Básicas de Vacaciones
# ============================================================================

print_step "COLECCIÓN 1: Creando solicitudes básicas de vacaciones..."

create_vacation "E001" "soporte" "2026-05-10" "2026-05-12"
create_vacation "E002" "soporte" "2026-05-10" "2026-05-12"
create_vacation "E003" "soporte" "2026-05-15" "2026-05-17"
create_vacation "E004" "soporte" "2026-05-20" "2026-05-22"
create_vacation "E005" "ventas"  "2026-05-12" "2026-05-14"
create_vacation "E006" "ventas"  "2026-05-18" "2026-05-20"
create_vacation "E007" "soporte" "2026-06-01" "2026-06-05"
create_vacation "E008" "soporte" "2026-06-10" "2026-06-12"

# ============================================================================
# COLECCIÓN 2: Casos Especiales
# ============================================================================

print_step "COLECCIÓN 2: Creando casos especiales..."

create_vacation "E009" "soporte" "2026-06-15" "2026-06-10"  # Fechas inválidas
create_vacation "E010" "soporte" "2026-07-01" "2026-07-07"  # Vacaciones largas
create_vacation "E011" "ventas"  "2026-07-15" "2026-07-17"  # Ventas semana
create_vacation "E012" "soporte" "2026-08-01" "2026-08-03"  # Agosto
create_vacation "E013" "soporte" "2026-08-10" "2026-08-12"  # Agosto 2

# ============================================================================
# COLECCIÓN 3: Reglas de Cobertura
# ============================================================================

print_step "COLECCIÓN 3: Probando reglas de cobertura..."

create_vacation "E014" "soporte" "2026-09-01" "2026-09-03"
create_vacation "E015" "soporte" "2026-09-01" "2026-09-03"
create_vacation "E016" "soporte" "2026-09-01" "2026-09-03"
create_vacation "E017" "ventas"  "2026-09-05" "2026-09-07"
create_vacation "E018" "ventas"  "2026-09-05" "2026-09-07"

# ============================================================================
# COLECCIÓN 4: Ejecutar Simulaciones
# ============================================================================

print_step "COLECCIÓN 4: Ejecutando simulaciones..."

print_info "Simulando escenario pequeño (2 iteraciones, soporte, 3 empleados)..."
run_simulation 2 "soporte" 3

print_info "Simulando escenario multi-área (3 iteraciones, soporte+ventas, 2 empleados)..."
run_simulation 3 "soporte,ventas" 2

print_info "Simulando escenario grande (5 iteraciones, soporte+ventas, 5 empleados)..."
run_simulation 5 "soporte,ventas" 5

# ============================================================================
# MOSTRAR RESULTADOS
# ============================================================================

print_step "RESULTADOS FINALES"

echo -e "${WHITE}Historial de solicitudes:${NC}"
history_count=$(get_history_count)
echo -e "  Total de solicitudes: ${CYAN}$history_count${NC}"

echo ""
echo -e "${WHITE}Estadísticas por Área - Soporte:${NC}"
stats_soporte=$(get_stats "soporte")
total_soporte=$(echo "$stats_soporte" | grep -o '"total":[0-9]*' | cut -d: -f2)
approved_soporte=$(echo "$stats_soporte" | grep -o '"approved":[0-9]*' | cut -d: -f2)
rejected_soporte=$(echo "$stats_soporte" | grep -o '"rejected":[0-9]*' | cut -d: -f2)
conflicts_soporte=$(echo "$stats_soporte" | grep -o '"conflicts":[0-9]*' | cut -d: -f2)
echo -e "  Total: ${CYAN}$total_soporte${NC}, Aprobadas: ${CYAN}$approved_soporte${NC}, Rechazadas: ${CYAN}$rejected_soporte${NC}, Conflictos: ${CYAN}$conflicts_soporte${NC}"

echo ""
echo -e "${WHITE}Estadísticas por Área - Ventas:${NC}"
stats_ventas=$(get_stats "ventas")
total_ventas=$(echo "$stats_ventas" | grep -o '"total":[0-9]*' | cut -d: -f2)
approved_ventas=$(echo "$stats_ventas" | grep -o '"approved":[0-9]*' | cut -d: -f2)
rejected_ventas=$(echo "$stats_ventas" | grep -o '"rejected":[0-9]*' | cut -d: -f2)
conflicts_ventas=$(echo "$stats_ventas" | grep -o '"conflicts":[0-9]*' | cut -d: -f2)
echo -e "  Total: ${CYAN}$total_ventas${NC}, Aprobadas: ${CYAN}$approved_ventas${NC}, Rechazadas: ${CYAN}$rejected_ventas${NC}, Conflictos: ${CYAN}$conflicts_ventas${NC}"

echo ""
echo -e "${WHITE}Métricas del Sistema:${NC}"
metrics=$(get_metrics)
total_requests=$(echo "$metrics" | grep -o '"totalRequests":[0-9]*' | cut -d: -f2)
approved=$(echo "$metrics" | grep -o '"approved":[0-9]*' | cut -d: -f2)
rejected=$(echo "$metrics" | grep -o '"rejected":[0-9]*' | cut -d: -f2)
conflicts=$(echo "$metrics" | grep -o '"conflicts":[0-9]*' | cut -d: -f2)
avg_ms=$(echo "$metrics" | grep -o '"averageProcessingMs":[0-9.]*' | cut -d: -f2)
p50=$(echo "$metrics" | grep -o '"percentile50Ms":[0-9.]*' | cut -d: -f2)
p90=$(echo "$metrics" | grep -o '"percentile90Ms":[0-9.]*' | cut -d: -f2)
p95=$(echo "$metrics" | grep -o '"percentile95Ms":[0-9.]*' | cut -d: -f2)

echo -e "${CYAN}"
echo "  Total Requests:    $total_requests"
echo "  Approved:         $approved"
echo "  Rejected:         $rejected"
echo "  Conflicts:        $conflicts"
echo "  Avg Processing:   $avg_ms ms"
echo "  P50:              $p50 ms"
echo "  P90:              $p90 ms"
echo "  P95:              $p95 ms"
echo -e "${NC}"

# ============================================================================
# FINALIZACIÓN
# ============================================================================

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  POBLADO COMPLETADO EXITOSAMENTE${NC}"
echo -e "${GREEN}========================================${NC}\n"

echo -e "${WHITE}El sistema ahora contiene datos de prueba.${NC}"
echo -e "Puedes acceder a la API en: ${CYAN}http://localhost:8080${NC}"
echo -e "Swagger UI: ${CYAN}http://localhost:8080/swagger-ui.html${NC}"