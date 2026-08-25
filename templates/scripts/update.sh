#!/bin/bash

set -e

INSTALL_DIR="/opt/aidnos"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGE_DIR="$(dirname "$SCRIPT_DIR")"


rollback() {
    echo
    echo "Starting rollback..."

    docker compose down
    
    if [ ! -f "$INSTALL_DIR/releases/$CURRENT_VERSION/docker-compose.yml" ]; then
	    echo "Rollback release not found."
	    exit 1
		fi

    cp "$INSTALL_DIR/releases/$CURRENT_VERSION/docker-compose.yml" \
       "$INSTALL_DIR/docker-compose.yml"

    docker compose up -d

    echo "Rollback health check..."

    if ./scripts/health-check.sh
    then
        echo "Rollback completed successfully."
    else
        echo "Rollback failed."
        exit 1
    fi
}


# 0. Root 실행 여부 및 설치 여부 확인

if [ "$EUID" -ne 0 ]; then
    echo "Run as root."
    exit 1
fi


if [ ! -d "$INSTALL_DIR" ]; then
    echo "AIDNOS is not installed."
    echo "Run install.sh first."
    exit 1
fi


if [ ! -L "$INSTALL_DIR/releases/current" ]; then
    echo "Current release is not registered."
    echo "Run install.sh first."
    exit 1
fi


# 1. Version 확인

NEW_VERSION="{{VERSION}}"

CURRENT_VERSION=$(readlink "$INSTALL_DIR/releases/current")


if [ "$NEW_VERSION" = "$CURRENT_VERSION" ]; then
    echo "Already running version: $NEW_VERSION"
    exit 0
fi


echo "=== AIDNOS Update ==="
echo
echo "Current version : $CURRENT_VERSION"
echo "Update version  : $NEW_VERSION"
echo


# 2. Docker Image Load

echo "[1/5] Loading Docker images"

for image in "$PACKAGE_DIR"/images/*.tar
do
    echo "Loading $(basename "$image")"
    docker load -i "$image"
done

echo


cd "$INSTALL_DIR"


# 3. Release 등록

echo "[2/5] Register new release"


rm -rf "releases/$NEW_VERSION"

mkdir -p "releases/$NEW_VERSION"


cp "$PACKAGE_DIR/docker-compose.yml" \
	"releases/$NEW_VERSION/docker-compose.yml"


echo "Release registered:"
echo "releases/$NEW_VERSION"

echo


# 4. 서비스 적용

echo "[3/5] Apply new release"


cp "releases/$NEW_VERSION/docker-compose.yml" \
   "$INSTALL_DIR/docker-compose.yml"


docker compose up -d


echo


# 5. Health Check

echo "[4/5] Running health check"


if ./scripts/health-check.sh
then
    echo
    echo "Update health check passed."


    cd "$INSTALL_DIR/releases"

    ln -sfn "$NEW_VERSION" current


    echo
    echo "Current release:"
    readlink current


else
    echo
    echo "Update health check failed."

    rollback

    exit 1
fi


echo


# 6. 결과 출력

echo "[5/5] Update completed"

echo

echo "=== Release Information ==="

echo "Previous version:"
echo "$CURRENT_VERSION"

echo

echo "Current version:"
readlink "$INSTALL_DIR/releases/current"

echo

echo "=== Container Status ==="

docker compose ps

echo

echo "AIDNOS update completed."