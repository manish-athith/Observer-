# Expected Detection Outputs

Run `testing/windows/Invoke-ObserverSafeTelemetry.ps1` from an elevated PowerShell prompt on a Windows endpoint in the isolated lab.

Expected Kibana detections:

| Test | Expected Rule |
| --- | --- |
| Encoded PowerShell | OBS-T1059-001 Suspicious PowerShell Encoded Command |
| Certutil hash execution | OBS-T1218 LOLBin Abuse Candidate |
| Run key modification | OBS-T1060 Registry Run Key Persistence |
| Scheduled task creation | OBS-T1053 Scheduled Task Abuse |
| Service creation | OBS-T1543 Unauthorized Service Creation |
| Documentation IOC connection | OBS-IOC Lab IOC Destination |

Validation query:

```kql
tags : "observer_detection" or process.command_line : "*OBSERVER*" or registry.path : "*ObserverLabPersistenceTest*"
```

