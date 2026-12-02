# Veterinaria San Marcos — Fullstack EV3

Guía de ejecución y defensa técnica (Windows / PowerShell).

**Rama correcta: `ev3-version-probada`.** La rama `main` corresponde a Base de Datos.

## 1. Descargar y abrir el proyecto

1. Entrar a [la rama Fullstack](https://github.com/JosueAndres1/Veterinaria-San-Marcos-EV3/tree/ev3-version-probada).
2. Code → Download ZIP. Extraer el ZIP completamente.
3. En VS Code: File → Open Folder. Elegir la carpeta que contiene directamente `Backend` y `Fronted` (el nombre Fronted es intencional en este repositorio).
4. Terminal → New Terminal. Seleccionar PowerShell.
5. Ejecutar `dir` y comprobar que aparecen ambas carpetas. Si aparece otra carpeta del repositorio, entrar primero en ella.

Alternativa con Git:

```powershell
git clone -b ev3-version-probada https://github.com/JosueAndres1/Veterinaria-San-Marcos-EV3.git
cd Veterinaria-San-Marcos-EV3
```

## 2. Requisitos

JDK 21, Node.js compatible con la versión de Vite del proyecto, npm, VS Code e Internet para descargar dependencias la primera vez. No se necesita instalar un servidor H2 ni Maven globalmente: se usa Maven Wrapper.

```powershell
java -version
node -v
npm.cmd -v
```

Si Java muestra 1.8 pero JAVA_HOME apunta a JDK 21:

```powershell
$env:JAVA_HOME
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
java -version
```

Si JAVA_HOME no apunta al JDK correcto, localizar la carpeta real de instalación y configurarla (ejemplo, reemplazar la ruta):

```powershell
$env:JAVA_HOME = 'C:\ruta\real\jdk-21'
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
java -version
```

## 3. Terminal 1 — Backend

Desde la raíz del proyecto:

```powershell
cd Backend
```

Configurar las variables en esta misma terminal. Los comandos siguientes solicitan valores localmente; no publicar contraseñas en GitHub. En una base nueva, elegir contraseñas de demostración y recordarlas. Si la base ya existe, usar la contraseña original de H2 y las credenciales de usuarios existentes.

```powershell
$env:DB_USERNAME = 'sa'
$env:DB_PASSWORD = Read-Host 'Contrasena H2'
$env:ADMIN_PASSWORD = Read-Host 'Contrasena inicial admin'
$env:CLIENTE_PASSWORD = Read-Host 'Contrasena inicial cliente'
$bytes = New-Object byte[] 48
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$env:JWT_SECRET = [Convert]::ToBase64String($bytes)
$rng.Dispose()
.\mvnw.cmd spring-boot:run
```

Esperar a que Spring Boot indique `Started` y el servidor escuche en 8080. No cerrar esta terminal. La primera ejecución puede tardar por las dependencias.

Los usuarios `admin` y `cliente` se crean cuando no existen usuarios en la base. Cambiar las variables iniciales no cambia automáticamente sus contraseñas existentes. Generar otra clave JWT invalida los access tokens firmados con la anterior.

## 4. Terminal 2 — Frontend

Abrir otra terminal desde la raíz (no detener el backend). Verificar la ubicación con `Get-Location`.

```powershell
cd Fronted
npm.cmd ci
npm.cmd run dev
```

Si la terminal nueva quedó dentro de Backend, usar `cd ..\Fronted` en vez de `cd Fronted`.

Esperar a que Vite muestre la URL local. Mantener ambas terminales abiertas.

## 5. Abrir la aplicación

| Servicio | Dirección |
|---|---|
| React | http://localhost:5173 |
| Backend | http://localhost:8080 |
| Swagger | http://localhost:8080/swagger-ui/index.html |

Iniciar sesión con `admin` o `cliente` y las contraseñas correspondientes. El administrador gestiona el catálogo; el cliente consulta y compra. No publicar credenciales reales.

## 6. Solución rápida de errores

| Error | Solución |
|---|---|
| Cannot find path / cd Backend falla | Ejecutar `dir` y entrar en la carpeta que contiene Backend y Fronted. |
| Java 1.8 / invalid target release 21 | Configurar JAVA_HOME y Path con JDK 21 (paso 2). |
| java o node no reconocido | Verificar instalación y PATH; reabrir VS Code si se instaló recién. |
| npm.ps1 no se puede ejecutar | Usar `npm.cmd ci` y `npm.cmd run dev`. No cambiar políticas del PC institucional. |
| mvnw no reconocido | Estar dentro de Backend y usar `.\mvnw.cmd spring-boot:run`. |
| Variables faltantes / JWT secret | Configurar todas las variables del paso 3 en la misma terminal del backend. |
| Wrong user name or password (H2) | Usar la contraseña original de la base existente. No borrar los datos. |
| Database already in use | Detener otra instancia del backend con Ctrl+C en su terminal. |
| Puerto 8080 o 5173 ocupado | Detener la instancia anterior propia; revisar los procesos con los comandos de abajo. |
| npm ci falla por red | Revisar conexión y repetir. Si falta package-lock.json, comprobar que se descargó la rama correcta. |
| Failed to fetch / Network Error | Verificar backend activo en 8080, frontend en 5173 y configuración de CORS. |
| 401 en Swagger | Iniciar sesión y autorizar con el access token vigente, no el refresh token. |
| 403 | Verificar el rol del usuario; usar admin para modificar productos. |
| Sesión antigua después de reiniciar | Cerrar sesión y volver a entrar. Si es necesario, eliminar solo vsm-sesion desde Local Storage. |

Consultar procesos que escuchan en los puertos:

```powershell
Get-NetTCPConnection -LocalPort 8080,5173 -State Listen -ErrorAction SilentlyContinue | Select-Object LocalPort,OwningProcess
```

Identificar el proceso con `Get-Process -Id NUMERO_PID` (reemplazar NUMERO_PID). Cerrar únicamente una instancia propia que se reconozca. No detener procesos institucionales desconocidos.

Si Vite cambia a 5174, liberar el 5173 y volver a ejecutar para evitar problemas de CORS. Para detener los servidores, Ctrl+C en cada terminal. Si npm informa vulnerabilidades, no ejecutar `npm audit fix --force` justo antes de la defensa; revisar posteriormente.
