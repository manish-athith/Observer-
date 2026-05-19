#!/usr/bin/env bash
set -euo pipefail

repo_root="${OBSERVER_REPO_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
manifest="${OBSERVER_INTEGRITY_MANIFEST:-${repo_root}/secrets/observer-integrity-manifest.sha256}"
mode="${1:-verify}"

tracked_paths=(
  "README.md"
  ".env.example"
  "architecture"
  "config"
  "detections"
  "dashboards"
  "alerting"
  "scripts"
  "testing"
  "automation"
  "docs"
)

create_manifest() {
  install -d -m 0750 "$(dirname "${manifest}")"
  : > "${manifest}"
  for item in "${tracked_paths[@]}"; do
    if [[ -e "${repo_root}/${item}" ]]; then
      find "${repo_root}/${item}" -type f ! -path "*/secrets/*" -print0
    fi
  done | sort -z | xargs -0 sha256sum > "${manifest}"
  chmod 0640 "${manifest}"
  echo "Created integrity manifest: ${manifest}"
}

verify_manifest() {
  if [[ ! -f "${manifest}" ]]; then
    echo "Manifest not found: ${manifest}. Run '$0 create' first." >&2
    exit 2
  fi
  sha256sum -c "${manifest}"
}

case "${mode}" in
  create) create_manifest ;;
  verify) verify_manifest ;;
  *) echo "Usage: $0 [create|verify]" >&2; exit 1 ;;
esac

