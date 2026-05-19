# OBSERVER Project Overview

OBSERVER is a miniature enterprise SOC platform built around the Elastic Stack. It is intended for live Windows endpoint monitoring in VMware-based environments, not static screenshots or toy log samples.

## Capabilities

- Real-time Windows telemetry collection from Sysmon and native event channels.
- TLS-protected event forwarding from endpoints to Logstash.
- ECS-style event normalization and enrichment.
- Elasticsearch storage with ILM and index templates.
- Kibana dashboards for SOC overview, authentication, PowerShell, endpoint, network, malware, timeline, UBA, and host risk views.
- Detection rules mapped to MITRE ATT&CK.
- Alerting connector automation and triage playbooks.
- Safe isolated-lab telemetry generation for validation.
- Maintenance, hardening, backup, and future scale guidance.

## Deployment Boundary

The default build is a single-node SIEM suitable for labs, training ranges, and small monitored environments. The architecture intentionally separates endpoint, SOC analyst, and security services zones so it can grow into a multi-node enterprise deployment.

## Production Assumptions

- Time is synchronized across all systems.
- Elasticsearch and Kibana are not exposed to untrusted networks.
- Secrets are provided through environment variables or service environment files.
- Analysts do not use the `elastic` superuser for daily work.
- Detection tuning is treated as an ongoing engineering process.

