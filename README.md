# PetMarket – Veterinaria San Marcos

## Evaluación Final Transversal – BDY1103

**Integrantes:** Pablo Díaz y Josué Vera  
**Institución:** Duoc UC  
**Asignatura:** Taller de Base de Datos

## 1. Descripción del proyecto

PetMarket es una aplicación web para una tienda de mascotas que permite consultar productos, administrar el catálogo, revisar inventarios y consultar reportes de ventas.

El sistema utiliza dos bases de datos:

- MongoDB Atlas: administración y CRUD de productos.
- Oracle FreeSQL: inventario, ventas y procesamiento PL/SQL.

Ambas bases de datos se conectan mediante Spring Boot y utilizan conjuntos de datos independientes.

## 2. Nuevas funcionalidades EFT

- Integración de Oracle FreeSQL mediante JDBC.
- Ejecución de funciones PL/SQL desde Java.
- Panel de reportes Oracle.
- Consulta de inventario.
- Consulta del total de productos.
- Consulta de ventas por identificador.
- Indicador de stock crítico.
- Manejo de ventas inexistentes.
- Protección de reportes mediante JWT.
- Integración de SQL y NoSQL en una misma aplicación.

## 3. Tecnologías utilizadas

- React
- JavaScript
- Vite
- Java 21
- Spring Boot
- Maven
- MongoDB Atlas
- Oracle FreeSQL
- PL/SQL
- JDBC
- JWT
- Swagger
- Git y GitHub

## 4. Requisitos para ejecutar el proyecto

El computador debe tener instalado:

- Git
- Java JDK 21
- Node.js
- Visual Studio Code

También se necesitan las credenciales privadas de Oracle, MongoDB y del administrador.

## 5. Clonar el repositorio

Abrir PowerShell y ejecutar:

```powershell
cd "$env:USERPROFILE\Desktop"
git clone -b main https://github.com/JosueAndres1/Veterinaria-San-Marcos-EV3.git PetMarket-EFT
cd PetMarket-EFT
code .
```

Si el comando code no funciona, abrir Visual Studio Code manualmente y seleccionar la carpeta PetMarket-EFT.

## 6. Verificar las instalaciones

```powershell
git --version
java -version
node --version
npm.cmd --version
```

Java debe corresponder a la versión 21.

Si JAVA_HOME está configurado correctamente pero aparece otra versión de Java, ejecutar:

```powershell
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
java -version
```

Si JAVA_HOME no está configurado, establecer la ruta real de instalación del JDK 21.

## 7. Configurar MongoDB Atlas

1. Ingresar a https://cloud.mongodb.com/
2. Seleccionar el proyecto correspondiente.
3. Entrar a Network Access.
4. Agregar la IP pública del computador.
5. Verificar los permisos del usuario de base de datos.
6. Obtener la URI de conexión.
7. Utilizar la base de datos petmarket_ev3.

La URI y la contraseña deben mantenerse privadas.

## 8. Configurar Oracle FreeSQL

Ingresar a https://freesql.com/

Comprobar que el esquema contiene las tablas, registros y objetos PL/SQL.

Los scripts originales se encuentran en la carpeta SQL del repositorio.

Si la base de datos ya está configurada, no ejecutar nuevamente los scripts completos.

Para verificar los objetos PL/SQL:

```sql
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type IN (
    'PROCEDURE',
    'FUNCTION',
    'PACKAGE',
    'PACKAGE BODY',
    'TRIGGER'
)
ORDER BY object_type, object_name;
```

Los ocho objetos esperados deben aparecer con estado VALID.

## 9. Configurar el backend

Abrir una terminal PowerShell en VS Code.

```powershell
cd Backend
```

Configurar las siguientes variables de entorno en la misma terminal:

```powershell
$env:MONGODB_URI = [System.Net.NetworkCredential]::new("", (Read-Host "URI MongoDB" -AsSecureString)).Password

$env:ORACLE_URL = Read-Host "URL JDBC Oracle"

$env:ORACLE_USER = Read-Host "Usuario Oracle"

$env:ORACLE_PASSWORD = [System.Net.NetworkCredential]::new("", (Read-Host "Password Oracle" -AsSecureString)).Password

$env:JWT_SECRET = [System.Net.NetworkCredential]::new("", (Read-Host "Clave JWT" -AsSecureString)).Password

$env:ADMIN_EMAIL = Read-Host "Correo administrador"

$env:ADMIN_PASSWORD = [System.Net.NetworkCredential]::new("", (Read-Host "Password administrador" -AsSecureString)).Password
```

Ingresar las credenciales privadas correspondientes al proyecto.

La clave JWT debe tener al menos 32 bytes para HMAC SHA-256.

No cerrar esta terminal, ya que las variables de entorno se mantienen en ella.

## 10. Ejecutar el backend

```powershell
.\mvnw.cmd -version
.\mvnw.cmd clean compile
.\mvnw.cmd spring-boot:run
```

El backend estará disponible en:

http://localhost:8080

Mantener la terminal abierta.

## 11. Ejecutar el frontend

Abrir una segunda terminal desde la raíz del proyecto.

```powershell
cd Fronted
npm.cmd install
npm.cmd run dev
```

Abrir en el navegador:

http://localhost:5173

Si Vite indica otro puerto, utilizar la dirección mostrada en la terminal.

Mantener ambas terminales abiertas.

## 12. Swagger y autenticación

Abrir:

http://localhost:8080/swagger-ui/index.html

Para obtener el token JWT:

1. Buscar POST /api/auth/login.
2. Presionar Try it out.
3. Ingresar las credenciales del administrador.
4. Presionar Execute.
5. Copiar el token recibido.
6. Presionar Authorize.
7. Ingresar el token según el formato solicitado.

