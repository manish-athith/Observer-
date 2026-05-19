#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root with sudo." >&2
  exit 1
fi

apt-get update
apt-get install -y auditd audispd-plugins fail2ban unattended-upgrades chrony apparmor apparmor-utils

cat > /etc/sysctl.d/98-observer-defense.conf <<'EOF'
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=1
kernel.unprivileged_bpf_disabled=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.default.accept_redirects=0
net.ipv6.conf.all.accept_redirects=0
net.ipv6.conf.default.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv4.conf.default.send_redirects=0
net.ipv4.conf.all.accept_source_route=0
net.ipv4.conf.default.accept_source_route=0
net.ipv6.conf.all.accept_source_route=0
net.ipv6.conf.default.accept_source_route=0
net.ipv4.conf.all.log_martians=1
net.ipv4.conf.default.log_martians=1
net.ipv4.tcp_syncookies=1
net.ipv4.icmp_echo_ignore_broadcasts=1
net.ipv4.icmp_ignore_bogus_error_responses=1
fs.protected_hardlinks=1
fs.protected_symlinks=1
fs.protected_fifos=2
fs.protected_regular=2
EOF
sysctl --system >/dev/null

cat > /etc/audit/rules.d/observer.rules <<'EOF'
-w /etc/observer/ -p wa -k observer_config_change
-w /etc/elasticsearch/ -p wa -k observer_elasticsearch_config_change
-w /etc/logstash/ -p wa -k observer_logstash_config_change
-w /etc/kibana/ -p wa -k observer_kibana_config_change
-w /usr/share/elasticsearch/ -p wa -k observer_elasticsearch_binary_change
-w /usr/share/logstash/ -p wa -k observer_logstash_binary_change
-w /usr/share/kibana/ -p wa -k observer_kibana_binary_change
-w /var/log/elasticsearch/ -p wa -k observer_elasticsearch_log_change
-w /var/log/logstash/ -p wa -k observer_logstash_log_change
-w /var/log/kibana/ -p wa -k observer_kibana_log_change
-w /etc/sudoers -p wa -k privilege_config_change
-w /etc/sudoers.d/ -p wa -k privilege_config_change
-w /etc/ssh/sshd_config -p wa -k ssh_config_change
-w /etc/passwd -p wa -k identity_config_change
-w /etc/shadow -p wa -k identity_secret_change
EOF
augenrules --load
systemctl enable --now auditd chrony apparmor

cat > /etc/fail2ban/jail.d/observer-sshd.conf <<'EOF'
[sshd]
enabled = true
maxretry = 4
findtime = 10m
bantime = 1h
EOF
systemctl enable --now fail2ban

dpkg-reconfigure -f noninteractive unattended-upgrades || true
echo "OBSERVER host hardening applied."

