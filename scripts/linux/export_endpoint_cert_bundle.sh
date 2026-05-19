#!/usr/bin/env bash
set -euo pipefail

cert_dir="${OBSERVER_CERT_DIR:-/etc/observer/certs}"
out_dir="${OBSERVER_ENDPOINT_BUNDLE_DIR:-/var/lib/observer/endpoint-bundles}"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
bundle="${out_dir}/observer-endpoint-cert-bundle-${stamp}.tar.gz"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root because endpoint certificate material is protected." >&2
  exit 1
fi

for file in observer-ca.crt observer-endpoint.crt observer-endpoint.key; do
  if [[ ! -f "${cert_dir}/${file}" ]]; then
    echo "Missing ${cert_dir}/${file}. Run deploy_observer_configs.sh first." >&2
    exit 1
  fi
done

install -d -m 0750 "${out_dir}"
tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

install -m 0644 "${cert_dir}/observer-ca.crt" "${tmp}/observer-ca.crt"
install -m 0644 "${cert_dir}/observer-endpoint.crt" "${tmp}/observer-endpoint.crt"
install -m 0600 "${cert_dir}/observer-endpoint.key" "${tmp}/observer-endpoint.key"
sha256sum "${tmp}"/* > "${tmp}/SHA256SUMS"

tar -C "${tmp}" -czf "${bundle}" .
chmod 0600 "${bundle}"
sha256sum "${bundle}" > "${bundle}.sha256"

echo "Endpoint bundle: ${bundle}"
echo "Checksum: ${bundle}.sha256"

