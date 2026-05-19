# OBSERVER Maintenance Guide

## Daily

- Confirm all services are healthy.
- Review critical and high alerts.
- Check ingestion volume for endpoint drop-offs.
- Confirm disk usage is below 75%.

## Weekly

- Export Kibana saved objects.
- Back up `/etc/elasticsearch`, `/etc/logstash`, `/etc/kibana`, `/etc/filebeat`, and OBSERVER repo changes.
- Review false positives and tune detection exceptions.
- Verify Windows endpoints are still sending Sysmon events.

## Monthly

- Patch Ubuntu and Windows systems.
- Review Elasticsearch ILM behavior.
- Test one incident response playbook.
- Validate certificate expiry.
- Run safe detection validation scripts.

