#!/bin/bash

INSTALL_DIR="/opt/aidnos"

echo "=== Starting AIDNOS Services ==="

cd "$INSTALL_DIR" || exit 1

docker compose up -d

echo "Services started."