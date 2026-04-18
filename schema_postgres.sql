CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    CONSTRAINT fk_category FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    subtotal DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order FOREIGN KEY (order_id) REFERENCES orders(id),
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(id)
);


-- ==========================================
-- CREACIÓN DEL TRIGGER 
-- ==========================================

-- 1. Primero creamos la función
CREATE OR REPLACE FUNCTION validate_order_item_subtotal()
RETURNS TRIGGER AS $$
DECLARE
    product_price DECIMAL(10,2);
    expected_subtotal DECIMAL(10,2);
BEGIN
    -- Obtener el precio del producto
    SELECT price INTO product_price FROM products WHERE id = NEW.product_id;

    -- Calcular el subtotal esperado
    expected_subtotal := NEW.quantity * product_price;

    -- Validar
    IF NEW.subtotal != expected_subtotal THEN
        RAISE EXCEPTION 'Error de Integridad: Subtotal incorrecto. Calculado: %, Ingresado: %', expected_subtotal, NEW.subtotal;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Luego creamos el trigger que llama a esa función
CREATE TRIGGER check_subtotal_trigger
BEFORE INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION validate_order_item_subtotal();
