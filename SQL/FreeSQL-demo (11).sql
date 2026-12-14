-- PETMARKET - BDY1103
-- ARCHIVO 2 DE 2: REQUISITOS PL/SQL, TRIGGERS, PRUEBAS Y CONSULTAS
-- Ejecutar despues de PetMarket_Base.sql en un esquema limpio.
-- En esquema nuevo: ejecutar los bloques A, B, C y D en ese orden.
-- En esta base, primero se crean y prueban los objetos; despues se registran los movimientos nuevos.
-- Este archivo no vuelve a crear tablas ni inserta de nuevo categorias, productos, ventas o detalles.
-- En tu FreeSQL actual, que ya esta poblado, ejecuta solo el BLOQUE D de consultas de solo lectura.

-- BLOQUE A: REQUISITOS N1-N10, OBJETOS PL/SQL Y DEMOSTRACIONES.
-- Las demostraciones consultan datos; las definiciones crean objetos. Ningun INSERT de movimientos ocurre antes del trigger.

-- N1. RECORD: agrupa nombre, precio y stock del producto consultado.
---REQUISITO N1: USO DE RECORD
DECLARE
    TYPE producto_record IS RECORD (
        nombre producto.nombre%TYPE,
        precio producto.precio%TYPE,
        stock producto.stock%TYPE
    );

    v_producto producto_record;

BEGIN
    SELECT nombre, precio, stock
    INTO v_producto.nombre, v_producto.precio, v_producto.stock
    FROM producto
    WHERE id_producto = 1;

    DBMS_OUTPUT.PUT_LINE('PRODUCTO: ' || v_producto.nombre);
    DBMS_OUTPUT.PUT_LINE('PRECIO: $' || v_producto.precio);
    DBMS_OUTPUT.PUT_LINE('STOCK: ' || v_producto.stock);
END;
/



-- N2. VARRAY: recorre una lista limitada de cinco nombres de productos.
---REQUISITO N2: USO DE VARRAY
DECLARE

    TYPE productos_varray IS VARRAY(5) OF VARCHAR2(100);

    v_productos productos_varray := productos_varray(
        'Alimento para perro',
        'Alimento para gato',
        'Alimento para cachorro',
        'Snack para perro',
        'Shampoo para mascotas'
    );

BEGIN

    FOR i IN 1..v_productos.COUNT LOOP

        DBMS_OUTPUT.PUT_LINE(
            'Producto ' || i || ': ' || v_productos(i)
        );

    END LOOP;

END;
/


-- N3. CURSOR SIN PARAMETROS: recorre el catalogo completo.
---REQUISITO N3: CURSOR SIN PARAMETROS

DECLARE

    CURSOR c_productos IS
        SELECT id_producto, nombre, precio, stock
        FROM producto
        ORDER BY id_producto;

BEGIN

    FOR producto_actual IN c_productos LOOP

        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || producto_actual.id_producto ||
            ' | PRODUCTO: ' || producto_actual.nombre ||
            ' | PRECIO: $' || producto_actual.precio ||
            ' | STOCK: ' || producto_actual.stock
        );

    END LOOP;

END;
/



-- N4. CURSOR CON PARAMETROS: filtra productos por el ID de categoria recibido.
---REQUISITO N4: CURSOR CON PARAMETROS

DECLARE

    CURSOR c_productos_categoria(p_id_categoria NUMBER) IS
        SELECT id_producto, nombre, precio, stock
        FROM producto
        WHERE id_categoria = p_id_categoria
        ORDER BY id_producto;

BEGIN

    DBMS_OUTPUT.PUT_LINE('PRODUCTOS DE LA CATEGORIA ALIMENTOS');
    DBMS_OUTPUT.PUT_LINE('--------------------------------');

    FOR producto_actual IN c_productos_categoria(1) LOOP

        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || producto_actual.id_producto ||
            ' | PRODUCTO: ' || producto_actual.nombre ||
            ' | PRECIO: $' || producto_actual.precio ||
            ' | STOCK: ' || producto_actual.stock
        );

    END LOOP;

END;
/



-- N5. LOOPS ANIDADOS: recorre categorias y, dentro de cada una, sus productos.
---REQUISITO N5: LOOPS ANIDADOS

DECLARE

    CURSOR c_categorias IS
        SELECT id_categoria, nombre
        FROM categoria
        ORDER BY id_categoria;

    CURSOR c_productos(p_id_categoria NUMBER) IS
        SELECT nombre, precio, stock
        FROM producto
        WHERE id_categoria = p_id_categoria
        ORDER BY nombre;

