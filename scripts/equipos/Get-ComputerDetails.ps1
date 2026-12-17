[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$ComputerIdentity
)

$ErrorActionPreference = "Stop"

try {
    $Computer = Invoke-Command -Session $Session `
        -ArgumentList $ComputerIdentity `
        -ScriptBlock {
            param($Identity)

            Import-Module ActiveDirectory -ErrorAction Stop

            Get-ADComputer -Identity $Identity -Properties `
                DNSHostName,
                Enabled,
                OperatingSystem,
                OperatingSystemVersion,
                LastLogonDate,
                whenCreated,
                whenChanged,
                Description,
                ManagedBy,
                MemberOf,
                ServicePrincipalName |
            Select-Object `
                Name,
                DNSHostName,
                Enabled,
                OperatingSystem,
                OperatingSystemVersion,
                LastLogonDate,
                whenCreated,
                whenChanged,
                Description,
                ManagedBy,
                MemberOf,
                ServicePrincipalName,
                DistinguishedName
        } -ErrorAction Stop

    Write-Host "`n=== DETALLES DEL EQUIPO ===" -ForegroundColor Cyan
    Write-Host "Nombre: $($Computer.Name)" -ForegroundColor Green

    return $Computer
}
catch {
    Write-Host "[ERROR] No se pudo consultar el equipo." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}