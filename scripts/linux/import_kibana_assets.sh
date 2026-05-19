#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
KIBANA_URL="${OBSERVER_KIBANA_URL:-https://127.0.0.1:5601}"
ES_USER="${OBSERVER_ES_USER:-elastic}"
ES_PASS="${OBSERVER_ES_PASS:-}"
CA="/etc/observer/certs/observer-ca.crt"

if [[ -z "${ES_PASS}" ]]; then
  echo "Set OBSERVER_ES_PASS before importing Kibana assets." >&2
  exit 1
fi

curl_kibana() {
  curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" -H "kbn-xsrf: observer" "$@"
}

for _ in {1..60}; do
  if curl_kibana "${KIBANA_URL}/api/status" >/dev/null; then
    break
  fi
  sleep 5
done

curl_kibana -X POST "${KIBANA_URL}/api/data_views/data_view" \
  -H "Content-Type: application/json" \
  --data '{"data_view":{"title":"observer-winlog-*","name":"OBSERVER Windows Telemetry","timeFieldName":"@timestamp"}}' || true

curl_kibana -X POST "${KIBANA_URL}/api/saved_objects/_import?overwrite=true" \
  --form "file=@${repo_root}/dashboards/kibana/observer-dashboards.ndjson"

curl_kibana -X POST "${KIBANA_URL}/api/detection_engine/rules/_import?overwrite=true" \
  --form "file=@${repo_root}/detections/kibana/observer-rules.ndjson"

echo "Kibana dashboards and detection rules imported."

