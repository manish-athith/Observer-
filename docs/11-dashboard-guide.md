# OBSERVER Dashboard Guide

## Enhanced Dashboard Pack

The Kibana export in `dashboards/kibana/observer-dashboards.ndjson` now contains the original focused dashboards plus the enhanced `OBSERVER SOC Command Center`. The command center is the first screen for SOC analysts because it combines health, detection, triage, and investigation signals in one place.

## Dashboard Parameters

| Parameter | Field | Used For |
| --- | --- | --- |
| Time range | `@timestamp` | All panels, alert pivots, and incident timelines |
| Host | `host.name` | Endpoint focus, host risk, lateral movement pivots |
| User | `user.name` | Authentication, UBA, privilege activity |
| Dataset | `observer.dataset` | Sysmon, Security, PowerShell, Defender, and forwarded event separation |
| Event category | `event.category` | Process, network, registry, file, authentication, service |
| Event code | `event.code` | Windows event and Sysmon event ID filtering |
| Risk score | `observer.risk_score` | High-risk host and event prioritization |
| Severity | `event.severity` | Alert and enrichment prioritization |
| Process | `process.name`, `process.command_line` | Parent-child, LOLBin, PowerShell, and malware triage |
| Network | `source.ip`, `destination.ip`, `destination.port` | Beaconing, lateral movement, and IOC investigation |
| Registry | `registry.path` | Persistence and defense evasion review |
| DNS | `dns.question.name` | Command-and-control and suspicious domain hunting |
| MITRE | `threat.tactic.*`, `threat.technique.*` | ATT&CK heatmap and detection coverage |

## Command Center Panels

| Panel | Graphic Type | Analyst Question |
| --- | --- | --- |
| Total Events | Metric | Is telemetry arriving? |
| Unique Hosts | Metric | How many endpoints are reporting? |
| High-Risk Events | Metric | Is there urgent activity? |
| Failed Logons | Metric | Is authentication noise or attack volume rising? |
| Events Over Time | Time-series | Did activity spike? |
| Dataset Breakdown | Donut chart | Which log sources are active? |
| Event Category By Host | Heatmap | Which hosts are producing unusual activity? |
| MITRE Techniques | Heatmap | Which ATT&CK behaviors are represented? |
| Host Risk Score | Ranked table | Which endpoints should be investigated first? |
| Top Processes | Horizontal bar | Which binaries dominate activity? |
| Network Destinations | Table | Where are endpoints connecting? |
| DNS Queries | Table | Which domains require review? |
| Persistence Registry Changes | Table | Which autorun paths changed? |
| Service And Task Changes | Table | Which services or scheduled tasks changed? |

## Recommended Filters

Use these KQL filters directly in Kibana:

```kql
observer.risk_score >= 70
event.category : process and process.name : ("powershell.exe" or "pwsh.exe")
event.category : authentication and event.code : "4625"
event.category : network and destination.ip : *
registry.path : ("*\\CurrentVersion\\Run*" or "*\\Services\\*")
threat.technique.id : *
```

## Import

```bash
sudo -E bash scripts/linux/import_kibana_assets.sh
```

After import, open Kibana Dashboards and select `OBSERVER SOC Command Center`.

