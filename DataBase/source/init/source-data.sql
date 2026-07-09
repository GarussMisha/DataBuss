-- Начальные данные для customer
INSERT INTO customer (name, phone, email) VALUES
    ('Иванов Иван', '+7-900-123-4567', 'ivanov@example.com'),
    ('Петров Пётр', '+7-900-765-4321', 'petrov@example.com'),
    ('Сидоров Алексей', '+7-900-111-2233', 'sidorov@example.com');

-- Начальные данные для product
INSERT INTO product (name, price, remains) VALUES
    ('Ноутбук', 50000.00, 10),
    ('Клавиатура', 5000.00, 50),
    ('Монитор', 25000.00, 25);

-- Начальные данные для orders
INSERT INTO orders (customer_id, amount, status) VALUES
    (1, 50000.00, 'completed'),
    (2, 30000.00, 'pending');
