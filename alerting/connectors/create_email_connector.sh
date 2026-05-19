#!/usr/bin/env bash
set -euo pipefail

KIBANA_URL="${OBSERVER_KIBANA_URL:-https://127.0.0.1:5601}"
ES_USER="${OBSERVER_ES_USER:-elastic}"
ES_PASS="${OBSERVER_ES_PASS:-}"
SMTP_HOST="${OBSERVER_SMTP_HOST:-smtp.example.internal}"
SMTP_PORT="${OBSERVER_SMTP_PORT:-587}"
ALERT_FROM="${OBSERVER_ALERT_FROM:-observer-siem@example.internal}"
SMTP_USER="${OBSERVER_SMTP_USER:-}"
SMTP_PASS="${OBSERVER_SMTP_PASS:-}"
CA="/etc/observer/certs/observer-ca.crt"

if [[ -z "${ES_PASS}" || -z "${SMTP_USER}" || -z "${SMTP_PASS}" ]]; then
  echo "Set OBSERVER_ES_PASS, OBSERVER_SMTP_USER, and OBSERVER_SMTP_PASS." >&2
  exit 1
fi

payload="$(mktemp)"
jq -n \
  --arg name "OBSERVER SOC Email" \
  --arg host "${SMTP_HOST}" \
  --argjson port "${SMTP_PORT}" \
  --arg from "${ALERT_FROM}" \
  --arg user "${SMTP_USER}" \
  --arg pass "${SMTP_PASS}" \
  '{
    name: $name,
    connector_type_id: ".email",
    config: {
      service: "other",
      host: $host,
      port: $port,
      secure: false,
      from: $from
    },
    secrets: {
      user: $user,
      password: $pass
    }
  }' > "${payload}"

curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" \
  -H "kbn-xsrf: observer" -H "Content-Type: application/json" \
  -X POST "${KIBANA_URL}/api/actions/connector" \
  --data-binary @"${payload}"

rm -f "${payload}"

