[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [Parameter()]
    [ValidateRange(1, 3650)]
    [int]$DaysInactive = 90,

    [Parameter()]
    [ValidateRange(1, 3650)]
    [int]$DaysChanges = 30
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

    $AuditScript = Join-Path $PSScriptRoot "Get-ADSecurityAudit.ps1"

    $Results = @(
        & $AuditScript `
            -Session $Session `
            -DaysInactive $DaysInactive `
            -DaysChanges $DaysChanges
    )

    if ($Results.Count -eq 0) {
        Write-Host "[INFO] La auditoría no produjo hallazgos para exportar." -ForegroundColor Yellow
        return
    }

    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

    $FileName = "AD_Security_Audit_$Timestamp.csv"
    $ExportPath = Join-Path $ToolkitConfig.ReportPath $FileName

    $Results | Export-Csv `
        -Path $ExportPath `
        -NoTypeInformation `
        -Encoding UTF8

    Write-Host "`n=== INFORME DE AUDITORIA EXPORTADO ===" -ForegroundColor Cyan
    Write-Host "Hallazgos: $($Results.Count)" -ForegroundColor Green
    Write-Host "Archivo: $ExportPath" -ForegroundColor Green

    return $ExportPath
}
catch {
    Write-Host "[ERROR] No se pudo exportar el informe de auditoría." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}