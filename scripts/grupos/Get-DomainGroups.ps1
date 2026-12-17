[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Groups = @(Invoke-Command -Session $Session -ScriptBlock {
        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADGroup -Filter * -Properties Description |
        Select-Object Name, SamAccountName, GroupCategory,
            GroupScope, Description, DistinguishedName
    } -ErrorAction Stop)

    Write-Host "`n=== INVENTARIO DE GRUPOS ===" -ForegroundColor Cyan
    Write-Host "Total de grupos: $($Groups.Count)" -ForegroundColor Green

    return $Groups
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los grupos." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
