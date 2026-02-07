-- =========================================
-- M5 - MODELADO Y CONSULTAS SQL
-- PostgreSQL
-- =========================================

DROP TABLE IF EXISTS orden_items CASCADE;
DROP TABLE IF EXISTS ordenes CASCADE;
DROP TABLE IF EXISTS inventario CASCADE;
DROP TABLE IF EXISTS productos CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

-- =========================================
-- TABLA: usuarios
-- =========================================
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    creado_en TIMESTAMP DEFAULT now()
);

-- =========================================
-- TABLA: productos
-- =========================================
CREATE TABLE productos (
    id_producto SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    precio NUMERIC(10,2) NOT NULL CHECK (precio > 0),
    activo BOOLEAN DEFAULT TRUE
);

-- =========================================
-- TABLA: inventario
-- =========================================
CREATE TABLE inventario (
    id_producto INT PRIMARY KEY REFERENCES productos(id_producto) ON DELETE CASCADE,
    stock INT NOT NULL CHECK (stock >= 0)
);

-- =========================================
-- TABLA: ordenes
-- =========================================
CREATE TABLE ordenes (
    id_orden SERIAL PRIMARY KEY,
    id_usuario INT NOT NULL REFERENCES usuarios(id_usuario) ON DELETE RESTRICT,
    fecha DATE NOT NULL,
    total NUMERIC(12,2)
);

CREATE INDEX idx_ordenes_fecha ON ordenes(fecha);
CREATE INDEX idx_ordenes_usuario ON ordenes(id_usuario);

-- =========================================
-- TABLA: orden_items
-- =========================================
CREATE TABLE orden_items (
    id_item SERIAL PRIMARY KEY,
    id_orden INT NOT NULL REFERENCES ordenes(id_orden) ON DELETE CASCADE,
    id_producto INT NOT NULL REFERENCES productos(id_producto),
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(10,2) NOT NULL CHECK (precio_unitario > 0)
);

-- =========================================
-- DATOS DE EJEMPLO (SEED)
-- =========================================

INSERT INTO usuarios (nombre, email) VALUES
('Juan Pérez', 'juan@mail.cl'),
('María Soto', 'maria@mail.cl'),
('Pedro López', 'pedro@mail.cl'),
('Ana Díaz', 'ana@mail.cl'),
('Luis Torres', 'luis@mail.cl');

INSERT INTO productos (nombre, precio) VALUES
('Notebook', 800000),
('Mouse', 15000),
('Teclado', 30000),
('Monitor', 180000),
('Audífonos', 45000);

INSERT INTO inventario (id_producto, stock) VALUES
(1, 10),
(2, 4),
(3, 15),
(4, 3),
(5, 8);

INSERT INTO ordenes (id_usuario, fecha) VALUES
(1, '2022-12-10'),
(2, '2022-12-15'),
(1, '2022-11-20'),
(3, '2022-12-05'),
(1, '2022-12-22');

INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 800000),
(1, 2, 2, 15000),
(2, 3, 1, 30000),
(2, 5, 2, 45000),
(5, 4, 1, 180000);

SELECT * FROM usuarios;
SELECT * FROM productos;
SELECT * FROM inventario;
SELECT * FROM ordenes;
SELECT * FROM orden_items;

-- OFERTA VERANO: -20% EN TODOS LOS PRODUCTOS
UPDATE productos
SET precio = ROUND(precio * 0.80, 2);

-- PRODUCTOS CON STOCK CRÍTICO
SELECT p.id_producto, p.nombre, i.stock
FROM inventario i
JOIN productos p USING (id_producto)
WHERE i.stock <= 5;

--Simular compra (3 productos + IVA 19%)

-- 1) Crear la orden
INSERT INTO ordenes (id_usuario, fecha)
VALUES (1, '2022-12-15')
RETURNING id_orden;

-- 2) Insertar ítems
INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(6, 1, 1, 800000),
(6, 2, 2, 15000),
(6, 5, 1, 45000);

-- 3) Totales
SELECT
    SUM(cantidad * precio_unitario) AS subtotal,
    ROUND(SUM(cantidad * precio_unitario) * 1.19, 2) AS total_con_iva
FROM orden_items
WHERE id_orden = 6;

--Total ventas diciembre 2022

SELECT SUM(oi.cantidad * oi.precio_unitario) AS total_neto
FROM ordenes o
JOIN orden_items oi ON o.id_orden = oi.id_orden
WHERE o.fecha BETWEEN '2022-12-01' AND '2022-12-31';

--Usuario con más compras (2022)

WITH por_usuario AS (
    SELECT id_usuario, COUNT(*) AS total_ordenes
    FROM ordenes
    WHERE fecha BETWEEN '2022-01-01' AND '2022-12-31'
    GROUP BY id_usuario
)
SELECT *
FROM por_usuario
ORDER BY total_ordenes DESC
LIMIT 1;

