# OBSERVER Enterprise Architecture

## Objective

OBSERVER centralizes Windows endpoint security telemetry and gives analysts a live investigation surface for process, network, registry, authentication, PowerShell, service, scheduled task, and file activity.

## Reference Topology

```text
SOC Analyst VLAN
  Analyst Workstation
        |
        | HTTPS 5601
        v
Security Services VLAN
  observer-elk-01 Ubuntu 22.04
    - Elasticsearch HTTPS 9200
    - Logstash Beats TLS 5044
    - Kibana HTTPS 5601
        ^
        | TLS 5044
        |
Endpoint VLAN
  win-dc-01 Windows Server
  win-srv-01 Windows Server
  win-wks-01 Windows 11
  win-wks-02 Windows 10
    - Sysmon
    - Filebeat winlog input
```

## Component Interaction

1. Sysmon records high-fidelity telemetry into `Microsoft-Windows-Sysmon/Operational`.
2. Windows native audit providers record Security, System, PowerShell, Task Scheduler, Defender, and WMI events.
3. Filebeat reads Windows Event Logs through the `winlog` input and forwards over TLS to Logstash.
4. Logstash performs ECS normalization, event categorization, IOC tagging, GeoIP enrichment, MITRE ATT&CK mapping, risk scoring, and routing.
5. Elasticsearch stores events in the `observer-winlog-*` data stream with lifecycle controls.
6. Kibana provides dashboards, detection rules, cases, timelines, alert triage, and threat hunting.

## Why ELK

ELK was chosen because it provides open, searchable security telemetry at enterprise scale, supports custom detection engineering, integrates with Elastic Security, handles long-tail logs through Logstash, and gives analysts fast investigation workflows through Kibana Discover, Lens, Dashboards, Alerts, and Cases.

## Why Sysmon

Native Windows Security logs are necessary but incomplete for endpoint detection. Sysmon adds process command lines, parent-child relationships, process GUID correlation, network connection ownership, DNS query visibility, registry and file events, driver loads, WMI persistence indicators, and image load telemetry. That extra context is critical for detecting LOLBins abuse, credential access preparation, persistence, lateral movement, suspicious PowerShell, and ransomware precursor behavior.

## Security Zones

| Zone | Assets | Allowed Inbound |
| --- | --- | --- |
| Endpoint VLAN | Windows clients and servers | Domain services only; no inbound from ELK required |
| Security Services VLAN | ELK server | 5044/TCP from endpoints, 5601/TCP from SOC subnet, 9200/TCP from localhost/admin only |
| SOC Analyst VLAN | Analyst browsers and admin hosts | SSH to ELK, HTTPS to Kibana |
| Management VLAN | Backup and monitoring hosts | SSH/API restricted by firewall and RBAC |

## VM Sizing

| Size | Endpoints | vCPU | RAM | Disk | Notes |
| --- | ---: | ---: | ---: | ---: | --- |
| Lab | 1-10 | 4 | 16 GB | 300 GB SSD | Single-node ELK |
| Small SOC | 10-100 | 8 | 32 GB | 1 TB SSD | Dedicated data disk strongly recommended |
| Growth | 100-500 | 16 | 64 GB | 3+ TB SSD | Move to multi-node Elasticsearch |

Use separate disks for OS and Elasticsearch data. Keep heap at about 50% of RAM, capped below compressed ordinary object pointer limits; this repo defaults to `4g` for lab and documents larger sizing.

## Storage Planning

Approximate daily telemetry for Sysmon plus security logs is 100-400 MB per busy Windows endpoint before replica overhead. For 25 endpoints at 250 MB/day and one replica disabled on a single node:

```text
25 endpoints * 250 MB * 30 hot days = 187.5 GB
Add 30% merge/watermark/headroom = 244 GB
```

Use ILM to keep 30 days hot by default and delete after 90 days unless legal or operational retention requires more.

## Data Lifecycle

1. Hot searchable data: 0-30 days.
2. Warm searchable data: 31-90 days in future multi-node designs.
3. Delete: after 90 days in the default single-node lab policy.
4. Backups: daily configuration backups and scheduled Elasticsearch snapshots when shared storage is available.

## High-Level SOC Workflow

1. Alert lands in Kibana Security.
2. Analyst validates source host, user, process tree, command line, and network context.
3. Analyst pivots into dashboards and timeline.
4. Analyst classifies true positive, benign true positive, or false positive.
5. Analyst enriches with host/user history and IOC context.
6. Incident response playbook is executed when containment is required.
7. Detection tuning is filed after every false positive or missed expected signal.

## Naming Conventions

| Item | Convention | Example |
| --- | --- | --- |
| Cluster | `observer-siem` | `observer-siem` |
| Node | `observer-elk-NN` | `observer-elk-01` |
| Windows host | `win-role-NN` | `win-wks-01` |
| Data stream | `observer-winlog-*` | `observer-winlog-default` |
| Rule ID | `OBS-T####-name` | `OBS-T1059-powershell-encoded` |
| Tags | `observer`, `mitre:<technique>`, `source:<log>` | `mitre:T1059.001` |

