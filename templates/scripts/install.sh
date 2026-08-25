#!/bin/bash

set -e

INSTALL_DIR="/opt/aidnos"

echo "=== AIDNOS Installation ==="

if [ "$EUID" -ne 0 ]; then
    echo "Run as root."
    exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker is not installed."
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "Docker Compose is not available."
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "curl is not installed."
    exit 1
fi

if [ -d "$INSTALL_DIR" ]; then
    echo "Existing installation found."
    echo "Use update.sh instead."
    exit 1
fi


SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGE_DIR="$(dirname "$SCRIPT_DIR")"


echo "Installing files..."

mkdir -p "$INSTALL_DIR"

cp "$PACKAGE_DIR/docker-compose.yml" \
   "$INSTALL_DIR/"

cp "$PACKAGE_DIR/.env.example" \
   "$INSTALL_DIR/"

cp "$PACKAGE_DIR/README.md" \
   "$INSTALL_DIR/"

cp -r "$PACKAGE_DIR/scripts" \
   "$INSTALL_DIR/"


echo "Creating environment file..."

cp "$INSTALL_DIR/.env.example" "$INSTALL_DIR/.env"


echo "Loading Docker images..."

for image in "$PACKAGE_DIR"/images/*.tar
do
    docker load -i "$image"
done


cd "$INSTALL_DIR"


echo "Validating docker compose..."

docker compose config >/dev/null


echo "Starting services..."

docker compose up -d


echo "Running health check..."

echo
./scripts/health-check.sh


echo "Registering aidnos command..."

cat > /usr/local/bin/aidnos <<'EOF'
#!/bin/bash

INSTALL_DIR="/opt/aidnos"

case "$1" in
    start)
        "$INSTALL_DIR/scripts/start.sh"
        ;;
    stop)
        "$INSTALL_DIR/scripts/stop.sh"
        ;;
    status)
        "$INSTALL_DIR/scripts/status.sh"
        ;;
    logs)
        "$INSTALL_DIR/scripts/logs.sh"
        ;;
    *)
        echo "Usage: aidnos {start|stop|status|logs}"
        exit 1
        ;;
esac
EOF

chmod +x /usr/local/bin/aidnos


echo "Registering release..."

RELEASE_VERSION="{{VERSION}}"
RELEASE_DIR="$INSTALL_DIR/releases/$RELEASE_VERSION"

mkdir -p "$RELEASE_DIR"


# 현재 Compose 설정 저장
cp "$INSTALL_DIR/docker-compose.yml" \
"$RELEASE_DIR/docker-compose.yml"


# current 심볼릭 링크 생성
ln -sfn "$RELEASE_VERSION" \
"$INSTALL_DIR/releases/current"


echo
echo "=== Release Information ==="

cat "$RELEASE_DIR/metadata"


echo
echo "=== Container Status ==="

docker compose ps


echo
echo "AIDNOS installation completed."