#!/usr/bin/env bash
set -euo pipefail

backup_root="${OBSERVER_BACKUP_DIR:-/var/backups/observer}"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
target="${backup_root}/observer-config-${stamp}.tar.gz"

install -d -m 0750 "${backup_root}"
tar --warning=no-file-changed --ignore-failed-read -czf "${target}" \
  /etc/observer \
  /etc/elasticsearch/elasticsearch.yml \
  /etc/elasticsearch/jvm.options.d/observer.options \
  /etc/logstash \
  /etc/kibana/kibana.yml

chmod 0640 "${target}"
echo "${target}"

