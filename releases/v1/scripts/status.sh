#!/bin/bash

INSTALL_DIR="/opt/aidnos"

echo "=== AIDNOS Service Status ==="

cd "$INSTALL_DIR" || exit 1

docker compose ps