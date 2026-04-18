-- ========================================================
-- Archivo: schema_mysql.sql
-- Motor: MySQL
-- ========================================================

-- Crear base de datos (opcional, dependiendo de tu docker-compose)
CREATE DATABASE IF NOT EXISTS lab22_das;
USE lab22_das;

-- ========================================================
-- DDL: Creación de Tablas
-- ========================================================

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ========================================================
-- RETO TÉCNICO: Lógica de Integridad (Trigger)
-- ========================================================
-- Se cambia el delimitador para poder definir el bloque BEGIN...END del trigger
DELIMITER //

CREATE TRIGGER trg_validate_subtotal_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_product_price DECIMAL(10,2);
    DECLARE v_expected_subtotal DECIMAL(10,2);

    -- 1. Obtener el precio del producto desde la tabla products
    SELECT price INTO v_product_price
    FROM products
    WHERE id = NEW.product_id;

    -- 2. Calcular el subtotal correcto (cantidad * precio)
    SET v_expected_subtotal = NEW.quantity * v_product_price;

    -- 3. Validar si el valor ingresado manualmente coincide con el cálculo
    IF NEW.subtotal != v_expected_subtotal THEN
        -- Si no coincide, se lanza un error y se detiene la inserción
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error de validación: El subtotal ingresado no coincide con el cálculo de cantidad * precio.';
    END IF;
END; //

-- Se restaura el delimitador por defecto
DELIMITER ;

-- Insertar Categorías
INSERT INTO categories (name) VALUES 
('Electrónica'), 
('Ropa'), 
('Hogar'), 
('Deportes'), 
('Libros');

-- Insertar Productos (Relacionados con categories)
INSERT INTO products (name, price, category_id) VALUES 
('Laptop Gamin', 1200.00, 1),
('Camiseta de Algodón', 15.50, 2),
('Licuadora', 45.00, 3),
('Balón de Fútbol', 25.00, 4),
('Libro de SQL', 30.00, 5);

-- Insertar Usuarios
INSERT INTO users (username, email) VALUES 
('wrivas', 'wrivas@example.com'),
('jdoe', 'jdoe@example.com'),
('asmith', 'asmith@example.com'),
('mgarcia', 'mgarcia@example.com'),
('ptorres', 'ptorres@example.com');

-- Insertar Órdenes (Relacionadas con users)
INSERT INTO orders (user_id) VALUES 
(1), (2), (3), (4), (5);

-- Insertar Detalles de Órdenes (Relacionados con orders y products)
-- NOTA: El subtotal debe ser exactamente (cantidad * precio) o el Trigger fallará.
INSERT INTO order_items (order_id, product_id, quantity, subtotal) VALUES 
(1, 1, 1, 1200.00),  -- 1 Laptop x $1200.00
(2, 2, 3, 46.50),    -- 3 Camisetas x $15.50
(3, 3, 2, 90.00),    -- 2 Licuadoras x $45.00
(4, 4, 1, 25.00),    -- 1 Balón x $25.00
(5, 5, 4, 120.00);   -- 4 Libros x $30.00