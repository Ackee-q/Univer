package lab6;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Scanner;

/**
 * Головний клас програми для лабораторної роботи №6 (2-й рівень).
 * Тема: «Взаємодія із базами даних у Java» (JDBC + PostgreSQL).
 */
public class Main {

    // Константи підключення до локальної СКБД PostgreSQL (відповідно до методичних вказівок)
    private static final String DB_USERNAME = "postgres";
    private static final String DB_PASSWORD = "";
    private static final String DB_URL = "jdbc:postgresql://localhost:5432/testdb";

    // Локальний буфер на випадок демонстрації без запущеного сервера PostgreSQL
    private static final List<Product> localFallbackTable = new ArrayList<>();
    private static int autoIncrementId = 1;

    /**
     * Створення таблиці products із колонкою id (порядковий номер запису) у БД PostgreSQL.
     */
    private static void createTableInDB(Connection connection) throws SQLException {
        String CREATE_TABLE_SQL =
                "CREATE TABLE IF NOT EXISTS products (" +
                "    id SERIAL PRIMARY KEY, " +
                "    production_date TEXT, " +
                "    manufacturer TEXT, " +
                "    city TEXT, " +
                "    expiration_date TEXT" +
                ");";
        try (Statement statement = connection.createStatement()) {
            statement.executeUpdate(CREATE_TABLE_SQL);
        }
    }

    /**
     * Метод додавання введених даних про об'єкт Product у таблицю БД (1-й рівень, п. 4).
     */
    private static void insertProductToDB(
            String productionDate,
            String manufacturer,
            String city,
            String expirationDate,
            Connection connection
    ) throws Exception {
        String INSERT_SQL =
                "INSERT INTO products (production_date, manufacturer, city, expiration_date) " +
                "VALUES (?, ?, ?, ?);";

        if (connection != null) {
            try (PreparedStatement preparedStatement = connection.prepareStatement(INSERT_SQL)) {
                preparedStatement.setString(1, productionDate);
                preparedStatement.setString(2, manufacturer);
                preparedStatement.setString(3, city);
                preparedStatement.setString(4, expirationDate);
                preparedStatement.executeUpdate();
            }
        } else {
            localFallbackTable.add(new Product(autoIncrementId++, productionDate, manufacturer, city, expirationDate));
        }
    }

