[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Policy = Invoke-Command -Session $Session -ScriptBlock {
        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADDefaultDomainPasswordPolicy |
        Select-Object `
            DistinguishedName,
            ComplexityEnabled,
            MinPasswordLength,
            PasswordHistoryCount,
            MinPasswordAge,
            MaxPasswordAge,
            LockoutThreshold,
            LockoutDuration,
            LockoutObservationWindow,
            ReversibleEncryptionEnabled
    } -ErrorAction Stop

    Write-Host "`n=== POLITICA DE CONTRASEÑAS DEL DOMINIO ===" -ForegroundColor Cyan

    return $Policy
}
catch {
    Write-Host "[ERROR] No se pudo consultar la política de contraseñas." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}