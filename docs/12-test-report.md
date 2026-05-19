# OBSERVER Test Report

## Test Date

2026-05-13

## Scope

This report covers static validation of the OBSERVER repository assets after dashboard enhancement. Runtime ELK service tests require an Ubuntu ELK VM with Elasticsearch, Logstash, and Kibana installed.

## Assets Tested

| Asset | Result |
| --- | --- |
| Elasticsearch ILM JSON | Passed |
| Elasticsearch index template JSON | Passed |
| Elasticsearch roles JSON | Passed |
| Kibana dashboard NDJSON | Passed |
| Kibana detection rule NDJSON | Passed |
| Sysmon XML | Passed |
| PowerShell endpoint scripts | Passed |
| Bash deployment scripts | Passed |
| Filebeat YAML indentation sanity | Passed |

## Dashboard Test Summary

| Check | Result | Notes |
| --- | --- | --- |
| Dashboard export parses as NDJSON | Passed | 29 valid saved object lines |
| Enhanced dashboard object exists | Passed | `observer-soc-command-center` added |
| Visualization object count increased | Passed | 18 visualization objects and 11 dashboard objects |
| Detection dashboard references remain present | Passed | Original focused dashboards retained |
| Product dashboard documentation exists | Passed | `docs/11-dashboard-guide.md` added |

## Static Validation Results

| Validation | Result |
| --- | --- |
| `dashboards/kibana/observer-dashboards.ndjson` outer JSON | Passed, 29 lines |
| Embedded Kibana `visState`, `panelsJSON`, `optionsJSON`, `searchSourceJSON` | Passed |
| `detections/kibana/observer-rules.ndjson` | Passed, 20 rules |
| Elasticsearch ILM, template, and roles JSON | Passed |
| `config/sysmon/observer-sysmon.xml` | Passed XML parse |
| Windows PowerShell scripts | Passed parser validation |
| Linux, alerting, and CI Bash scripts | Passed `bash -n` |
| YAML indentation sanity | Passed, no tabs detected in service YAML files |
| Mutual TLS config presence | Passed, Logstash requires client certificates and Filebeat presents endpoint certificate |
| Sovereign hardening scripts | Passed syntax validation |

## Security Enhancement Validation

| Control | File | Result |
| --- | --- | --- |
| Logstash mTLS required | `config/logstash/conf.d/10-input-beats.conf` | Passed static review |
| Filebeat client certificate configured | `config/filebeat/filebeat.yml` | Passed static review |
| Elasticsearch audit logging enabled | `config/elasticsearch/elasticsearch.yml` | Passed static review |
| Kibana audit logging and secure cookies | `config/kibana/kibana.yml` | Passed static review |
| Linux host hardening script | `scripts/linux/apply_host_hardening.sh` | Passed Bash syntax |
| Endpoint certificate bundle export | `scripts/linux/export_endpoint_cert_bundle.sh` | Passed Bash syntax |
| Integrity manifest verification | `scripts/linux/observer_integrity_check.sh` | Passed Bash syntax |
| Windows endpoint hardening | `scripts/windows/Set-ObserverEndpointHardening.ps1` | Passed PowerShell parser |
| Tamper detections | `detections/kibana/observer-rules.ndjson` | Passed JSON parse |

## Validation Commands

Run from the repository root on Windows:

```powershell
$ErrorActionPreference='Stop'
Get-Content config\elasticsearch\ilm\observer-winlog-ilm.json -Raw | ConvertFrom-Json | Out-Null
Get-Content config\elasticsearch\templates\observer-winlog-template.json -Raw | ConvertFrom-Json | Out-Null
Get-Content config\elasticsearch\roles\observer-roles.json -Raw | ConvertFrom-Json | Out-Null
Get-Content detections\kibana\observer-rules.ndjson | ForEach-Object { if ($_.Trim()) { $_ | ConvertFrom-Json | Out-Null } }
Get-Content dashboards\kibana\observer-dashboards.ndjson | ForEach-Object { if ($_.Trim()) { $_ | ConvertFrom-Json | Out-Null } }
[xml](Get-Content config\sysmon\observer-sysmon.xml -Raw) | Out-Null
```

PowerShell parser validation:

```powershell
$parser=[System.Management.Automation.Language.Parser]
foreach($f in @(
  'scripts\windows\Install-ObserverEndpoint.ps1',
  'scripts\windows\Test-ObserverEndpoint.ps1',
  'testing\windows\Invoke-ObserverSafeTelemetry.ps1'
)){
  $tokens=$null
  $errors=$null
  $null=$parser::ParseFile((Resolve-Path $f), [ref]$tokens, [ref]$errors)
  if($errors.Count -gt 0){ throw "$f has parser errors" }
}
```

Git Bash syntax validation:

```bash
bash -n scripts/linux/install_elk_ubuntu.sh
bash -n scripts/linux/deploy_observer_configs.sh
bash -n scripts/linux/bootstrap_elasticsearch.sh
bash -n scripts/linux/import_kibana_assets.sh
bash -n scripts/linux/observer_health_check.sh
bash -n scripts/linux/backup_observer_configs.sh
bash -n alerting/connectors/create_email_connector.sh
bash -n automation/ci/validate-observer.sh
```

## Runtime Acceptance Tests

After deployment to the VMware lab:

| Test | Expected Result |
| --- | --- |
| `systemctl status elasticsearch logstash kibana` | All active |
| `scripts/linux/observer_health_check.sh` | Cluster health and Kibana API respond |
| `Test-NetConnection <ELK-IP> -Port 5044` from Windows | `TcpTestSucceeded=True` |
| `Test-ObserverEndpoint.ps1` | Sysmon/Filebeat running and recent telemetry generated |
| `Invoke-ObserverSafeTelemetry.ps1` | Expected detections listed in `testing/linux/expected-detections.md` |
| Kibana dashboard import | `OBSERVER SOC Command Center` appears without import errors |

## Known Runtime Dependencies

- Elastic Stack packages must be installed on Ubuntu.
- SMTP testing requires a real SMTP relay and credentials.
- Dashboard panels show data only after Windows endpoints send telemetry.
- GeoIP enrichment depends on the Logstash GeoIP database available on the ELK server.

## Final Result

The enhanced dashboard assets and documentation passed static validation. The project is ready for runtime deployment and acceptance testing in the VMware OBSERVER lab.
