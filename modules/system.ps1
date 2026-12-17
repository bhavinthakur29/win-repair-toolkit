function Invoke-SystemRepair {
    Clear-Host
    Write-Host "[3] Running DISM, SFC & Windows Update Reset..." -ForegroundColor Yellow
    DISM /Online /Cleanup-Image /RestoreHealth
    sfc /scannow
    Write-Host "`nResetting Windows Update cache..." -ForegroundColor Cyan
    $svcs = "wuauserv", "bits", "cryptsvc"
    Stop-Service $svcs -Force -ErrorAction SilentlyContinue
    $tag = Get-Date -Format "yyyyMMddHHmmss"
    Rename-Item "C:\Windows\SoftwareDistribution" "SoftwareDistribution.old_$tag" -ErrorAction SilentlyContinue
    Rename-Item "C:\Windows\System32\catroot2" "catroot2.old_$tag" -ErrorAction SilentlyContinue
    Start-Service $svcs -ErrorAction SilentlyContinue
    Write-Host "`n[DONE] System repair finished." -ForegroundColor Green
}