BEGIN

    FOR categoria_actual IN c_categorias LOOP

        DBMS_OUTPUT.PUT_LINE(
            'CATEGORIA: ' || categoria_actual.nombre
        );

        FOR producto_actual IN c_productos(categoria_actual.id_categoria) LOOP

            DBMS_OUTPUT.PUT_LINE(
                '   - ' || producto_actual.nombre ||
                ' | Precio: $' || producto_actual.precio ||
                ' | Stock: ' || producto_actual.stock
            );

        END LOOP;

        DBMS_OUTPUT.PUT_LINE('--------------------------------');

    END LOOP;

END;
/



-- N6. EXCEPCIONES: maneja un producto inexistente y una excepcion definida por el usuario.
---REQUISITO N6: EXCEPCIONES

DECLARE

    v_nombre producto.nombre%TYPE;
    v_precio producto.precio%TYPE;

BEGIN

    SELECT nombre, precio
    INTO v_nombre, v_precio
    FROM producto
    WHERE id_producto = 999;

    DBMS_OUTPUT.PUT_LINE('Producto: ' || v_nombre);
    DBMS_OUTPUT.PUT_LINE('Precio: $' || v_precio);

EXCEPTION

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: El producto solicitado no existe.'
        );

END;
/
---EXCEPCION PERSONALIZADA
DECLARE
    e_stock_insuficiente EXCEPTION;
    v_stock producto.stock%TYPE;
    v_cantidad NUMBER := 100;
BEGIN
    SELECT stock
    INTO v_stock
    FROM producto
    WHERE id_producto = 1;

    IF v_cantidad > v_stock THEN
        RAISE e_stock_insuficiente;
    END IF;

    DBMS_OUTPUT.PUT_LINE('Salida de stock válida.');

EXCEPTION
    WHEN e_stock_insuficiente THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: Stock insuficiente para realizar la salida.'
        );
END;
/




-- N7. PROCEDIMIENTO CON PARAMETRO: consulta y muestra un producto por ID.
CREATE OR REPLACE PROCEDURE mostrar_producto (
    p_id_producto IN NUMBER
)
IS
    v_nombre producto.nombre%TYPE;
    v_precio producto.precio%TYPE;
    v_stock producto.stock%TYPE;

BEGIN

    SELECT nombre, precio, stock
    INTO v_nombre, v_precio, v_stock
    FROM producto
    WHERE id_producto = p_id_producto;

    DBMS_OUTPUT.PUT_LINE('PRODUCTO: ' || v_nombre);
    DBMS_OUTPUT.PUT_LINE('PRECIO: $' || v_precio);
    DBMS_OUTPUT.PUT_LINE('STOCK: ' || v_stock);

EXCEPTION

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'ERROR: El producto no existe.'
        );

END;
/
--mostrar producto
BEGIN
    mostrar_producto(7);
END;
/



-- N8. FUNCION CON PARAMETRO: calcula el total sumando cantidad por precio unitario.
CREATE OR REPLACE FUNCTION calcular_total_venta (
    p_id_venta IN NUMBER
)
RETURN NUMBER
IS
    v_total NUMBER := 0;

BEGIN

    SELECT SUM(cantidad * precio_unitario)
    INTO v_total
    FROM detalle_venta
    WHERE id_venta = p_id_venta;

    RETURN NVL(v_total, 0);

END;
/
--total de venta
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'TOTAL DE LA VENTA 1: $' || calcular_total_venta(1)
    );
END;
/

-- N9. PACKAGE: su especificacion publica las operaciones disponibles.
-- REQUISITO N9: PACKAGE
-- ESPECIFICACION DEL PACKAGE

CREATE OR REPLACE PACKAGE pkg_petmarket IS

    PROCEDURE mostrar_producto(
        p_id_producto IN NUMBER
    );

    FUNCTION calcular_total_venta(
        p_id_venta IN NUMBER
    ) RETURN NUMBER;

END pkg_petmarket;
/

-- N10. TRIGGER POR FILA: al insertar o modificar un movimiento actualiza el stock.
-- REQUISITO N10: TRIGGER
-- ACTUALIZACION AUTOMATICA DEL STOCK
---NEW TRIGGER

CREATE OR REPLACE TRIGGER trg_actualizar_stock
AFTER INSERT OR UPDATE ON movimiento_stock
FOR EACH ROW
BEGIN
    -- Al modificar un movimiento, deshacer primero su efecto anterior
    IF UPDATING THEN
        IF UPPER(:OLD.tipo_movimiento) = 'ENTRADA' THEN
            UPDATE producto
            SET stock = stock - :OLD.cantidad
            WHERE id_producto = :OLD.id_producto;
        ELSIF UPPER(:OLD.tipo_movimiento) = 'SALIDA' THEN
            UPDATE producto
            SET stock = stock + :OLD.cantidad
            WHERE id_producto = :OLD.id_producto;
        END IF;
    END IF;

    -- Aplicar el efecto del movimiento nuevo
    IF UPPER(:NEW.tipo_movimiento) = 'ENTRADA' THEN
        UPDATE producto
        SET stock = stock + :NEW.cantidad
        WHERE id_producto = :NEW.id_producto;
    ELSIF UPPER(:NEW.tipo_movimiento) = 'SALIDA' THEN
        UPDATE producto
        SET stock = stock - :NEW.cantidad
        WHERE id_producto = :NEW.id_producto;
    END IF;
