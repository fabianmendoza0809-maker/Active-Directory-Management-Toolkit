[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SearchTerm
)

$ErrorActionPreference = "Stop"

try {
    $Users = Invoke-Command -Session $Session -ArgumentList $SearchTerm -ScriptBlock {
        param($Term)

        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADUser -Filter * -Properties Department, EmailAddress |
        Where-Object {
            $_.Name -like "*$Term*" -or
            $_.SamAccountName -like "*$Term*" -or
            $_.UserPrincipalName -like "*$Term*"
        } |
        Select-Object Name, SamAccountName, Enabled,
            Department, EmailAddress, DistinguishedName
    } -ErrorAction Stop

    Write-Host "`n=== BUSQUEDA DE USUARIOS ===" -ForegroundColor Cyan
    Write-Host "Termino: $SearchTerm"
    Write-Host "Resultados: $(@($Users).Count)" -ForegroundColor Green

    return $Users
}
catch {
    Write-Host "[ERROR] No se pudo realizar la busqueda." -ForegroundColor Red
    throw
}
