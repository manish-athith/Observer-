# Suspicious PowerShell Alert Playbook

## Severity

Default high. Escalate to critical when command line shows download cradle, credential access, Defender tampering, or outbound network connection.

## Triage

1. Review `process.command_line`, `process.parent.*`, `user.name`, and `host.name`.
2. Pivot to PowerShell event IDs 4103 and 4104 for the same host and user.
3. Check Sysmon network event ID 3 within 15 minutes.
4. Search the same command across all hosts.
5. Confirm whether the user or automation account is approved for this host.

## Containment

Isolate the endpoint when the command downloaded content, disabled controls, touched credentials, or spawned additional suspicious processes.