END;
/

-- Trigger por sentencia: impide borrar movimientos para conservar la trazabilidad.
---NEW TRIGGER
CREATE OR REPLACE TRIGGER trg_bloquear_borrado_mov
BEFORE DELETE ON movimiento_stock
BEGIN
    RAISE_APPLICATION_ERROR(
        -20001,
        'No se eliminan movimientos de stock; registre un movimiento inverso.'
    );
END;
/

-- Procedimiento sin parametros: recorre y muestra todos los productos.
-- Procedimiento sin parámetros: recorre y muestra todos los productos.
CREATE OR REPLACE PROCEDURE listar_productos_sin_param
IS
BEGIN
    FOR p IN (
        SELECT id_producto, nombre, precio, stock
        FROM producto
        ORDER BY id_producto
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'ID: ' || p.id_producto ||
            ' | PRODUCTO: ' || p.nombre ||
            ' | PRECIO: $' || p.precio ||
            ' | STOCK: ' || p.stock
        );
    END LOOP;
END;
/

-- Funcion sin parametros: devuelve el numero total de productos.
-- Función sin parámetros: devuelve cuántos productos hay registrados.
CREATE OR REPLACE FUNCTION contar_productos
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_total
    FROM producto;

    RETURN v_total;
END;
/

-- Cuerpo del package: implementa las operaciones publicas y la funcion privada de estado de stock.
CREATE OR REPLACE PACKAGE BODY pkg_petmarket IS

    -- Función privada: solo se puede usar dentro de este package
    FUNCTION estado_stock_privado(
        p_stock NUMBER,
        p_stock_minimo NUMBER
    ) RETURN VARCHAR2
    IS
    BEGIN
        IF p_stock <= p_stock_minimo THEN
            RETURN 'REPOSICION';
        ELSE
            RETURN 'DISPONIBLE';
        END IF;
    END estado_stock_privado;

    PROCEDURE mostrar_producto(
        p_id_producto IN NUMBER
    )
    IS
        v_nombre producto.nombre%TYPE;
        v_precio producto.precio%TYPE;
        v_stock producto.stock%TYPE;
        v_stock_minimo producto.stock_minimo%TYPE;
    BEGIN
        SELECT nombre, precio, stock, stock_minimo
        INTO v_nombre, v_precio, v_stock, v_stock_minimo
        FROM producto
        WHERE id_producto = p_id_producto;

        DBMS_OUTPUT.PUT_LINE('PRODUCTO: ' || v_nombre);
        DBMS_OUTPUT.PUT_LINE('PRECIO: $' || v_precio);
        DBMS_OUTPUT.PUT_LINE('STOCK: ' || v_stock);
        DBMS_OUTPUT.PUT_LINE(
            'ESTADO: ' ||
            estado_stock_privado(v_stock, v_stock_minimo)
        );
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('ERROR: El producto no existe.');
    END mostrar_producto;

    FUNCTION calcular_total_venta(
        p_id_venta IN NUMBER
    ) RETURN NUMBER
    IS
        v_total NUMBER := 0;
    BEGIN
        SELECT SUM(cantidad * precio_unitario)
        INTO v_total
        FROM detalle_venta
        WHERE id_venta = p_id_venta;

        RETURN NVL(v_total, 0);
    END calcular_total_venta;

END pkg_petmarket;
/

-- BLOQUE B: CONSULTA PORTABLE DE COLUMNAS DE MOVIMIENTO_STOCK.
SELECT column_name, data_type, nullable
FROM user_tab_columns
WHERE table_name = 'MOVIMIENTO_STOCK'
ORDER BY column_id;

-- BLOQUE C: MOVIMIENTOS NUEVOS. Ejecutar solo despues de que trg_actualizar_stock este habilitado.

