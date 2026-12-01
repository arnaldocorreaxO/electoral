#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/home/acor/electoral/app"
VENV_PIP="/home/acor/electoral/.env/bin/pip"
VENV_PYTHON="/home/acor/electoral/.env/bin/python"
SERVICE_NAME="electoral-web.service"

echo "=== [Electoral] Iniciando actualización ==="
cd "$APP_DIR"

echo "[1/5] Descargando últimos cambios de Git..."
git pull --ff-only

if [ -f "$APP_DIR/requirements.txt" ] && [ -x "$VENV_PIP" ]; then
    echo "[2/5] Verificando dependencias Python..."
    "$VENV_PIP" install -r "$APP_DIR/requirements.txt"
fi

echo "[3/5] Aplicando migraciones de Django..."
"$VENV_PYTHON" manage.py migrate --noinput

echo "[4/5] Recolectando archivos estáticos..."
"$VENV_PYTHON" manage.py collectstatic --noinput

echo "[5/5] Reiniciando servicio $SERVICE_NAME..."
systemctl restart "$SERVICE_NAME"
systemctl is-active "$SERVICE_NAME"
echo "=== [Electoral] Actualización completada ==="

