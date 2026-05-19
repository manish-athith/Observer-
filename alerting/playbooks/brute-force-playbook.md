# Brute Force Alert Playbook

## Triage

1. Group failed logons by `source.ip`, `user.name`, `host.name`, and logon type.
2. Check for successful logon after failures.
3. Review account lockout event 4740.
4. Identify whether the source is a scanner, service, VPN, domain controller, or workstation.

## Response

Disable or reset targeted accounts when a successful login follows repeated failures and the source is not approved.

