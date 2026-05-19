# OBSERVER Incident Response Guide

## Escalation Flow

1. Analyst validates the alert.
2. Senior analyst confirms impact and scope.
3. Incident commander opens an incident record.
4. Endpoint owner is notified for containment.
5. Evidence is preserved before destructive remediation.
6. Containment, eradication, recovery, and lessons learned are tracked.

## Containment Checklist

| Action | Owner |
| --- | --- |
| Isolate affected endpoint from network | Endpoint/SOC |
| Disable compromised account | IAM/AD |
| Preserve volatile evidence when possible | IR |
| Collect relevant logs from Kibana timeline | SOC |
| Block confirmed IOC at firewall/proxy/EDR | Security Engineering |
| Create tuning or new detection ticket | Detection Engineering |

## IOC Handling

Classify IOCs as confirmed malicious, suspicious, benign, or expired. Store active IOCs in `config/logstash/iocs.yml` when local matching is needed, and migrate to a threat intelligence platform when available.

