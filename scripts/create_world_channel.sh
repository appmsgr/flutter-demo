#!/usr/bin/env bash
# Creates a world channel and prints the channel ID.
# Usage: ./scripts/create_world_channel.sh
set -euo pipefail

ENV_FILE="$(dirname "$0")/../.env.local"
[[ -f "$ENV_FILE" ]] && source "$ENV_FILE"

: "${APPMSGR_API_KEY:?Set APPMSGR_API_KEY or run run_demo.sh first}"
: "${APPMSGR_TENANT_ID:?Set APPMSGR_TENANT_ID or run run_demo.sh first}"
BASE_URL="${APPMSGR_BASE_URL:-https://api.appmsgr.com}"

curl -s -X POST "$BASE_URL/api/v1/tenants/$APPMSGR_TENANT_ID/channels" \
  -H "X-API-Key: $APPMSGR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"name":"World","type":"world","scope":"global"}' | python3 -m json.tool
