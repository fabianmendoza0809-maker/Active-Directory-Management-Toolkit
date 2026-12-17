
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Users = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            $Domain = Get-ADDomain

            $ADUsers = Get-ADUser `
                -Filter 'PasswordNeverExpires -eq $true' `
                -Properties Enabled, PasswordNeverExpires, PasswordLastSet, `
                    LastLogonDate, Department, Description, SID

            foreach ($User in $ADUsers) {

                $RID = ($User.SID.Value -split "-")[-1]
                $IsBuiltIn = $RID -in @("500", "501", "502")

                if (-not $User.Enabled) {
                    $AccountStatus = "Deshabilitada"
                    $Severity = "Informativa"
                }
                else {
                    $AccountStatus = "Habilitada"
                    $Severity = "Revisión"
                }

                if ($IsBuiltIn) {
                    $AccountType = "Cuenta integrada"
                }
                else {
                    $AccountType = "Cuenta de usuario"
                }

                [PSCustomObject]@{
                    Name                = $User.Name
                    SamAccountName      = $User.SamAccountName
                    Enabled             = $User.Enabled
                    AccountStatus       = $AccountStatus
                    AccountType         = $AccountType
                    IsBuiltIn           = $IsBuiltIn
                    PasswordNeverExpires = $User.PasswordNeverExpires
                    PasswordLastSet     = $User.PasswordLastSet
                    LastLogonDate       = $User.LastLogonDate
                    Department          = $User.Department
                    Description         = $User.Description
                    Severity            = $Severity
                    DistinguishedName   = $User.DistinguishedName
                }
            }
        } -ErrorAction Stop
    )

    Write-Host "`n=== CUENTAS CON CONTRASENA SIN EXPIRACION ===" -ForegroundColor Cyan
    Write-Host "Cuentas encontradas: $($Users.Count)" -ForegroundColor Yellow

    $Users |
        Group-Object Severity |
        ForEach-Object {
            Write-Host "$($_.Name): $($_.Count)"
        }

    return $Users
}
catch {
    Write-Host "[ERROR] No se pudieron consultar las cuentas." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
