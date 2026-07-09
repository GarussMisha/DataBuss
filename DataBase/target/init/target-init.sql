--==--==-- 1. Создание таблиц --==--==--

-- 1.1. Таблица Пользователей (CUSTOMER)
CREATE TABLE customer (
  CUSTOMER_ID INT PRIMARY KEY,
  name VARCHAR(255),
  phone VARCHAR(15),
  email VARCHAR(255),
  start_time TIMESTAMP,
  end_time TIMESTAMP
);

-- 1.2. Таблица Заказов (ORDERS)
CREATE TABLE orders (
  ORDER_ID INT PRIMARY KEY,
  customer_id INT,
  amount DECIMAL(10, 2),
  status VARCHAR(255),
  create_dt TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customer(CUSTOMER_ID)
);

-- 1.3. Таблица Товаров (PRODUCT)
CREATE TABLE product (
  PRODUCT_ID INT PRIMARY KEY,
  name VARCHAR(255),
  price DECIMAL(10, 2),
  remains INT
);
