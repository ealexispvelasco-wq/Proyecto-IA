# ============================================================================
# Script PowerShell para poblar el sistema con datos de prueba
# Plataforma Multi-Agente - Vacaciones
# ============================================================================
# Uso: Ejecutar en PowerShell desde la raíz del proyecto
# Asegúrate de que el servidor esté corriendo en http://localhost:8080
# ============================================================================

param(
    [switch]$CleanStart,
    [switch]$LargeDataset,
    [int]$NumRequests = 10
)

$BaseUrl = "http://localhost:8080"
$Username = "employee"
$Password = "password"
$Headers = @{
    "Content-Type" = "application/json"
}

function Test-ServerConnection {
    try {
        $response = Invoke-WebRequest -Uri "$BaseUrl/vacations" -Method GET -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing -TimeoutSec 5
        return $true
    } catch {
        return $false
    }
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host $Message -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
}

function Create-VacationRequest {
    param(
        [string]$EmployeeId,
        [string]$Area,
        [string]$StartDate,
        [string]$EndDate
    )

    $body = @{
        employeeId = $EmployeeId
        area = $Area
        startDate = $StartDate
        endDate = $EndDate
    } | ConvertTo-Json

    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/vacations" -Method POST -Headers $Headers -Body $body -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing
        Write-Host "  [$EmployeeId] $Area ($StartDate - $EndDate) -> $response" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "  [$EmployeeId] Error: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

function Get-History {
    $response = Invoke-RestMethod -Uri "$BaseUrl/vacations/history" -Method GET -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing
    return $response
}

function Get-Stats {
    param([string]$Area)
    $response = Invoke-RestMethod -Uri "$BaseUrl/vacations/stats/area/$Area" -Method GET -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing
    return $response
}

function Get-Metrics {
    $response = Invoke-RestMethod -Uri "$BaseUrl/vacations/metrics" -Method GET -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing
    return $response
}

function Run-Simulation {
    param(
        [int]$Iterations,
        [string]$Areas,
        [int]$EmployeesPerArea
    )

    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/vacations/simulate?iterations=$Iterations&areas=$Areas&employeesPerArea=$EmployeesPerArea" -Method GET -Credential (New-Object System.Management.Automation.PSCredential($Username, (ConvertTo-SecureString $Password -AsPlainText -Force))) -UseBasicParsing
        Write-Host "  Simulación completada: $($response.Count) registros generados" -ForegroundColor Green
        return $response.Count
    } catch {
        Write-Host "  Error en simulación: $($_.Exception.Message)" -ForegroundColor Red
        return 0
    }
}

# ============================================================================
# INICIO DEL SCRIPT
# ============================================================================

Clear-Host

Write-Host @"
╔══════════════════════════════════════════════════════════════════════════╗
║          PLATAFORMA MULTI-AGENTE - POBLADO DE DATOS DE PRUEBA             ║
╚═════════════════���════════════════════════════════════════════════════════╝
"@ -ForegroundColor Magenta

# Verificar conexión
Write-Step "Verificando conexión al servidor..."

if (-not (Test-ServerConnection)) {
    Write-Host "ERROR: No se puede conectar al servidor en $BaseUrl" -ForegroundColor Red
    Write-Host "Asegúrate de que el servidor esté corriendo: .\gradlew.bat :gateway-service:bootRun" -ForegroundColor Yellow
    exit 1
}

Write-Host "Conexión exitosa al servidor" -ForegroundColor Green

# ============================================================================
# COLECCIÓN 1: Solicitudes Básicas de Vacaciones
# ============================================================================

Write-Step "COLECCIÓN 1: Creando solicitudes básicas de vacaciones..."

$basicRequests = @(
    @{EmployeeId="E001"; Area="soporte"; StartDate="2026-05-10"; EndDate="2026-05-12"},
    @{EmployeeId="E002"; Area="soporte"; StartDate="2026-05-10"; EndDate="2026-05-12"},
    @{EmployeeId="E003"; Area="soporte"; StartDate="2026-05-15"; EndDate="2026-05-17"},
    @{EmployeeId="E004"; Area="soporte"; StartDate="2026-05-20"; EndDate="2026-05-22"},
    @{EmployeeId="E005"; Area="ventas"; StartDate="2026-05-12"; EndDate="2026-05-14"},
    @{EmployeeId="E006"; Area="ventas"; StartDate="2026-05-18"; EndDate="2026-05-20"},
    @{EmployeeId="E007"; Area="soporte"; StartDate="2026-06-01"; EndDate="2026-06-05"},
    @{EmployeeId="E008"; Area="soporte"; StartDate="2026-06-10"; EndDate="2026-06-12"}
)

foreach ($req in $basicRequests) {
    Create-VacationRequest -EmployeeId $req.EmployeeId -Area $req.Area -StartDate $req.StartDate -EndDate $req.EndDate
}

# ============================================================================
# COLECCIÓN 2: Solicitudes con Casos Especiales
# ============================================================================

Write-Step "COLECCIÓN 2: Creando casos especiales..."

$specialRequests = @(
    @{EmployeeId="E009"; Area="soporte"; StartDate="2026-06-15"; EndDate="2026-06-10"; Description="Fechas inválidas"},
    @{EmployeeId="E010"; Area="soporte"; StartDate="2026-07-01"; EndDate="2026-07-07"; Description="Vacaciones largas"},
    @{EmployeeId="E011"; Area="ventas"; StartDate="2026-07-15"; EndDate="2026-07-17"; Description="Ventas semana"},
    @{EmployeeId="E012"; Area="soporte"; StartDate="2026-08-01"; EndDate="2026-08-03"; Description="Agosto"},
    @{EmployeeId="E013"; Area="soporte"; StartDate="2026-08-10"; EndDate="2026-08-12"; Description="Agosto 2"}
)

