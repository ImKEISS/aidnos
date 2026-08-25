#!/bin/bash

set -e

VERSION="$1"
FORCE=false

# 0. Version 검증

if [ -z "$VERSION" ]; then
  echo "Usage: ./scripts/build-release.sh <version> [--force]"
  exit 1
fi

if [[ ! "$VERSION" =~ ^v[0-9]+(-[0-9]+)?$ ]]; then
  echo "Invalid version format: $VERSION"
  echo "Example: v2"
  exit 1
fi

if [ "$2" = "--force" ]; then
  FORCE=true
elif [ -n "$2" ]; then
  echo "Unknown option: $2"
  echo "Usage: ./scripts/build-release.sh <version> [--force]"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

RELEASE_DIR="$PROJECT_DIR/releases/$VERSION"
IMAGE_DIR="$RELEASE_DIR/images"
PACKAGE="$PROJECT_DIR/aidnos-release-$VERSION.tar.gz"
TEMPLATE_DIR="$PROJECT_DIR/templates"


echo "=== Build Release $VERSION ==="
echo


# 1. 기존 Release 존재 여부 확인

echo "[1/8] Check Existing Release"

if [ -d "$RELEASE_DIR" ]; then
  if [ "$FORCE" = true ]; then
    echo
    echo "Release $VERSION already exists."
    echo
    echo "Rebuilding this release will delete:"
    echo "  $RELEASE_DIR"
    echo

    read -r -p "Are you sure? [y/N]: " CONFIRM

    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
      echo "Release build aborted."
      exit 1
    fi

    echo
    echo "Removing existing release..."
    rm -rf "$RELEASE_DIR"

  else
    echo "Release directory already exists: $RELEASE_DIR"
    echo
    echo "Release build aborted."
    echo
    echo "If you intentionally want to rebuild this release, use:"
    echo "./scripts/build-release.sh $VERSION --force"
    exit 1
  fi
fi


# 2. Release 디렉터리 생성

echo "[2/8] Create Release Directory"

mkdir -p "$IMAGE_DIR"
mkdir -p "$RELEASE_DIR/scripts"


# 3. Docker Image Build

echo "[3/8] Build Docker Images"

docker build -t aidnos/frontend:$VERSION "$PROJECT_DIR/frontend"

docker build -t aidnos/api-gateway:$VERSION "$PROJECT_DIR/api-gateway"

docker build -t aidnos/service-a:$VERSION "$PROJECT_DIR/service-a"

docker build -t aidnos/service-b:$VERSION "$PROJECT_DIR/service-b"


docker image inspect postgres:18 >/dev/null 2>&1 \
  || docker pull postgres:18



# 4. Release 파일 생성

echo "[4/8] Create Release Files"


# docker-compose.yml 생성

sed "s/{{VERSION}}/$VERSION/g" \
  "$TEMPLATE_DIR/docker-compose.yml" \
  > "$RELEASE_DIR/docker-compose.yml"


# .env.example 복사

cp "$TEMPLATE_DIR/.env.example" \
  "$RELEASE_DIR/.env.example"


# README.md 생성

sed "s/{{VERSION}}/$VERSION/g" \
  "$TEMPLATE_DIR/README.md" \
  > "$RELEASE_DIR/README.md"


# Release Script 복사

if [ -d "$TEMPLATE_DIR/scripts" ]; then

  mkdir -p "$RELEASE_DIR/scripts"

  for script in "$TEMPLATE_DIR/scripts/"*
  do
    filename=$(basename "$script")

    sed "s/{{VERSION}}/$VERSION/g" \
      "$script" \
      > "$RELEASE_DIR/scripts/$filename"

    chmod +x "$RELEASE_DIR/scripts/$filename"
  done

fi



# 5. Image Export

echo "[5/8] Export Docker Images"


docker save -o "$IMAGE_DIR/frontend-$VERSION.tar" \
  aidnos/frontend:$VERSION


docker save -o "$IMAGE_DIR/api-gateway-$VERSION.tar" \
  aidnos/api-gateway:$VERSION


docker save -o "$IMAGE_DIR/service-a-$VERSION.tar" \
  aidnos/service-a:$VERSION


docker save -o "$IMAGE_DIR/service-b-$VERSION.tar" \
  aidnos/service-b:$VERSION


docker save -o "$IMAGE_DIR/postgres-18.tar" \
  postgres:18



# 6. Compose 검증

echo "[6/8] Validate Release Compose"

(
  cd "$RELEASE_DIR"
  docker compose config
)



# 7. Release 패키지 압축

echo "[7/8] Create Release Package"

rm -f "$PACKAGE"

tar -czf "$PACKAGE" -C "$PROJECT_DIR/releases" "$VERSION"



# 8. Release Build 완료

echo

echo "[8/8] Release Build Complete"

echo

echo "Release package created:"
echo "$PACKAGE"