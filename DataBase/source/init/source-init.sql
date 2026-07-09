--==--==-- 1. Создание таблиц --==--==--

-- 1.1. Таблица Пользователей (CUSTOMER)
CREATE TABLE customer (
  CUSTOMER_ID SERIAL PRIMARY KEY,
  name VARCHAR(255),
  phone VARCHAR(15),
  email VARCHAR(255),
  start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  end_time TIMESTAMP DEFAULT '9999-12-31'
);

-- 1.2. Таблица Заказов (ORDERS)
CREATE TABLE orders (
  ORDER_ID SERIAL PRIMARY KEY,
  customer_id INT,
  amount DECIMAL(10, 2),
  status VARCHAR(255),
  create_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customer(CUSTOMER_ID)
);

-- 1.3. Таблица Товаров (PRODUCT)
CREATE TABLE product (
  PRODUCT_ID SERIAL PRIMARY KEY,
  name VARCHAR(255),
  price DECIMAL(10, 2),
  remains INT
);

--==--==-- 2. Создание MLOG$_... --==--==--

-- 2.1 Таблица MLOG$_CUSTOMER
CREATE TABLE mlog$_customer (
  snaptime__ TIMESTAMP,
  dmltype__ CHAR(1),
  old_new__ CHAR(1) DEFAULT 'O',
  id$$ BIGSERIAL PRIMARY KEY,
  id INT
);

-- 2.2. Таблица MLOG$_ORDERS
CREATE TABLE mlog$_orders (
  snaptime__ TIMESTAMP,
  dmltype__ CHAR(1),
  old_new__ CHAR(1) DEFAULT 'O',
  id$$ BIGSERIAL PRIMARY KEY,
  id INT,
  customer_id INT
);

-- 2.3. Таблица MLOG$_PRODUCT
CREATE TABLE mlog$_product (
  snaptime__ TIMESTAMP,
  dmltype__ CHAR(1),
  old_new__ CHAR(1) DEFAULT 'O',
  id$$ BIGSERIAL PRIMARY KEY,
  id INT
);

--==--==-- 3. Создание VIEW --==--==--

-- 3.1. Представление Пользователей (CUSTOMER)
CREATE VIEW v_customer AS SELECT * FROM customer;

-- 3.2. Представление Заказов (ORDERS)
CREATE VIEW v_orders AS SELECT * FROM orders;

-- 3.3. Представление Товаров (PRODUCT)
CREATE VIEW v_product AS SELECT * FROM product;


--==--==-- 4. Создание FUNCTION --==--==--

-- 4.1. Функция для логирования изменений в таблице CUSTOMER
CREATE OR REPLACE FUNCTION fn_log_customer()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO mlog$_customer (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'I', 'O', NEW.CUSTOMER_ID);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO mlog$_customer (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'U', 'O', NEW.CUSTOMER_ID);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO mlog$_customer (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'D', 'O', OLD.CUSTOMER_ID);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- 4.2. Функция для логирования изменений в таблице ORDERS
CREATE OR REPLACE FUNCTION fn_log_orders()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO mlog$_orders (snaptime__, dmltype__, old_new__, id, customer_id)
        VALUES (NOW(), 'I', 'O', NEW.ORDER_ID, NEW.customer_id);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO mlog$_orders (snaptime__, dmltype__, old_new__, id, customer_id)
        VALUES (NOW(), 'U', 'O', NEW.ORDER_ID, NEW.customer_id);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO mlog$_orders (snaptime__, dmltype__, old_new__, id, customer_id)
        VALUES (NOW(), 'D', 'O', OLD.ORDER_ID, OLD.customer_id);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- 4.3. Функция для логирования изменений в таблице PRODUCT
CREATE OR REPLACE FUNCTION fn_log_product()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO mlog$_product (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'I', 'O', NEW.PRODUCT_ID);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO mlog$_product (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'U', 'O', NEW.PRODUCT_ID);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO mlog$_product (snaptime__, dmltype__, old_new__, id)
        VALUES (NOW(), 'D', 'O', OLD.PRODUCT_ID);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


--==--==-- 5. Создание TRIGGER --==--==--

-- 5.1. Триггеры для customer
CREATE TRIGGER trg_customer_insert
    AFTER INSERT ON customer
    FOR EACH ROW EXECUTE FUNCTION fn_log_customer();

CREATE TRIGGER trg_customer_update
    AFTER UPDATE ON customer
    FOR EACH ROW EXECUTE FUNCTION fn_log_customer();

CREATE TRIGGER trg_customer_delete
    AFTER DELETE ON customer
    FOR EACH ROW EXECUTE FUNCTION fn_log_customer();

-- 5.2. Триггеры для orders
CREATE TRIGGER trg_orders_insert
    AFTER INSERT ON orders
    FOR EACH ROW EXECUTE FUNCTION fn_log_orders();

CREATE TRIGGER trg_orders_update
    AFTER UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION fn_log_orders();

CREATE TRIGGER trg_orders_delete
    AFTER DELETE ON orders
    FOR EACH ROW EXECUTE FUNCTION fn_log_orders();

-- 5.3. Триггеры для product
CREATE TRIGGER trg_product_insert
    AFTER INSERT ON product
    FOR EACH ROW EXECUTE FUNCTION fn_log_product();

CREATE TRIGGER trg_product_update
    AFTER UPDATE ON product
    FOR EACH ROW EXECUTE FUNCTION fn_log_product();

CREATE TRIGGER trg_product_delete
    AFTER DELETE ON product
    FOR EACH ROW EXECUTE FUNCTION fn_log_product();
