package lab3;

import java.util.Scanner;

/**
 * Головний клас програми для демонстрації виконання завдань 3-го рівня
 * Лабораторної роботи №3 з дисципліни "Кросплатформене програмування".
 *
 * Демонструє:
 * 1. Створення двовимірного масиву через конструктор з параметрами.
 * 2. Заповнення масиву випадковими числами.
 * 3. Заповнення масиву числами з клавіатури (перевантажений метод).
 * 4. Виведення вмісту масиву на екран.
 * 5. Роботу методів equals() та toString().
 * 6. Глобальне сортування масиву за зростанням.
 */
public class Main {

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.println("======================================================================");
        System.out.println("       ЛАБОРАТОРНА РОБОТА №3: КРОСПЛАТФОРМЕНЕ ПРОГРАМУВАННЯ           ");
        System.out.println("                  ТЕМА: РОБОТА З МАСИВАМИ В JAVA                      ");
        System.out.println("                        ЗАВДАННЯ 3-Й РІВЕНЬ                           ");
        System.out.println("======================================================================\n");

        boolean running = true;
        while (running) {
            System.out.println("Оберіть режим роботи програми:");
            System.out.println("1. Автоматична комплексна демонстрація всіх пунктів 3-го рівня");
            System.out.println("2. Інтерактивний тест (введення розмірів та елементів вручну з клавіатури)");
            System.out.println("0. Вихід з програми");
            System.out.print("Ваш вибір: ");

            String choice = scanner.hasNext() ? scanner.next() : "0";

            switch (choice) {
                case "1":
                    runDemonstration();
                    break;
                case "2":
                    runInteractiveMode(scanner);
                    break;
                case "0":
                    running = false;
                    System.out.println("\nРоботу програми завершено. Успіхів у навчанні!");
                    break;
                default:
                    System.out.println("Некоректний вибір. Спробуйте ще раз.\n");
            }

            if (running) {
                System.out.println("\n----------------------------------------------------------------------\n");
            }
        }

