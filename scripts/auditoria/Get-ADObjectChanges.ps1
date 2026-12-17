[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter()]
    [ValidateRange(1, 3650)]
    [int]$Days = 30
)

$ErrorActionPreference = "Stop"

try {
    $CutoffDate = (Get-Date).AddDays(-$Days)

    $Objects = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            $Domain = Get-ADDomain

            Get-ADObject `
                -SearchBase $Domain.DistinguishedName `
                -SearchScope Subtree `
                -Filter * `
                -Properties whenCreated, whenChanged, objectClass
        } -ErrorAction Stop
    )

    $Results = @(
        $Objects |
        Where-Object {
            $_.whenChanged -ge $CutoffDate -or
            $_.whenCreated -ge $CutoffDate
        } |
        Sort-Object whenChanged -Descending |
        Select-Object `
            Name,
            ObjectClass,
            whenCreated,
            whenChanged,
            DistinguishedName,
            @{
                Name = "ChangeType"
                Expression = {
                    if ($_.whenCreated -ge $CutoffDate) {
                        "Creación reciente"
                    }
                    else {
                        "Modificación reciente"
                    }
                }
            }
    )

    Write-Host "`n=== CAMBIOS RECIENTES EN ACTIVE DIRECTORY ===" -ForegroundColor Cyan
    Write-Host "Periodo: $Days días"
    Write-Host "Fecha de referencia: $CutoffDate"
    Write-Host "Objetos encontrados: $($Results.Count)" -ForegroundColor Green

    return $Results
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los cambios." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}