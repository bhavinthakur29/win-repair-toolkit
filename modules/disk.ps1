function Invoke-DiskHealth {
    Clear-Host
    Write-Host "[2] Checking Disk Health, Dirty Bit & TRIM..." -ForegroundColor Yellow
    fsutil dirty query C:
    Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus | Format-Table -AutoSize
    Write-Host "Running SSD TRIM / Optimization..." -ForegroundColor Cyan
    defrag C: /O
    Write-Host "`nRunning Online NTFS Scan (Repair-Volume)..." -ForegroundColor Cyan
    $scanResult = Repair-Volume -DriveLetter C -Scan
    Write-Host "Scan Result: $scanResult" -ForegroundColor $(if ($scanResult -eq "NoErrorsFound") { "Green" } else { "Red" })

    if ($scanResult -eq "ScanErrorsFoundNeedSpotFix") {
        $ans = Read-Host "`nNTFS errors found. Schedule SpotFix for next reboot? (Y/N)"
        if ($ans -match '^[Yy]$') {
            Repair-Volume -DriveLetter C -SpotFix
            $reb = Read-Host "SpotFix scheduled. Reboot now to apply? (Y/N)"
            if ($reb -match '^[Yy]$') { Restart-Computer -Force }
        }
    }
    Write-Host "`n[DONE] Disk health check complete." -ForegroundColor Green
}