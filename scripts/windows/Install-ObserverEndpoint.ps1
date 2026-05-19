param(
    [Parameter(Mandatory = $true)]
    [string]$ElkServer,

    [string]$ElasticVersion = "9.4.0",
    [string]$WorkDir = "C:\ObserverDeploy",
    [string]$InstallRoot = "C:\Program Files",
    [string]$CaCertificatePath = "C:\ObserverDeploy\observer-ca.crt",
    [string]$ClientCertificatePath = "C:\ObserverDeploy\observer-endpoint.crt",
    [string]$ClientKeyPath = "C:\ObserverDeploy\observer-endpoint.key",
    [switch]$SkipEndpointHardening,
    [switch]$SkipDownloads
)

$ErrorActionPreference = "Stop"

function Assert-Administrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Run this script in an elevated PowerShell session."
    }
}

function Enable-AuditPolicy {
    auditpol /set /subcategory:"Process Creation" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Account Lockout" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Security Group Management" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Credential Validation" /success:enable /failure:enable | Out-Null

    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" -Force | Out-Null
    New-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" -Name "ProcessCreationIncludeCmdLine_Enabled" -PropertyType DWord -Value 1 -Force | Out-Null
}

function Enable-PowerShellLogging {
    $base = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell"
    New-Item -Path "$base\ScriptBlockLogging" -Force | Out-Null
    New-ItemProperty -Path "$base\ScriptBlockLogging" -Name EnableScriptBlockLogging -PropertyType DWord -Value 1 -Force | Out-Null
    New-Item -Path "$base\ModuleLogging\ModuleNames" -Force | Out-Null
    New-ItemProperty -Path "$base\ModuleLogging" -Name EnableModuleLogging -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path "$base\ModuleLogging\ModuleNames" -Name "*" -PropertyType String -Value "*" -Force | Out-Null
    New-Item -Path "$base\Transcription" -Force | Out-Null
    New-ItemProperty -Path "$base\Transcription" -Name EnableTranscripting -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path "$base\Transcription" -Name OutputDirectory -PropertyType String -Value "C:\ProgramData\Observer\PowerShellTranscripts" -Force | Out-Null
    New-Item -Path "C:\ProgramData\Observer\PowerShellTranscripts" -ItemType Directory -Force | Out-Null
}

function Install-Sysmon {
    $sysmonConfig = Join-Path $WorkDir "config\sysmon\observer-sysmon.xml"
    if (-not (Test-Path $sysmonConfig)) {
        throw "Missing Sysmon config: $sysmonConfig"
    }

    $sysmonDir = Join-Path $WorkDir "tools\Sysmon"
    if (-not (Test-Path $sysmonDir)) {
        New-Item -Path $sysmonDir -ItemType Directory -Force | Out-Null
    }

    if (-not $SkipDownloads) {
        $zip = Join-Path $WorkDir "Sysmon.zip"
        Invoke-WebRequest -Uri "https://download.sysinternals.com/files/Sysmon.zip" -OutFile $zip
        Expand-Archive -Path $zip -DestinationPath $sysmonDir -Force
    }

    $sysmonExe = Join-Path $sysmonDir "Sysmon64.exe"
    if (-not (Test-Path $sysmonExe)) {
        $sysmonExe = Join-Path $sysmonDir "Sysmon.exe"
    }
    if (-not (Test-Path $sysmonExe)) {
        throw "Sysmon executable not found in $sysmonDir"
    }

    $service = Get-Service -Name "Sysmon64" -ErrorAction SilentlyContinue
    if (-not $service) {
        & $sysmonExe -accepteula -i $sysmonConfig
    } else {
        & $sysmonExe -c $sysmonConfig
    }
}

function Install-Filebeat {
    $filebeatDir = Join-Path $InstallRoot "Filebeat"
    if (-not (Test-Path $filebeatDir)) {
        New-Item -Path $filebeatDir -ItemType Directory -Force | Out-Null
    }

    if (-not $SkipDownloads) {
        $zip = Join-Path $WorkDir "filebeat-$ElasticVersion-windows-x86_64.zip"
        $uri = "https://artifacts.elastic.co/downloads/beats/filebeat/filebeat-$ElasticVersion-windows-x86_64.zip"
        Invoke-WebRequest -Uri $uri -OutFile $zip
        $extract = Join-Path $WorkDir "tools"
        Expand-Archive -Path $zip -DestinationPath $extract -Force
        $expanded = Get-ChildItem -Path $extract -Directory -Filter "filebeat-$ElasticVersion-windows-x86_64" | Select-Object -First 1
        Copy-Item -Path (Join-Path $expanded.FullName "*") -Destination $filebeatDir -Recurse -Force
    }

    $template = Join-Path $WorkDir "config\filebeat\filebeat.yml"
    if (-not (Test-Path $template)) {
        throw "Missing Filebeat config: $template"
    }

    Copy-Item -Path $template -Destination (Join-Path $filebeatDir "filebeat.yml") -Force
    New-Item -Path (Join-Path $filebeatDir "certs") -ItemType Directory -Force | Out-Null
    Copy-Item -Path $CaCertificatePath -Destination (Join-Path $filebeatDir "certs\observer-ca.crt") -Force
    Copy-Item -Path $ClientCertificatePath -Destination (Join-Path $filebeatDir "certs\observer-endpoint.crt") -Force
    Copy-Item -Path $ClientKeyPath -Destination (Join-Path $filebeatDir "certs\observer-endpoint.key") -Force

    [Environment]::SetEnvironmentVariable("OBSERVER_LOGSTASH_HOST", $ElkServer, "Machine")
    $env:OBSERVER_LOGSTASH_HOST = $ElkServer

    Push-Location $filebeatDir
    if (-not (Get-Service -Name "filebeat" -ErrorAction SilentlyContinue)) {
        powershell.exe -ExecutionPolicy Bypass -File ".\install-service-filebeat.ps1"
    }
    .\filebeat.exe test config -c .\filebeat.yml
    .\filebeat.exe test output -c .\filebeat.yml
    Start-Service filebeat
    Set-Service filebeat -StartupType Automatic
    Pop-Location
}

function Protect-ObserverFiles {
    $paths = @(
        "C:\Program Files\Filebeat",
        "C:\ProgramData\filebeat",
        "C:\ProgramData\Observer"
    )
    foreach ($path in $paths) {
        if (Test-Path $path) {
            icacls $path /inheritance:r | Out-Null
            icacls $path /grant:r "SYSTEM:(OI)(CI)F" "Administrators:(OI)(CI)F" | Out-Null
        }
    }

    $keyPath = "C:\Program Files\Filebeat\certs\observer-endpoint.key"
    if (Test-Path $keyPath) {
        icacls $keyPath /inheritance:r | Out-Null
        icacls $keyPath /grant:r "SYSTEM:F" "Administrators:F" | Out-Null
    }
}

Assert-Administrator
New-Item -Path $WorkDir -ItemType Directory -Force | Out-Null
Enable-AuditPolicy
Enable-PowerShellLogging
Install-Sysmon
Install-Filebeat
Protect-ObserverFiles
if (-not $SkipEndpointHardening) {
    $hardeningScript = Join-Path $WorkDir "scripts\windows\Set-ObserverEndpointHardening.ps1"
    if (Test-Path $hardeningScript) {
        & $hardeningScript -EnableControlledFolderAccess
    } else {
        Write-Warning "Endpoint hardening script not found at $hardeningScript"
    }
}
Write-Host "OBSERVER endpoint deployment complete on $env:COMPUTERNAME"
