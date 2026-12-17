function Invoke-HardwareDiag {
    param($BaseDir, $LogDir)
    Clear-Host
    Write-Host "[5] Backing Up Drivers & Collecting Hardware Info..." -ForegroundColor Yellow
    $drvDir = Join-Path $BaseDir "DriverBackup_$($env:COMPUTERNAME)"
    New-Item -ItemType Directory -Path $drvDir -Force | Out-Null
    dism /online /export-driver /destination:"$drvDir"
    powercfg /batteryreport /output (Join-Path $LogDir "BatteryReport_$($env:COMPUTERNAME).html") | Out-Null
    Get-ComputerInfo | Select-Object WindowsProductName, OsVersion, CsManufacturer, CsModel, CsTotalPhysicalMemory | Format-List
    Write-Host "[DONE] Drivers -> $drvDir | Battery Report -> $LogDir" -ForegroundColor Green
}