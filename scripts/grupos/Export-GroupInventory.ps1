[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $ConfigPath = Join-Path $PSScriptRoot "..\..\config\ToolkitConfig.ps1"

    if (-not (Test-Path $ConfigPath)) {
        throw "No se encontro el archivo de configuracion."
    }

    . $ConfigPath

    if (-not (Test-Path $ToolkitConfig.ReportPath)) {
        New-Item -ItemType Directory `
            -Path $ToolkitConfig.ReportPath -Force |
            Out-Null
    }

    $InventoryScript = Join-Path $PSScriptRoot "Get-DomainGroups.ps1"

    $Groups = @(
        & $InventoryScript -Session $Session
    )

    if ($Groups.Count -eq 0) {
        Write-Host "[INFO] No hay grupos para exportar." -ForegroundColor Yellow
        return
    }

    $Date = Get-Date -Format "yyyyMMdd_HHmmss"
    $FilePath = Join-Path $ToolkitConfig.ReportPath "AD_Groups_$Date.csv"

    $Groups | Export-Csv -Path $FilePath `
        -NoTypeInformation -Encoding UTF8

    Write-Host "[OK] Inventario exportado correctamente." -ForegroundColor Green
    Write-Host "Archivo: $FilePath" -ForegroundColor Cyan
    Write-Host "Grupos exportados: $($Groups.Count)" -ForegroundColor Green

    return $FilePath
}
catch {
    Write-Host "[ERROR] No se pudo exportar el inventario." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}