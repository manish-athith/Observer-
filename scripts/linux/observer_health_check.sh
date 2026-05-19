#!/usr/bin/env bash
set -euo pipefail

ES_URL="${OBSERVER_ES_URL:-https://127.0.0.1:9200}"
KIBANA_URL="${OBSERVER_KIBANA_URL:-https://127.0.0.1:5601}"
ES_USER="${OBSERVER_ES_USER:-elastic}"
ES_PASS="${OBSERVER_ES_PASS:-}"
CA="/etc/observer/certs/observer-ca.crt"

if [[ -z "${ES_PASS}" ]]; then
  echo "Set OBSERVER_ES_PASS for API checks. Service checks will still run."
fi

systemctl is-active --quiet elasticsearch && echo "OK elasticsearch active" || echo "FAIL elasticsearch inactive"
systemctl is-active --quiet logstash && echo "OK logstash active" || echo "FAIL logstash inactive"
systemctl is-active --quiet kibana && echo "OK kibana active" || echo "FAIL kibana inactive"

if [[ -n "${ES_PASS}" ]]; then
  curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" "${ES_URL}/_cluster/health?pretty"
  curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" "${ES_URL}/_cat/indices/observer-*?v" || true
  curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" -H "kbn-xsrf: observer" "${KIBANA_URL}/api/status" >/dev/null && echo "OK kibana api"
fi

