#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    echo "Run as root with sudo -E." >&2
    exit 1
  fi
}

random_key() {
  openssl rand -base64 48 | tr -d '\n'
}

write_env_file() {
  install -d -m 0750 /etc/observer
  local env_file="/etc/observer/observer.env"
  local saved_objects_key="${OBSERVER_KIBANA_SAVED_OBJECTS_KEY:-$(random_key)}"
  local reporting_key="${OBSERVER_KIBANA_REPORTING_KEY:-$(random_key)}"
  local security_key="${OBSERVER_KIBANA_SECURITY_KEY:-$(random_key)}"

  cat > "${env_file}" <<EOF
OBSERVER_CLUSTER_NAME=${OBSERVER_CLUSTER_NAME:-observer-siem}
OBSERVER_NODE_NAME=${OBSERVER_NODE_NAME:-observer-elk-01}
OBSERVER_ELK_IP=${OBSERVER_ELK_IP:-127.0.0.1}
OBSERVER_ES_URL=${OBSERVER_ES_URL:-https://127.0.0.1:9200}
OBSERVER_LOGSTASH_USER=${OBSERVER_LOGSTASH_USER:-observer_logstash_writer}
OBSERVER_LOGSTASH_PASS=${OBSERVER_LOGSTASH_PASS:-}
OBSERVER_KIBANA_SYSTEM_PASS=${OBSERVER_KIBANA_SYSTEM_PASS:-}
OBSERVER_KIBANA_SAVED_OBJECTS_KEY=${saved_objects_key}
OBSERVER_KIBANA_REPORTING_KEY=${reporting_key}
OBSERVER_KIBANA_SECURITY_KEY=${security_key}
EOF
  chmod 0640 "${env_file}"
  chown root:root "${env_file}"
}

generate_certs() {
  local cert_dir="/etc/observer/certs"
  local ip="${OBSERVER_ELK_IP:-127.0.0.1}"
  install -d -m 0750 "${cert_dir}"

  if [[ ! -f "${cert_dir}/observer-ca.crt" ]]; then
    openssl genrsa -out "${cert_dir}/observer-ca.key" 4096
    openssl req -x509 -new -nodes -key "${cert_dir}/observer-ca.key" -sha256 -days 3650 \
      -subj "/C=US/O=OBSERVER/OU=SOC/CN=OBSERVER-CA" \
      -out "${cert_dir}/observer-ca.crt"
  fi

  cat > "${cert_dir}/observer-server.cnf" <<EOF
[req]
distinguished_name=req_distinguished_name
req_extensions=v3_req
prompt=no
[req_distinguished_name]
C=US
O=OBSERVER
OU=SOC
CN=observer-elk-01
[v3_req]
keyUsage=keyEncipherment,digitalSignature
extendedKeyUsage=serverAuth
subjectAltName=@alt_names
[alt_names]
DNS.1=observer-elk-01
DNS.2=localhost
IP.1=${ip}
IP.2=127.0.0.1
EOF

  for service in elasticsearch kibana logstash; do
    if [[ ! -f "${cert_dir}/${service}.crt" ]]; then
      openssl genrsa -out "${cert_dir}/${service}.key" 4096
      openssl req -new -key "${cert_dir}/${service}.key" -out "${cert_dir}/${service}.csr" -config "${cert_dir}/observer-server.cnf"
      openssl x509 -req -in "${cert_dir}/${service}.csr" -CA "${cert_dir}/observer-ca.crt" -CAkey "${cert_dir}/observer-ca.key" \
        -CAcreateserial -out "${cert_dir}/${service}.crt" -days 825 -sha256 -extensions v3_req -extfile "${cert_dir}/observer-server.cnf"
    fi
  done

  cat > "${cert_dir}/observer-endpoint.cnf" <<'EOF'
[req]
distinguished_name=req_distinguished_name
req_extensions=v3_req
prompt=no
[req_distinguished_name]
C=US
O=OBSERVER
OU=Windows Endpoints
CN=observer-endpoint-client
[v3_req]
keyUsage=digitalSignature,keyEncipherment
extendedKeyUsage=clientAuth
EOF

  if [[ ! -f "${cert_dir}/observer-endpoint.crt" ]]; then
    openssl genrsa -out "${cert_dir}/observer-endpoint.key" 4096
    openssl req -new -key "${cert_dir}/observer-endpoint.key" -out "${cert_dir}/observer-endpoint.csr" -config "${cert_dir}/observer-endpoint.cnf"
    openssl x509 -req -in "${cert_dir}/observer-endpoint.csr" -CA "${cert_dir}/observer-ca.crt" -CAkey "${cert_dir}/observer-ca.key" \
      -CAcreateserial -out "${cert_dir}/observer-endpoint.crt" -days 397 -sha256 -extensions v3_req -extfile "${cert_dir}/observer-endpoint.cnf"
  fi

  openssl pkcs8 -inform PEM -in "${cert_dir}/logstash.key" -topk8 -nocrypt -out "${cert_dir}/logstash.pkcs8.key"
  chmod 0755 "${cert_dir}"
  chmod 0644 "${cert_dir}"/*.crt
  chmod 0600 "${cert_dir}/observer-ca.key" "${cert_dir}/observer-endpoint.key"
  chmod 0640 "${cert_dir}/elasticsearch.key" "${cert_dir}/kibana.key" "${cert_dir}/logstash.key" "${cert_dir}/logstash.pkcs8.key"
  chown root:elasticsearch "${cert_dir}/elasticsearch.key" "${cert_dir}/elasticsearch.crt"
  chown root:kibana "${cert_dir}/kibana.key" "${cert_dir}/kibana.crt"
  chown root:logstash "${cert_dir}/logstash.key" "${cert_dir}/logstash.pkcs8.key" "${cert_dir}/logstash.crt"
  chown root:root "${cert_dir}/observer-ca.key" "${cert_dir}/observer-endpoint.key"
}

deploy_configs() {
  install -m 0640 "${repo_root}/config/elasticsearch/elasticsearch.yml" /etc/elasticsearch/elasticsearch.yml
  install -d -m 0755 /etc/elasticsearch/jvm.options.d
  install -m 0644 "${repo_root}/config/elasticsearch/jvm.options.d/observer.options" /etc/elasticsearch/jvm.options.d/observer.options
  chown root:elasticsearch /etc/elasticsearch/elasticsearch.yml /etc/elasticsearch/jvm.options.d/observer.options

  install -m 0640 "${repo_root}/config/kibana/kibana.yml" /etc/kibana/kibana.yml
  chown root:kibana /etc/kibana/kibana.yml

  install -m 0644 "${repo_root}/config/logstash/logstash.yml" /etc/logstash/logstash.yml
  install -m 0644 "${repo_root}/config/logstash/pipelines.yml" /etc/logstash/pipelines.yml
  install -d -m 0755 /etc/logstash/conf.d /etc/logstash/patterns
  install -m 0644 "${repo_root}"/config/logstash/conf.d/*.conf /etc/logstash/conf.d/
  install -m 0644 "${repo_root}/config/logstash/patterns/observer" /etc/logstash/patterns/observer
  install -m 0644 "${repo_root}/config/logstash/observer-iocs.yml" /etc/logstash/observer-iocs.yml
  chown -R root:logstash /etc/logstash
}

systemd_env_overrides() {
  for service in elasticsearch logstash kibana; do
    install -d -m 0755 "/etc/systemd/system/${service}.service.d"
    cat > "/etc/systemd/system/${service}.service.d/observer-env.conf" <<'EOF'
[Service]
EnvironmentFile=/etc/observer/observer.env
EOF
  done
  systemctl daemon-reload
}

systemd_security_overrides() {
  for service in elasticsearch logstash kibana; do
    install -d -m 0755 "/etc/systemd/system/${service}.service.d"
    cat > "/etc/systemd/system/${service}.service.d/observer-hardening.conf" <<'EOF'
[Service]
NoNewPrivileges=true
PrivateTmp=true
ProtectHome=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
RestrictSUIDSGID=true
LockPersonality=true
RestrictAddressFamilies=AF_UNIX AF_INET AF_INET6
SystemCallArchitectures=native
EOF
  done
  systemctl daemon-reload
}

firewall_rules() {
  local endpoints="${OBSERVER_ALLOWED_ENDPOINT_CIDR:-192.168.56.0/24}"
  local soc="${OBSERVER_ALLOWED_SOC_CIDR:-192.168.56.0/24}"
  local admin="${OBSERVER_ALLOWED_ADMIN_CIDR:-${soc}}"
  ufw default deny incoming
  ufw default allow outgoing
  ufw allow from "${endpoints}" to any port 5044 proto tcp comment "OBSERVER Filebeat to Logstash"
  ufw allow from "${soc}" to any port 5601 proto tcp comment "OBSERVER Kibana"
  ufw allow from "${admin}" to any port 22 proto tcp comment "OBSERVER SSH admin"
  ufw allow from "${admin}" to any port 9200 proto tcp comment "OBSERVER Elasticsearch admin"
  ufw --force enable
}

main() {
  require_root
  write_env_file
  generate_certs
  deploy_configs
  systemd_env_overrides
  systemd_security_overrides
  firewall_rules
  systemctl enable elasticsearch logstash kibana
  echo "Configuration deployed. Run scripts/linux/bootstrap_elasticsearch.sh next."
}

main "$@"
