[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$ConfigPath = Join-Path $PSScriptRoot "..\..\config\ToolkitConfig.ps1"

if (-not (Test-Path $ConfigPath)) {
    throw "No se encontro el archivo de configuracion: $ConfigPath"
}

. $ConfigPath

Write-Host "`n=== CONEXION A ACTIVE DIRECTORY ===" -ForegroundColor Cyan
Write-Host "Servidor: $($ToolkitConfig.ServerName)"
Write-Host "Dominio: $($ToolkitConfig.DomainName)"

$Credential = Get-Credential `
    -UserName "$($ToolkitConfig.DomainNetBIOS)\usr_adtoolkit" `
    -Message "Credenciales para consultar Active Directory"

try {
    $Session = New-PSSession `
        -ComputerName $ToolkitConfig.ServerName `
        -Authentication Negotiate `
        -Credential $Credential `
        -ErrorAction Stop

    $DomainInfo = Invoke-Command -Session $Session -ScriptBlock {
        Import-Module ActiveDirectory
        Get-ADDomain | Select-Object DNSRoot, NetBIOSName
    }

    Write-Host "`n[OK] Conexion establecida correctamente." -ForegroundColor Green
    Write-Host "Dominio: $($DomainInfo.DNSRoot)" -ForegroundColor Green

    return $Session
}
catch {
    Write-Host "`n[ERROR] No fue posible conectar con Active Directory." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
finally {
    Remove-Variable Credential -ErrorAction SilentlyContinue
}
