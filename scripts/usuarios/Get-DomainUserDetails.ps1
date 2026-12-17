[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$SamAccountName
)

$ErrorActionPreference = "Stop"

try {
    $User = Invoke-Command -Session $Session -ArgumentList $SamAccountName -ScriptBlock {
        param($Account)

        Import-Module ActiveDirectory -ErrorAction Stop

        Get-ADUser -Identity $Account -Properties `
            Department, Title, EmailAddress, Description,
            Created, Modified, LastLogonDate, PasswordLastSet |
        Select-Object Name, SamAccountName, UserPrincipalName,
            Enabled, Department, Title, EmailAddress,
            Description, Created, Modified, LastLogonDate,
            PasswordLastSet, DistinguishedName
    } -ErrorAction Stop

    Write-Host "`n=== DETALLES DEL USUARIO ===" -ForegroundColor Cyan

    return $User
}
catch {
    Write-Host "[ERROR] No se pudo consultar el usuario: $SamAccountName" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
