[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SearchTerm
)

$ErrorActionPreference = "Stop"

try {
    $Groups = @(Invoke-Command -Session $Session `
        -ArgumentList $SearchTerm `
        -ScriptBlock {
            param($Term)

            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADGroup -Filter * |
            Where-Object {
                $_.Name -like "*$Term*" -or
                $_.SamAccountName -like "*$Term*"
            } |
            Select-Object Name, SamAccountName,
                GroupCategory, GroupScope, DistinguishedName
        } -ErrorAction Stop)

    Write-Host "`n=== BUSQUEDA DE GRUPOS ===" -ForegroundColor Cyan
    Write-Host "Termino: $SearchTerm"
    Write-Host "Resultados: $($Groups.Count)" -ForegroundColor Green

    return $Groups
}
catch {
    Write-Host "[ERROR] No se pudo realizar la busqueda." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
