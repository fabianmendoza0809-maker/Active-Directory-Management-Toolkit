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

function New-AuditFinding {
    param(
        [string]$Category,
        [string]$ObjectName,
        [string]$Finding,
        [string]$Severity,
        [string]$Recommendation,
        [string]$DistinguishedName
    )

    [PSCustomObject]@{
        AuditDate         = Get-Date
        Category          = $Category
        ObjectName        = $ObjectName
        Finding           = $Finding
        Severity          = $Severity
        Recommendation    = $Recommendation
        DistinguishedName = $DistinguishedName
    }
}

try {
    $AuditPath = $PSScriptRoot

    $Findings = [System.Collections.Generic.List[object]]::new()

    Write-Host "`n=== AUDITORIA CONSOLIDADA DE ACTIVE DIRECTORY ===" -ForegroundColor Cyan


    # 1. Usuarios privilegiados
    Write-Host "[1/7] Consultando usuarios privilegiados..." -ForegroundColor Yellow

    $Privileged = @(
        & (Join-Path $AuditPath "Get-PrivilegedUsers.ps1") -Session $Session
    )

    foreach ($Item in $Privileged) {

        if ($Item.Enabled) {
            $Severity = "Revisión"
            $Recommendation = "Verificar que la pertenencia al grupo privilegiado este justificada y autorizada."
        }
        else {
            $Severity = "Informativa"
            $Recommendation = "La cuenta esta deshabilitada. Verificar que no sea habilitada sin autorizacion."
        }

        $FindingText = "Miembro del grupo $($Item.GroupName). Estado: $($Item.AccountStatus)."

        $Findings.Add((New-AuditFinding `
            -Category "Usuarios privilegiados" `
            -ObjectName $Item.SamAccountName `
            -Finding $FindingText `
            -Severity $Severity `
            -Recommendation $Recommendation `
            -DistinguishedName $Item.DistinguishedName))
    }



    # 2. Contraseñas sin expiración
    Write-Host "[2/7] Consultando contraseñas sin expiración..." -ForegroundColor Yellow

    $NoExpiration = @(
        & (Join-Path $AuditPath "Get-UsersWithoutExpiration.ps1") -Session $Session
    )

    foreach ($Item in $NoExpiration) {

        if ($Item.Enabled) {
            $Severity = "Revisión"
            $Recommendation = "Revisar si la cuenta habilitada necesita realmente una contraseña que no expire."
        }
        else {
            $Severity = "Informativa"
            $Recommendation = "La cuenta esta deshabilitada. Mantener documentada la configuracion y revisar si sigue siendo necesaria."
        }

        $FindingText = "PasswordNeverExpires esta habilitado. Estado: $($Item.AccountStatus). Tipo: $($Item.AccountType)."

        $Findings.Add((New-AuditFinding `
            -Category "Contraseña sin expiración" `
            -ObjectName $Item.SamAccountName `
            -Finding $FindingText `
            -Severity $Severity `
            -Recommendation $Recommendation `
            -DistinguishedName $Item.DistinguishedName))
    }


    # 3. Cuentas inactivas
    Write-Host "[3/7] Consultando cuentas inactivas..." -ForegroundColor Yellow

    $StaleUsers = @(
        & (Join-Path $AuditPath "Get-StaleUserAccounts.ps1") `
            -Session $Session `
            -Days $DaysInactive
    )

    foreach ($Item in $StaleUsers) {

        $Severity = $Item.Severity

        if ($Item.IsBuiltIn -and -not $Item.Enabled) {
            $Recommendation = "Cuenta integrada deshabilitada. Mantener su estado y verificar periodicamente que siga protegida."
        }
        elseif (-not $Item.Enabled) {
            $Recommendation = "Cuenta deshabilitada. Verificar si debe conservarse por motivos administrativos o historicos."
        }
        elseif ($Item.IsBuiltIn) {
            $Recommendation = "Cuenta integrada habilitada sin actividad reciente. Revisar si su habilitacion esta justificada."
        }
        else {
            $Recommendation = "Cuenta habilitada sin actividad reciente. Verificar con el responsable si sigue siendo necesaria."
        }

        $FindingText = "$($Item.AuditReason). Estado: $($Item.AccountStatus). Tipo: $($Item.AccountType)."

        $Findings.Add((New-AuditFinding `
            -Category "Cuenta inactiva" `
            -ObjectName $Item.SamAccountName `
            -Finding $FindingText `
            -Severity $Severity `
            -Recommendation $Recommendation `
            -DistinguishedName $Item.DistinguishedName))
    }



    # 4. Grupos vacíos
    Write-Host "[4/7] Consultando grupos vacíos..." -ForegroundColor Yellow

    $EmptyGroups = @(
        & (Join-Path $AuditPath "Get-EmptyGroups.ps1") -Session $Session
    )

    foreach ($Item in $EmptyGroups) {

        if ($Item.IsOrganizational) {
            $Recommendation = "Grupo organizacional sin integrantes. Verificar con el responsable si sigue siendo necesario."
        }
        elseif ($Item.IsBuiltIn) {
            $Recommendation = "Grupo integrado o predeterminado sin integrantes. Documentar y conservar su configuracion salvo que exista una razon administrativa para cambiarla."
        }
        else {
            $Recommendation = "Grupo del dominio sin integrantes. Comprobar su funcion y propietario antes de tomar decisiones."
        }

        $FindingText = "El grupo no tiene integrantes directos. Tipo: $($Item.GroupType)."

        $Findings.Add((New-AuditFinding `
            -Category "Grupo sin integrantes directos" `
            -ObjectName $Item.Name `
            -Finding $FindingText `
            -Severity "Informativa" `
            -Recommendation $Recommendation `
            -DistinguishedName $Item.DistinguishedName))
    }


    # 5. OU vacías
    Write-Host "[5/7] Consultando unidades organizativas vacías..." -ForegroundColor Yellow

    $EmptyOUs = @(
        & (Join-Path $AuditPath "Get-EmptyOrganizationalUnits.ps1") -Session $Session
    )

    foreach ($Item in $EmptyOUs) {
        $Findings.Add((New-AuditFinding `
            -Category "OU sin objetos directos" `
            -ObjectName $Item.Name `
            -Finding "La unidad organizativa no contiene objetos directos." `
            -Severity "Informativa" `
            -Recommendation "Verificar si la unidad organizativa sigue siendo necesaria." `
            -DistinguishedName $Item.DistinguishedName))
    }

    # 6. Política de contraseñas
    Write-Host "[6/7] Consultando política de contraseñas..." -ForegroundColor Yellow

    $Policy = & (Join-Path $AuditPath "Get-DomainPasswordPolicy.ps1") -Session $Session

    $Findings.Add((New-AuditFinding `
        -Category "Política de contraseñas" `
        -ObjectName $Policy.DistinguishedName `
        -Finding "Longitud mínima: $($Policy.MinPasswordLength); complejidad: $($Policy.ComplexityEnabled); expiración máxima: $($Policy.MaxPasswordAge)." `
        -Severity "Informativa" `
        -Recommendation "Revisar la política según los requisitos de seguridad de la organización." `
        -DistinguishedName $Policy.DistinguishedName))

    # 7. Cambios recientes
    Write-Host "[7/7] Consultando cambios recientes..." -ForegroundColor Yellow

    $Changes = @(
        & (Join-Path $AuditPath "Get-ADObjectChanges.ps1") `
            -Session $Session `
            -Days $DaysChanges
    )

    foreach ($Item in $Changes) {
        $Findings.Add((New-AuditFinding `
            -Category "Cambio reciente en AD" `
            -ObjectName $Item.Name `
            -Finding "$($Item.ChangeType): $($Item.ObjectClass). Último cambio registrado: $($Item.whenChanged)." `
            -Severity "Informativa" `
            -Recommendation "Consultar los registros de auditoría de Windows si se necesita identificar al responsable del cambio." `
            -DistinguishedName $Item.DistinguishedName))
    }

    $AuditResults = @($Findings)

    Write-Host "`n=== RESUMEN DE AUDITORIA ===" -ForegroundColor Cyan
    Write-Host "Hallazgos totales: $($AuditResults.Count)" -ForegroundColor Green

    $SeveritySummary = @($AuditResults | Group-Object Severity)

foreach ($Group in $SeveritySummary) {
    Write-Host "$($Group.Name): $($Group.Count)"
}

    return $AuditResults
}
catch {
    Write-Host "[ERROR] La auditoría consolidada no pudo completarse." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
