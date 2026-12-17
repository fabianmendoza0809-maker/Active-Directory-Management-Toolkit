
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter()]
    [ValidateRange(1, 3650)]
    [int]$Days = 90
)

$ErrorActionPreference = "Stop"

try {
    $Results = @(
        Invoke-Command -Session $Session -ArgumentList $Days -ScriptBlock {
            param($InactiveDays)

            Import-Module ActiveDirectory -ErrorAction Stop

            $CutoffDate = (Get-Date).AddDays(-$InactiveDays)

            $Users = Get-ADUser -Filter * -Properties `
                Enabled, LastLogonDate, WhenCreated, SID, `
                Description, Department

            foreach ($User in $Users) {

                $IsStale = (
                    $null -eq $User.LastLogonDate -or
                    $User.LastLogonDate -lt $CutoffDate
                )

                if (-not $IsStale) {
                    continue
                }

                $SIDValue = $User.SID.Value
                $RID = ($SIDValue -split "-")[-1]

                $IsBuiltIn = $RID -in @("500", "501", "502")

                if ($IsBuiltIn) {
                    $AccountType = "Cuenta integrada"
                }
                else {
                    $AccountType = "Cuenta de usuario"
                }

                if (-not $User.Enabled) {
                    $Status = "Deshabilitada"
                    $Severity = "Informativa"
                }
                elseif ($IsBuiltIn) {
                    $Status = "Integrada habilitada"
                    $Severity = "Revisión"
                }
                else {
                    $Status = "Habilitada"
                    $Severity = "Revisión"
                }

                if ($null -eq $User.LastLogonDate) {
                    $Reason = "Sin fecha de ultimo inicio de sesion registrada"
                }
                else {
                    $Reason = "Ultimo inicio de sesion anterior al periodo establecido"
                }

                [PSCustomObject]@{
                    Name              = $User.Name
                    SamAccountName    = $User.SamAccountName
                    Enabled           = $User.Enabled
                    AccountStatus     = $Status
                    AccountType       = $AccountType
                    IsBuiltIn         = $IsBuiltIn
                    LastLogonDate     = $User.LastLogonDate
                    DaysInactive      = if ($User.LastLogonDate) {
                        [int]((Get-Date) - $User.LastLogonDate).TotalDays
                    } else {
                        $null
                    }
                    AuditReason       = $Reason
                    Severity          = $Severity
                    Department        = $User.Department
                    DistinguishedName = $User.DistinguishedName
                }
            }
        } -ErrorAction Stop
    )

    Write-Host "`n=== AUDITORIA DE CUENTAS INACTIVAS ===" -ForegroundColor Cyan
    Write-Host "Periodo evaluado: $Days dias"
    Write-Host "Cuentas encontradas: $($Results.Count)" -ForegroundColor Yellow

    return $Results

}
catch {
    Write-Host "[ERROR] No se pudieron consultar las cuentas inactivas." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
