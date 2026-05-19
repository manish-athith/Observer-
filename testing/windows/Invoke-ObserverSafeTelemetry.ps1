param(
    [string]$BeaconHost = "203.0.113.250",
    [int]$BeaconPort = 8080
)

$ErrorActionPreference = "SilentlyContinue"

Write-Host "OBSERVER safe telemetry test. Run only in an isolated lab."

Write-Host "1. Suspicious PowerShell command-line pattern"
powershell.exe -NoProfile -ExecutionPolicy Bypass -EncodedCommand "VwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAnAE8AQgBTAEUAUgBWAEUAUgAgAGUAbgBjAG8AZABlAGQAIABjAG8AbQBtAGEAbgBkACAAdABlAHMAdAAnAA=="

Write-Host "2. LOLBin process execution"
Start-Process -FilePath "$env:SystemRoot\System32\certutil.exe" -ArgumentList "-hashfile `"$env:SystemRoot\System32\notepad.exe`" SHA256" -Wait -WindowStyle Hidden

Write-Host "3. Registry persistence-like lab key"
$runPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
New-ItemProperty -Path $runPath -Name "ObserverLabPersistenceTest" -Value "$env:SystemRoot\System32\notepad.exe" -PropertyType String -Force | Out-Null

Write-Host "4. Scheduled task creation and cleanup"
$taskName = "ObserverLabTask"
schtasks.exe /Create /TN $taskName /SC ONCE /ST 23:59 /TR "$env:SystemRoot\System32\notepad.exe" /F | Out-Null
schtasks.exe /Delete /TN $taskName /F | Out-Null

Write-Host "5. Service creation and cleanup"
sc.exe create ObserverLabSvc binPath= "$env:SystemRoot\System32\cmd.exe /c exit 0" start= demand | Out-Null
sc.exe delete ObserverLabSvc | Out-Null

Write-Host "6. File modification in Temp"
$file = Join-Path $env:TEMP "observer-lab-file.txt"
"observer file telemetry $(Get-Date -Format o)" | Out-File -FilePath $file -Encoding ascii
Remove-Item -Path $file -Force

Write-Host "7. Network connection attempt to documentation-only IOC IP"
$client = New-Object System.Net.Sockets.TcpClient
$async = $client.BeginConnect($BeaconHost, $BeaconPort, $null, $null)
$async.AsyncWaitHandle.WaitOne(1000) | Out-Null
$client.Close()

Remove-ItemProperty -Path $runPath -Name "ObserverLabPersistenceTest" -ErrorAction SilentlyContinue
Write-Host "Safe telemetry test complete."

