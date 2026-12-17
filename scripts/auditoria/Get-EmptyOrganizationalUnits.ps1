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

            $OUs = Get-ADOrganizationalUnit -Filter *

            foreach ($OU in $OUs) {
                $Objects = @(
                    Get-ADObject `
                        -SearchBase $OU.DistinguishedName `
                        -SearchScope OneLevel `
                        -Filter * `
                        -ErrorAction Stop
                )

                if ($Objects.Count -eq 0) {
                    [PSCustomObject]@{
                        Name              = $OU.Name
                        ObjectCount       = 0
                        DistinguishedName = $OU.DistinguishedName
                    }
                }
            }
        } -ErrorAction Stop
    )

    Write-Host "`n=== AUDITORIA DE OU VACIAS ===" -ForegroundColor Cyan
    Write-Host "OU sin objetos directos: $($Results.Count)" -ForegroundColor Yellow

    return $Results
}
catch {
    Write-Host "[ERROR] No se pudieron consultar las OU vacías." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}