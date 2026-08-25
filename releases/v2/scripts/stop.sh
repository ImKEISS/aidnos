#!/bin/bash

INSTALL_DIR="/opt/aidnos"

echo "=== Stopping AIDNOS Services ==="

cd "$INSTALL_DIR" || exit 1

docker compose down

echo "Services stopped."