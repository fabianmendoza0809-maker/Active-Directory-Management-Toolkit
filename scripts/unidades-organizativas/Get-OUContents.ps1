[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter(Mandatory = $true)]
    [string]$OUIdentity
)

$ErrorActionPreference = "Stop"

try {
    $Objects = @(
        Invoke-Command -Session $Session `
            -ArgumentList $OUIdentity `
            -ScriptBlock {
                param($Identity)

                Import-Module ActiveDirectory -ErrorAction Stop

                $OU = Get-ADOrganizationalUnit `
                    -Identity $Identity `
                    -ErrorAction Stop

                Get-ADObject `
                    -SearchBase $OU.DistinguishedName `
                    -SearchScope OneLevel `
                    -Filter * `
                    -Properties objectClass, whenCreated, whenChanged |
                Select-Object `
                    Name,
                    ObjectClass,
                    whenCreated,
                    whenChanged,
                    DistinguishedName
            } -ErrorAction Stop
    )

    Write-Host "`n=== CONTENIDO DE LA UNIDAD ORGANIZATIVA ===" -ForegroundColor Cyan
    Write-Host "OU: $OUIdentity"
    Write-Host "Objetos encontrados: $($Objects.Count)" -ForegroundColor Green

    return $Objects
}
catch {
    Write-Host "[ERROR] No se pudo consultar el contenido de la OU." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}