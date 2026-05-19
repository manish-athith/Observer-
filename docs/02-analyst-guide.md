# OBSERVER Analyst Guide

## Daily Workflow

Start with the SOC Overview dashboard, then pivot into Threat Detection, Authentication Monitoring, PowerShell Activity, Endpoint Activity, and Incident Timeline. Use these primary fields in Discover and Timeline:

| Purpose | Fields |
| --- | --- |
| Host | `host.name`, `host.ip`, `observer.host_role` |
| User | `user.name`, `user.domain`, `winlog.event_data.SubjectUserName` |
| Process | `process.name`, `process.executable`, `process.command_line`, `process.parent.name` |
| Network | `source.ip`, `source.port`, `destination.ip`, `destination.port`, `network.direction` |
| Rule | `rule.name`, `rule.id`, `event.severity`, `threat.technique.id` |

## Triage Method

1. Identify the alerted host and user.
2. Confirm the exact event source and event ID.
3. Reconstruct the process tree with parent and child command lines.
4. Check whether the user and host normally perform this activity.
5. Pivot to nearby events within 15 minutes.
6. Search for the same command line, hash, destination, or registry key across all hosts.
7. Classify and document the alert outcome.

## Severity Model

| Severity | Meaning | Response Target |
| --- | --- | --- |
| Critical | Active compromise or high-confidence destructive activity | Immediate containment |
| High | Strong malicious pattern or privileged credential risk | 30 minutes |
| Medium | Suspicious behavior needing investigation | 4 hours |
| Low | Weak signal, hygiene, or early-stage anomaly | 1 business day |

