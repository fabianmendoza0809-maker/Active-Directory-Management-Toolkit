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

            Get-ADComputer -Filter 'Enabled -eq $false' -Properties `
                OperatingSystem,
                LastLogonDate,
                whenChanged,
                Description |
            Select-Object `
                Name,
                Enabled,
                OperatingSystem,
                LastLogonDate,
                whenChanged,
                Description,
                DistinguishedName
        } -ErrorAction Stop
    )

    Write-Host "`n=== EQUIPOS DESHABILITADOS ===" -ForegroundColor Cyan
    Write-Host "Equipos deshabilitados: $($Computers.Count)" -ForegroundColor Yellow

    return $Computers
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los equipos deshabilitados." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}