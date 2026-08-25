#!/bin/bash

set -e

INSTALL_DIR="/opt/aidnos"

cd "$INSTALL_DIR"

echo "=== AIDNOS Health Check ==="

MAX_RETRIES=30
RETRY_INTERVAL=2

check_url() {
    local name="$1"
    local url="$2"

    echo
    echo "Checking $name..."

    for ((i=1; i<=MAX_RETRIES; i++)); do
        STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$url" || true)

        if [ "$STATUS" = "200" ]; then
            echo "$name: OK"
            return 0
        fi

        echo "$name: waiting... ($i/$MAX_RETRIES)"
        sleep "$RETRY_INTERVAL"
    done

    echo "$name: FAILED"
    return 1
}

check_url "Frontend" "http://localhost:3000"
check_url "Service A API" "http://localhost:8082/api/tasks"
check_url "Service B API" "http://localhost:8082/api/boards"

echo
echo "=== Health Check Passed ==="