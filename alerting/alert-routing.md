# OBSERVER Alert Routing

## Routing Model

| Severity | Channel | Owner | Response Target |
| --- | --- | --- | --- |
| Critical | Kibana alert, email, incident bridge | SOC lead | Immediate |
| High | Kibana alert, email | Tier 2 analyst | 30 minutes |
| Medium | Kibana alert | Tier 1 analyst | 4 hours |
| Low | Kibana alert | Detection engineering review | 1 business day |

## Email Connector

Create the connector:

```bash
export OBSERVER_ES_PASS='secure-elastic-password'
export OBSERVER_SMTP_HOST='smtp.example.internal'
export OBSERVER_SMTP_PORT=587
export OBSERVER_SMTP_USER='observer-siem@example.internal'
export OBSERVER_SMTP_PASS='secure-smtp-password'
export OBSERVER_ALERT_FROM='observer-siem@example.internal'
bash alerting/connectors/create_email_connector.sh
```

Attach the connector to detection rules in Kibana Security rules. Use critical and high severities for email by default; route medium and low alerts to Kibana unless the SOC wants all-rule email noise.

## Incident Categories

- Credential access
- Lateral movement
- Persistence
- Command and control
- Malware/ransomware
- Defense evasion
- Policy violation
- Detection validation

