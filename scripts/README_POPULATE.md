# Scripts de Poblado de Datos - Plataforma Multi-Agente

Este directorio contiene scripts para poblar automáticamente el sistema con datos de prueba.

---

## Archivos Disponibles

| Archivo | Descripción |
|---------|-------------|
| `populate_data.ps1` | Script PowerShell para Windows |
| `populate_data.sh` | Script Bash para Linux/macOS |
| `sample_data.json` | Archivo JSON con datos de ejemplo |

---

## Requisitos Previos

1. **Servidor corriendo**: El servidor debe estar en ejecución
   ```bash
   # Opción 1: Gradle
   .\gradlew.bat :gateway-service:bootRun
   
   # Opción 2: JAR
   java -jar gateway-service/build/libs/gateway-service-0.1.0.jar
   ```

2. **PowerShell** (para Windows) o **Bash** (para Linux/macOS)

3. **Conexión de red** al servidor en `http://localhost:8080`

---

## Uso Rápido

### Windows (PowerShell)

```powershell
# Ejecutar con parámetros por defecto
.\scripts\populate_data.ps1

# Ejecutar con dataset grande (50 solicitudes)
.\scripts\populate_data.ps1 -LargeDataset

# Ejecutar con número específico de solicitudes
.\scripts\populate_data.ps1 -LargeDataset -NumRequests 100
```

### Linux/macOS (Bash)

```bash
# Dar permisos de ejecución
chmod +x scripts/populate_data.sh

# Ejecutar
./scripts/populate_data.sh
```

---

## Opciones del Script

### PowerShell

| Parámetro | Descripción | Valor por Defecto |
|-----------|-------------|-------------------|
| `-CleanStart` | Reinicia datos (requiere reiniciar servidor) | No |
| `-LargeDataset` | Genera dataset grande | No |
| `-NumRequests` | Número de solicitudes para dataset grande | 10 |

### Bash

El script Bash no acepta parámetros. Para modificar el comportamiento, edita las variables al inicio del script.

---

## Datos Generados

### Colección 1: Solicitudes Básicas (8 solicitudes)
- 6 solicitudes para área `soporte`
- 2 solicitudes para área `ventas`
- Fechas distribuidas entre mayo y junio 2026

### Colección 2: Casos Especiales (5 solicitudes)
- 1 solicitud con fechas inválidas (fin antes que inicio)
- 1 vacaciones largas (7 días)
- 3 solicitudes normales adicionales

### Colección 3: Reglas de Cobertura (5 solicitudes)
- 3 solicitudes para `soporte` en el mismo período
- 2 solicitudes para `ventas` en el mismo período
- Prueba reglas de cobertura de personal mínimo

### Colección 4: Simulaciones (3 simulaciones)
- Simulación pequeña: 2 iteraciones × 1 área × 3 empleados = 6 registros
- Simulación multi-área: 3 iteraciones × 2 áreas × 2 empleados = 12 registros
- Simulación grande: 5 iteraciones × 2 áreas × 5 empleados = 50 registros

---

## Verificación Post-Ejecución

Después de ejecutar el script, puedes verificar los datos:

### Verificar Historial
```bash
curl -u employee:password http://localhost:8080/vacations/history | jq
```

### Verificar Estadísticas
```bash
curl -u employee:password http://localhost:8080/vacations/stats/area/soporte
curl -u employee:password http://localhost:8080/vacations/stats/area/ventas
```

### Verificar Métricas
```bash
curl -u employee:password http://localhost:8080/vacations/metrics
```

---

## Reiniciar Datos

El `PlatformEngine` es un singleton con estado en memoria. Para reiniciar con datos limpios:

1. **Detén el servidor** (Ctrl+C)
2. **Inicia el servidor nuevamente**:
   ```bash
   .\gradlew.bat :gateway-service:bootRun
   ```
3. **Ejecuta el script de poblado**:
   ```bash
   .\scripts\populate_data.ps1
   ```

---

## Solución de Problemas

### Error de Conexión
```
ERROR: No se puede conectar al servidor en http://localhost:8080
```
**Solución**: Verifica que el servidor esté corriendo en el puerto 8080.

### Error de Autenticación
**Solución**: Verifica las credenciales en el script:
- Usuario: `employee`
- Contraseña: `password`

### PowerShell no permite ejecución de scripts
```powershell
# Ejecutar como administrador o cambiar política
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## Estructura de Datos en sample_data.json

```json
{
  "solicitudes": [...],   // Array de solicitudes POST
  "simulaciones": [...]   // Array de configuraciones de simulación
}
```

Puedes modificar `sample_data.json` para cambiar los datos de prueba y luego adaptar los scripts para leer desde este archivo.

---

## Personalización

### Modificar Áreas
Edita las líneas con `area = "soporte"` o `area = "ventas"` en los scripts.

### Modificar Fechas
Cambia los valores de `startDate` y `endDate` en formato `YYYY-MM-DD`.

### Agregar Más Solicitudes
Agrega más elementos a los arrays `$basicRequests`, `$specialRequests`, etc.

---

## Integración con CI/CD

Para usar en pipelines de integración:

```bash
# Esperar a que el servidor esté listo
until curl -s http://localhost:8080/vacations > /dev/null; do
    echo "Esperando servidor..."
    sleep 5
done

# Ejecutar poblado
./scripts/populate_data.sh

# Ejecutar pruebas
./gradlew test
```