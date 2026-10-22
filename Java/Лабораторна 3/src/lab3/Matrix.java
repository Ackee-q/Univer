package lab3;

import java.util.Arrays;
import java.util.Random;
import java.util.Scanner;

/**
 * Клас для роботи з двовимірним масивом (матрицею).
 * Реалізує всі вимоги 3-го рівня лабораторної роботи №3:
 * 1. Конструктор з розмірами масиву.
 * 2. Заповнення масиву випадковими числами.
 * 3. Заповнення масиву числами з клавіатури (перевантаження методу заповнення).
 * 4. Виведення вмісту масиву на екран.
 * 5. Перевизначення методів класу Object: equals() (поелементне порівняння) та toString() (виведення масиву).
 * 6. Глобальне сортування масиву (всі елементи сортуються та розміщуються по рядках у порядку зростання).
 */
public class Matrix {

    private final int rows;
    private final int cols;
    private final int[][] data;

    /**
     * 1. Конструктор: створює двовимірний масив розміром rows x cols,
     * який передається через параметри конструктора.
     *
     * @param rows кількість рядків (повинна бути > 0)
     * @param cols кількість стовпців (повинна бути > 0)
     */
    public Matrix(int rows, int cols) {
        if (rows <= 0 || cols <= 0) {
            throw new IllegalArgumentException(
                    "Розміри масиву повинні бути більшими за нуль! Передано: rows = " + rows + ", cols = " + cols
            );
        }
        this.rows = rows;
        this.cols = cols;
        this.data = new int[rows][cols];
    }

    /**
     * Конструктор копіювання (створює точну глибоку копію іншої матриці).
     *
     * @param other матриця для копіювання
     */
    public Matrix(Matrix other) {
        if (other == null) {
            throw new IllegalArgumentException("Неможливо скопіювати null-об'єкт!");
        }
        this.rows = other.rows;
        this.cols = other.cols;
        this.data = new int[rows][cols];
        for (int i = 0; i < rows; i++) {
            System.arraycopy(other.data[i], 0, this.data[i], 0, cols);
        }
    }

    // --- ГЕТЕРИ ТА ДОСТУП ДО ЕЛЕМЕНТІВ ---

    public int getRows() {
        return rows;
    }

    public int getCols() {
        return cols;
    }

    public int get(int row, int col) {
        checkBounds(row, col);
        return data[row][col];
    }

    public void set(int row, int col, int value) {
        checkBounds(row, col);
        data[row][col] = value;
    }

    private void checkBounds(int row, int col) {
        if (row < 0 || row >= rows || col < 0 || col >= cols) {
            throw new IndexOutOfBoundsException(
                    String.format("Індекс [%d][%d] виходить за межі матриці розміром %dx%d!", row, col, rows, cols)
            );
        }
    }

    // --- 2. ЗАПОВНЕННЯ МАСИВУ ВИПАДКОВИМИ ЧИСЛАМИ ---

    /**
     * 2. Заповнює масив випадковими числами у стандартному діапазоні [-50; 50].
     */
    public void fill() {
        fill(-50, 50);
    }

