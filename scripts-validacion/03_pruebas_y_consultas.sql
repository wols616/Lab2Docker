-- Descripción: Consultas de validación y pruebas de Trigger
-- ========================================================

-- --------------------------------------------------------
-- PRUEBA V.2: Consulta Comparativa (Total vendido por categoría)
-- --------------------------------------------------------
SELECT 
    c.name AS categoria,
    COUNT(oi.id) AS cantidad_items_vendidos,
    SUM(oi.subtotal) AS total_por_categoria
FROM categories c
JOIN products p ON c.id = p.category_id
JOIN order_items oi ON p.id = oi.product_id
GROUP BY c.name
ORDER BY total_por_categoria DESC;

-- --------------------------------------------------------
-- PRUEBA V.3: Lógica de Integridad (Prueba de Fallo del Trigger)
-- --------------------------------------------------------
-- El producto 1 (Monitor Xiaomi) cuesta $250.00. 
-- Intentamos insertar 1 unidad con un subtotal erróneo de $100.00.
-- RESULTADO ESPERADO: Ambos motores deben bloquear la transacción y mostrar un error.
INSERT INTO order_items (order_id, product_id, quantity, subtotal) 
VALUES (1, 1, 1, 100.00);

-- --------------------------------------------------------
-- PRUEBA EXTRA: Lógica de Integridad (Inserción Exitosa)
-- --------------------------------------------------------
-- El producto 4 (Teclado Keychron) cuesta $85.00. 
-- Insertamos 2 unidades con el subtotal matemáticamente perfecto ($170.00).
-- RESULTADO ESPERADO: La transacción se guarda con éxito.
INSERT INTO order_items (order_id, product_id, quantity, subtotal) 
VALUES (2, 4, 2, 170.00);

-- Comprobación visual de que el registro anterior se guardó correctamente:
SELECT * FROM order_items WHERE order_id = 2 AND product_id = 4;
