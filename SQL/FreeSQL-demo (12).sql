-- PETMARKET - BDY1103
-- ARCHIVO 1 DE 2: BASE DE DATOS (TABLAS, DATOS Y AJUSTE HISTORICO)
-- Ejecutar una sola vez y solo en un esquema vacio.
-- Este archivo crea las tablas y carga los datos iniciales y ampliados.
-- No ejecutarlo sobre el FreeSQL actual: las tablas y registros ya existen en esa base.

-- BLOQUE A: CREACION DE LAS OCHO TABLAS EN ORDEN DE DEPENDENCIA.

-- 1. Tabla de categorias: clasifica el catalogo de productos.
CREATE TABLE categoria (
    id_categoria NUMBER PRIMARY KEY,
    nombre VARCHAR2(50) NOT NULL,
    descripcion VARCHAR2(150)
);

-- 2. Tabla de proveedores: registra quienes abastecen la tienda.
CREATE TABLE proveedor (
    id_proveedor NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    telefono VARCHAR2(20),
    email VARCHAR2(100)
);

-- 3. Tabla de clientes: guarda los datos de quienes compran.
CREATE TABLE cliente (
    id_cliente NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    telefono VARCHAR2(20),
    email VARCHAR2(100)
);

-- 4. Tabla de empleados: identifica al personal que registra ventas.
CREATE TABLE empleado (
    id_empleado NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    cargo VARCHAR2(50)
);

-- 5. Tabla de productos: conecta cada producto con su categoria y proveedor.
CREATE TABLE producto (
    id_producto NUMBER PRIMARY KEY,
    nombre VARCHAR2(100) NOT NULL,
    descripcion VARCHAR2(200),
    precio NUMBER(10,2) NOT NULL,
    stock NUMBER NOT NULL,
    stock_minimo NUMBER NOT NULL,
    id_categoria NUMBER NOT NULL,
    id_proveedor NUMBER NOT NULL,

    CONSTRAINT fk_producto_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categoria(id_categoria),

    CONSTRAINT fk_producto_proveedor
        FOREIGN KEY (id_proveedor)
        REFERENCES proveedor(id_proveedor)
);

-- 6. Tabla de ventas: guarda encabezado, fecha, cliente y vendedor.
CREATE TABLE venta (
    id_venta NUMBER PRIMARY KEY,
    fecha DATE NOT NULL,
    id_cliente NUMBER NOT NULL,
    id_empleado NUMBER NOT NULL,

    CONSTRAINT fk_venta_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente),

    CONSTRAINT fk_venta_empleado
        FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado)
);

-- 7. Tabla de detalle_venta: guarda productos y cantidades de cada venta.
CREATE TABLE detalle_venta (
    id_detalle NUMBER PRIMARY KEY,
    id_venta NUMBER NOT NULL,
    id_producto NUMBER NOT NULL,
    cantidad NUMBER NOT NULL,
    precio_unitario NUMBER(10,2) NOT NULL,

    CONSTRAINT fk_detalle_venta
        FOREIGN KEY (id_venta)
        REFERENCES venta(id_venta),

    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
);

-- 8. Tabla de movimiento_stock: registra entradas y salidas de inventario.
CREATE TABLE movimiento_stock (
    id_movimiento NUMBER PRIMARY KEY,
    id_producto NUMBER NOT NULL,
    tipo_movimiento VARCHAR2(20) NOT NULL,
    cantidad NUMBER NOT NULL,
    fecha DATE NOT NULL,

    CONSTRAINT fk_movimiento_producto
        FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
);

-- BLOQUE B: CARGA DE CATEGORIAS, PROVEEDORES, CLIENTES, EMPLEADOS, PRODUCTOS, VENTAS Y MOVIMIENTOS BASE.

-- 1. Categorias usadas para clasificar los productos.
---CATEGORIAS(3)
INSERT INTO categoria (id_categoria, nombre, descripcion)
VALUES (1, 'Alimentos', 'Productos de alimentacion para mascotas');

INSERT INTO categoria (id_categoria, nombre, descripcion)
VALUES (2, 'Higiene', 'Productos para la higiene y cuidado de mascotas');

INSERT INTO categoria (id_categoria, nombre, descripcion)
VALUES (3, 'Accesorios', 'Accesorios para mascotas');

COMMIT;

-- 2. Proveedores iniciales, requeridos por los productos de IDs 1-10.
---INSERTAR PROVEEDORES(2)
INSERT INTO proveedor (id_proveedor, nombre, telefono, email)
VALUES (1, 'PetFood Chile', '912345678', 'ventas@petfood.cl');

INSERT INTO proveedor (id_proveedor, nombre, telefono, email)
VALUES (2, 'Mascotas Distribucion', '987654321', 'contacto@mascotasdistribucion.cl');

COMMIT;

