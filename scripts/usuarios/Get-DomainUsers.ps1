[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    if ($Session.State -ne "Opened") {
        throw "La sesion remota no esta abierta."
    }

    $Users = @(Invoke-Command -Session $Session -ScriptBlock {
        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADUser -Filter * -Properties Department, Title, EmailAddress |
        Select-Object Name, SamAccountName, Enabled,
            Department, Title, EmailAddress, DistinguishedName
    } -ErrorAction Stop)

    Write-Host "`n=== USUARIOS DE TODO EL DOMINIO ===" -ForegroundColor Cyan
    Write-Host "Total encontrados: $($Users.Count)" -ForegroundColor Green

    return $Users
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los usuarios del dominio." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
