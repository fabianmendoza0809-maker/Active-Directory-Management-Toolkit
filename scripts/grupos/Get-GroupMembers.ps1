
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$GroupIdentity,

    [Parameter()]
    [switch]$Recursive
)

$ErrorActionPreference = "Stop"

try {
    $Members = @(Invoke-Command -Session $Session `
        -ArgumentList $GroupIdentity, $Recursive.IsPresent `
        -ScriptBlock {
            param($Identity, $UseRecursive)

            Import-Module ActiveDirectory -ErrorAction Stop

            if ($UseRecursive) {
                $GroupMembers = Get-ADGroupMember -Identity $Identity -Recursive
            }
            else {
                $GroupMembers = Get-ADGroupMember -Identity $Identity
            }

            $GroupMembers |
                Select-Object Name, SamAccountName, ObjectClass,
                    DistinguishedName

        } -ErrorAction Stop)

    Write-Host "`n=== INTEGRANTES DEL GRUPO ===" -ForegroundColor Cyan
    Write-Host "Grupo: $GroupIdentity"
    Write-Host "Integrantes encontrados: $($Members.Count)" -ForegroundColor Green

    return $Members
}
catch {
    Write-Host "[ERROR] No se pudieron consultar los integrantes." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
