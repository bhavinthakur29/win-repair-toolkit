function Invoke-DeepCleanup {
    Clear-Host
    Write-Host "[4] Cleaning Temp, Prefetch, DO Cache & Recycle Bin..." -ForegroundColor Yellow
    $paths = @(
        "$env:TEMP\*",
        "C:\Windows\Temp\*",
        "C:\Windows\Prefetch\*",
        "C:\Windows\SoftwareDistribution\DeliveryOptimization\*"
    )
    foreach ($p in $paths) { Remove-Item -Path $p -Recurse -Force -ErrorAction SilentlyContinue }
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue
    Write-Host "`n[DONE] Deep cleanup complete." -ForegroundColor Green
}