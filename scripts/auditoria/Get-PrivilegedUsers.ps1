
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Results = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            $Domain = Get-ADDomain
            $DomainSID = $Domain.DomainSID.Value

            $PrivilegedSIDs = @(
                "$DomainSID-512", # Domain Admins
                "$DomainSID-518", # Schema Admins
                "$DomainSID-519", # Enterprise Admins
                "$DomainSID-520", # Group Policy Creator Owners
                "S-1-5-32-544",   # Administrators
                "S-1-5-32-548",   # Account Operators
                "S-1-5-32-549",   # Server Operators
                "S-1-5-32-550",   # Print Operators
                "S-1-5-32-551"    # Backup Operators
            )

            $Findings = foreach ($SID in $PrivilegedSIDs) {
                try {
                    $Group = Get-ADGroup -Identity $SID -ErrorAction Stop

                    $Members = @(
                        Get-ADGroupMember `
                            -Identity $Group.DistinguishedName `
                            -Recursive `
                            -ErrorAction Stop |
                        Where-Object { $_.ObjectClass -eq "user" }
                    )

                    foreach ($Member in $Members) {
                        $User = Get-ADUser `
                            -Identity $Member.DistinguishedName `
                            -Properties Enabled, Department, LastLogonDate, SID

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

                        [PSCustomObject]@{
                            GroupName          = $Group.Name
                            GroupSID           = $SID
                            UserName           = $User.Name
                            SamAccountName     = $User.SamAccountName
                            Enabled            = $User.Enabled
                            AccountStatus      = $AccountStatus
                            IsBuiltIn          = $IsBuiltIn
                            Department         = $User.Department
                            LastLogonDate      = $User.LastLogonDate
                            Severity           = $Severity
                            DistinguishedName  = $User.DistinguishedName
                        }
                    }
                }
                catch {
                    # Un grupo inexistente en este dominio se omite.
                }
            }

            $Findings
        } -ErrorAction Stop
    )

    $UniqueUsers = @(
        $Results |
            Select-Object -ExpandProperty SamAccountName -Unique
    )

    Write-Host "`n=== AUDITORIA DE USUARIOS PRIVILEGIADOS ===" -ForegroundColor Cyan
    Write-Host "Asignaciones encontradas: $($Results.Count)" -ForegroundColor Yellow
    Write-Host "Usuarios unicos: $($UniqueUsers.Count)" -ForegroundColor Yellow

    return $Results
}
catch {
    Write-Host "[ERROR] No se pudo realizar la auditoria de privilegios." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
