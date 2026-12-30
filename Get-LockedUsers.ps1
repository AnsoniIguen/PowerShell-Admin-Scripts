<#
    Find locked Active Directory accounts.
    Optionally unlock them.
#>

param(
    [switch]$Unlock
)

$lockedUsers = Search-ADAccount -LockedOut | Select-Object Name, SamAccountName, LastLogonDate, LockedOut

if ($lockedUsers.Count -eq 0) {
    Write-Host "No locked accounts found." -ForegroundColor Green
    return
}

Write-Host "Locked accounts found: $($lockedUsers.Count)" -ForegroundColor Yellow
$lockedUsers | Format-Table -AutoSize

if ($Unlock) {
    foreach ($user in $lockedUsers) {
        try {
            Unlock-ADAccount -Identity $user.SamAccountName
            Write-Host "Unlocked: $($user.Name) ($($user.SamAccountName))" -ForegroundColor Green
        }
        catch {
            Write-Error "Failed to unlock $($user.Name): $_"
        }
    }
}
else {
    Write-Host "Run with -Unlock to unlock these accounts." -ForegroundColor Gray
}
