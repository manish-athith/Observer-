param(
    [switch]$EnableControlledFolderAccess,
    [switch]$DisableLegacyProtocols
)

$ErrorActionPreference = "Stop"

function Assert-Administrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw "Run this script in an elevated PowerShell session."
    }
}

function Set-AuditPolicy {
    auditpol /set /subcategory:"Process Creation" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Logoff" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Account Lockout" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Special Logon" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Security Group Management" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Audit Policy Change" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"System Integrity" /success:enable /failure:enable | Out-Null
    auditpol /set /subcategory:"Security System Extension" /success:enable /failure:enable | Out-Null
}

function Set-PowerShellPolicy {
    $base = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell"
    New-Item -Path "$base\ScriptBlockLogging" -Force | Out-Null
    New-ItemProperty -Path "$base\ScriptBlockLogging" -Name EnableScriptBlockLogging -PropertyType DWord -Value 1 -Force | Out-Null
    New-Item -Path "$base\ModuleLogging\ModuleNames" -Force | Out-Null
    New-ItemProperty -Path "$base\ModuleLogging" -Name EnableModuleLogging -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path "$base\ModuleLogging\ModuleNames" -Name "*" -PropertyType String -Value "*" -Force | Out-Null
    New-Item -Path "$base\Transcription" -Force | Out-Null
    New-ItemProperty -Path "$base\Transcription" -Name EnableTranscripting -PropertyType DWord -Value 1 -Force | Out-Null
    New-ItemProperty -Path "$base\Transcription" -Name OutputDirectory -PropertyType String -Value "C:\ProgramData\Observer\PowerShellTranscripts" -Force | Out-Null
}

function Set-DefenderPolicy {
    if (Get-Command Set-MpPreference -ErrorAction SilentlyContinue) {
        Set-MpPreference -DisableRealtimeMonitoring $false
        Set-MpPreference -DisableBehaviorMonitoring $false
        Set-MpPreference -DisableBlockAtFirstSeen $false
        Set-MpPreference -MAPSReporting Advanced
        Set-MpPreference -SubmitSamplesConsent SendSafeSamples
        Set-MpPreference -PUAProtection Enabled
        if ($EnableControlledFolderAccess) {
            Set-MpPreference -EnableControlledFolderAccess Enabled
        }
    }
}

function Disable-LegacyCrypto {
    if (-not $DisableLegacyProtocols) {
        return
    }
    $protocols = @("SSL 2.0", "SSL 3.0", "TLS 1.0", "TLS 1.1")
    foreach ($protocol in $protocols) {
        $base = "HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\$protocol"
        foreach ($role in @("Client", "Server")) {
            New-Item -Path "$base\$role" -Force | Out-Null
            New-ItemProperty -Path "$base\$role" -Name Enabled -PropertyType DWord -Value 0 -Force | Out-Null
            New-ItemProperty -Path "$base\$role" -Name DisabledByDefault -PropertyType DWord -Value 1 -Force | Out-Null
        }
    }
}

function Set-LocalFirewall {
    New-NetFirewallRule -DisplayName "OBSERVER Allow Filebeat Outbound Logstash" -Direction Outbound -Protocol TCP -RemotePort 5044 -Action Allow -Profile Any -ErrorAction SilentlyContinue | Out-Null
    New-NetFirewallRule -DisplayName "OBSERVER Block Filebeat Inbound" -Direction Inbound -Program "C:\Program Files\Filebeat\filebeat.exe" -Action Block -Profile Any -ErrorAction SilentlyContinue | Out-Null
}

Assert-Administrator
New-Item -Path "C:\ProgramData\Observer\PowerShellTranscripts" -ItemType Directory -Force | Out-Null
Set-AuditPolicy
Set-PowerShellPolicy
Set-DefenderPolicy
Disable-LegacyCrypto
Set-LocalFirewall
Write-Host "OBSERVER endpoint hardening complete."

