<#
    Check disk space on a list of servers.
    Alerts if any drive is below the threshold.
#>

param(
    [int]$ThresholdPercent = 20
)

$servers = @("SRV-APP01", "SRV-DB01", "SRV-FILE01")

foreach ($server in $servers) {
    try {
        $disks = Get-CimInstance Win32_LogicalDisk -ComputerName $server -Filter "DriveType=3"

        foreach ($disk in $disks) {
            $freePercent = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
            $freeMB = [math]::Round($disk.FreeSpace / 1GB, 1)
            $totalGB = [math]::Round($disk.Size / 1GB, 1)

            if ($freePercent -lt $ThresholdPercent) {
                Write-Warning "[$server] $($disk.DeviceID) - $freeMB GB free / $totalGB GB ($freePercent%) - LOW SPACE"
            }
            else {
                Write-Host "[$server] $($disk.DeviceID) - $freeMB GB free / $totalGB GB ($freePercent%) - OK" -ForegroundColor Green
            }
        }
    }
    catch {
        Write-Error "[$server] Unreachable - $_"
    }
}
