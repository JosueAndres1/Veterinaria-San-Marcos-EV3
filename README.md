# Veterinaria San Marcos — Fullstack EV3

Versión de presentación: [ev3-version-probada](https://github.com/JosueAndres1/Veterinaria-San-Marcos-EV3/tree/ev3-version-probada).

## 1. Descargar y abrir (Windows)

1. [Descargar ZIP de la rama correcta](https://github.com/JosueAndres1/Veterinaria-San-Marcos-EV3/archive/refs/heads/ev3-version-probada.zip).
2. Clic derecho sobre el ZIP → Extraer todo. No abrir el ZIP directamente.
3. En VS Code: File → Open Folder. Seleccionar la carpeta interior que contiene **Backend**, **Fronted** (así se llama) y **Documentacion_EV3**.
4. Terminal → New Terminal. Ejecutar `Get-ChildItem -Name`. Deben aparecer Backend y Fronted. Si no aparecen, abrir la carpeta interior correcta antes de continuar.
5. Verificar requisitos: `java -version` (JDK 21), `node -v` (Node 24 LTS recomendado), `npm.cmd -v`. Se necesita Internet para descargar dependencias por primera vez. No se necesita MySQL ni MongoDB.

## 2. Terminal 1 — Backend

Desde la raíz del proyecto, ejecutar primero:

```powershell
cd Backend
Get-Item .\mvnw.cmd
```

Si falla, detenerse y corregir la carpeta. Si aparece mvnw.cmd, continuar:

```powershell
$env:DB_USERNAME = 'sa'
$env:DB_PASSWORD = Read-Host 'Clave local H2 (conservar para futuros reinicios)'
$env:JWT_SECRET = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
$env:ADMIN_PASSWORD = Read-Host 'Clave admin de demostracion'
$env:CLIENTE_PASSWORD = Read-Host 'Clave cliente de demostracion'
.\mvnw.cmd spring-boot:run
```

Elegir claves de demostración fuertes y no reutilizar claves personales. Conservar la clave H2 para la misma base de datos; las claves de las cuentas iniciales solo se aplican al crear usuarios por primera vez. No publicar secretos. Esperar `Started DemoApplication` y puerto 8080. Mantener esta terminal abierta. Si se reinicia en la misma terminal, basta ejecutar nuevamente Maven; si se abre otra terminal, volver a configurar las variables con la clave H2 original. Cambiar JWT_SECRET invalida tokens anteriores.

## 3. Terminal 2 — Frontend

Abrir una terminal nueva con +. Desde la raíz del proyecto (si quedó en Backend, ejecutar `cd ..` primero):

```powershell
cd Fronted
Get-Item package.json
npm.cmd ci
npm.cmd run dev -- --port 5173 --strictPort
```

Esperar la dirección Local. Mantener la terminal abierta. Abrir:

- Aplicación: http://localhost:5173
- Swagger: http://localhost:8080/swagger-ui/index.html

## 4. Demostración

Consultar los nombres de las cuentas iniciales en `Backend/src/main/java/com/example/demo/config/DataInitializer.java`. Usar las claves ingresadas en el primer arranque de esa base. También se puede registrar un cliente nuevo. Mostrar catálogo, CRUD con administrador, compra simulada con cliente, historial y comprobante. En Swagger mostrar los endpoints y autenticación sin exponer tokens ni claves. La base anterior no viaja en el ZIP: los datos de demostración se inicializan localmente.

## 5. Errores frecuentes

| Error | Solución |
|---|---|
| cd Backend no encuentra ruta | Abrir la carpeta interior que contiene Backend y Fronted. |
| mvnw.cmd no reconocido | Verificar que la terminal esté dentro de Backend. |
| Java no reconocido | Verificar JDK 21 y JAVA_HOME; solicitar ayuda si faltan permisos. |
| npm no reconocido | Verificar Node.js y npm; solicitar ayuda si faltan permisos. |
| Conexión rechazada | Verificar que Spring Boot siga activo en 8080. |
| Puerto ocupado | Detener la instancia anterior propia antes de reiniciar. |
| H2: contraseña incorrecta | Usar la clave original de esa base; no borrar los datos. |
| 401 / 403 | Iniciar sesión de nuevo / revisar permisos del rol. |

## 6. Pruebas y alcance

Desde Fronted: `npm.cmd run build` y `npm.cmd test` (Q para salir). Se observaron 19 pruebas frontend aprobadas, inicio del backend y compra e historial funcionales. No se ha confirmado el arranque limpio en el PC institucional ni la privacidad entre dos clientes. Los pagos son simulados y el comprobante no tiene validez tributaria. La consola web H2 no forma parte de la demostración.

Documentación adicional: carpeta `Documentacion_EV3`.
