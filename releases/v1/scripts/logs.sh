#!/bin/bash

INSTALL_DIR="/opt/aidnos"

echo "=== AIDNOS Logs ==="

cd "$INSTALL_DIR" || exit 1

docker compose logs --tail=100