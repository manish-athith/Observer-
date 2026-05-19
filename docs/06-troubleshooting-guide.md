# OBSERVER Troubleshooting Guide

## No Events in Kibana

1. On Windows, run `Get-Service Sysmon64, filebeat`.
2. Check `C:\ProgramData\filebeat\Logs\filebeat`.
3. Test network connectivity: `Test-NetConnection <ELK-IP> -Port 5044`.
4. On ELK, check `sudo journalctl -u logstash -n 100`.
5. Search Elasticsearch: `curl -k -u "$OBSERVER_ES_USER:$OBSERVER_ES_PASS" "$OBSERVER_ES_URL/_cat/indices/observer-*?v"`.

## Logstash Pipeline Fails

Run:

```bash
sudo /usr/share/logstash/bin/logstash --path.settings /etc/logstash -t
```

Check for syntax errors in `/etc/logstash/conf.d` and missing certificates under `/etc/observer/certs`.

## Kibana Cannot Connect

Check:

```bash
sudo systemctl status kibana
sudo journalctl -u kibana -n 100
curl -k https://127.0.0.1:5601/api/status
```

## High Disk Usage

Inspect index size:

```bash
curl -k -u "$OBSERVER_ES_USER:$OBSERVER_ES_PASS" "$OBSERVER_ES_URL/_cat/indices/observer-*?v&s=store.size:desc"
```

Reduce retention in `config/elasticsearch/ilm/observer-winlog-ilm.json` only after confirming compliance requirements.

