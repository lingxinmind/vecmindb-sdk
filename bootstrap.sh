#!/usr/bin/env bash
# VecminDB standalone bootstrap: fetch manifest, start the engine, verify health.
# Usage:
#   curl -sSL https://raw.githubusercontent.com/lingxinmind/vecmindb-sdk/main/bootstrap.sh -o bootstrap.sh
#   export VECMIN_ADMIN_KEY=$(openssl rand -hex 16)   # optional; generated if unset
#   bash bootstrap.sh
set -euo pipefail

COMPOSE_FILE="docker-compose.yml"
API="http://localhost:5520"
RAW_URL="https://raw.githubusercontent.com/lingxinmind/vecmindb-sdk/main/${COMPOSE_FILE}"
JSD_URL="https://cdn.jsdelivr.net/gh/lingxinmind/vecmindb-sdk@main/${COMPOSE_FILE}"

command -v docker >/dev/null 2>&1 || {
  echo "ERROR: docker not found. Install Docker 24+ first: https://docs.docker.com/get-docker/"
  exit 1
}
docker compose version >/dev/null 2>&1 || {
  echo "ERROR: 'docker compose' plugin not available. Install docker-compose-plugin."
  exit 1
}

if [ ! -f "${COMPOSE_FILE}" ]; then
  echo "[1/4] Downloading ${COMPOSE_FILE}..."
  curl -fsSL "${RAW_URL}" -o "${COMPOSE_FILE}" || curl -fsSL "${JSD_URL}" -o "${COMPOSE_FILE}"
else
  echo "[1/4] ${COMPOSE_FILE} already present, skipping download."
fi

# Resolve the admin key: honor an already-exported value, otherwise generate one.
if [ -z "${VECMIN_ADMIN_KEY:-}" ]; then
  if command -v openssl >/dev/null 2>&1; then
    VECMIN_ADMIN_KEY="$(openssl rand -hex 16)"
  else
    VECMIN_ADMIN_KEY="$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  fi
  export VECMIN_ADMIN_KEY
fi

# Persist the key next to the manifest so plain `docker compose` commands and
# later sessions still resolve it (compose auto-loads .env). Never overwrite
# an existing .env — the user's key is the source of truth.
if [ ! -f .env ]; then
  printf 'VECMIN_ADMIN_KEY=%s\n' "${VECMIN_ADMIN_KEY}" > .env
  chmod 600 .env 2>/dev/null || true
fi

echo "[2/4] Starting VecminDB (first start pulls the image and loads builtin models)..."
docker compose -f "${COMPOSE_FILE}" up -d

echo "[3/4] Waiting for the readiness probe (builtin model load can take ~30s)..."
healthy=0
for i in $(seq 1 90); do
  if curl -fsS "${API}/healthz/ready" >/dev/null 2>&1; then
    healthy=1
    break
  fi
  sleep 1
done
if [ "${healthy}" -ne 1 ]; then
  echo "ERROR: engine not healthy after 90s. Inspect: docker compose -f ${COMPOSE_FILE} logs --tail 50"
  exit 1
fi
echo "      healthy."

echo "[4/4] Ready."
echo ""
echo "  Admin key : ${VECMIN_ADMIN_KEY}"
echo "              (persisted in ./.env — later 'docker compose' runs reuse it)"
echo "  Dashboard : ${API}/dashboard"
echo ""
echo "  Store a memory:"
echo "    curl -X POST ${API}/api/v1/mcp/message \\"
echo "      -H 'Content-Type: application/json' \\"
echo "      -H \"x-api-key: ${VECMIN_ADMIN_KEY}\" \\"
echo "      -d '{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/call\",\"params\":{\"name\":\"store_memory\",\"arguments\":{\"text\":\"hello memory\",\"agent_id\":\"demo\"}}}'"
echo ""
echo "  Ops      : docker compose -f ${COMPOSE_FILE} ps"
echo "  Logs     : docker compose -f ${COMPOSE_FILE} logs -f vecmindb"
echo "  Upgrade  : docker compose -f ${COMPOSE_FILE} pull && docker compose -f ${COMPOSE_FILE} up -d"
