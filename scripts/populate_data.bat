@echo off
REM ============================================================================
REM Script Batch para poblar el sistema con datos de prueba
REM Plataforma Multi-Agente - Vacaciones
REM ============================================================================
REM Uso: populate_data.bat [opcion]
REM Opciones:
REM   1 - Poblar con datos basicos
REM   2 - Poblar con dataset grande (50 solicitudes)
REM   3 - Mostrar datos actuales
REM   4 - Salir
REM ============================================================================

setlocal enabledelayedexpansion

set BASE_URL=http://localhost:8080
set USERNAME=employee
set PASSWORD=password

:PASSWORD_MENU
cls
echo ========================================
echo  POBLADO DE DATOS - PLATAFORMA VACACIONES
echo ========================================
echo.
echo  1. Poblar con datos basicos
echo  2. Poblar con dataset grande
echo  3. Mostrar datos actuales
echo  4. Salir
echo.
set /p choice="Selecciona una opcion: "

if "%choice%"=="1" goto POPULATE_BASIC
if "%choice%"=="2" goto POPULATE_LARGE
if "%choice%"=="3" goto SHOW_DATA
if "%choice%"=="4" goto END
goto PASSWORD_MENU

:POPULATE_BASIC
echo.
echo Poblando con datos basicos...
echo.

call :CREATE_REQUEST "E001" "soporte" "2026-05-10" "2026-05-12"
call :CREATE_REQUEST "E002" "soporte" "2026-05-10" "2026-05-12"
call :CREATE_REQUEST "E003" "soporte" "2026-05-15" "2026-05-17"
call :CREATE_REQUEST "E004" "soporte" "2026-05-20" "2026-05-22"
call :CREATE_REQUEST "E005" "ventas"  "2026-05-12" "2026-05-14"
call :CREATE_REQUEST "E006" "ventas"  "2026-05-18" "2026-05-20"
call :CREATE_REQUEST "E007" "soporte" "2026-06-01" "2026-06-05"
call :CREATE_REQUEST "E008" "soporte" "2026-06-10" "2026-06-12"
call :CREATE_REQUEST "E009" "soporte" "2026-06-15" "2026-06-10"
call :CREATE_REQUEST "E010" "soporte" "2026-07-01" "2026-07-07"
call :CREATE_REQUEST "E011" "ventas"  "2026-07-15" "2026-07-17"
call :CREATE_REQUEST "E012" "soporte" "2026-08-01" "2026-08-03"
call :CREATE_REQUEST "E013" "soporte" "2026-08-10" "2026-08-12"
call :CREATE_REQUEST "E014" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E015" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E016" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E017" "ventas"  "2026-09-05" "2026-09-07"
call :CREATE_REQUEST "E018" "ventas"  "2026-09-05" "2026-09-07"

call :RUN_SIMULATION 2 "soporte" 3
call :RUN_SIMULATION 3 "soporte,ventas" 2
call :RUN_SIMULATION 5 "soporte,ventas" 5

echo.
echo Poblando con dataset grande...
echo.

set NUM=100
for %%i in (100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120) do (
    call :CREATE_REQUEST "BIG%%i" "soporte" "2026-10-01" "2026-10-03"
)

echo.
call :SHOW_RESULTS
goto DONE

:POPULATE_LARGE
echo.
echo Poblando con dataset grande...
echo.

call :CREATE_REQUEST "E001" "soporte" "2026-05-10" "2026-05-12"
call :CREATE_REQUEST "E002" "soporte" "2026-05-10" "2026-05-12"
call :CREATE_REQUEST "E003" "soporte" "2026-05-15" "2026-05-17"
call :CREATE_REQUEST "E004" "soporte" "2026-05-20" "2026-05-22"
call :CREATE_REQUEST "E005" "ventas"  "2026-05-12" "2026-05-14"
call :CREATE_REQUEST "E006" "ventas"  "2026-05-18" "2026-05-20"
call :CREATE_REQUEST "E007" "soporte" "2026-06-01" "2026-06-05"
call :CREATE_REQUEST "E008" "soporte" "2026-06-10" "2026-06-12"
call :CREATE_REQUEST "E009" "soporte" "2026-06-15" "2026-06-10"
call :CREATE_REQUEST "E010" "soporte" "2026-07-01" "2026-07-07"
call :CREATE_REQUEST "E011" "ventas"  "2026-07-15" "2026-07-17"
call :CREATE_REQUEST "E012" "soporte" "2026-08-01" "2026-08-03"
call :CREATE_REQUEST "E013" "soporte" "2026-08-10" "2026-08-12"
call :CREATE_REQUEST "E014" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E015" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E016" "soporte" "2026-09-01" "2026-09-03"
call :CREATE_REQUEST "E017" "ventas"  "2026-09-05" "2026-09-07"
call :CREATE_REQUEST "E018" "ventas"  "2026-09-05" "2026-09-07"

call :RUN_SIMULATION 2 "soporte" 3
call :RUN_SIMULATION 3 "soporte,ventas" 2
call :RUN_SIMULATION 5 "soporte,ventas" 5

set NUM=100
for %%i in (100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119 120) do (
    call :CREATE_REQUEST "BIG%%i" "soporte" "2026-10-01" "2026-10-03"
)

set NUM=120
for %%i in (121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138 139 140) do (
    call :CREATE_REQUEST "BIG%%i" "ventas" "2026-10-05" "2026-10-07"
)

call :SHOW_RESULTS
goto DONE

:SHOW_DATA
echo.
echo Obteniendo historial...
echo.
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/history"

echo.
echo.
echo Obteniendo metricas...
echo.
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/metrics"

echo.
echo.
echo Obteniendo estadisticas soporte...
echo.
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/stats/area/soporte"

echo.
echo.
echo Obteniendo estadisticas ventas...
echo.
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/stats/area/ventas"

echo.
pause
goto PASSWORD_MENU

:CREATE_REQUEST
set EMP_ID=%1
set AREA=%2
set START=%3
set END=%4

curl -s -X POST "%BASE_URL%/vacations" ^
    -H "Content-Type: application/json" ^
    -u "%USERNAME%:%PASSWORD%" ^
    -d "{\"employeeId\":\"%EMP_ID%\",\"area\":\"%AREA%\",\"startDate\":\"%START%\",\"endDate\":\"%END%\"}"

echo.
exit /b 0

:RUN_SIMULATION
set ITER=%1
set AREAS=%2
set EMP=%3

echo Ejecutando simulacion: iter=%ITER%, areas=%AREAS%, emp=%EMP%
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/simulate?iterations=%ITER%&areas=%AREAS%&employeesPerArea=%EMP%"
echo.
exit /b 0

:SHOW_RESULTS
echo.
echo ========================================
echo  RESULTADOS
echo ========================================
echo.
echo Historial:
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/history" | findstr /c:"employeeId" | find /c /v ""
echo solicitudes en historial.
echo.
echo Estadisticas Soporte:
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/stats/area/soporte"
echo.
echo.
echo Estadisticas Ventas:
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/stats/area/ventas"
echo.
echo.
echo Metricas:
curl -s -u "%USERNAME%:%PASSWORD%" "%BASE_URL%/vacations/metrics"
echo.
exit /b 0

:DONE
echo.
echo ========================================
echo  POBLADO COMPLETADO
echo ========================================
echo.
pause

:END
endlocal
exit /b 0