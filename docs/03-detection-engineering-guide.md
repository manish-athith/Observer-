# OBSERVER Detection Engineering Guide

## Rule Standard

Every rule must include:

| Field | Requirement |
| --- | --- |
| Rule ID | Stable `OBS-*` identifier |
| Name | Analyst-readable behavior |
| Severity | Low, medium, high, or critical |
| Risk score | 0-100 |
| MITRE ATT&CK | Tactic and technique IDs |
| Query | KQL, Lucene, or EQL |
| Triage | Immediate validation steps |
| False positives | Known benign causes |
| Tuning | Suppression or exception guidance |

## Engineering Loop

1. Define the behavior, not only one tool name.
2. Map required telemetry to Sysmon or Windows Security event IDs.
3. Write a broad query, then reduce false positives with path, parent process, signer, user, and host role context.
4. Test with safe lab scripts.
5. Import into Kibana, run in preview, and validate generated alerts.
6. Document tuning decisions in the rule description.

## ECS Normalization Targets

Normalize around `event.*`, `host.*`, `user.*`, `process.*`, `source.*`, `destination.*`, `registry.*`, `file.*`, `dns.*`, `rule.*`, and `threat.*`. Keep original Windows fields under `winlog.event_data.*` for forensics.

