# OBSERVER Sovereign Defense Hardening

## Purpose

This profile moves OBSERVER toward a high-assurance, sovereign, air-gap-ready security monitoring posture. It does not claim that the platform is certified for classified or military use; certification requires formal accreditation, supply-chain review, environmental controls, and organization-specific authority to operate. The goal is to provide strong technical controls that are appropriate for a national-defense-style lab or protected enterprise enclave.

## Security Principles

| Principle | Implementation |
| --- | --- |
| Identity before ingestion | Filebeat must present a client certificate to Logstash |
| Encrypt every administrative path | Elasticsearch, Kibana, and Logstash use TLS |
| Deny by default | UFW blocks inbound traffic except approved CIDRs and ports |
| Minimum privilege | Dedicated Logstash writer role and analyst roles |
| Tamper visibility | Audit logs, Windows tamper detections, and integrity manifests |
| Operational sovereignty | No required cloud dependencies after packages and binaries are staged |
| Evidence preservation | Immutable-style backups and hash manifests are generated for controlled assets |

## High-Assurance Deployment Procedure

1. Build the VMware network as an isolated enclave.
2. Stage Elastic packages, Sysmon, Filebeat, and this repository from trusted media.
3. Install ELK with `scripts/linux/install_elk_ubuntu.sh`.
4. Deploy OBSERVER configs with `scripts/linux/deploy_observer_configs.sh`.
5. Apply host hardening with `scripts/linux/apply_host_hardening.sh`.
6. Bootstrap Elasticsearch security with `scripts/linux/bootstrap_elasticsearch.sh`.
7. Export endpoint cert bundle with `scripts/linux/export_endpoint_cert_bundle.sh`.
8. Transfer endpoint files using controlled media.
9. Install endpoints with `scripts/windows/Install-ObserverEndpoint.ps1`.
10. Create the integrity manifest with `scripts/linux/observer_integrity_check.sh create`.
11. Import dashboards and rules.
12. Run safe validation telemetry and document results.

## Mutual TLS Ingestion

Logstash now requires client certificates on port `5044/TCP`. Filebeat is configured with:

```yaml
ssl.certificate_authorities: ["C:/Program Files/Filebeat/certs/observer-ca.crt"]
ssl.certificate: "C:/Program Files/Filebeat/certs/observer-endpoint.crt"
ssl.key: "C:/Program Files/Filebeat/certs/observer-endpoint.key"
```

The default bundle uses a shared endpoint client certificate for fast lab deployment. For a stricter production enclave, issue one certificate per endpoint and revoke certificates during host retirement or compromise.

## Linux Hardening

Run:

```bash
sudo bash scripts/linux/apply_host_hardening.sh
```

This applies:

- Kernel and network sysctl hardening.
- Auditd rules for OBSERVER configs, Elastic binaries, logs, SSH, sudo, and identity files.
- Fail2ban SSH protection.
- AppArmor and unattended security update support.
- Chrony time synchronization support.

## Windows Hardening

The endpoint installer applies `Set-ObserverEndpointHardening.ps1` by default. It enables:

- Process creation, logon, account, audit policy, and system integrity auditing.
- PowerShell script block, module, and transcription logging.
- Microsoft Defender behavior monitoring, cloud reporting, PUA protection, and controlled folder access.
- Filebeat private key ACL restrictions.
- Local firewall rules to limit Filebeat exposure.

Use `-SkipEndpointHardening` only when domain GPO already enforces equivalent or stronger controls.

## Integrity Verification

Create a baseline:

```bash
sudo bash scripts/linux/observer_integrity_check.sh create
```

Verify:

```bash
sudo bash scripts/linux/observer_integrity_check.sh verify
```

The cron profile runs verification every 15 minutes and writes to `/var/log/observer-integrity.log`.

## Tamper Detection Coverage

Additional critical detections include:

- Windows event log clearing.
- Sysmon or Filebeat service interruption.
- Audit policy weakening.
- Privileged account or group change.
- Security tool suppression commands.

## Air-Gapped Operation Notes

For a sovereign enclave, mirror these artifacts internally:

- Elastic APT packages and GPG key.
- Sysmon zip from a trusted staging process.
- Filebeat Windows zip.
- Ubuntu package repository or offline deb bundle.
- This repository with signed release archive and hash manifest.

Do not allow endpoints to reach the internet. Only allow endpoint-to-Logstash `5044/TCP`, analyst-to-Kibana `5601/TCP`, and approved admin access.

## Accreditation Gap

Before using OBSERVER in a regulated defense environment, complete:

- Formal threat model.
- Supply-chain validation.
- Vulnerability scanning.
- Backup and restore exercise.
- RBAC review.
- Log retention approval.
- Incident response tabletop.
- Change-control board approval.
- Authority-to-operate documentation.

