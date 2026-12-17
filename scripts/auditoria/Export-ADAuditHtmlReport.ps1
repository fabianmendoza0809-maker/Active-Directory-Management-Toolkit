[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session,

    [ValidateRange(1, 3650)]
    [int]$DaysInactive = 90,

    [ValidateRange(1, 3650)]
    [int]$DaysChanges = 30
)

$ErrorActionPreference = "Stop"

try {
    # Cargar configuracion
    $ConfigPath = Join-Path $PSScriptRoot "..\..\config\ToolkitConfig.ps1"

    if (-not (Test-Path $ConfigPath)) {
        throw "No se encontro ToolkitConfig.ps1."
    }

    . $ConfigPath

    # Crear carpeta de reportes
    if (-not (Test-Path $ToolkitConfig.ReportPath)) {
        New-Item -Path $ToolkitConfig.ReportPath `
            -ItemType Directory -Force | Out-Null
    }

    # Ejecutar auditoria consolidada
    $AuditScript = Join-Path $PSScriptRoot "Get-ADSecurityAudit.ps1"

    $Results = @(
        & $AuditScript `
            -Session $Session `
            -DaysInactive $DaysInactive `
            -DaysChanges $DaysChanges
    )

    # Fecha y nombre del archivo
    $Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $GeneratedAt = Get-Date -Format "dd/MM/yyyy HH:mm:ss"

    $FileName = "AD_Security_Audit_$Timestamp.html"
    $ExportPath = Join-Path $ToolkitConfig.ReportPath $FileName

    # Resumen
    $Total = $Results.Count
    $Review = @($Results | Where-Object { $_.Severity -eq "Revisión" }).Count
    $Informative = @($Results | Where-Object { $_.Severity -eq "Informativa" }).Count

    $ByCategory = @(
        $Results |
            Group-Object Category |
            Sort-Object Count -Descending |
            Select-Object @{
                Name = "Categoria"
                Expression = { $_.Name }
            }, @{
                Name = "Hallazgos"
                Expression = { $_.Count }
            }
    )

    # Tablas HTML
    $CategoryHtml = if ($ByCategory.Count -gt 0) {
        ($ByCategory | ConvertTo-Html -Fragment) -join "`n"
    }
    else {
        "<p>No hay categorias para mostrar.</p>"
    }

    $FindingsHtml = if ($Total -gt 0) {
        (
            $Results |
                Select-Object Category, ObjectName, Severity,
                    Finding, Recommendation, DistinguishedName |
                ConvertTo-Html -Fragment
        ) -join "`n"
    }
    else {
        "<p>No se encontraron hallazgos durante la auditoria.</p>"
    }

    # Documento HTML
    $Html = @"
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Active Directory - Informe de Auditoria</title>

<style>
* {
    box-sizing: border-box;
}

body {
    font-family: Segoe UI, Arial, sans-serif;
    background: #f3f5f8;
    color: #202938;
    margin: 0;
    padding: 30px;
}

.container {
    max-width: 1250px;
    margin: auto;
}

.header {
    background: #172b4d;
    color: white;
    padding: 28px;
    border-radius: 12px;
    margin-bottom: 25px;
}

.header h1 {
    margin: 0 0 10px;
}

.header p {
    margin: 5px 0;
    color: #dbe5f3;
}

.cards {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
    gap: 16px;
    margin-bottom: 25px;
}

.card {
    background: white;
    padding: 22px;
    border-radius: 10px;
    box-shadow: 0 2px 8px rgba(0,0,0,.05);
}

.card h3 {
    font-size: 14px;
    color: #667085;
    margin: 0 0 12px;
}

.number {
    font-size: 32px;
    font-weight: 700;
}

.review {
    color: #b45309;
}

.info {
    color: #2563eb;
}

.section {
    background: white;
    padding: 24px;
    margin-bottom: 22px;
    border-radius: 10px;
    overflow-x: auto;
}

h2 {
    margin-top: 0;
    color: #172b4d;
}

table {
    border-collapse: collapse;
    width: 100%;
    font-size: 13px;
}

th {
    background: #e9eef5;
    text-align: left;
}

th, td {
    border: 1px solid #e2e8f0;
    padding: 10px;
    vertical-align: top;
}

tr:nth-child(even) {
    background: #f8fafc;
}

.footer {
    text-align: center;
    color: #667085;
    font-size: 12px;
    padding: 20px;
}

@media print {
    body {
        background: white;
        padding: 0;
    }

    .section, .card {
        box-shadow: none;
        break-inside: avoid;
    }
}
</style>
</head>

<body>
<div class="container">

    <div class="header">
        <h1>Active Directory Management Toolkit</h1>
        <p>Informe consolidado de auditoria de seguridad</p>
        <p>Dominio: $($ToolkitConfig.DomainName)</p>
        <p>Servidor: $($ToolkitConfig.ServerName)</p>
        <p>Generado: $GeneratedAt</p>
        <p>Periodo de inactividad: $DaysInactive dias</p>
        <p>Periodo de cambios: $DaysChanges dias</p>
    </div>

    <div class="cards">
        <div class="card">
            <h3>Total de hallazgos</h3>
            <div class="number">$Total</div>
        </div>

        <div class="card">
            <h3>Requieren revision</h3>
            <div class="number review">$Review</div>
        </div>

        <div class="card">
            <h3>Informativos</h3>
            <div class="number info">$Informative</div>
        </div>
    </div>

    <div class="section">
        <h2>Resumen por categoria</h2>
        $CategoryHtml
    </div>

    <div class="section">
        <h2>Detalle de hallazgos y recomendaciones</h2>
        $FindingsHtml
    </div>

    <div class="footer">
        Active Directory Management Toolkit |
        Informe generado automaticamente.
        Este documento es una herramienta de apoyo para auditoria,
        no sustituye una revision administrativa completa.
    </div>

</div>
</body>
</html>
"@

    # Guardar informe
    $Html | Out-File -FilePath $ExportPath -Encoding UTF8

    Write-Host "`n=== INFORME HTML GENERADO ===" -ForegroundColor Cyan
    Write-Host "Hallazgos: $Total" -ForegroundColor Green
    Write-Host "Requieren revision: $Review" -ForegroundColor Yellow
    Write-Host "Informativos: $Informative" -ForegroundColor Cyan
    Write-Host "Archivo: $ExportPath" -ForegroundColor Green

    return $ExportPath
}
catch {
    Write-Host "[ERROR] No se pudo generar el informe HTML." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}