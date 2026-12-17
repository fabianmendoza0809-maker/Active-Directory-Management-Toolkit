# Active Directory Management Toolkit

Toolkit modular desarrollado en PowerShell para la consulta, administración informativa y auditoría de entornos Active Directory. Permite realizar consultas remotas desde un equipo Windows cliente conectado a un controlador de dominio, automatizar tareas de soporte TI y generar informes en formatos CSV y HTML.

El proyecto está diseñado como una herramienta de portafolio para demostrar conocimientos en administración de sistemas, infraestructura, Active Directory, automatización con PowerShell y administración remota.

## Objetivo

Desarrollar una herramienta que facilite tareas de soporte TI y administración de Active Directory mediante automatización, administración remota, organización modular de scripts y generación de informes.

## Tecnologías utilizadas

- PowerShell 5.1
- Windows Server 2022
- Windows 11
- Active Directory Domain Services (AD DS)
- Windows Remote Management (WinRM)
- PowerShell Remoting
- Git y GitHub
- CSV y HTML

## Funcionalidades

### 1. Conexión remota

- Comprobación de conectividad con el servidor.
- Establecimiento de sesiones mediante PowerShell Remoting.
- Autenticación mediante credenciales.
- Consulta del estado de conexión.
- Reconexión al servidor.
- Cierre controlado de sesiones.

### 2. Administración de usuarios

- Inventario de usuarios del dominio.
- Consulta de usuarios habilitados y deshabilitados.
- Búsqueda de usuarios.
- Consulta de información detallada.
- Consulta de grupos asociados.
- Exportación de inventarios a CSV.

### 3. Administración de grupos

- Inventario de grupos del dominio.
- Búsqueda de grupos.
- Consulta de integrantes directos y recursivos.
- Identificación de grupos sin integrantes.
- Clasificación de grupos vacíos.
- Exportación de inventarios a CSV.

### 4. Administración de equipos

- Inventario de equipos registrados en Active Directory.
- Búsqueda y consulta detallada.
- Identificación de equipos deshabilitados.
- Consulta de equipos sin actividad reciente registrada.
- Resumen de sistemas operativos.
- Exportación de inventarios a CSV.

### 5. Unidades organizativas

- Inventario y búsqueda de unidades organizativas (OU).
- Consulta de detalles y contenido de las OU.
- Visualización de la jerarquía organizativa.
- Identificación de la protección contra eliminación accidental.
- Exportación de inventarios a CSV.

### 6. Auditoría de Active Directory

- Identificación de usuarios privilegiados.
- Detección de cuentas sin expiración de contraseña.
- Consulta de cuentas inactivas.
- Identificación y clasificación de grupos vacíos.
- Identificación de unidades organizativas vacías.
- Consulta de la política de contraseñas del dominio.
- Consulta de cambios recientes en objetos de Active Directory.
- Generación de auditorías consolidadas.
- Exportación de resultados a CSV y HTML.

## Menú principal

El proyecto incluye un punto de entrada que centraliza las funcionalidades:

```powershell
.\Start-ADToolkit.ps1
```

El menú principal permite acceder a las siguientes operaciones:

| Opción | Funcionalidad |
|---|---|
| 1 - 4 | Consultas de usuarios |
| 5 - 7 | Consultas de grupos |
| 8 - 10 | Consultas de equipos |
| 11 - 12 | Consultas de unidades organizativas |
| 13 | Auditoría consolidada |
| 14 | Consulta de política de contraseñas |
| 15 - 16 | Exportación de auditoría CSV y generación HTML |
| 17 - 20 | Exportación de inventarios |
| 21 - 22 | Estado de conexión y reconexión |
| 0 | Desconectar y salir |

## Arquitectura del proyecto

El toolkit utiliza una arquitectura modular que separa las funcionalidades por categorías para facilitar su mantenimiento, reutilización y ampliación.

