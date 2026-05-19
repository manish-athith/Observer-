#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

jq empty "${repo_root}/config/elasticsearch/ilm/observer-winlog-ilm.json"
jq empty "${repo_root}/config/elasticsearch/templates/observer-winlog-template.json"
jq empty "${repo_root}/config/elasticsearch/roles/observer-roles.json"

while IFS= read -r line; do
  [[ -z "${line}" ]] && continue
  jq empty <<< "${line}"
done < "${repo_root}/detections/kibana/observer-rules.ndjson"

while IFS= read -r line; do
  [[ -z "${line}" ]] && continue
  jq empty <<< "${line}"
done < "${repo_root}/dashboards/kibana/observer-dashboards.ndjson"

while IFS= read -r line; do
  [[ -z "${line}" ]] && continue
  for field in visState panelsJSON optionsJSON; do
    value="$(jq -r --arg field "${field}" '.attributes[$field] // empty' <<< "${line}")"
    if [[ -n "${value}" ]]; then
      jq empty <<< "${value}"
    fi
  done
  search_source="$(jq -r '.attributes.kibanaSavedObjectMeta.searchSourceJSON // empty' <<< "${line}")"
  if [[ -n "${search_source}" ]]; then
    jq empty <<< "${search_source}"
  fi
done < "${repo_root}/dashboards/kibana/observer-dashboards.ndjson"

rule_count="$(grep -cve '^[[:space:]]*$' "${repo_root}/detections/kibana/observer-rules.ndjson")"
dashboard_count="$(grep -cve '^[[:space:]]*$' "${repo_root}/dashboards/kibana/observer-dashboards.ndjson")"
if [[ "${rule_count}" -lt 20 ]]; then
  echo "Expected at least 20 detection rules, found ${rule_count}" >&2
  exit 1
fi
if [[ "${dashboard_count}" -lt 29 ]]; then
  echo "Expected at least 29 dashboard saved objects, found ${dashboard_count}" >&2
  exit 1
fi

echo "OBSERVER static validation passed."
