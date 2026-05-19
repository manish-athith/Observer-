#!/usr/bin/env bash
set -euo pipefail

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run as root with sudo -E." >&2
    exit 1
  fi
}

install_stack() {
  local major="${OBSERVER_STACK_MAJOR:-9.x}"
  local version="${OBSERVER_STACK_VERSION:-}"

  apt-get update
  apt-get install -y curl wget gpg apt-transport-https ca-certificates jq ufw openssl unzip

  install -d -m 0755 /usr/share/keyrings
  wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | gpg --dearmor -o /usr/share/keyrings/elastic-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/elastic-keyring.gpg] https://artifacts.elastic.co/packages/${major}/apt stable main" > "/etc/apt/sources.list.d/elastic-${major}.list"

  apt-get update
  if [[ -n "${version}" ]]; then
    apt-get install -y "elasticsearch=${version}" "logstash=${version}" "kibana=${version}" "filebeat=${version}"
  else
    apt-get install -y elasticsearch logstash kibana filebeat
  fi
}

configure_os() {
  sysctl -w vm.max_map_count=262144
  echo "vm.max_map_count=262144" > /etc/sysctl.d/99-observer-elasticsearch.conf

  install -d -m 0755 /etc/systemd/system/elasticsearch.service.d
  cat > /etc/systemd/system/elasticsearch.service.d/override.conf <<'EOF'
[Service]
LimitMEMLOCK=infinity
EOF

  systemctl daemon-reload
}

main() {
  require_root
  install_stack
  configure_os
  echo "Elastic packages installed. Run scripts/linux/deploy_observer_configs.sh next."
}

main "$@"

