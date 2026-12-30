<#
    Verify that critical services are running.
    Optionally restart stopped services.
#>

param(
    [switch]$AutoRestart
)

$criticalServices = @(
    @{ Name = "Spooler";   Display = "Print Spooler" },
    @{ Name = "W32Time";   Display = "Windows Time" },
    @{ Name = "MSSQLSERVER"; Display = "SQL Server" },
    @{ Name = "WinRM";     Display = "Windows Remote Management" }
)

foreach ($svc in $criticalServices) {
    $service = Get-Service -Name $svc.Name -ErrorAction SilentlyContinue

    if (-not $service) {
        Write-Warning "$($svc.Display) ($($svc.Name)) - NOT FOUND"
        continue
    }

    if ($service.Status -eq "Running") {
        Write-Host "$($svc.Display) - RUNNING" -ForegroundColor Green
    }
    else {
        Write-Warning "$($svc.Display) - $($service.Status)"

        if ($AutoRestart) {
            try {
                Start-Service -Name $svc.Name
                Write-Host "  -> Restarted successfully" -ForegroundColor Yellow
            }
            catch {
                Write-Error "  -> Failed to restart: $_"
            }
        }
    }
}
