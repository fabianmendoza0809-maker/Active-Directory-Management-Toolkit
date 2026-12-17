
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter()]
    [string]$SearchBase = ""
)

$ErrorActionPreference = "Stop"

try {
    if ($Session.State -ne "Opened") {
        throw "La sesion remota no esta abierta."
    }

    $Users = Invoke-Command -Session $Session -ArgumentList $SearchBase -ScriptBlock {
        param($Base)

        Import-Module ActiveDirectory -ErrorAction Stop

        # Si no se especifica una OU, utilizar la raiz del dominio.
        if ([string]::IsNullOrWhiteSpace($Base)) {
            $Base = (Get-ADDomain).DistinguishedName
        }

        Get-ADUser -Filter * `
            -SearchBase $Base `
            -SearchScope Subtree `
            -Properties Department, Title, EmailAddress, LastLogonDate, whenCreated |
        Select-Object `
            Name,
            SamAccountName,
            Enabled,
            Department,
            Title,
            EmailAddress,
            LastLogonDate,
            whenCreated,
            DistinguishedName
    } -ErrorAction Stop

    Write-Host "`n=== INVENTARIO DE USUARIOS ===" -ForegroundColor Cyan
    Write-Host "Total de usuarios: $($Users.Count)" -ForegroundColor Green

    return $Users
}
catch {
    Write-Host "[ERROR] No se pudo consultar el inventario." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