```text
Active-Directory-Management-Toolkit/
│
├── Start-ADToolkit.ps1
│
├── config/
│   ├── ToolkitConfig.example.ps1
│   └── ToolkitConfig.ps1          # Configuración local, no publicada
│
├── scripts/
│   ├── auditoria/
│   ├── conexion/
│   ├── equipos/
│   ├── grupos/
│   ├── unidades-organizativas/
│   └── usuarios/
│
├── documentacion/
├── evidencias/
│   ├── 01-conexion/
│   ├── 02-modulos/
│   ├── 03-auditoria/
│   └── 04-exportaciones/
│
├── casos-practicos/
├── reportes/
│
├── .gitignore
└── README.md
```

### Organización de los módulos

- `auditoria/`: análisis de seguridad, cuentas, grupos, OU y generación de informes.
- `conexion/`: establecimiento, comprobación y cierre de conexiones remotas.
- `equipos/`: consultas e inventarios de equipos.
- `grupos/`: consultas e inventarios de grupos.
- `unidades-organizativas/`: consultas y análisis de OU.
- `usuarios/`: consultas e inventarios de usuarios.

## Entorno de laboratorio

El proyecto fue desarrollado y probado en un entorno virtualizado con la siguiente configuración:

| Componente | Configuración |
|---|---|
| Servidor | Windows Server 2022 |
| Rol | Active Directory Domain Services |
| Cliente de administración | Windows 11 |
| Comunicación remota | WinRM / PowerShell Remoting |
| Automatización | PowerShell 5.1 |
| Virtualización | Hyper-V |

Los nombres de dominio, direcciones IP y credenciales dependen de cada entorno y deben configurarse localmente.

## Requisitos

- Equipo cliente con Windows y Windows PowerShell 5.1.
- Controlador de dominio Windows Server con AD DS.
- Módulo de PowerShell ActiveDirectory disponible en el servidor.
- WinRM y PowerShell Remoting configurados.
- Conectividad de red entre el cliente y el servidor.
- Cuenta autorizada para realizar las consultas requeridas.

## Instalación y configuración

### 1. Clonar el repositorio

```powershell
git clone <URL_DEL_REPOSITORIO>
```

Entrar en la carpeta del proyecto:

```powershell
cd Active-Directory-Management-Toolkit
```

### 2. Crear el archivo de configuración local

El repositorio incluye una plantilla de configuración de ejemplo. Para crear el archivo local, ejecutar:

```powershell
Copy-Item .\config\ToolkitConfig.example.ps1 .\config\ToolkitConfig.ps1
```

### 3. Configurar los parámetros

Editar el archivo:

`config/ToolkitConfig.ps1`

Adaptar los valores al entorno de Active Directory correspondiente:

- Nombre DNS del servidor.
- Nombre DNS del dominio.
- Nombre NetBIOS.
- Dirección IP del servidor.
- Ruta local para guardar los informes.

El archivo `ToolkitConfig.ps1` es de uso local y está excluido del control de versiones para evitar publicar información específica del laboratorio.

### 4. Preparar la conexión remota

Antes de ejecutar el toolkit, verificar que:

- El cliente pueda comunicarse con el controlador de dominio.
- WinRM esté habilitado y configurado.
- PowerShell Remoting permita establecer sesiones remotas.
- La cuenta utilizada tenga los permisos necesarios para las consultas.

## Ejecución

### Iniciar el toolkit

Desde PowerShell, ubicado en la carpeta raíz del proyecto:

```powershell
.\Start-ADToolkit.ps1
```

El programa solicita las credenciales necesarias para establecer la conexión remota y presenta el menú principal.

### Ejecutar módulos individualmente

También es posible ejecutar los scripts por separado.

Ejemplo de conexión:

```powershell
$Session = & ".\scripts\conexion\Connect-ADServer.ps1"
```

Consultar usuarios:

```powershell
& ".\scripts\usuarios\Get-DomainUsers.ps1" -Session $Session
```

Consultar grupos:

```powershell
& ".\scripts\grupos\Get-DomainGroups.ps1" -Session $Session
```

Consultar equipos:

```powershell
& ".\scripts\equipos\Get-DomainComputers.ps1" -Session $Session
```

