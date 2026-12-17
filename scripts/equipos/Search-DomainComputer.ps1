[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SearchTerm
)

$ErrorActionPreference = "Stop"

try {
    $AllComputers = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADComputer -Filter * -Properties `
                DNSHostName,
                Enabled,
                OperatingSystem,
                LastLogonDate
        } -ErrorAction Stop
    )

    $Results = @(
        $AllComputers | Where-Object {
            $_.Name -like "*$SearchTerm*" -or
            $_.DNSHostName -like "*$SearchTerm*"
        } | Select-Object `
            Name,
            DNSHostName,
            Enabled,
            OperatingSystem,
            LastLogonDate,
            DistinguishedName
    )

    Write-Host "`n=== BUSQUEDA DE EQUIPOS ===" -ForegroundColor Cyan
    Write-Host "Termino: $SearchTerm"
    Write-Host "Resultados: $($Results.Count)" -ForegroundColor Green

    return $Results
}
catch {
    Write-Host "[ERROR] No se pudo realizar la búsqueda." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}