#!/usr/bin/env bash
set -euo pipefail

ENV_FILE="$(dirname "$0")/../.env.local"

load_env() {
  if [[ -f "$ENV_FILE" ]]; then
    # shellcheck disable=SC1090
    source "$ENV_FILE"
  fi
}

save_env() {
  cat > "$ENV_FILE" <<EOF
APPMSGR_API_KEY="$APPMSGR_API_KEY"
APPMSGR_TENANT_ID="$APPMSGR_TENANT_ID"
APPMSGR_BASE_URL="${APPMSGR_BASE_URL:-https://api.appmsgr.com}"
EOF
  echo ".env.local saved."
}

load_env

if [[ -z "${APPMSGR_API_KEY:-}" ]]; then
  read -rp "AppMsgr API key (appmsgr_live_...): " APPMSGR_API_KEY
fi

if [[ -z "${APPMSGR_TENANT_ID:-}" ]]; then
  read -rp "Tenant ID (UUID): " APPMSGR_TENANT_ID
fi

save_env

cd "$(dirname "$0")/.."

flutter run \
  --dart-define="APPMSGR_API_KEY=$APPMSGR_API_KEY" \
  --dart-define="APPMSGR_TENANT_ID=$APPMSGR_TENANT_ID" \
  --dart-define="APPMSGR_BASE_URL=${APPMSGR_BASE_URL:-https://api.appmsgr.com}" \
  "$@"
