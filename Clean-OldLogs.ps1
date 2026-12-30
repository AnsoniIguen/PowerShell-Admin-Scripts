<#
    Delete log files older than a specified number of days.
    Targets common log directories.
#>

param(
    [int]$DaysOld = 30,
    [switch]$WhatIf
)

$logPaths = @(
    "C:\Logs",
    "C:\inetpub\logs\LogFiles",
    "C:\Windows\Temp"
)

$cutoffDate = (Get-Date).AddDays(-$DaysOld)
$totalDeleted = 0
$totalSizeMB = 0

foreach ($path in $logPaths) {
    if (-not (Test-Path $path)) {
        Write-Host "[$path] - Path not found, skipping" -ForegroundColor Gray
        continue
    }

    $oldFiles = Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt $cutoffDate -and $_.Extension -match '\.(log|tmp|txt)$' }

    foreach ($file in $oldFiles) {
        $sizeMB = [math]::Round($file.Length / 1MB, 2)

        if ($WhatIf) {
            Write-Host "[WHATIF] Would delete: $($file.FullName) ($sizeMB MB)" -ForegroundColor Yellow
        }
        else {
            try {
                Remove-Item $file.FullName -Force -Confirm:$false
                $totalDeleted++
                $totalSizeMB += $sizeMB
            }
            catch {
                Write-Warning "Cannot delete $($file.FullName): $_"
            }
        }
    }
}

Write-Host "`nDone. Deleted $totalDeleted files ($([math]::Round($totalSizeMB, 1)) MB freed)." -ForegroundColor Cyan