-- 3. Clientes iniciales para las ventas de demostracion.
---INSERTAR CLIENTES(4)
INSERT INTO cliente (id_cliente, nombre, telefono, email)
VALUES (1, 'Juan Perez', '912345678', 'juan.perez@gmail.com');

INSERT INTO cliente (id_cliente, nombre, telefono, email)
VALUES (2, 'Maria Gonzalez', '987654321', 'maria.gonzalez@gmail.com');

INSERT INTO cliente (id_cliente, nombre, telefono, email)
VALUES (3, 'Carlos Soto', '956789123', 'carlos.soto@gmail.com');

INSERT INTO cliente (id_cliente, nombre, telefono, email)
VALUES (4, 'Ana Morales', '934567812', 'ana.morales@gmail.com');

COMMIT;

-- 4. Empleados iniciales que registran las ventas.
---INSERTAR EMPLEADOS(2)
INSERT INTO empleado (id_empleado, nombre, cargo)
VALUES (1, 'Diego Ramirez', 'Vendedor');

INSERT INTO empleado (id_empleado, nombre, cargo)
VALUES (2, 'Sofia Contreras', 'Vendedora');

COMMIT;

-- 5. Diez productos iniciales, con su stock de partida.
---INSERTAR PRODUCTOS(10)
INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (1, 'Alimento para perro', 'Alimento seco para perros adultos', 15000, 20, 5, 1, 1);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (2, 'Alimento para gato', 'Alimento seco para gatos adultos', 12000, 15, 5, 1, 1);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (3, 'Alimento para cachorro', 'Alimento seco para perros cachorros', 13000, 18, 5, 1, 1);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (4, 'Snack para perro', 'Premios para perros', 5000, 25, 5, 1, 2);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (5, 'Shampoo para mascotas', 'Shampoo para higiene de perros y gatos', 8000, 10, 3, 2, 2);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (6, 'Arena para gato', 'Arena sanitaria para gatos', 7000, 12, 4, 2, 2);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (7, 'Cepillo para mascotas', 'Cepillo para el cuidado del pelaje', 4000, 8, 2, 2, 1);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (8, 'Collar para perro', 'Collar ajustable para perros', 5000, 8, 2, 3, 1);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (9, 'Correa para perro', 'Correa resistente para perros', 7000, 10, 3, 3, 2);

