# OBSERVER Hardening Checklist

## Elasticsearch

- Enable HTTPS and authentication.
- Bind Elasticsearch to the SIEM server IP only.
- Use least-privilege users for Logstash and analysts.
- Disable direct endpoint access to port 9200.
- Keep snapshots off-host.
- Monitor disk watermarks and JVM pressure.

## Logstash

- Require TLS on Beats input.
- Require client certificate authentication on Beats input.
- Store Elasticsearch credentials in the Logstash keystore or systemd environment file.
- Enable persistent queues and dead-letter queues.
- Restrict 5044/TCP to endpoint CIDRs.

## Kibana

- Enable HTTPS.
- Set encryption keys for saved objects, reporting, and security sessions.
- Restrict 5601/TCP to analyst/admin CIDRs.
- Use RBAC roles rather than shared superuser accounts.

## Windows Endpoints

- Run Sysmon with protected service defaults.
- Enable PowerShell module, script block, and transcription logging where policy allows.
- Restrict local admin rights.
- Protect Filebeat config and certificate files with Administrators/System ACLs.
- Keep endpoint clocks synchronized.
- Present a valid OBSERVER endpoint client certificate to Logstash.
- Enable Microsoft Defender behavior monitoring and PUA protection where supported.
- Monitor log clearing, audit policy weakening, and telemetry service interruption.

## Sovereign Controls

- Keep Elastic packages, Sysmon, Filebeat, and repository releases on trusted internal media.
- Create and verify `secrets/observer-integrity-manifest.sha256`.
- Review `/var/log/observer-integrity.log` daily.
- Rotate endpoint certificates on host retirement, compromise, or administrator turnover.
- Store endpoint private keys using controlled media and restrict file ACLs.
