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
                DNSHostName,
                Enabled,
                OperatingSystem,
                OperatingSystemVersion,
                LastLogonDate,
                whenCreated,
                Description |
            Select-Object `
                Name,
                DNSHostName,
                Enabled,
                OperatingSystem,
                OperatingSystemVersion,
                LastLogonDate,
                whenCreated,
                Description,
                DistinguishedName
        } -ErrorAction Stop
    )

    Write-Host "`n=== INVENTARIO DE EQUIPOS DEL DOMINIO ===" -ForegroundColor Cyan
    Write-Host "Equipos encontrados: $($Computers.Count)" -ForegroundColor Green

    return $Computers
}
catch {
    Write-Host "[ERROR] No se pudo obtener el inventario de equipos." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}