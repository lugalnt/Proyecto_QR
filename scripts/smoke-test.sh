#!/bin/bash
set -e

APP_URL=${1:-"http://localhost:8080"}
MAX_RESPONSE_TIME="2.0"
echo "Iniciando Smoke Tests y verificacion de SLA en: $APP_URL"

check_http_and_latency() {
    local url=$1
    local expected_status=$2
    local headers_file
    headers_file=$(mktemp)

    local metrics
    metrics=$(curl -s -D "$headers_file" -o /dev/null -w "%{http_code} %{time_total}" "$url")

    local actual_status
    local response_time
    actual_status=$(echo "$metrics" | awk '{print $1}')
    response_time=$(echo "$metrics" | awk '{print $2}')

    if [ "$actual_status" -ne "$expected_status" ]; then
        rm -f "$headers_file"
        echo "FAILURE: $url respondio con HTTP $actual_status (esperado: $expected_status)."
        exit 1
    fi

    if ! awk -v t="$response_time" -v max="$MAX_RESPONSE_TIME" 'BEGIN { exit !(t < max) }'; then
        rm -f "$headers_file"
        echo "FAILURE: $url excedio el SLA de latencia (${response_time}s >= ${MAX_RESPONSE_TIME}s)."
        exit 1
    fi

    if ! grep -qi "^x-frame-options:" "$headers_file" || ! grep -qi "^x-content-type-options:" "$headers_file"; then
        rm -f "$headers_file"
        echo "FAILURE: Faltan cabeceras HTTP de seguridad requeridas en $url."
        exit 1
    fi

    rm -f "$headers_file"
    echo "SUCCESS: $url respondio con HTTP $actual_status en ${response_time}s (umbral SLA: < ${MAX_RESPONSE_TIME}s) y cabeceras de seguridad activas."
}

check_http_and_latency "$APP_URL/health.php" 200
echo "Pruebas de humo y rendimiento basico completadas exitosamente."
