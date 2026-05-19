#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ES_URL="${OBSERVER_ES_URL:-https://127.0.0.1:9200}"
ES_USER="${OBSERVER_ES_USER:-elastic}"
ES_PASS="${OBSERVER_ES_PASS:-}"
LOGSTASH_USER="${OBSERVER_LOGSTASH_USER:-observer_logstash_writer}"
LOGSTASH_PASS="${OBSERVER_LOGSTASH_PASS:-}"
KIBANA_PASS="${OBSERVER_KIBANA_SYSTEM_PASS:-}"
CA="/etc/observer/certs/observer-ca.crt"

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run as root with sudo -E." >&2
    exit 1
  fi
  if [[ -z "${ES_PASS}" || -z "${LOGSTASH_PASS}" || -z "${KIBANA_PASS}" ]]; then
    echo "Set OBSERVER_ES_PASS, OBSERVER_LOGSTASH_PASS, and OBSERVER_KIBANA_SYSTEM_PASS before running." >&2
    exit 1
  fi
}

api() {
  local method="$1"
  local path="$2"
  local body="${3:-}"
  if [[ -n "${body}" ]]; then
    curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" -H "Content-Type: application/json" -X "${method}" "${ES_URL}${path}" --data-binary @"${body}"
  else
    curl --fail --silent --show-error --cacert "${CA}" -u "${ES_USER}:${ES_PASS}" -X "${method}" "${ES_URL}${path}"
  fi
}

wait_for_es() {
  systemctl restart elasticsearch
  for _ in {1..60}; do
    if curl --silent --cacert "${CA}" "${ES_URL}" >/dev/null; then
      return 0
    fi
    sleep 5
  done
  echo "Elasticsearch did not become reachable." >&2
  exit 1
}

set_builtin_passwords() {
  printf 'y\n%s\n%s\n' "${ES_PASS}" "${ES_PASS}" | /usr/share/elasticsearch/bin/elasticsearch-reset-password -u elastic -i >/dev/null
  printf 'y\n%s\n%s\n' "${KIBANA_PASS}" "${KIBANA_PASS}" | /usr/share/elasticsearch/bin/elasticsearch-reset-password -u kibana_system -i >/dev/null
}

load_security_objects() {
  api PUT "/_ilm/policy/observer-winlog-ilm" "${repo_root}/config/elasticsearch/ilm/observer-winlog-ilm.json" >/dev/null
  api PUT "/_index_template/observer-winlog-template" "${repo_root}/config/elasticsearch/templates/observer-winlog-template.json" >/dev/null

  jq -c 'to_entries[]' "${repo_root}/config/elasticsearch/roles/observer-roles.json" | while read -r row; do
    local name body
    name="$(jq -r '.key' <<< "${row}")"
    body="$(mktemp)"
    jq '.value' <<< "${row}" > "${body}"
    api PUT "/_security/role/${name}" "${body}" >/dev/null
    rm -f "${body}"
  done

  tmp_user="$(mktemp)"
  jq -n --arg password "${LOGSTASH_PASS}" --arg role "${LOGSTASH_USER}" '{password:$password, roles:[$role], full_name:"OBSERVER Logstash Writer", enabled:true}' > "${tmp_user}"
  api PUT "/_security/user/${LOGSTASH_USER}" "${tmp_user}" >/dev/null
  rm -f "${tmp_user}"
}

start_services() {
  systemctl restart kibana logstash
  systemctl --no-pager status elasticsearch kibana logstash
}

main() {
  require_root
  wait_for_es
  set_builtin_passwords
  load_security_objects
  start_services
  echo "Elasticsearch bootstrap complete."
}

main "$@"
