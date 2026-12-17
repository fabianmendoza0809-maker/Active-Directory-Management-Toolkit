[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Computers = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADComputer -Filter * -Properties `
                OperatingSystem,
                OperatingSystemVersion,
                Enabled |
            Select-Object `
                Name,
                OperatingSystem,
                OperatingSystemVersion,
                Enabled
        } -ErrorAction Stop
    )

    $Summary = @(
        $Computers |
        Group-Object -Property OperatingSystem |
        Sort-Object Count -Descending |
        Select-Object @{
            Name = "SistemaOperativo"
            Expression = {
                if ([string]::IsNullOrWhiteSpace($_.Name)) {
                    "No especificado"
                }
                else {
                    $_.Name
                }
            }
        }, Count
    )

    Write-Host "`n=== SISTEMAS OPERATIVOS REGISTRADOS ===" -ForegroundColor Cyan
    Write-Host "Equipos analizados: $($Computers.Count)" -ForegroundColor Green

    return $Summary
}
catch {
    Write-Host "[ERROR] No se pudo generar el resumen de sistemas operativos." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}