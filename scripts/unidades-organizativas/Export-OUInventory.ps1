[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $ConfigPath = Join-Path $PSScriptRoot "..\..\config\ToolkitConfig.ps1"

    if (-not (Test-Path $ConfigPath)) {
        throw "No se encontró la configuración: $ConfigPath"
    }

    . $ConfigPath

    if (-not (Test-Path $ToolkitConfig.ReportPath)) {
        New-Item -Path $ToolkitConfig.ReportPath -ItemType Directory -Force |
            Out-Null
    }

    $InventoryScript = Join-Path $PSScriptRoot "Get-DomainOUs.ps1"

    $OUs = @(
        & $InventoryScript -Session $Session
    )

    if ($OUs.Count -eq 0) {
        Write-Host "[INFO] No hay unidades organizativas para exportar." -ForegroundColor Yellow
        return
    }

    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $FileName = "AD_OUs_$Timestamp.csv"
    $ExportPath = Join-Path $ToolkitConfig.ReportPath $FileName

    $OUs | Export-Csv `
        -Path $ExportPath `
        -NoTypeInformation `
        -Encoding UTF8

    Write-Host "`n=== EXPORTACION DE OU COMPLETADA ===" -ForegroundColor Cyan
    Write-Host "Registros: $($OUs.Count)" -ForegroundColor Green
    Write-Host "Archivo: $ExportPath" -ForegroundColor Green

    return $ExportPath
}
catch {
    Write-Host "[ERROR] No se pudo exportar el inventario de OU." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}