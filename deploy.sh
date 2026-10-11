#!/usr/bin/env bash
set -euo pipefail

SERVER="${SERVER:-grupo2@146.83.216.166}"
REMOTE_DIR="${REMOTE_DIR:-nexo_corte}"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SSH_OPTIONS=(-o ConnectTimeout=15 -o ServerAliveInterval=15 -o ServerAliveCountMax=3)
if [[ "${SSH_DEBUG:-0}" == "1" ]]; then SSH_OPTIONS+=(-v); fi
SPINNER_PID=""
TOTAL_STARTED=$SECONDS

stop_spinner() {
  if [[ -n "$SPINNER_PID" ]]; then
    kill "$SPINNER_PID" 2>/dev/null || true
    wait "$SPINNER_PID" 2>/dev/null || true
    SPINNER_PID=""
  fi
}

trap stop_spinner EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

show_progress() {
  local label="$1" started="$2" frame=0
  while true; do
    # No borrar ni sobrescribir líneas: SSH puede pedir contraseña o confirmación.
    if ((frame > 0 && frame % 10 == 0)); then
      printf '\n  ... %s · %ss transcurridos\n' "$label" "$((SECONDS - started))" >&2
    fi
    frame=$((frame + 1))
    sleep 1
  done
}

run_step() {
  local label="$1" started=$SECONDS status
  shift
  printf '\n==> %s\n' "$label"
  show_progress "$label" "$started" &
  SPINNER_PID=$!
  # El comando sigue en primer plano para permitir contraseñas de SSH.
  if "$@"; then status=0; else status=$?; fi
  stop_spinner
  if ((status != 0)); then
    printf '!! Falló: %s (código %s, %ss).\n' "$label" "$status" "$((SECONDS - started))" >&2
    return "$status"
  fi
  printf '✓ %s completado en %ss\n' "$label" "$((SECONDS - started))"
}

echo "==> Servidor: $SERVER   Carpeta: ~/$REMOTE_DIR"
echo "    SSH: 15s para la conexión inicial; autenticación y comandos pueden tardar más."
echo "    SSH puede pedir la contraseña del servidor o confirmar su clave."
echo "    Para ver detalles de conexión: SSH_DEBUG=1 ./deploy.sh"

run_step "[1/6] Conectando por SSH y preparando carpeta" \
  ssh "${SSH_OPTIONS[@]}" "$SERVER" "mkdir -p '$REMOTE_DIR'"

if run_step "[2/6] Verificando .env en el servidor" \
  ssh "${SSH_OPTIONS[@]}" "$SERVER" "test -f '$REMOTE_DIR/.env'"; then
  :
else
  status=$?
  if ((status == 1)); then
    echo "!! Falta ~/$REMOTE_DIR/.env en el servidor."
    echo "   Crealo una sola vez con los valores de .env.server.example:"
    echo "     scp .env.server.example $SERVER:$REMOTE_DIR/.env   # y luego editalo"
  else
    echo "!! No se pudo verificar .env. Revisa el error de SSH mostrado arriba." >&2
  fi
  exit "$status"
fi

run_step "[3/6] Copiando docker-compose" \
  scp "${SSH_OPTIONS[@]}" "$SCRIPT_DIR/docker-compose.server.yml" "$SERVER:$REMOTE_DIR/docker-compose.yml"

run_step "[4/6] Descargando imágenes (Docker mostrará el progreso)" \
  ssh "${SSH_OPTIONS[@]}" "$SERVER" "cd '$REMOTE_DIR' && docker-compose pull"

echo "    El backend espera que MySQL pase su comprobación de salud."
if run_step "[5/6] Iniciando contenedores y esperando a MySQL" \
  ssh "${SSH_OPTIONS[@]}" "$SERVER" "cd '$REMOTE_DIR' && docker-compose up -d"; then
  :
else
  status=$?
  echo "==> Diagnóstico del arranque: estado y últimos mensajes de MySQL"
  ssh "${SSH_OPTIONS[@]}" "$SERVER" \
    "cd '$REMOTE_DIR' && docker-compose ps && docker-compose logs --tail=50 corte-db" || true
  exit "$status"
fi

run_step "[6/6] Consultando estado final" \
  ssh "${SSH_OPTIONS[@]}" "$SERVER" "cd '$REMOTE_DIR' && docker-compose ps"

echo "==> Listo en $((SECONDS - TOTAL_STARTED))s -> https://corte-cuellonegro.inf.uach.cl"
