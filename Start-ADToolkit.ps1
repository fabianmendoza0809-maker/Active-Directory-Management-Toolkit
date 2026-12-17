[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Rutas principales
$RootPath = $PSScriptRoot
$ScriptsPath = Join-Path $RootPath "scripts"

$Session = $null

# ============================================
# FUNCIONES GENERALES
# ============================================

function Show-MainMenu {

    Clear-Host

    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host "       ACTIVE DIRECTORY MANAGEMENT TOOLKIT       " -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan

    Write-Host ""

    if ($Session -and $Session.State -eq "Opened") {
        Write-Host "Conexion: CONECTADO" -ForegroundColor Green
    }
    else {
        Write-Host "Conexion: DESCONECTADO" -ForegroundColor Red
    }

    Write-Host ""

    Write-Host "  USUARIOS"
    Write-Host "  1. Listar usuarios del dominio"
    Write-Host "  2. Buscar usuario"
    Write-Host "  3. Consultar detalles de usuario"
    Write-Host "  4. Consultar grupos de un usuario"

    Write-Host ""
    Write-Host "  GRUPOS"
    Write-Host "  5. Listar grupos"
    Write-Host "  6. Consultar integrantes de un grupo"
    Write-Host "  7. Buscar grupo"

    Write-Host ""
    Write-Host "  EQUIPOS"
    Write-Host "  8. Listar equipos"
    Write-Host "  9. Buscar equipo"
    Write-Host " 10. Consultar detalles de equipo"

    Write-Host ""
    Write-Host "  UNIDADES ORGANIZATIVAS"
    Write-Host " 11. Listar unidades organizativas"
    Write-Host " 12. Consultar jerarquia de OU"

    Write-Host ""
    Write-Host "  AUDITORIA"
    Write-Host " 13. Ejecutar auditoria consolidada"
    Write-Host " 14. Consultar politica de contrasenas"
    Write-Host " 15. Exportar auditoria CSV"
    Write-Host " 16. Generar informe HTML"

    Write-Host ""
    Write-Host "  EXPORTACIONES"
    Write-Host " 17. Exportar inventario de usuarios"
    Write-Host " 18. Exportar inventario de grupos"
    Write-Host " 19. Exportar inventario de equipos"
    Write-Host " 20. Exportar inventario de OU"

    Write-Host ""
    Write-Host "  CONEXION"
    Write-Host " 21. Consultar estado de conexion"
    Write-Host " 22. Reconectar al servidor"

    Write-Host ""
    Write-Host "  0. Desconectar y salir"

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
}

function Test-ToolkitSession {

    if (-not $Session) {
        Write-Host "[ERROR] No existe una sesion remota." -ForegroundColor Red
        return $false
    }

    if ($Session.State -ne "Opened") {
        Write-Host "[ERROR] La sesion remota no esta abierta." -ForegroundColor Red
        return $false
    }

    return $true
}

function Invoke-ToolkitScript {

    param(
        [Parameter(Mandatory = $true)]
        [string]$RelativePath,

        [hashtable]$Parameters = @{}
    )

    if (-not (Test-ToolkitSession)) {
        return
    }

    $ScriptPath = Join-Path $RootPath $RelativePath

    if (-not (Test-Path $ScriptPath)) {
        Write-Host "[ERROR] No existe el script: $ScriptPath" -ForegroundColor Red
        return
    }

    try {
        Write-Host "`nEjecutando: $RelativePath" -ForegroundColor Cyan

        $Result = @(
            & $ScriptPath @Parameters
        )

        if ($Result.Count -gt 0) {
            Write-Host "`n=== RESULTADOS ===" -ForegroundColor Cyan

            $Result |
                Format-Table -AutoSize -Wrap |
                Out-Host
        }
        else {
            Write-Host "[INFO] No se recibieron registros." -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "`n[ERROR] No se pudo ejecutar la operacion." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

function Read-ToolkitInput {

    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    do {
        $Value = Read-Host $Message

        if ([string]::IsNullOrWhiteSpace($Value)) {
            Write-Host "El valor no puede estar vacio." -ForegroundColor Yellow
        }

    } while ([string]::IsNullOrWhiteSpace($Value))

    return $Value.Trim()
}

function Pause-Toolkit {
    Write-Host ""
    Read-Host "Presiona ENTER para continuar" | Out-Null
}

# ============================================
# CONEXION INICIAL
# ============================================

try {

    Write-Host "`nIniciando Active Directory Management Toolkit..." -ForegroundColor Cyan

    $ConnectScript = Join-Path $ScriptsPath "conexion\Connect-ADServer.ps1"

    if (-not (Test-Path $ConnectScript)) {
        throw "No se encontro Connect-ADServer.ps1."
    }

    $Session = & $ConnectScript

    if (-not $Session -or $Session.State -ne "Opened") {
        throw "No se pudo establecer una sesion remota valida."
    }

    Write-Host "`n[OK] Toolkit iniciado correctamente." -ForegroundColor Green
}
catch {

    Write-Host "`n[ERROR] No se pudo iniciar el toolkit." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red

    return
}

# ============================================
# MENU PRINCIPAL
# ============================================

$Running = $true

while ($Running) {

    Show-MainMenu

    $Option = Read-Host "Selecciona una opcion"

    switch ($Option) {

        # USUARIOS

        "1" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\usuarios\Get-DomainUsers.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "2" {
            $SearchTerm = Read-ToolkitInput "Nombre o usuario que deseas buscar"

            Invoke-ToolkitScript `
                -RelativePath "scripts\usuarios\Search-DomainUser.ps1" `
                -Parameters @{
                    Session = $Session
                    SearchTerm = $SearchTerm
                }

            Pause-Toolkit
        }

        "3" {
            $SamAccountName = Read-ToolkitInput "SamAccountName del usuario"

            Invoke-ToolkitScript `
                -RelativePath "scripts\usuarios\Get-DomainUserDetails.ps1" `
                -Parameters @{
                    Session = $Session
                    SamAccountName = $SamAccountName
                }

            Pause-Toolkit
        }

        "4" {
            $SamAccountName = Read-ToolkitInput "SamAccountName del usuario"

            Invoke-ToolkitScript `
                -RelativePath "scripts\usuarios\Get-UserGroups.ps1" `
                -Parameters @{
                    Session = $Session
                    SamAccountName = $SamAccountName
                }

            Pause-Toolkit
        }

        # GRUPOS

        "5" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\grupos\Get-DomainGroups.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "6" {
            $GroupIdentity = Read-ToolkitInput "Nombre del grupo"

            $RecursiveAnswer = Read-Host "Incluir miembros anidados? (S/N)"

            $GroupParameters = @{
                Session = $Session
                GroupIdentity = $GroupIdentity
            }

            if ($RecursiveAnswer -match "^[Ss]$") {
                $GroupParameters.Recursive = $true
            }

            Invoke-ToolkitScript `
                -RelativePath "scripts\grupos\Get-GroupMembers.ps1" `
                -Parameters $GroupParameters

            Pause-Toolkit
        }

        "7" {
            $SearchTerm = Read-ToolkitInput "Nombre del grupo"

            Invoke-ToolkitScript `
                -RelativePath "scripts\grupos\Search-DomainGroup.ps1" `
                -Parameters @{
                    Session = $Session
                    SearchTerm = $SearchTerm
                }

            Pause-Toolkit
        }

        # EQUIPOS

        "8" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\equipos\Get-DomainComputers.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "9" {
            $SearchTerm = Read-ToolkitInput "Nombre del equipo"

            Invoke-ToolkitScript `
                -RelativePath "scripts\equipos\Search-DomainComputer.ps1" `
                -Parameters @{
                    Session = $Session
                    SearchTerm = $SearchTerm
                }

            Pause-Toolkit
        }

        "10" {
            $ComputerIdentity = Read-ToolkitInput "Identidad del equipo"

            Invoke-ToolkitScript `
                -RelativePath "scripts\equipos\Get-ComputerDetails.ps1" `
                -Parameters @{
                    Session = $Session
                    ComputerIdentity = $ComputerIdentity
                }

            Pause-Toolkit
        }

        # UNIDADES ORGANIZATIVAS

        "11" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\unidades-organizativas\Get-DomainOUs.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "12" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\unidades-organizativas\Get-OUHierarchy.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        # AUDITORIA

        "13" {
            $DaysInactive = Read-Host "Dias para considerar una cuenta inactiva (90 por defecto)"
            $DaysChanges = Read-Host "Dias para consultar cambios (30 por defecto)"

            if ([string]::IsNullOrWhiteSpace($DaysInactive)) {
                $DaysInactive = 90
            }

            if ([string]::IsNullOrWhiteSpace($DaysChanges)) {
                $DaysChanges = 30
            }

            try {
                $DaysInactive = [int]$DaysInactive
                $DaysChanges = [int]$DaysChanges

                Invoke-ToolkitScript `
                    -RelativePath "scripts\auditoria\Get-ADSecurityAudit.ps1" `
                    -Parameters @{
                        Session = $Session
                        DaysInactive = $DaysInactive
                        DaysChanges = $DaysChanges
                    }
            }
            catch {
                Write-Host "[ERROR] Introduce valores numericos validos." -ForegroundColor Red
            }

            Pause-Toolkit
        }

        "14" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\auditoria\Get-DomainPasswordPolicy.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "15" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\auditoria\Export-ADAuditReport.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "16" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\auditoria\Export-ADAuditHtmlReport.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        # EXPORTACIONES

        "17" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\usuarios\Export-ADUserInventory.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "18" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\grupos\Export-GroupInventory.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "19" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\equipos\Export-ComputerInventory.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        "20" {
            Invoke-ToolkitScript `
                -RelativePath "scripts\unidades-organizativas\Export-OUInventory.ps1" `
                -Parameters @{ Session = $Session }

            Pause-Toolkit
        }

        # CONEXION

        "21" {
            if (Test-ToolkitSession) {
                try {
                    $DomainInfo = Invoke-Command -Session $Session -ScriptBlock {
                        Get-ADDomain |
                            Select-Object DNSRoot, NetBIOSName, PDCEmulator
                    }

                    Write-Host "`n=== ESTADO DE CONEXION ===" -ForegroundColor Cyan
                    Write-Host "Sesion: Abierta" -ForegroundColor Green
                    $DomainInfo | Format-List | Out-Host
                }
                catch {
                    Write-Host "[ERROR] No se pudo verificar el servidor." -ForegroundColor Red
                    Write-Host $_.Exception.Message -ForegroundColor Red
                }
            }

            Pause-Toolkit
        }

        "22" {
            if ($Session -and $Session.State -eq "Opened") {
                Remove-PSSession -Session $Session
            }

            $Session = & $ConnectScript

            if ($Session -and $Session.State -eq "Opened") {
                Write-Host "[OK] Nueva conexion establecida." -ForegroundColor Green
            }
            else {
                Write-Host "[ERROR] No se pudo reconectar." -ForegroundColor Red
            }

            Pause-Toolkit
        }

        # SALIR

        "0" {
            $Running = $false
        }

        default {
            Write-Host "`nOpcion no valida." -ForegroundColor Yellow
            Start-Sleep -Seconds 1
        }
    }
}

# ============================================
# CIERRE SEGURO
# ============================================

Write-Host "`nCerrando toolkit..." -ForegroundColor Cyan

if ($Session) {
    $DisconnectScript = Join-Path $ScriptsPath "conexion\Disconnect-ADServer.ps1"

    if (Test-Path $DisconnectScript) {
        & $DisconnectScript -Session $Session
    }
}

Write-Host "[OK] Active Directory Management Toolkit finalizado." -ForegroundColor Green