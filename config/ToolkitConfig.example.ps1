# ============================================
# ACTIVE DIRECTORY MANAGEMENT TOOLKIT
# Configuracion de ejemplo
# Copiar como ToolkitConfig.ps1 y personalizar.
# ============================================

$ToolkitConfig = @{
    ServerName    = "DC01.example.local"
    DomainName    = "example.local"
    DomainNetBIOS = "EXAMPLE"
    ServerIP      = "192.0.2.10"
    ReportPath    = Join-Path $PSScriptRoot "..\reportes"
}

$ToolkitConfig.ReportPath = [System.IO.Path]::GetFullPath(
    $ToolkitConfig.ReportPath
)