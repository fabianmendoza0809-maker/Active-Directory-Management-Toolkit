[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$OUIdentity
)

$ErrorActionPreference = "Stop"

try {
    $OU = Invoke-Command -Session $Session `
        -ArgumentList $OUIdentity `
        -ScriptBlock {
            param($Identity)

            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADOrganizationalUnit -Identity $Identity -Properties `
                Description,
                whenCreated,
                whenChanged,
                ProtectedFromAccidentalDeletion,
                ManagedBy,
                gPLink |
            Select-Object `
                Name,
                DistinguishedName,
                Description,
                ProtectedFromAccidentalDeletion,
                ManagedBy,
                gPLink,
                whenCreated,
                whenChanged
        } -ErrorAction Stop

    Write-Host "`n=== DETALLES DE LA UNIDAD ORGANIZATIVA ===" -ForegroundColor Cyan
    Write-Host "OU: $($OU.Name)" -ForegroundColor Green

    return $OU
}
catch {
    Write-Host "[ERROR] No se pudo consultar la unidad organizativa." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}