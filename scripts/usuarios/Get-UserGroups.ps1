[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SamAccountName
)

$ErrorActionPreference = "Stop"

try {
    $Groups = Invoke-Command -Session $Session -ArgumentList $SamAccountName -ScriptBlock {
        param($Account)

        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADPrincipalGroupMembership -Identity $Account |
        Select-Object Name, GroupCategory, GroupScope, DistinguishedName
    } -ErrorAction Stop

    Write-Host "`n=== GRUPOS DEL USUARIO: $SamAccountName ===" -ForegroundColor Cyan
    Write-Host "Grupos encontrados: $($Groups.Count)" -ForegroundColor Green

    return $Groups
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los grupos del usuario." -ForegroundColor Red
    throw
}
