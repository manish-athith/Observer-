# OBSERVER Deployment Guide

## VMware Build

Create an isolated host-only or private VLAN in VMware Workstation or ESXi. Assign the ELK node a static IP, for example `192.168.56.10`, and place Windows endpoints in the same internal network. Do not bridge this lab directly to production or the internet unless you have routing, DNS, firewall, and patching controls.

Recommended VMs:

| VM | OS | Role | CPU | RAM | Disk |
| --- | --- | --- | ---: | ---: | ---: |
| observer-elk-01 | Ubuntu Server 22.04 | ELK | 4-8 | 16-32 GB | 300 GB+ |
| win-dc-01 | Windows Server 2019/2022 | AD/DNS optional | 2-4 | 4-8 GB | 80 GB |
| win-wks-01 | Windows 10/11 | Endpoint | 2 | 4-8 GB | 80 GB |
| win-wks-02 | Windows 10/11 | Endpoint | 2 | 4-8 GB | 80 GB |

## Ubuntu Preparation

Run on the ELK server:

```bash
sudo timedatectl set-timezone UTC
sudo hostnamectl set-hostname observer-elk-01
sudo apt-get update
sudo apt-get install -y curl wget gpg apt-transport-https ca-certificates jq ufw unzip
```

Set deployment variables:

```bash
export OBSERVER_ELK_IP=192.168.56.10
export OBSERVER_ALLOWED_ENDPOINT_CIDR=192.168.56.0/24
export OBSERVER_ALLOWED_SOC_CIDR=192.168.56.0/24
export OBSERVER_ES_PASS='change-this-before-production'
export OBSERVER_LOGSTASH_PASS='change-this-too'
export OBSERVER_KIBANA_SYSTEM_PASS='change-this-too'
```

Install and configure:

```bash
sudo -E bash scripts/linux/install_elk_ubuntu.sh
sudo -E bash scripts/linux/deploy_observer_configs.sh
sudo -E bash scripts/linux/apply_host_hardening.sh
sudo -E bash scripts/linux/bootstrap_elasticsearch.sh
sudo -E bash scripts/linux/import_kibana_assets.sh
sudo -E bash scripts/linux/export_endpoint_cert_bundle.sh
sudo -E bash scripts/linux/observer_integrity_check.sh create
sudo bash scripts/linux/observer_health_check.sh
```

## Windows Endpoint Preparation

Copy `config/sysmon`, `config/filebeat`, `scripts/windows`, and the files from the endpoint certificate bundle to `C:\ObserverDeploy` on each endpoint. Required certificate files are `observer-ca.crt`, `observer-endpoint.crt`, and `observer-endpoint.key`. Run PowerShell as Administrator:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
cd C:\ObserverDeploy
.\scripts\windows\Install-ObserverEndpoint.ps1 -ElkServer "192.168.56.10"
.\scripts\windows\Test-ObserverEndpoint.ps1 -ElkServer "192.168.56.10"
```

## Operational Validation

1. Confirm Filebeat service is running on every endpoint.
2. Confirm Logstash sees beats connections in `/var/log/logstash/logstash-plain.log`.
3. Confirm `observer-winlog-*` contains new events.
4. Open Kibana, set data view to `observer-winlog-*`, and search `observer.dataset : "sysmon"`.
5. Run safe tests in `testing/windows` only inside the isolated lab.
