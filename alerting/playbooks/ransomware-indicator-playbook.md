# Ransomware Indicator Playbook

## Immediate Actions

1. Isolate the host.
2. Preserve event timeline and process tree.
3. Identify the process creating suspicious files.
4. Search for the same hash, command line, destination, and user across all hosts.
5. Notify incident commander.

## Evidence

Export Kibana timeline, relevant Sysmon event IDs 1, 3, 11, 12, 13, 14, 23, and Windows Security events for the affected user.