INSERT INTO producto (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
VALUES (10, 'Juguete para perro', 'Juguete de goma para perros', 6000, 10, 3, 3, 2);

COMMIT;


-- 6. Inserta cuatro ventas iniciales y sus ocho lineas de detalle.
---SIMULACION DE VENTAS(4)
INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
VALUES (1, TO_DATE('15-09-2026', 'DD-MM-YYYY'), 1, 1);

INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
VALUES (2, TO_DATE('15-09-2026', 'DD-MM-YYYY'), 2, 2);

INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
VALUES (3, TO_DATE('16-09-2026', 'DD-MM-YYYY'), 3, 1);

INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
VALUES (4, TO_DATE('16-09-2026', 'DD-MM-YYYY'), 4, 2);

COMMIT;




---VENTA 1
INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (1, 1, 1, 2, 15000);

INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (2, 1, 8, 1, 5000);

---VENTA 2
INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (3, 2, 2, 1, 12000);

INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (4, 2, 4, 2, 5000);

---VENTA 3
INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (5, 3, 5, 1, 8000);

INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (6, 3, 6, 1, 7000);

---VENTA 4
INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (7, 4, 9, 1, 7000);

INSERT INTO detalle_venta 
(id_detalle, id_venta, id_producto, cantidad, precio_unitario)
VALUES (8, 4, 10, 2, 6000);

COMMIT;
-- 7. Movimientos historicos iniciales, cargados antes de crear el trigger.
---MOVIMIENTO DE STOCK(6)
INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (1, 1, 'ENTRADA', 20, TO_DATE('10-09-2026', 'DD-MM-YYYY'));

INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (2, 2, 'ENTRADA', 15, TO_DATE('10-09-2026', 'DD-MM-YYYY'));

INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (3, 3, 'ENTRADA', 18, TO_DATE('11-09-2026', 'DD-MM-YYYY'));

INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (4, 5, 'ENTRADA', 10, TO_DATE('11-09-2026', 'DD-MM-YYYY'));

INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (5, 8, 'ENTRADA', 8, TO_DATE('12-09-2026', 'DD-MM-YYYY'));

INSERT INTO movimiento_stock
(id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
VALUES (6, 10, 'ENTRADA', 10, TO_DATE('12-09-2026', 'DD-MM-YYYY'));

COMMIT;

-- 8. Datos maestros adicionales: nuevos proveedores, clientes y empleados.
-- Agrega proveedores, clientes y empleados ficticios para diversificar las relaciones del caso.
BEGIN
    INSERT INTO proveedor
        (id_proveedor, nombre, telefono, email)
    VALUES
        (3, 'Patitas del Sur Distribuciones', NULL, 'ventas@patitas.example');

    INSERT INTO proveedor
        (id_proveedor, nombre, telefono, email)
    VALUES
        (4, 'Mundo Animal Mayorista', NULL, 'contacto@mundoanimal.example');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (5, 'Camila Rojas', NULL, 'cliente05@example.com');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (6, 'Martin Fuentes', NULL, 'cliente06@example.com');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (7, 'Paula Reyes', NULL, 'cliente07@example.com');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (8, 'Nicolas Vera', NULL, 'cliente08@example.com');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (9, 'Fernanda Lagos', NULL, 'cliente09@example.com');

    INSERT INTO cliente
        (id_cliente, nombre, telefono, email)
    VALUES
        (10, 'Tomas Herrera', NULL, 'cliente10@example.com');

    INSERT INTO empleado
        (id_empleado, nombre, cargo)
    VALUES
        (3, 'Javiera Munoz', 'Vendedora');

    INSERT INTO empleado
        (id_empleado, nombre, cargo)
    VALUES
        (4, 'Felipe Araya', 'Vendedor');

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 9. Diez productos adicionales. Parten con stock cero y se abastecen con movimientos en el archivo de scripts, bloque de movimientos.
-- Agrega diez productos en las categorías existentes. El stock parte en cero y se carga con movimientos de entrada.
BEGIN
    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (11, 'Alimento humedo para perro', 'Alimento humedo para perros adultos', 3500, 0, 6, 1, 3);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (12, 'Alimento humedo para gato', 'Alimento humedo para gatos adultos', 3200, 0, 5, 1, 4);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (13, 'Snacks dentales para perro', 'Premios masticables para higiene dental', 4500, 0, 4, 1, 3);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (14, 'Shampoo antipulgas', 'Shampoo de higiene para perros y gatos', 9000, 0, 3, 2, 4);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (15, 'Cepillo dental para mascotas', 'Cepillo para higiene dental de mascotas', 4500, 0, 3, 2, 3);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (16, 'Toallitas de limpieza', 'Toallitas humedas para mascotas', 3800, 0, 4, 2, 4);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (17, 'Arnes ajustable para perro', 'Arnes mediano ajustable para paseo', 12000, 0, 2, 3, 3);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (18, 'Rascador para gato', 'Rascador compacto para gatos', 18000, 0, 2, 3, 4);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (19, 'Cama pequeña para mascotas', 'Cama acolchada para mascotas pequeñas', 22000, 0, 2, 3, 3);

    INSERT INTO producto
        (id_producto, nombre, descripcion, precio, stock, stock_minimo, id_categoria, id_proveedor)
    VALUES
        (20, 'Juguete interactivo para gato', 'Juguete interactivo para estimular gatos', 7500, 0, 4, 3, 4);

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 10. Encabezados de las seis ventas nuevas; clientes y empleados ya existen.
    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (5, DATE '2026-10-20', 5, 3);

    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (6, DATE '2026-10-21', 6, 4);

    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (7, DATE '2026-10-22', 7, 3);

    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (8, DATE '2026-10-23', 8, 4);

    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (9, DATE '2026-10-24', 9, 3);

    INSERT INTO venta (id_venta, fecha, id_cliente, id_empleado)
    VALUES (10, DATE '2026-10-25', 10, 4);

-- 11. Detalles de esas ventas; las salidas de inventario se guardan en el archivo de scripts, bloque de movimientos.
    -- Productos y cantidades de cada venta
    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (9, 5, 11, 2, 3500);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (10, 5, 17, 1, 12000);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (11, 6, 12, 1, 3200);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (12, 6, 20, 2, 7500);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (13, 7, 13, 3, 4500);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (14, 7, 18, 1, 18000);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (15, 8, 14, 1, 9000);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (16, 8, 15, 1, 4500);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (17, 9, 16, 2, 3800);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (18, 9, 19, 1, 22000);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (19, 10, 11, 1, 3500);

    INSERT INTO detalle_venta
        (id_detalle, id_venta, id_producto, cantidad, precio_unitario)
    VALUES (20, 10, 20, 1, 7500);


-- Confirma la transaccion de carga de los encabezados y detalles nuevos.
COMMIT;

-- BLOQUE C: AJUSTA TRES MOVIMIENTOS HISTORICOS ANTES DE CREAR EL TRIGGER.

-- Convierte tres entradas historicas en salidas para reflejar consumos/ventas previas.
---ACTUALIZACION DE ENTRADA Y SALIDA DE STOCK
UPDATE movimiento_stock
SET tipo_movimiento = 'SALIDA',
    cantidad = 2
WHERE id_movimiento = 3;

UPDATE movimiento_stock
SET tipo_movimiento = 'SALIDA',
    cantidad = 1
WHERE id_movimiento = 5;

UPDATE movimiento_stock
SET tipo_movimiento = 'SALIDA',
    cantidad = 2
WHERE id_movimiento = 6;

COMMIT;