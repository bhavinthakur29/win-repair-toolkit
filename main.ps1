#Requires -Version 5.1
$RepoBase = "https://raw.githubusercontent.com/bhavinthakur29/win-repair-toolkit/main"

# Auto-elevate to Admin
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $argsList = if ($PSCommandPath) { "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" } else { "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$RepoBase/main.ps1' | iex`"" }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $argsList
    exit
}

# Set base directory (USB root if external, else Desktop)
$ScriptDrive = if ($PSScriptRoot) { Split-Path -Qualifier $PSScriptRoot } else { $env:SystemDrive }
$IsLocal = $PSScriptRoot -and (Test-Path "$PSScriptRoot\modules")
$BaseDir = if ($ScriptDrive -ne $env:SystemDrive) { $PSScriptRoot } else { "$env:USERPROFILE\Desktop\RepairToolkit" }
$LogDir  = Join-Path $BaseDir "Logs"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$LogFile = Join-Path $LogDir "RepairLog_$($env:COMPUTERNAME)_$(Get-Date -Format 'yyyyMMdd_HHmmss').txt"
Start-Transcript -Path $LogFile -Append | Out-Null

# Load modules (local or GitHub)
foreach ($mod in @("network", "disk", "system", "cleanup", "hardware")) {
    if ($IsLocal) { . "$PSScriptRoot\modules\$mod.ps1" }
    else { Invoke-Expression (Invoke-RestMethod "$RepoBase/modules/$mod.ps1") }
}

function Show-BootMenu {
    Clear-Host
    Write-Host "=== POWER & BOOT SHORTCUTS ===" -ForegroundColor Cyan
    Write-Host "[1] Reboot to WinRE`n[2] Reboot to BIOS/UEFI`n[3] Enable Safe Mode`n[4] Disable Safe Mode`n[0] Back"
    switch (Read-Host "Select") {
        '1' { shutdown /r /o /f /t 0; exit }
        '2' { shutdown /r /fw /f /t 0; exit }
        '3' { bcdedit /set "{current}" safeboot minimal; Pause }
        '4' { bcdedit /deletevalue "{current}" safeboot; Pause }
    }
}

while ($true) {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host "  WINDOWS REPAIR TOOLKIT  |  PC: $env:COMPUTERNAME" -ForegroundColor Cyan
    Write-Host "  Logs: $LogDir" -ForegroundColor DarkGray
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host "  [1] Network & Wi-Fi Fix"
    Write-Host "  [2] Disk & SSD Health (Dirty Bit + TRIM + Scan)"
    Write-Host "  [3] Windows System Repair (DISM + SFC + WU Reset)"
    Write-Host "  [4] Deep Cleanup (Temp + Prefetch + Recycle Bin)"
    Write-Host "  [5] Driver Backup & Hardware Diagnostics"
    Write-Host "  [6] Power & Boot Shortcuts"
    Write-Host "  [7] Open Session Log"
    Write-Host "  [0] Exit"
    Write-Host "====================================================" -ForegroundColor Cyan

    switch (Read-Host "Select (0-7)") {
        '1' { Invoke-NetworkFix; Pause }
        '2' { Invoke-DiskHealth; Pause }
        '3' { Invoke-SystemRepair; Pause }
        '4' { Invoke-DeepCleanup; Pause }
        '5' { Invoke-HardwareDiag -BaseDir $BaseDir -LogDir $LogDir; Pause }
        '6' { Show-BootMenu }
        '7' { notepad $LogFile }
        '0' { Stop-Transcript | Out-Null; exit }
    }
}