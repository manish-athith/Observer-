# OBSERVER Administrator Manual

## Services

| Service | Host | Purpose |
| --- | --- | --- |
| elasticsearch | observer-elk-01 | Stores searchable SIEM events |
| logstash | observer-elk-01 | Receives, normalizes, enriches, and routes events |
| kibana | observer-elk-01 | Analyst UI, dashboards, detections, cases |
| filebeat | Windows endpoints | Sends Windows Event Logs to Logstash |
| Sysmon64 | Windows endpoints | Produces deep endpoint telemetry |

## Start, Stop, Restart

```bash
sudo systemctl restart elasticsearch
sudo systemctl restart logstash
sudo systemctl restart kibana
sudo systemctl status elasticsearch logstash kibana
```

Windows:

```powershell
Restart-Service Sysmon64
Restart-Service filebeat
Get-Service Sysmon64, filebeat
```

## Configuration Paths

| Component | Path |
| --- | --- |
| Elasticsearch | `/etc/elasticsearch/elasticsearch.yml` |
| Logstash | `/etc/logstash/logstash.yml`, `/etc/logstash/conf.d/*.conf` |
| Kibana | `/etc/kibana/kibana.yml` |
| OBSERVER certs | `/etc/observer/certs` |
| OBSERVER env | `/etc/observer/observer.env` |
| Windows Filebeat | `C:\Program Files\Filebeat\filebeat.yml` |
| Windows Sysmon | `C:\ObserverDeploy\config\sysmon\observer-sysmon.xml` |

## Windows Event Forwarding

OBSERVER primarily uses local Filebeat collection from every endpoint. The Filebeat configuration also includes a `ForwardedEvents` input so a Windows Event Collector can forward events centrally. When using WEF, configure the subscription format as RenderedText and keep Filebeat on the collector host pointed at the same Logstash endpoint.

## Adding an Endpoint

1. Copy this repository folder or deployment subset to `C:\ObserverDeploy`.
2. Copy `/etc/observer/certs/observer-ca.crt` from the ELK server to `C:\ObserverDeploy\observer-ca.crt`.
3. Run `Install-ObserverEndpoint.ps1` as Administrator.
4. Validate with `Test-ObserverEndpoint.ps1`.
5. Confirm events in Kibana with `host.name : "<endpoint>"`.

## Backup

Run:

```bash
sudo OBSERVER_BACKUP_DIR=/var/backups/observer bash scripts/linux/backup_observer_configs.sh
```

For data backups, configure Elasticsearch snapshots to a mounted repository and test restore procedures before relying on them.

