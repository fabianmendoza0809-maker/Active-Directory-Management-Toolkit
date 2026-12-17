[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter()]
    [ValidateRange(1, 3650)]
    [int]$DaysInactive = 90
)

$ErrorActionPreference = "Stop"

try {
    $CutoffDate = (Get-Date).AddDays(-$DaysInactive)

    $Computers = @(
        Invoke-Command -Session $Session `
            -ArgumentList $DaysInactive `
            -ScriptBlock {
                param($Days)

                Import-Module ActiveDirectory -ErrorAction Stop

                Get-ADComputer -Filter * -Properties `
                    OperatingSystem,
                    LastLogonDate,
                    Enabled,
                    whenCreated
            } -ErrorAction Stop
    )

    $Inactive = @(
        $Computers | Where-Object {
            $null -eq $_.LastLogonDate -or
            $_.LastLogonDate -lt $CutoffDate
        } | Select-Object `
            Name,
            Enabled,
            OperatingSystem,
            LastLogonDate,
            whenCreated,
            DistinguishedName
    )

    Write-Host "`n=== EQUIPOS SIN ACTIVIDAD RECIENTE ===" -ForegroundColor Cyan
    Write-Host "Periodo evaluado: $DaysInactive días"
    Write-Host "Fecha de referencia: $CutoffDate"
    Write-Host "Equipos encontrados: $($Inactive.Count)" -ForegroundColor Yellow

    return $Inactive
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los equipos inactivos." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}