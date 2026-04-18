-- ========================================================
-- Archivo: 01_inserts_mysql.sql
-- Descripción: Inserción de datos iniciales para MySQL
-- ========================================================

-- 1. Insertar Categorías
INSERT INTO categories (name) VALUES 
('Monitores y Pantallas'), 
('Componentes de PC'), 
('Almacenamiento'), 
('Periféricos'), 
('Laptops');

-- 2. Insertar Productos 
INSERT INTO products (name, price, category_id) VALUES 
('Monitor Xiaomi Curvo 30" 200Hz', 250.00, 1),
('Procesador AMD Ryzen 7 5800X', 320.00, 2),
('SSD NVMe Samsung 980 PRO 1TB', 110.00, 3),
('Teclado Mecánico Keychron K2', 85.00, 4),
('MacBook Air M4 24GB RAM', 1299.00, 5);

-- 3. Insertar Usuarios (Equipo de trabajo)
INSERT INTO users (username, email) VALUES 
('rrivas', 'rrivas@unicaes.edu'),
('msantamaria', 'msantamaria@unicaes.edu'),
('rcarranza', 'rcarranza@unicaes.edu'),
('shernandez', 'shernandez@unicaes.edu'),
('vmagana', 'vmagana@unicaes.edu');

-- 4. Insertar Órdenes 
INSERT INTO orders (user_id) VALUES 
(1), (2), (3), (4), (5);

-- 5. Insertar Detalles de Órdenes (Subtotales matemáticamente exactos)
INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES 
(1, 1, 2, 500.00),   -- 2 Monitores Xiaomi ($250 * 2)
(2, 2, 1, 320.00),   -- 1 Procesador AMD ($320 * 1)
(3, 3, 3, 330.00),   -- 3 SSDs Samsung ($110 * 3)
(4, 4, 1, 85.00),    -- 1 Teclado Keychron ($85 * 1)
(5, 5, 2, 2598.00);  -- 2 MacBooks Air M4 ($1299 * 2)