        scanner.close();
    }

    /**
     * Повна автоматична демонстрація всіх пунктів завдання 3-го рівня.
     */
    private static void runDemonstration() {
        System.out.println("\n======================================================================");
        System.out.println("             АВТОМАТИЧНА ДЕМОНСТРАЦІЯ ВИМОГ 3-ГО РІВНЯ                ");
        System.out.println("======================================================================\n");

        // -------------------------------------------------------------
        // ПУНКТ 1: Створення двовимірного масиву через конструктор
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 1] Створення масивів через конструктор з параметрами:");
        int rows = 3;
        int cols = 4;
        System.out.printf("Створюємо матрицю A розміром %d x %d...%n", rows, cols);
        Matrix matrixA = new Matrix(rows, cols);
        System.out.printf("Створено: rows = %d, cols = %d%n%n", matrixA.getRows(), matrixA.getCols());

        // -------------------------------------------------------------
        // ПУНКТ 2: Заповнення масиву випадковими числами
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 2] Заповнення матриці A випадковими числами:");
        System.out.println("Викликаємо метод: matrixA.fill(-30, 70);");
        matrixA.fill(-30, 70);
        System.out.println("Масив заповнено успішно!\n");

        // -------------------------------------------------------------
        // ПУНКТ 4: Виведення вмісту масиву на екран
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 4] Виведення вмісту матриці A на екран (метод print()):");
        matrixA.print("Вміст матриці A (початковий):");
        System.out.println();

        // -------------------------------------------------------------
        // ПУНКТ 3: Заповнення масиву з клавіатури (перевантажений метод)
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 3] Заповнення масиву числами через перевантажений метод fill(Scanner):");
        System.out.println("Створюємо тестову матрицю B розміром 2 x 3:");
        Matrix matrixB = new Matrix(2, 3);

        // Для демонстрації перевантаженого методу використаємо фіксований потік Scanner
        String testInput = "15 -4 8 42 0 -19";
        System.out.println("Зчитуємо дані для матриці B: \"" + testInput + "\"");
        Scanner demoScanner = new Scanner(testInput);
        matrixB.fill(demoScanner, false);

        matrixB.print("Вміст матриці B (заповнено через перевантажений метод fill(Scanner)):");
        System.out.println();

        // -------------------------------------------------------------
        // ПУНКТ 5: Перевірка методів Object: equals() та toString()
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 5] Перевірка методів Object: equals() та toString():");

        // Тест toString()
        System.out.println("1. Перевірка toString():");
        String strRepr = matrixB.toString();
        System.out.println("Результат matrixB.toString():");
        System.out.print(strRepr);

        // Тест equals()
        System.out.println("2. Перевірка equals() (поелементне порівняння):");
        Matrix matrixCopy = new Matrix(matrixB); // точна копія матриці B
        Matrix matrixDifferent = new Matrix(2, 3);
        matrixDifferent.fill(1, 10);

        System.out.printf("Порівняння matrixB.equals(matrixCopy) [однакові елементи]: %b%n", matrixB.equals(matrixCopy));
        System.out.printf("Порівняння matrixB.equals(matrixDifferent) [різні елементи]: %b%n", matrixB.equals(matrixDifferent));
        System.out.printf("Порівняння matrixB.equals(matrixA) [різні розміри]: %b%n", matrixB.equals(matrixA));
        System.out.printf("Порівняння matrixB.equals(null): %b%n", matrixB.equals((Object) null));
        System.out.printf("Хеш-коди однакових об'єктів (hashCode): matrixB = %d, copy = %d (збігаються: %b)%n%n",
                matrixB.hashCode(), matrixCopy.hashCode(), matrixB.hashCode() == matrixCopy.hashCode());

        // -------------------------------------------------------------
        // ПУНКТ 6: Глобальне сортування масиву
        // -------------------------------------------------------------
        System.out.println(">>> [ПУНКТ 6] Виконання глобального сортування масиву за зростанням:");
        System.out.println("Усі елементи масиву сортуються та розміщуються по рядках (зліва направо, зверху вниз).");

        System.out.println("\n--- Тест сортування на матриці B ---");
        matrixB.print("Матриця B ДО сортування:");
        matrixB.sort();
        matrixB.print("Матриця B ПІСЛЯ сортування (matrixB.sort()):");

        System.out.println("\n--- Тест сортування на матриці A (3 x 4) ---");
        matrixA.print("Матриця A ДО сортування:");
        matrixA.sort();
        matrixA.print("Матриця A ПІСЛЯ сортування (matrixA.sort()):");

        System.out.println("Всі вимоги 3-го рівня успішно виконано та продемонстровано!");
    }

    /**
     * Інтерактивний режим для тестування користувачем з довільними даними.
     */
    private static void runInteractiveMode(Scanner scanner) {
        System.out.println("\n======================================================================");
        System.out.println("                       ІНТЕРАКТИВНИЙ РЕЖИМ                            ");
        System.out.println("======================================================================\n");

        int rows = readPositiveInt(scanner, "Введіть кількість рядків матриці: ");
        int cols = readPositiveInt(scanner, "Введіть кількість стовпців матриці: ");

        Matrix matrix = new Matrix(rows, cols);
        System.out.printf("%nМатрицю розміром %d x %d успішно створено!%n%n", rows, cols);

        System.out.println("Оберіть спосіб заповнення матриці:");
        System.out.println("1. Випадковими числами (fill(min, max))");
        System.out.println("2. Вручну з клавіатури (перевантажений метод fill(scanner))");
        System.out.print("Ваш вибір: ");

        int fillChoice = readInt(scanner, "");
        if (fillChoice == 2) {
            // Пункт 3: заповнення з клавіатури
            matrix.fill(scanner, true);
        } else {
            // Пункт 2: заповнення випадковими числами
            int min = readInt(scanner, "Введіть мінімальне значення діапазону (min): ");
            int max = readInt(scanner, "Введіть максимальне значення діапазону (max): ");
            matrix.fill(min, max);
        }

        System.out.println("\n--- Результат заповнення (Пункти 4 та 5: print / toString) ---");
        matrix.print("Поточна матриця:");

        System.out.print("\nБажаєте виконати глобальне сортування за зростанням (Пункт 6)? (1 - так, 0 - ні): ");
        int sortChoice = readInt(scanner, "");
        if (sortChoice == 1) {
            matrix.sort();
            System.out.println("\n--- Результат після сортування ---");
            matrix.print("Відсортована матриця (по рядках за зростанням):");
        }
    }

    private static int readPositiveInt(Scanner scanner, String prompt) {
        int val;
        while (true) {
            val = readInt(scanner, prompt);
            if (val > 0) {
                return val;
            }
            System.out.println("Помилка: число повинно бути строго більшим за 0!");
        }
    }

    private static int readInt(Scanner scanner, String prompt) {
        if (prompt != null && !prompt.isEmpty()) {
            System.out.print(prompt);
        }
        while (!scanner.hasNextInt()) {
            System.out.println("Помилка: необхідно ввести ціле число!");
            if (prompt != null && !prompt.isEmpty()) {
                System.out.print(prompt);
            }
            scanner.next();
        }
        return scanner.nextInt();
    }
}
