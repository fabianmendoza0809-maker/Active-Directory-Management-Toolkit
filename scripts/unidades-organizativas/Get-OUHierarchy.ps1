[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $Hierarchy = @(
        Invoke-Command -Session $Session -ScriptBlock {
            Import-Module ActiveDirectory -ErrorAction Stop

            $AllOUs = Get-ADOrganizationalUnit -Filter *

            foreach ($OU in $AllOUs) {
                $Level = ([regex]::Matches(
                    $OU.DistinguishedName,
                    "(?i)(?<!\\),OU="
                )).Count

                [PSCustomObject]@{
                    Name              = $OU.Name
                    Level             = $Level
                    DistinguishedName = $OU.DistinguishedName
                }
            }
        } -ErrorAction Stop
    )

    $Hierarchy = @(
        $Hierarchy | Sort-Object `
            Level,
            DistinguishedName
    )

    Write-Host "`n=== JERARQUIA DE UNIDADES ORGANIZATIVAS ===" -ForegroundColor Cyan

    foreach ($OU in $Hierarchy) {
        $Indentation = " " * ($OU.Level * 4)
        Write-Host "$Indentation|- $($OU.Name)" -ForegroundColor Yellow
    }

    Write-Host "`nTotal de OU: $($Hierarchy.Count)" -ForegroundColor Green

    return $Hierarchy
}
catch {
    Write-Host "[ERROR] No se pudo obtener la jerarquía de OU." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}