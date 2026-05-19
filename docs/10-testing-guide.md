# OBSERVER Testing Guide

## Scope

Testing scripts generate benign telemetry patterns that exercise detections. They do not dump credentials, exploit hosts, deploy malware, encrypt files, or open real reverse shells.

## Endpoint Test

On a Windows endpoint:

```powershell
cd C:\ObserverDeploy
.\scripts\windows\Test-ObserverEndpoint.ps1 -ElkServer "192.168.56.10"
```

Expected:

- Sysmon service is running.
- Filebeat service is running.
- TCP 5044 reaches Logstash.
- Recent Sysmon and PowerShell events exist.

## Detection Test

Run only inside the isolated lab:

```powershell
.\testing\windows\Invoke-ObserverSafeTelemetry.ps1
```

Expected detections are documented in `testing/linux/expected-detections.md`.

## Pipeline Test

On the ELK server:

```bash
sudo /usr/share/logstash/bin/logstash --path.settings /etc/logstash -t
sudo bash scripts/linux/observer_health_check.sh
```

## Acceptance Criteria

| Area | Criteria |
| --- | --- |
| Ingest | New Windows events arrive in `observer-winlog-*` within 60 seconds |
| Detection | Safe telemetry creates expected alerts within rule interval |
| Dashboard | SOC Overview shows event volume and host activity |
| Alerting | Email connector can send a test alert to SOC distribution list |
| Hardening | UFW restricts ports to endpoint and SOC CIDRs |