    /**
     * 2 (перевантаження). Заповнює масив випадковими числами в заданому діапазоні [min; max].
     *
     * @param min мінімальне можливе значення
     * @param max максимальне можливе значення
     */
    public void fill(int min, int max) {
        if (min > max) {
            int temp = min;
            min = max;
            max = temp;
        }
        Random random = new Random();
        int range = max - min + 1;
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                data[i][j] = random.nextInt(range) + min;
            }
        }
    }

    /**
     * Аліас для fill() для прямого виклику за змістом.
     */
    public void fillRandom() {
        fill();
    }

    /**
     * Аліас для fill(min, max) для прямого виклику за змістом.
     */
    public void fillRandom(int min, int max) {
        fill(min, max);
    }

    // --- 3. ЗАПОВНЕННЯ МАСИВУ ЧИСЛАМИ З КЛАВІАТУРИ (ПЕРЕВАНТАЖУЄ МЕТОД 2) ---

    /**
     * 3. Заповнює масив числами з клавіатури через Scanner.
     * Цей метод ПЕРЕВАНТАЖУЄ метод fill (той самий ідентифікатор, але інші параметри).
     *
     * @param scanner екземпляр Scanner для зчитування введених даних
     */
    public void fill(Scanner scanner) {
        fill(scanner, true);
    }

    /**
     * 3 (перевантаження з можливістю увімкнення/вимкнення підказок).
     * Заповнює масив числами, зчитуючи їх через Scanner.
     *
     * @param scanner екземпляр Scanner
     * @param showPrompt чи виводити підказки користувачеві для кожного елемента
     */
    public void fill(Scanner scanner, boolean showPrompt) {
        if (scanner == null) {
            throw new IllegalArgumentException("Scanner не може бути null!");
        }

        if (showPrompt) {
            System.out.printf("Введіть %d елементів для матриці розміром %dx%d:%n", rows * cols, rows, cols);
        }

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                if (showPrompt) {
                    System.out.printf("Елемент [%d][%d]: ", i, j);
                }
                while (!scanner.hasNextInt()) {
                    System.out.println("Помилка: введіть ціле число!");
                    if (showPrompt) {
                        System.out.printf("Елемент [%d][%d]: ", i, j);
                    }
                    scanner.next(); // пропустити некоректний ввід
                }
                data[i][j] = scanner.nextInt();
            }
        }
    }

    /**
     * Аліас для fill(scanner) для зручності.
     */
    public void fillFromKeyboard(Scanner scanner) {
        fill(scanner);
    }

    // --- 4. ВИВЕДЕННЯ ВМІСТУ МАСИВУ НА ЕКРАН ---

    /**
     * 4. Виводить вміст масиву на екран у вигляді акуратно вирівняної таблиці.
     */
    public void print() {
        System.out.print(this.toString());
    }

    /**
     * 4 (перевантаження). Виводить вміст масиву з інформаційним заголовком.
     *
     * @param title заголовок перед виведенням матриці
     */
    public void print(String title) {
        if (title != null && !title.isEmpty()) {
            System.out.println(title);
        }
        print();
    }

    // --- 5. МЕТОДИ КЛАСУ OBJECT: equals() ТА toString() ---

    /**
     * 5. Перевизначення методу equals() класу Object.
     * Виконує повне поелементне порівняння двох масивів (матриць).
     *
     * @param obj об'єкт для порівняння
     * @return true, якщо об'єкти мають однаковий тип, однакові розміри та абсолютно однакові значення елементів
     */
    @Override
    public boolean equals(Object obj) {
        // 1. Перевірка на посилання на той самий об'єкт у пам'яті
        if (this == obj) {
            return true;
        }

        // 2. Перевірка на null та відповідність класів
        if (obj == null || getClass() != obj.getClass()) {
            return false;
        }

        // 3. Приведення типу до Matrix
        Matrix other = (Matrix) obj;

        // 4. Перевірка розмірностей
        if (this.rows != other.rows || this.cols != other.cols) {
            return false;
        }

        // 5. Поелементне порівняння
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                if (this.data[i][j] != other.data[i][j]) {
                    return false;
                }
            }
        }

        return true;
    }

    /**
     * Перевантаження equals спеціально для об'єктів типу Matrix (без необхідності приведення типів).
     *
     * @param other інша матриця
     * @return true, якщо розміри та всі елементи збігаються
     */
    public boolean equals(Matrix other) {
        return this.equals((Object) other);
    }

    /**
     * Перевизначення методу hashCode().
     * Згідно з контрактом Java, якщо два об'єкти рівні за equals(), вони ПОВИННІ мати однаковий hashCode().
     *
     * @return хеш-код об'єкта Matrix
     */
    @Override
    public int hashCode() {
        int result = Arrays.deepHashCode(data);
        result = 31 * result + rows;
        result = 31 * result + cols;
        return result;
    }

    /**
     * 5. Перевизначення методу toString() класу Object.
     * Форматує двовимірний масив у гарний текстовий вигляд з автоматичним вирівнюванням ширини стовпців.
     *
     * @return рядкове представлення масиву
     */
    @Override
    public String toString() {
        // 1. Знаходимо максимальну довжину числа для гарного вирівнювання стовпців
        int maxLen = 1;
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                int len = String.valueOf(data[i][j]).length();
                if (len > maxLen) {
                    maxLen = len;
                }
            }
        }

        // 2. Будуємо текстове представлення
        String formatSpec = "%" + (maxLen + 2) + "d";
        StringBuilder sb = new StringBuilder();
        sb.append(String.format("Матриця [%d x %d]:%n", rows, cols));

        for (int i = 0; i < rows; i++) {
            sb.append("  [");
            for (int j = 0; j < cols; j++) {
                sb.append(String.format(formatSpec, data[i][j]));
            }
            sb.append("  ]\n");
        }
        return sb.toString();
    }

    // --- 6. ВИКОНУЄ СОРТУВАННЯ МАСИВУ (ГЛОБАЛЬНЕ СОРТУВАННЯ ВСІХ ЧИСЕЛ) ---

    /**
     * 6. Виконує сортування масиву: враховуються УСІ числа, відсортовані елементи
     * розміщуються по рядках у порядку зростання (зліва направо, зверху вниз).
     *
     * Реалізовано через розгортання двовимірного масиву в одновимірний,
     * сортування та повернення елементів у вихідну структуру.
     */
    public void sort() {
        int totalElements = rows * cols;
        int[] flat = new int[totalElements];

        // 1. Розгортаємо 2D масив в 1D
        int k = 0;
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                flat[k++] = data[i][j];
            }
        }

        // 2. Сортуємо всі елементи (використовуємо кастомний алгоритм Quicksort або Arrays.sort)
        quickSort(flat, 0, flat.length - 1);

        // 3. Розміщуємо відсортовані елементи назад по рядках у порядку зростання
        k = 0;
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                data[i][j] = flat[k++];
            }
        }
    }

    /**
     * Класична реалізація швидкого сортування (QuickSort) для одновимірного масиву.
     *
     * @param arr  масив для сортування
     * @param low  початковий індекс
     * @param high кінцевий індекс
     */
    private static void quickSort(int[] arr, int low, int high) {
        if (low < high) {
            int pi = partition(arr, low, high);
            quickSort(arr, low, pi - 1);
            quickSort(arr, pi + 1, high);
        }
    }

    private static int partition(int[] arr, int low, int high) {
        int pivot = arr[high];
        int i = low - 1;
        for (int j = low; j < high; j++) {
            if (arr[j] <= pivot) {
                i++;
                int temp = arr[i];
                arr[i] = arr[j];
                arr[j] = temp;
            }
        }
        int temp = arr[i + 1];
        arr[i + 1] = arr[high];
        arr[high] = temp;
        return i + 1;
    }
}
