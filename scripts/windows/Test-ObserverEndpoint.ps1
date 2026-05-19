param(
    [Parameter(Mandatory = $true)]
    [string]$ElkServer
)

$ErrorActionPreference = "Stop"

$checks = [ordered]@{}
$checks.SysmonService = (Get-Service -Name Sysmon64 -ErrorAction SilentlyContinue).Status
$checks.FilebeatService = (Get-Service -Name filebeat -ErrorAction SilentlyContinue).Status
$checks.LogstashPort = (Test-NetConnection -ComputerName $ElkServer -Port 5044 -WarningAction SilentlyContinue).TcpTestSucceeded
$checks.SysmonRecentEvents = (Get-WinEvent -LogName "Microsoft-Windows-Sysmon/Operational" -MaxEvents 1 -ErrorAction SilentlyContinue | Measure-Object).Count
$checks.PowerShellOperational = (Get-WinEvent -LogName "Microsoft-Windows-PowerShell/Operational" -MaxEvents 1 -ErrorAction SilentlyContinue | Measure-Object).Count

$checks.GetEnumerator() | ForEach-Object {
    [PSCustomObject]@{
        Check = $_.Key
        Result = $_.Value
    }
}

Write-Host "Generating benign validation telemetry."
Start-Process -FilePath "$env:SystemRoot\System32\cmd.exe" -ArgumentList "/c whoami && hostname" -Wait -WindowStyle Hidden
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Write-Output 'OBSERVER validation script block event'"