Consultar unidades organizativas:

```powershell
& ".\scripts\unidades-organizativas\Get-DomainOUs.ps1" -Session $Session
```

Ejecutar auditoría consolidada:

```powershell
& ".\scripts\auditoria\Get-ADSecurityAudit.ps1" -Session $Session
```

Cerrar la sesión:

```powershell
& ".\scripts\conexion\Disconnect-ADServer.ps1" -Session $Session
```

## Informes y exportaciones

Los informes se almacenan localmente en la carpeta `reportes/`.

El toolkit permite generar:

- Inventarios de usuarios.
- Inventarios de grupos.
- Inventarios de equipos.
- Inventarios de unidades organizativas.
- Informes de auditoría en CSV.
- Informes de auditoría en HTML.

Los archivos generados se excluyen del control de versiones para evitar publicar información del entorno de laboratorio.

## Evidencias del proyecto

El repositorio incluye 20 capturas de pantalla que documentan el funcionamiento de las principales funcionalidades del toolkit.

Las evidencias están organizadas en cuatro categorías:

| Carpeta | Contenido |
|---|---|
| `01-conexion/` | Menú principal, conexión al servidor y estado de conexión. |
| `02-modulos/` | Consultas de usuarios, grupos, equipos y unidades organizativas. |
| `03-auditoria/` | Auditoría consolidada, política de contraseñas, informe HTML y clasificación de grupos vacíos. |
| `04-exportaciones/` | Exportación de inventarios y comprobación de archivos generados. |

Esta organización permite verificar visualmente las pruebas realizadas y consultar los resultados obtenidos durante la ejecución del proyecto.

## Seguridad

- Las credenciales se solicitan durante la conexión y no se guardan como contraseñas en los scripts.
- Se utiliza una cuenta específica para las consultas remotas.
- La configuración local está excluida del repositorio.
- Los informes generados están excluidos del control de versiones.
- No se deben publicar contraseñas, archivos de credenciales ni datos sensibles del dominio.
- Las funcionalidades implementadas están orientadas principalmente a consultas, auditoría y exportación; no realizan modificaciones automáticas sobre los objetos del dominio.
- La configuración de WinRM debe adaptarse al nivel de seguridad requerido por cada entorno.
- Para entornos de producción se recomienda utilizar Kerberos o WinRM sobre HTTPS, según la arquitectura disponible.

## Validación y pruebas

Se realizaron pruebas de sintaxis y funcionamiento sobre los scripts del proyecto.

Las pruebas incluyeron:

- Verificación de sintaxis de los scripts PowerShell.
- Conectividad y establecimiento de sesiones remotas.
- Consultas e inventarios de objetos de Active Directory.
- Búsqueda y consulta de usuarios.
- Consulta de grupos e integrantes.
- Consulta de equipos y sistemas operativos.
- Consulta de unidades organizativas y jerarquías.
- Auditoría consolidada de Active Directory.
- Consulta de la política de contraseñas.
- Clasificación de grupos vacíos.
- Exportación de archivos CSV.
- Generación y visualización de informes HTML.
- Ejecución del menú principal y cierre de sesiones.

Las pruebas funcionales se realizaron sobre un entorno de laboratorio con Windows Server 2022 y un equipo cliente Windows 11.

## Estado del proyecto

- [x] Conexión remota
- [x] Administración de usuarios
- [x] Administración de grupos
- [x] Administración de equipos
- [x] Administración de unidades organizativas
- [x] Auditoría de Active Directory
- [x] Informes consolidados CSV
- [x] Informes HTML
- [x] Menú principal
- [x] Validación de sintaxis
- [x] Pruebas funcionales
- [x] Capturas de evidencias
- [x] Documentación principal
- [ ] Documentación técnica ampliada
- [ ] Publicación en GitHub

## Autor

**Fabián David Mendoza Feria**

Ingeniero de Sistemas

Proyecto de portafolio orientado a administración de sistemas, soporte TI, infraestructura, Active Directory y automatización con PowerShell.