[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SearchTerm
)

$ErrorActionPreference = "Stop"

try {
    $AllOUs = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADOrganizationalUnit -Filter * -Properties `
                Description,
                ProtectedFromAccidentalDeletion
        } -ErrorAction Stop
    )

    $Results = @(
        $AllOUs | Where-Object {
            $_.Name -like "*$SearchTerm*" -or
            $_.DistinguishedName -like "*$SearchTerm*"
        } | Select-Object `
            Name,
            Description,
            ProtectedFromAccidentalDeletion,
            DistinguishedName
    )

    Write-Host "`n=== BUSQUEDA DE UNIDADES ORGANIZATIVAS ===" -ForegroundColor Cyan
    Write-Host "Termino: $SearchTerm"
    Write-Host "Resultados: $($Results.Count)" -ForegroundColor Green

    return $Results
}
catch {
    Write-Host "[ERROR] No se pudo realizar la búsqueda de OU." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}