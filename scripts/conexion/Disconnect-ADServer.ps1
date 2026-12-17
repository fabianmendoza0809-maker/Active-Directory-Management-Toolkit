[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

if ($Session.State -eq "Opened") {
    Remove-PSSession -Session $Session
    Write-Host "[OK] Sesion remota cerrada." -ForegroundColor Green
}
else {
    Write-Host "[INFO] La sesion ya estaba cerrada." -ForegroundColor Yellow
}
