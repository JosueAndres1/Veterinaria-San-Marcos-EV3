# Guía de defensa técnica

## Demostración después de la PPT
1. Mostrar Swagger y explicar GET, POST, PUT y DELETE.
2. Entrar como ADMIN, crear producto de prueba, editar precio y stock.
3. Entrar como CLIENTE, comprar dos unidades y abrir Mis compras.
4. Volver a ADMIN y comprobar stock; eliminar producto de prueba.
5. Mostrar código de ProductoController, ProductoService, SecurityConfig, api.js y MisCompras.jsx.
6. Probar con otro cliente que no vea compras ajenas (pendiente).

## Preguntas rápidas
- ¿Cómo se conecta React? Axios en services/api.js, base localhost:8080 y rutas REST.
- ¿Qué hace JWT? Identifica al usuario y permite verificar roles y expiración.
- ¿Dónde se guarda? Sesión en localStorage; refresh persistido en H2.
- ¿Cómo se protege el CRUD? Spring Security exige ADMIN para modificar; ProtectedRoute controla interfaz.
- ¿Dónde se guarda una compra? Comprobante y comprobante_detalles en H2.
- ¿Cómo se evita ver compras ajenas? Principal.getName() y consulta filtrada por usuario.
- ¿Qué hace @Transactional? Agrupa descuento de stock y persistencia de compra; revierte ante error no controlado.
- ¿Qué hace JPA? Mapea objetos Java a tablas.
- ¿Qué hace Swagger? Describe y permite probar endpoints.
- ¿Qué pruebas hay? 19 frontend aprobadas; no equivalen a cobertura completa.
- ¿Qué falta? VENDEDOR, versionado, pruebas pendientes y validar H2 con pauta.

## Comandos Git
`git status`, `git branch --show-current`, `git log -1`, `git push origin ev3-version-probada`. No mostrar secretos. Ver README para ejecución.
