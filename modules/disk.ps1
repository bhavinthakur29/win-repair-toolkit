function Invoke-DiskHealth {
    Clear-Host
    Write-Host "[2] Checking Disk Health, Dirty Bit & TRIM..." -ForegroundColor Yellow
    fsutil dirty query C:
    Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus | Format-Table -AutoSize
    Write-Host "Running SSD TRIM / Optimization..." -ForegroundColor Cyan
    defrag C: /O
    Write-Host "`nRunning Online NTFS Scan (Repair-Volume)..." -ForegroundColor Cyan
    Repair-Volume -DriveLetter C -Scan
    Write-Host "`n[DONE] Disk health check complete." -ForegroundColor Green
}