# OBSERVER

## Product Statement

OBSERVER is a live response SIEM platform for Windows security monitoring. It is built to behave like a compact enterprise SOC: endpoints produce real telemetry, Logstash normalizes and enriches the data, Elasticsearch stores it with lifecycle controls, Kibana presents investigation dashboards, and detection rules drive alert triage and incident response.

OBSERVER is a production-style ELK SIEM build for VMware labs and small enterprise security monitoring environments. It collects Windows endpoint telemetry with Sysmon and Filebeat, forwards events to Logstash, stores normalized ECS-aligned events in Elasticsearch, and exposes SOC dashboards, detections, alerting workflows, and incident response runbooks in Kibana.

This repository is designed for a dedicated Ubuntu Server 22.04 ELK node and Windows Server 2019/2022 plus Windows 10/11 endpoints on an isolated internal network.

## Product Modules

| Module | Purpose |
| --- | --- |
| OBSERVER Ingest | Sysmon and Windows Event Log collection with Filebeat over TLS |
| OBSERVER Pipeline | Logstash parsing, ECS normalization, enrichment, IOC tagging, and MITRE tagging |
| OBSERVER Store | Elasticsearch index templates, ILM, RBAC, and secure HTTPS APIs |
| OBSERVER Console | Kibana dashboards for command-center monitoring and deep investigation |
| OBSERVER Detect | Kibana detection rules for PowerShell, credential access, lateral movement, persistence, LOLBins, ransomware indicators, beaconing, and brute force |
| OBSERVER Respond | Alert routing, playbooks, analyst guides, and incident response workflow |
| OBSERVER Validate | Safe lab telemetry scripts and repeatable asset validation checks |
| OBSERVER Sovereign Defense | Air-gapped operation, mTLS ingestion, audit logging, host hardening, and integrity verification |

## Current Stack Baseline

Elastic currently publishes 9.x package repositories and requires matching versions across Elasticsearch, Logstash, Kibana, and Beats. OBSERVER therefore uses the Elastic 9.x APT repository by default and keeps the installed package version configurable through `OBSERVER_STACK_VERSION`.

## Repository Layout

```text
architecture/               Enterprise design, topology, data-flow diagrams
config/elasticsearch/        Elasticsearch node, ILM, templates, roles
config/filebeat/             Windows Filebeat configuration using winlog input
config/kibana/               Kibana service configuration
config/logstash/             Logstash service, pipelines, grok patterns
config/sysmon/               Sysmon XML configuration
detections/kibana/           Importable Kibana detection rules
dashboards/kibana/           Importable Kibana saved object exports
alerting/                    Connectors, routing, playbooks
scripts/linux/               Ubuntu installation, deployment, health, backup
scripts/windows/             Sysmon/Filebeat install and validation scripts
testing/                     Safe isolated-lab detection validation scripts
automation/                  DevSecOps pipeline examples and cron jobs
docs/                        Administrator, analyst, IR, testing, maintenance docs
secrets/                     Local-only generated secrets and certificates
```

## Quick Start

1. Build an isolated VMware network and assign a static IP to the Ubuntu ELK server.
2. On the ELK server, clone or copy this repository.
3. Review `.env.example`, then export the required environment variables.
4. Run `scripts/linux/install_elk_ubuntu.sh`.
5. Run `scripts/linux/deploy_observer_configs.sh`.
6. Run `scripts/linux/bootstrap_elasticsearch.sh`.
7. Copy `config/sysmon`, `config/filebeat`, and `scripts/windows` to Windows endpoints.
8. Run `scripts/windows/Install-ObserverEndpoint.ps1` as Administrator.
9. Import dashboards and detection rules with `scripts/linux/import_kibana_assets.sh`.

## Dashboard Experience

The enhanced dashboard pack includes an `OBSERVER SOC Command Center` dashboard with:

- KPI tiles for total events, unique hosts, high-risk events, and failed logons.
- Dataset and event-category graphics to show telemetry health.
- Host-risk, MITRE technique, and host/category heatmaps for triage.
- Top processes, PowerShell commands, DNS queries, network destinations, service creation, scheduled task, and registry persistence investigation panels.
- Focused dashboards for authentication, endpoint, PowerShell, malware indicators, network, incident timeline, user behavior, and host risk.

See `docs/11-dashboard-guide.md` for fields, parameters, filters, and expected analyst workflows.

## Security Model

OBSERVER uses TLS for Filebeat to Logstash and Kibana/Logstash to Elasticsearch, mutual TLS for endpoint ingestion, least-privilege Elasticsearch roles, environment-based secrets, local firewall restrictions, security audit logging, endpoint hardening, Linux host hardening, and manifest-based integrity verification. Do not expose Elasticsearch, Logstash, or Kibana directly to untrusted networks.

## Defense-Grade Controls

- Mutual TLS between Filebeat endpoints and Logstash.
- TLS 1.2/1.3 only for Elastic service communications.
- Elasticsearch and Kibana audit logging.
- UFW deny-by-default firewall posture.
- systemd service hardening for Elastic services.
- Linux audit rules for SIEM config, binary, log, SSH, sudo, and identity changes.
- Windows audit policy, PowerShell logging, Defender hardening, controlled folder access option, and Filebeat certificate ACL protection.
- Integrity manifest creation and scheduled verification for repository-controlled deployment assets.
- High-severity tamper detections for log clearing, audit policy weakening, security tool suppression, service stops, and privileged account changes.

See `docs/13-sovereign-defense-hardening.md` for the full hardening model and operational procedure.

## Primary Ports

| Port | Source | Destination | Purpose |
| --- | --- | --- | --- |
| 5044/TCP | Windows endpoints | Logstash | Beats ingestion over TLS |
| 9200/TCP | Kibana, Logstash, admin host | Elasticsearch | HTTPS API |
| 5601/TCP | SOC analyst subnet | Kibana | HTTPS UI |
| 22/TCP | Admin subnet | ELK server | SSH administration |
