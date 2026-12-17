[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $OUs = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADOrganizationalUnit -Filter * -Properties `
                Description,
                whenCreated,
                whenChanged,
                ProtectedFromAccidentalDeletion |
            Select-Object `
                Name,
                DistinguishedName,
                Description,
                ProtectedFromAccidentalDeletion,
                whenCreated,
                whenChanged
        } -ErrorAction Stop
    )

    Write-Host "`n=== INVENTARIO DE UNIDADES ORGANIZATIVAS ===" -ForegroundColor Cyan
    Write-Host "OU encontradas: $($OUs.Count)" -ForegroundColor Green

    return $OUs
}
catch {
    Write-Host "[ERROR] No se pudieron consultar las unidades organizativas." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}