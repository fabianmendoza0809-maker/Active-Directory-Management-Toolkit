
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [System.Management.Automation.Runspaces.PSSession]$Session
)

$ErrorActionPreference = "Stop"

try {
    $EmptyGroups = @(
        Invoke-Command -Session $Session -ScriptBlock {

            Import-Module ActiveDirectory -ErrorAction Stop

            $Domain = Get-ADDomain
            $DomainSID = $Domain.DomainSID.Value

            # RID de grupos predeterminados del dominio.
            $WellKnownRids = @(
                "498",
                "512", "513", "514", "515", "516", "517", "518", "519",
                "520", "521", "522", "525", "526", "527", "553", "554",
                "555", "556", "557", "558", "559", "560", "561", "562",
                "568", "569", "571", "572", "573", "574", "575", "576",
                "577", "578", "579", "580", "582"
            )

            # Grupos creados por funciones o servicios de Windows Server.
            $ServiceGroupSamNames = @(
                "DnsAdmins",
                "DnsUpdateProxy",
                "Usuarios de DHCP",
                "Administradores de DHCP"
            )

            $Groups = Get-ADGroup -Filter * -Properties `
                Description, GroupCategory, GroupScope, SID

            foreach ($Group in $Groups) {

                # Obtener integrantes directos del grupo.
                $Members = @(
                    Get-ADGroupMember `
                        -Identity $Group.DistinguishedName `
                        -ErrorAction Stop
                )

                # Continuar solamente con grupos vacíos.
                if ($Members.Count -ne 0) {
                    continue
                }

                $GroupSID = $Group.SID.Value
                $GroupRID = ($GroupSID -split "-")[-1]

                # Identificar grupos integrados de Windows.
                $IsWindowsBuiltIn = $GroupSID -like "S-1-5-32-*"

                # Identificar grupos predeterminados del dominio.
                $IsDomainDefault = (
                    $GroupSID.StartsWith("$DomainSID-") -and
                    $WellKnownRids -contains $GroupRID
                )

                # Identificar grupos de servicios DNS y DHCP.
                $IsServiceGroup = (
                    $ServiceGroupSamNames -contains $Group.SamAccountName
                )

                # Identificar grupos ubicados en cualquier unidad organizativa.
                $IsOrganizational = (
                    $Group.DistinguishedName -match ",OU=[^,]+,"
                )

                # Clasificar el grupo.
                $IsBuiltIn = $IsWindowsBuiltIn -or $IsDomainDefault

                if ($IsOrganizational) {
                    $GroupType = "Grupo organizacional"
                }
                elseif ($IsWindowsBuiltIn) {
                    $GroupType = "Grupo integrado de Windows"
                }
                elseif ($IsDomainDefault) {
                    $GroupType = "Grupo predeterminado del dominio"
                }
                elseif ($IsServiceGroup) {
                    $GroupType = "Grupo de servicio o función"
                }
                else {
                    $GroupType = "Otro grupo del dominio"
                }

                # Generar resultado.
                [PSCustomObject]@{
                    Name               = $Group.Name
                    SamAccountName     = $Group.SamAccountName
                    GroupSID           = $GroupSID
                    GroupCategory      = $Group.GroupCategory
                    GroupScope         = $Group.GroupScope
                    GroupType          = $GroupType
                    IsBuiltIn          = $IsBuiltIn
                    IsOrganizational   = $IsOrganizational
                    Description        = $Group.Description
                    MemberCount        = 0
                    DistinguishedName = $Group.DistinguishedName
                }
            }

        } -ErrorAction Stop
    )

    Write-Host "`n=== AUDITORIA DE GRUPOS VACIOS ===" -ForegroundColor Cyan

    Write-Host "Grupos sin integrantes directos: $($EmptyGroups.Count)" `
        -ForegroundColor Yellow

    Write-Host "`n=== CLASIFICACION DE GRUPOS ===" -ForegroundColor Cyan

    $EmptyGroups |
        Group-Object GroupType |
        Sort-Object Name |
        ForEach-Object {
            Write-Host "$($_.Name): $($_.Count)"
        }

    Write-Host "`n=== GRUPOS DE SERVICIO O FUNCION ===" -ForegroundColor Cyan

    $EmptyGroups |
    Where-Object { $_.GroupType -eq "Grupo de servicio o función" } |
    Select-Object Name, SamAccountName |
    Format-Table -AutoSize |
    Out-Host

    Write-Host "`n=== OTROS GRUPOS DEL DOMINIO ===" -ForegroundColor Cyan

    $EmptyGroups |
    Where-Object { $_.GroupType -eq "Otro grupo del dominio" } |
    Select-Object Name, SamAccountName, GroupSID |
    Format-Table -AutoSize |
    Out-Host

    return $EmptyGroups
}
catch {
    Write-Host "[ERROR] No se pudieron revisar los grupos." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    throw
}
