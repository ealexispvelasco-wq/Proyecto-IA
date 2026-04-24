#!/usr/bin/env bash
set -euo pipefail

BASE_URL=http://localhost:8080/vacations

echo "=== Demo: 3 escenarios predefinidos ==="

POST() {
  local payload="$1"
  curl -s -X POST -H "Content-Type: application/json" -d "$payload" "$BASE_URL"
  echo
}

HISTORY() {
  curl -s "$BASE_URL/history"
  echo
}

SCENARIO1_PAY='{"employeeId":"E-S1","area":"soporte","startDate":"2026-05-01","endDate":"2026-05-03"}'
SCENARIO2_PAY='{"employeeId":"E-S2","area":"soporte","startDate":"2026-05-02","endDate":"2026-05-04"}'
SCENARIO3_PAY='{"employeeId":"E-S3","area":"ventas","startDate":"2026-05-04","endDate":"2026-05-06"}'

echo "[SCENARIO 1] POST $SCENARIO1_PAY"
echo
RESP1=$(POST "$SCENARIO1_PAY")
echo "Response: $RESP1"
echo

echo "[SCENARIO 2] POST $SCENARIO2_PAY"
echo
RESP2=$(POST "$SCENARIO2_PAY")
echo "Response: $RESP2"
echo

echo "[SCENARIO 3] POST $SCENARIO3_PAY"
echo
RESP3=$(POST "$SCENARIO3_PAY")
echo "Response: $RESP3"
echo

echo "--- Historial (últimas 3 entradas) ---"
HISTORY | tail -n 20
echo

echo "=== End of demo ==="
