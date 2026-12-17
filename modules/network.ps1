function Invoke-NetworkFix {
    Clear-Host
    Write-Host "[1] Resetting Network Stack & Wi-Fi..." -ForegroundColor Yellow
    ipconfig /release | Out-Null
    ipconfig /flushdns | Out-Null
    ipconfig /renew | Out-Null
    netsh winsock reset | Out-Null
    netsh int ip reset | Out-Null
    Restart-Service wlansvc -Force -ErrorAction SilentlyContinue
    Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -or $_.Name -like '*Wi-Fi*' } | Restart-NetAdapter -Confirm:$false -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 4
    Write-Host "`nTesting connectivity (1.1.1.1)..." -ForegroundColor Cyan
    Test-Connection -ComputerName 1.1.1.1 -Count 3
    Write-Host "`n[DONE] Reboot if internet is still down." -ForegroundColor Green
}