
# ============================================
# ACTIVE DIRECTORY MANAGEMENT TOOLKIT
# Test-ADConnection.ps1
# Verificacion de conexion remota
# ============================================

$ErrorActionPreference = "Stop"

# Cargar configuracion
$ConfigPath = Join-Path $PSScriptRoot "..\..\config\ToolkitConfig.ps1"

if (-not (Test-Path $ConfigPath)) {
    Write-Error "No se encontro el archivo de configuracion."
    return
}

. $ConfigPath

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host " ACTIVE DIRECTORY MANAGEMENT TOOLKIT" -ForegroundColor Cyan
Write-Host " VERIFICACION DE CONEXION" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nServidor: $($ToolkitConfig.ServerName)"
Write-Host "Dominio: $($ToolkitConfig.DomainName)"

# Comprobar conectividad TCP
Write-Host "`nComprobando puerto WinRM..." -ForegroundColor Yellow

$Connection = Test-NetConnection `
    -ComputerName $ToolkitConfig.ServerName `
    -Port 5985 `
    -WarningAction SilentlyContinue

if (-not $Connection.TcpTestSucceeded) {
    Write-Host "[ERROR] No se puede establecer conexion TCP con WinRM." -ForegroundColor Red
    return
}

Write-Host "[OK] Puerto WinRM disponible." -ForegroundColor Green

Write-Host "`nLa conectividad TCP esta disponible." -ForegroundColor Green
Write-Host "La autenticacion remota se verificara en el siguiente paso."
