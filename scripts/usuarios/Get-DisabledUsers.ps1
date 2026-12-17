[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Users = Invoke-Command -Session $Session -ScriptBlock {
        Import-Module ActiveDirectory -ErrorAction Stop

        Search-ADAccount -AccountDisabled -UsersOnly |
        Select-Object Name, SamAccountName, Enabled, DistinguishedName
    } -ErrorAction Stop

    Write-Host "`n=== USUARIOS DESHABILITADOS ===" -ForegroundColor Cyan
    Write-Host "Total encontrados: $($Users.Count)" -ForegroundColor Yellow

    return $Users
}
catch {
    Write-Host "[ERROR] No se pudieron consultar las cuentas deshabilitadas." -ForegroundColor Red
    throw
}