foreach ($req in $specialRequests) {
    Create-VacationRequest -EmployeeId $req.EmployeeId -Area $req.Area -StartDate $req.StartDate -EndDate $req.EndDate
}

# ============================================================================
# COLECCIÓN 3: Múltiples empleados mismo período (cobertura)
# ============================================================================

Write-Step "COLECCIÓN 3: Probando reglas de cobertura..."

$coverageRequests = @(
    @{EmployeeId="E014"; Area="soporte"; StartDate="2026-09-01"; EndDate="2026-09-03"},
    @{EmployeeId="E015"; Area="soporte"; StartDate="2026-09-01"; EndDate="2026-09-03"},
    @{EmployeeId="E016"; Area="soporte"; StartDate="2026-09-01"; EndDate="2026-09-03"},
    @{EmployeeId="E017"; Area="ventas"; StartDate="2026-09-05"; EndDate="2026-09-07"},
    @{EmployeeId="E018"; Area="ventas"; StartDate="2026-09-05"; EndDate="2026-09-07"}
)

foreach ($req in $coverageRequests) {
    Create-VacationRequest -EmployeeId $req.EmployeeId -Area $req.Area -StartDate $req.StartDate -EndDate $req.EndDate
}

# ============================================================================
# COLECCIÓN 4: Dataset grande (si se especifica)
# ============================================================================

if ($LargeDataset) {
    Write-Step "COLECCIÓN 4: Generando dataset grande..."

    $startNum = 100
    $areas = @("soporte", "ventas")
    $startDate = Get-Date "2026-10-01"

    for ($i = 0; $i -lt $NumRequests; $i++) {
        $empId = "BIG" + ($startNum + $i).ToString("000")
        $area = $areas[$i % 2]
        $daysOffset = [Math]::Floor($i / 2) * 3
        $start = $startDate.AddDays($daysOffset)
        $end = $start.AddDays(2)

        Create-VacationRequest -EmployeeId $empId -Area $area -StartDate $start.ToString("yyyy-MM-dd") -EndDate $end.ToString("yyyy-MM-dd")

        if (($i + 1) % 20 -eq 0) {
            Write-Host "  Progreso: $($i + 1)/$NumRequests solicitudes creadas" -ForegroundColor Yellow
        }
    }
}

# ============================================================================
# COLECCIÓN 5: Ejecutar simulaciones
# ============================================================================

Write-Step "COLECCIÓN 5: Ejecutando simulaciones..."

Write-Host "  Simulando escenario pequeño (2 iteraciones, soporte, 3 empleados)..." -ForegroundColor Yellow
$sim1 = Run-Simulation -Iterations 2 -Areas "soporte" -EmployeesPerArea 3

Write-Host "  Simulando escenario multi-área (3 iteraciones, soporte+ventas, 2 empleados)..." -ForegroundColor Yellow
$sim2 = Run-Simulation -Iterations 3 -Areas "soporte,ventas" -EmployeesPerArea 2

Write-Host "  Simulando escenario grande (5 iteraciones, soporte+ventas, 5 empleados)..." -ForegroundColor Yellow
$sim3 = Run-Simulation -Iterations 5 -Areas "soporte,ventas" -EmployeesPerArea 5

# ============================================================================
# MOSTRAR RESULTADOS
# ============================================================================

Write-Step "RESULTADOS FINALES"

Write-Host "Historial de solicitudes:" -ForegroundColor White
$history = Get-History
Write-Host "  Total de solicitudes: $($history.Count)" -ForegroundColor Cyan

Write-Host "`nEstadísticas por Área - Soporte:" -ForegroundColor White
$statsSoporte = Get-Stats -Area "soporte"
Write-Host "  Total: $($statsSoporte.total), Aprobadas: $($statsSoporte.approved), Rechazadas: $($statsSoporte.rejected), Conflictos: $($statsSoporte.conflicts)" -ForegroundColor Cyan

Write-Host "`nEstadísticas por Área - Ventas:" -ForegroundColor White
$statsVentas = Get-Stats -Area "ventas"
Write-Host "  Total: $($statsVentas.total), Aprobadas: $($statsVentas.approved), Rechazadas: $($statsVentas.rejected), Conflictos: $($statsVentas.conflicts)" -ForegroundColor Cyan

Write-Host "`nMétricas del Sistema:" -ForegroundColor White
$metrics = Get-Metrics
Write-Host @"
  Total Requests:    $($metrics.totalRequests)
  Approved:         $($metrics.approved)
  Rejected:         $($metrics.rejected)
  Conflicts:        $($metrics.conflicts)
  Avg Processing:   $($metrics.averageProcessingMs) ms
  P50:              $($metrics.percentile50Ms) ms
  P90:              $($metrics.percentile90Ms) ms
  P95:              $($metrics.percentile95Ms) ms
"@ -ForegroundColor Cyan

# ============================================================================
# FINALIZACIÓN
# ============================================================================

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  POBLADO COMPLETADO EXITOSAMENTE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "El sistema ahora contiene datos de prueba." -ForegroundColor White
Write-Host "Puedes acceder a la API en: http://localhost:8080" -ForegroundColor White
Write-Host "Swagger UI: http://localhost:8080/swagger-ui.html" -ForegroundColor White