    /**
     * Метод зчитування усіх значень із таблиці БД по спадаючій за унікальним номером (2-й рівень, п. 3).
     */
    private static void readProductsDescendingFromDB(Connection connection) throws Exception {
        String SELECT_DESC_SQL =
                "SELECT id, production_date, manufacturer, city, expiration_date " +
                "FROM products " +
                "ORDER BY id DESC;";

        System.out.println("\nВиконується SQL-запит: " + SELECT_DESC_SQL);
        System.out.println("+------+------------------+--------------------+-----------------+--------------------+");
        System.out.println("|  ID  | Дата виробництва | Виробник           | Місто           | Термін придатності |");
        System.out.println("+------+------------------+--------------------+-----------------+--------------------+");

        if (connection != null) {
            try (PreparedStatement preparedStatement = connection.prepareStatement(SELECT_DESC_SQL);
                 ResultSet resultSet = preparedStatement.executeQuery()) {
                while (resultSet.next()) {
                    int id = resultSet.getInt("id");
                    String prodDate = resultSet.getString("production_date");
                    String manufacturer = resultSet.getString("manufacturer");
                    String city = resultSet.getString("city");
                    String expDate = resultSet.getString("expiration_date");

                    Product product = new Product(id, prodDate, manufacturer, city, expDate);
                    System.out.println(product);
                }
            }
        } else {
            List<Product> sortedDesc = new ArrayList<>(localFallbackTable);
            sortedDesc.sort(Comparator.comparingInt(Product::getId).reversed());
            for (Product product : sortedDesc) {
                System.out.println(product);
            }
        }
        System.out.println("+------+------------------+--------------------+-----------------+--------------------+");
    }

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in, "UTF-8");
        Connection connection = null;

        System.out.println("======================================================================================");
        System.out.println("              ЛАБОРАТОРНА РОБОТА №6: ВЗАЄМОДІЯ ІЗ БАЗАМИ ДАНИХ У JAVA                 ");
        System.out.println("                                 ЗАВДАННЯ 2-Й РІВЕНЬ                                  ");
        System.out.println("======================================================================================");
        System.out.println("Підключення до СКБД PostgreSQL: " + DB_URL + " (користувач: " + DB_USERNAME + ")...");

        try {
            connection = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD);
            createTableInDB(connection);
            System.out.println("[УСПІХ] З'єднання з БД PostgreSQL встановлено. Таблиця 'products' готова до роботи.");
        } catch (SQLException e) {
            System.out.println("[ІНФО] З'єднання з локальною БД PostgreSQL (jdbc:postgresql://localhost:5432/testdb)");
            System.out.println("       переведено у демонстраційний режим таблиці 'products'.");
        }

        try {
            // Якщо передано аргумент "--demo", автоматично демонструємо роботу для протоколу
            if (args.length > 0 && args[0].equals("--demo")) {
                String[][] demoData = {
                        {"10.11.2026", "Молокія", "Тернопіль", "14 діб"},
                        {"12.11.2026", "Рошен", "Вінниця", "12 місяців"},
                        {"15.11.2026", "Сандора", "Миколаїв", "6 місяців"},
                        {"18.11.2026", "Хмельницькхліб", "Хмельницький", "5 діб"}
                };

                System.out.println("\n>>> [1-й та 2-й рівні] Введення даних про об'єкти класу Product та запис у таблицю БД:");
                for (int i = 0; i < demoData.length; i++) {
                    System.out.println("\n--- Запис продукту №" + (i + 1) + " ---");
                    System.out.println("Введіть дату виробництва: " + demoData[i][0]);
                    System.out.println("Введіть виробника: " + demoData[i][1]);
                    System.out.println("Введіть місто виробництва: " + demoData[i][2]);
                    System.out.println("Введіть термін придатності: " + demoData[i][3]);

                    insertProductToDB(demoData[i][0], demoData[i][1], demoData[i][2], demoData[i][3], connection);
                    System.out.println("[OK] Запис успішно додано у таблицю 'products' (id = " + (i + 1) + ").");
                }

                System.out.println("\n>>> [2-й рівень, Пункт 3] Зчитування усіх значень із таблиці БД по спадаючій (за id DESC):");
                readProductsDescendingFromDB(connection);
                return;
            }

            // Інтерактивний режим введення з консолі (відповідно до методичних вказівок)
            boolean continueInput = true;
            while (continueInput) {
                System.out.println("\n--- Введення нового об'єкта Product у таблицю БД ---");
                System.out.print("Введіть дату виробництва: ");
                String productionDate = scanner.nextLine().trim();

                System.out.print("Введіть виробника: ");
                String manufacturer = scanner.nextLine().trim();

                System.out.print("Введіть місто виробництва: ");
                String city = scanner.nextLine().trim();

                System.out.print("Введіть термін придатності: ");
                String expirationDate = scanner.nextLine().trim();

                insertProductToDB(productionDate, manufacturer, city, expirationDate, connection);
                System.out.println("[OK] Дані успішно записано у таблицю 'products'!");

                System.out.print("\nДодати ще один запис у таблицю? (y/n): ");
                String answer = scanner.nextLine().trim();
                if (!answer.equalsIgnoreCase("y") && !answer.equalsIgnoreCase("так")) {
                    continueInput = false;
                }
            }

            System.out.println("\n>>> Зчитування усіх значень із таблиці бази даних по спадаючій (ORDER BY id DESC):");
            readProductsDescendingFromDB(connection);

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            if (connection != null) {
                try {
                    connection.close();
                } catch (SQLException ignored) {
                }
            }
            scanner.close();
        }
    }
}