-- 1. Prueba del trigger: la salida de dos unidades reduce el stock del producto 1.
BEGIN
    INSERT INTO movimiento_stock (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (7, 1, 'SALIDA', 2, SYSDATE);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 2. Conserva dos movimientos compensatorios: entrada y salida de una unidad.
-- Conserva dos movimientos existentes para el producto 1.
-- Una entrada y una salida de una unidad se compensan entre sí.
BEGIN
    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (8, 1, 'ENTRADA', 1, TO_DATE('24-09-2026 08:57:51', 'DD-MM-YYYY HH24:MI:SS'));

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (9, 1, 'SALIDA', 1, TO_DATE('24-09-2026 08:59:13', 'DD-MM-YYYY HH24:MI:SS'));

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 3. Registra entradas iniciales para productos 11-20; el trigger sube el stock desde cero.
BEGIN
    -- Las entradas dejan trazabilidad del stock inicial de cada producto.
    -- El trigger actualiza PRODUCTO.STOCK automáticamente.

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (10, 11, 'ENTRADA', 30, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (11, 12, 'ENTRADA', 24, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (12, 13, 'ENTRADA', 20, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (13, 14, 'ENTRADA', 15, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (14, 15, 'ENTRADA', 12, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (15, 16, 'ENTRADA', 18, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (16, 17, 'ENTRADA', 10, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (17, 18, 'ENTRADA', 8, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (18, 19, 'ENTRADA', 6, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES
        (19, 20, 'ENTRADA', 16, SYSDATE);

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- 5. Las siguientes salidas reflejan las cantidades vendidas en los detalles de PetMarket_Base.sql.
BEGIN
    -- Salidas de stock que corresponden a las cantidades vendidas
    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (20, 11, 'SALIDA', 2, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (21, 17, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (22, 12, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (23, 20, 'SALIDA', 2, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (24, 13, 'SALIDA', 3, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (25, 18, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (26, 14, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (27, 15, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (28, 16, 'SALIDA', 2, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (29, 19, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (30, 11, 'SALIDA', 1, SYSDATE);

    INSERT INTO movimiento_stock
        (id_movimiento, id_producto, tipo_movimiento, cantidad, fecha)
    VALUES (31, 20, 'SALIDA', 1, SYSDATE);

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- BLOQUE D: CONSULTAS FINALES DE VERIFICACION Y LLAMADAS DE SOLO LECTURA.

-- 1. Comprueba que los triggers de inventario y bloqueo de borrado esten habilitados.
SELECT trigger_name, trigger_type, triggering_event, table_name, status
FROM user_triggers
WHERE table_name IN ('PRODUCTO', 'MOVIMIENTO_STOCK')
ORDER BY table_name, trigger_name;

-- 2. Resume la cantidad de registros de las tablas principales.
SELECT 'PRODUCTO' AS tabla, COUNT(*) AS registros FROM producto
UNION ALL
SELECT 'PROVEEDOR', COUNT(*) FROM proveedor
UNION ALL
SELECT 'CLIENTE', COUNT(*) FROM cliente
UNION ALL
SELECT 'EMPLEADO', COUNT(*) FROM empleado
UNION ALL
SELECT 'VENTA', COUNT(*) FROM venta
UNION ALL
SELECT 'DETALLE_VENTA', COUNT(*) FROM detalle_venta
UNION ALL
SELECT 'MOVIMIENTO_STOCK', COUNT(*) FROM movimiento_stock
ORDER BY tabla;

-- 3. Revisa stock actual y stock minimo de los productos nuevos (IDs 11-20).
SELECT id_producto, nombre, stock, stock_minimo
FROM producto
WHERE id_producto BETWEEN 11 AND 20
ORDER BY id_producto;

-- 4. Calcula el total de cada venta nueva a partir de sus detalles.
SELECT v.id_venta, c.nombre AS cliente,
       SUM(d.cantidad * d.precio_unitario) AS total_venta
FROM venta v
JOIN cliente c ON c.id_cliente = v.id_cliente
JOIN detalle_venta d ON d.id_venta = v.id_venta
WHERE v.id_venta BETWEEN 5 AND 10
GROUP BY v.id_venta, c.nombre
ORDER BY v.id_venta;

-- 5. Comprueba las entradas iniciales de inventario para los productos 11-20.
SELECT p.id_producto, p.nombre, p.stock,
       m.id_movimiento, m.tipo_movimiento, m.cantidad
FROM producto p
JOIN movimiento_stock m ON m.id_producto = p.id_producto
WHERE p.id_producto BETWEEN 11 AND 20
  AND m.id_movimiento BETWEEN 10 AND 19
ORDER BY p.id_producto;

-- 6. Llama al procedimiento y la funcion sin parametros para mostrar el catalogo y su total.
BEGIN
    listar_productos_sin_param;
    DBMS_OUTPUT.PUT_LINE('TOTAL DE PRODUCTOS: ' || contar_productos);
END;
/

-- 7. Consulta la funcion con parametro desde SQL; DUAL permite seleccionar un valor calculado.
SELECT contar_productos AS total_productos FROM dual;
SELECT calcular_total_venta(1) AS total_venta FROM dual;

-- 8. Demuestra el acceso a las operaciones publicas del package.
BEGIN
    pkg_petmarket.mostrar_producto(1);
    DBMS_OUTPUT.PUT_LINE(
        'TOTAL VENTA 1: $' || pkg_petmarket.calcular_total_venta(1)
    );
END;
/




SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'PKG_PETMARKET'
ORDER BY object_type;