-- SQL-скрипт створення таблиці products у СУБД PostgreSQL (Лабораторна робота №6, 2-й рівень)
-- Колонка id зберігає унікальний порядковий номер запису таблиці (2-й рівень, п. 2)

CREATE TABLE IF NOT EXISTS products (
    id              SERIAL PRIMARY KEY,
    production_date TEXT,
    manufacturer    TEXT,
    city            TEXT,
    expiration_date TEXT
);

-- Приклад вибірки усіх записів по спадаючій за унікальним номером (2-й рівень, п. 3):
-- SELECT id, production_date, manufacturer, city, expiration_date FROM products ORDER BY id DESC;
