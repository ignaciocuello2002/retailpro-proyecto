USE Ventas_Tech_DB;
-- Consulta 1 — Resumen ejecutivo mensual
SELECT
MONTH(fecha_venta) AS mes,
SUM(cantidad * precio_unitario) AS total_facturado,
COUNT(*) AS cantidad_pedidos,
AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
-- Consulta 2 — Ranking de productos Top 5
SELECT TOP 5 
id_producto,
SUM(cantidad) AS unidades_vendidas,
SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- Consulta 3 — Clientes recurrentes
SELECT 
id_cliente,
COUNT(*) AS cantidad_pedidos,
SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1 
ORDER BY total_gastado DESC;

-- Consulta 4 — Productos por encima/por debajo del promedio
WITH ventas_por_producto AS (
SELECT
id_producto,
SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
)
SELECT 
id_producto,
total_facturado,
(SELECT AVG(total_facturado) FROM ventas_por_producto) AS promedio_por_producto,
CASE 
WHEN total_facturado > (SELECT AVG(total_facturado) FROM ventas_por_producto)
THEN 'Por encima'
ELSE 'Por debajo'
END AS estado_promedio
FROM ventas_por_producto
ORDER BY total_facturado DESC;

-- Bloque de cierre — 3 hallazgos concretos
-- 1) Se pudo observar que solo dos de los seis productos (id_producto 1 y 3) están por encima del promedio (1074.00), vendiendo ambos tres unidades y concentrando el 76.82% de lo facturado en el mes de marzo.
-- 2) En la consulta 2 se pudo ver que el id_producto 2 supera al resto de productos en unidades vendidas con 13 de las 29 totales, pero de igual manera queda en el quinto puesto porque su total facturado (364.00) es el más bajo del Top 5 (solo por encima del id_producto 4, que facturó 360.00 y quedó afuera), debido a su menor precio unitario.
-- 3) En la consulta 3 se puede ver cómo se concentra el total gastado en los dos primeros clientes (id_cliente 1 y 5), que reúnen el 73.56% de los ingresos totales (4740.00 sobre 6444.00), siendo que todos los clientes hicieron dos compras por igual.