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

    $InventoryScript = Join-Path $PSScriptRoot "Get-DomainComputers.ps1"

    $Computers = @(
        & $InventoryScript -Session $Session
    )

    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

    $FileName = "AD_Computers_$Timestamp.csv"
    $ExportPath = Join-Path $ToolkitConfig.ReportPath $FileName

    if ($Computers.Count -eq 0) {
        Write-Host "[INFO] No hay equipos para exportar." -ForegroundColor Yellow
        return
    }

    $Computers | Export-Csv `
        -Path $ExportPath `
        -NoTypeInformation `
        -Encoding UTF8

    Write-Host "`n=== EXPORTACION COMPLETADA ===" -ForegroundColor Cyan
    Write-Host "Registros: $($Computers.Count)" -ForegroundColor Green
    Write-Host "Archivo: $ExportPath" -ForegroundColor Green

    return $ExportPath
}
catch {
    Write-Host "[ERROR] No se pudo exportar el inventario." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}