Los reportes Oracle y las operaciones de escritura requieren autorización.

## 13. Endpoints MongoDB

| Método | Endpoint | Función |
|---|---|---|
| GET | /api/productos | Listar productos |
| GET | /api/productos/{id} | Consultar producto |
| POST | /api/productos | Crear producto |
| PUT | /api/productos/{id} | Actualizar producto |
| DELETE | /api/productos/{id} | Eliminar producto |

## 14. Endpoints Oracle

| Método | Endpoint | Función |
|---|---|---|
| GET | /api/reportes/conexion | Verificar conexión |
| GET | /api/reportes/inventario | Consultar inventario |
| GET | /api/reportes/total-productos | Contar productos |
| GET | /api/reportes/ventas/{id} | Calcular total de venta |

## 15. Demostración del proyecto

### MongoDB Atlas

1. Abrir la página principal.
2. Mostrar el catálogo.
3. Iniciar sesión como administrador.
4. Entrar al panel Admin.
5. Crear un producto de prueba.
6. Editar el precio o stock.
7. Reducir el stock hasta el mínimo para mostrar la alerta.
8. Eliminar el producto de prueba.

### Oracle FreeSQL

1. Entrar al panel Admin.
2. Presionar Ver reportes Oracle.
3. Mostrar el estado de conexión.
4. Mostrar el total de productos.
5. Mostrar la tabla de inventario.
6. Consultar la venta ID 1.
7. Consultar la venta ID 2.
8. Consultar la venta inexistente ID 99999.

Resultados observados durante el desarrollo:

- Inventario Oracle: 20 productos.
- Venta ID 1: $35.000.
- Venta ID 2: $22.000.
- Venta inexistente: mensaje de error HTTP 404.
- Objetos PL/SQL válidos: 8.

## 16. Implementación PL/SQL

El proyecto incorpora:

- RECORD.
- VARRAY.
- Cursores con y sin parámetros.
- Ciclos anidados.
- Excepciones predefinidas.
- Excepciones definidas por el usuario.
- Procedimientos con y sin parámetros.
- Funciones con y sin parámetros.
- Packages con componentes públicos y privados.
- Triggers por fila y por sentencia.

### Objetos principales

- mostrar_producto
- listar_productos_sin_param
- calcular_total_venta
- contar_productos
- pkg_petmarket
- trg_actualizar_stock
- trg_bloquear_borrado_mov

## 17. Archivos importantes para la defensa técnica

### Backend

- OracleService.java: establece la conexión JDBC con Oracle.
- ReporteController.java: ejecuta consultas y funciones PL/SQL.
- ProductoController.java: recibe las solicitudes del CRUD.
- ProductoService.java: contiene la lógica de productos.
- ProductoRepository.java: permite acceder a MongoDB.
- SecurityConfig.java: configura los permisos de acceso.
- JwtConfig.java: configura la autenticación JWT.
- AuthController.java: permite iniciar sesión.
- OpenApiConfig.java: configura Swagger.
- application.properties: configura las conexiones mediante variables de entorno.

### Frontend

- App.jsx: contiene las rutas de navegación.
- Admin.jsx: permite administrar los productos.
- Reportes.jsx: muestra la información de Oracle.
- Reportes.css: diseño del panel de reportes.
- reporteService.js: realiza las solicitudes HTTP de reportes.
- productoService.js: realiza las solicitudes del CRUD.
- StoreContext.jsx: administra el estado compartido de la aplicación.

## 18. Arquitectura

React se comunica con Spring Boot mediante una API REST.

Spring Boot utiliza dos conexiones:

- Spring Data MongoDB para administrar documentos.
- JDBC para consultar Oracle y ejecutar funciones PL/SQL.

Los resultados se devuelven en formato JSON y React los muestra al usuario.

Oracle y MongoDB contienen conjuntos de datos independientes. No existe sincronización automática entre ambas bases de datos.

## 19. Solución de problemas

### PowerShell bloquea npm

Utilizar:

```powershell
npm.cmd install
npm.cmd run dev
```

### Java incorrecto

Verificar JAVA_HOME y PATH.

Utilizar Java 21.

### MongoDB no conecta

Revisar la URI, contraseña, permisos e IP autorizada en Atlas.

### Oracle no conecta

Revisar la URL JDBC, usuario, contraseña y disponibilidad del servicio.

### Error HTTP 401

Cerrar sesión e iniciar sesión nuevamente. El token JWT puede haber expirado.

### Error HTTP 403

Comprobar los permisos del administrador.

### Error HTTP 404

El recurso solicitado no existe.

### Puerto ocupado

Comprobar si existe otra instancia del backend o frontend ejecutándose.

## 20. Estructura del repositorio

- Backend: código Java y Spring Boot.
- Fronted: aplicación React.
- SQL: scripts de Oracle y PL/SQL.
- Documentacion: informe final y presentación EFT.
- README.md: instrucciones de instalación y ejecución.

## 21. Documentación final

- [Informe final EFT](Documentacion/PetMarket_EFT_Informe_Final.docx)
- [Presentación final EFT](Documentacion/PetMarket_EFT_Defensa_Tecnica_v5.pptx)

## 22. Consideraciones finales

El proyecto integra bases de datos relacionales y no relacionales mediante una aplicación web.

Las credenciales se configuran mediante variables de entorno y no se publican en GitHub.

Las vulnerabilidades detectadas en las dependencias npm quedan pendientes de revisión.

La instalación desde una clonación limpia debe comprobarse antes de la presentación.

