# Veterinaria San Marcos — EV3
Rama: `ev3-version-probada` | DSY1104 | 30/11/2026

## Ejecutar en el instituto (Windows)
Descargar el ZIP de la rama correcta y extraerlo completo. Abrir la carpeta extraída en VS Code. Requisitos: JDK 21, Node.js 24 LTS, npm, PowerShell e Internet para descargar dependencias. Verificar `java -version`, `node -v`, `npm.cmd -v`. No se requieren MySQL ni MongoDB.

### Terminal 1 — Backend
Desde la raíz del proyecto:
```powershell
cd Backend
$env:DB_USERNAME = 'sa'
$env:DB_PASSWORD = [guid]::NewGuid().ToString('N')
$env:JWT_SECRET = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
$env:ADMIN_PASSWORD = Read-Host 'Clave de administrador de demostracion'
$env:CLIENTE_PASSWORD = Read-Host 'Clave de cliente de demostracion'
.\mvnw.cmd spring-boot:run
```
Usar claves de demostración nuevas y suficientemente fuertes; no subirlas a Git. Los comandos de generación de DB_PASSWORD son para una base nueva: conservar la misma contraseña si se vuelve a abrir la base existente. Mantener la terminal abierta. Esperar Started DemoApplication y puerto 8080. Si Java no se encuentra, configurar JAVA_HOME al JDK 21 instalado. No modificar políticas institucionales ni borrar la base para solucionar errores.

### Terminal 2 — Frontend
Abrir otra terminal desde la raíz del proyecto:
```powershell
cd Fronted
npm.cmd ci
npm.cmd run dev -- --port 5173 --strictPort
```
Abrir http://localhost:5173. Swagger: http://localhost:8080/swagger-ui/index.html. H2: http://localhost:8080/h2-console/ (solo entorno local), JDBC `jdbc:h2:file:./data/veterinaria`, usuario sa y contraseña configurada en terminal 1. No mostrar secretos durante la defensa.

### Cuentas
DataInitializer crea cuentas iniciales y catálogo cuando la tabla de usuarios está vacía. Revisar los nombres exactos de las cuentas en `Backend/src/main/java/com/example/demo/config/DataInitializer.java` de la rama final; usar las claves ingresadas al iniciar. También se puede registrar un cliente nuevo desde la interfaz. La base local anterior no viaja en el ZIP.

### Terminal 3 — Pruebas
```powershell
cd Fronted
npm.cmd run build
npm.cmd run test:run
```
Alternativa: `npm.cmd test` y Q para salir. Backend: desde Backend, con variables configuradas, ` .\mvnw.cmd test` (sin el espacio inicial). Evitar ejecutar pruebas sobre la base de demostración activa sin revisar configuración de test.

### Si falla
401: iniciar sesión nuevamente; 403: revisar rol; conexión rechazada: comprobar backend 8080; CORS: usar puerto 5173; error H2 de contraseña: usar la clave original de esa base. Si faltan permisos o Internet en el PC institucional, solicitar apoyo al docente y probar antes de exponer. No se ha verificado el arranque desde un ZIP limpio en ese equipo.
