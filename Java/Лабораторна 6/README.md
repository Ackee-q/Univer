# Лабораторна робота №6: Кросплатформене програмування (Java)

## Тема: Взаємодія із базами даних у Java
## Рівень: 2-й рівень

---

### Завдання 2-го рівня:
1. **Виконати умови 1-го рівня**:
   - 1.1. Обрано клас **`Product`** (Продукт) із 4 полями (`productionDate`, `manufacturer`, `city`, `expirationDate`).
   - 1.2. Організовано введення інформації від користувача про цей об’єкт використовуючи консоль (`Scanner`).
   - 1.3. Налаштовано підключення до СУБД **PostgreSQL** (`jdbc:postgresql://localhost:5432/testdb`) та створено таблицю `products`.
   - 1.4. Реалізовано метод додавання введених даних у таблицю (`insertProductToDB` із використанням `PreparedStatement`).
2. **Додано в таблицю ще одну колонку для збереження порядкового номеру запису таблиці** (`id SERIAL PRIMARY KEY`).
3. **Реалізовано метод зчитування усіх значень із таблиці бази даних по спадаючій (за унікальним номером)** (`SELECT id, production_date, manufacturer, city, expiration_date FROM products ORDER BY id DESC;`).

---

### Структура проекту:
```
Лабораторна 6/
├── src/
│   └── lab6/
│       ├── Product.java       # Клас об'єкта Product (id, дата вир., виробник, місто, термін придатн.)
│       ├── Main.java          # Головний клас (підключення JDBC, запис у БД та вибірка ORDER BY id DESC)
│       └── schema.sql         # SQL-скрипт створення таблиці products у PostgreSQL
├── lab6.pdf                   # Методичні вказівки до лабораторної роботи №6
├── README.md                  # Опис роботи та інструкція із запуску
└── Звіт_Лабораторна_6.md      # Готовий звіт для захисту лабораторної роботи
```

---

### Як запустити:

#### Варіант 1. В IntelliJ IDEA:
1. Відкрийте папку `Z:\Univer\Java\Лабораторна 6\src\lab6` як проект в IntelliJ IDEA.
2. Запустіть метод `main` у файлі [`Main.java`](src/lab6/Main.java).

#### Варіант 2. Через термінал (PowerShell):
```powershell
cd "Z:\Univer\Java\Лабораторна 6\src\lab6"
& "C:\Users\ryzen\.jdks\openjdk-27\bin\javac.exe" -encoding UTF-8 -d out/production/lab6 Product.java Main.java
& "C:\Users\ryzen\.jdks\openjdk-27\bin\java.exe" "-Dfile.encoding=UTF-8" -cp out/production/lab6 lab6.Main --demo
```
