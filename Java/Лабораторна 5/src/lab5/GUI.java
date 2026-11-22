package lab5;

import java.awt.*;
import java.awt.event.*;
import java.util.ArrayList;
import javax.swing.*;

/**
 * Клас GUI відповідає за побудову графічного інтерфейсу користувача (Java Swing).
 * Реалізує вимоги 1-го та 2-го рівнів лабораторної роботи №5.
 */
public class GUI extends JFrame {

    // Колекція для збереження створених об'єктів Product (Завдання 2-го рівня, п. 2)
    private final ArrayList<Product> productCollection = new ArrayList<>();

    // Підписи до полів введення
    private final JLabel labelProductionDate = new JLabel(" Дата виробництва:");
    private final JLabel labelManufacturer = new JLabel(" Виробник:");
    private final JLabel labelCity = new JLabel(" Місто виробництва:");
    private final JLabel labelExpirationDate = new JLabel(" Термін придатності:");

    // 4 текстових поля JTextField для введення інформації (Завдання 1-го рівня, п. 2)
    private final JTextField inputProductionDate = new JTextField("", 15);
    private final JTextField inputManufacturer = new JTextField("", 15);
    private final JTextField inputCity = new JTextField("", 15);
    private final JTextField inputExpirationDate = new JTextField("", 15);

    // Кнопка для створення об'єкта та додавання його в колекцію (Завдання 1-го рівня, п. 3)
    private final JButton buttonAdd = new JButton("Створити об'єкт");

    // JLabel із початковим значенням 0 (Завдання 1-го рівня, п. 4 та 2-го рівня, п. 3)
    private final JLabel labelCountTitle = new JLabel(" Кількість об'єктів у колекції:");
    private final JLabel labelCountValue = new JLabel("0");

    // Додаткове поле JTextArea для наочного відображення створених об'єктів колекції
    private final JTextArea textAreaLog = new JTextArea(6, 30);

    /**
     * Конструктор форми GUI.
     * Визначає стартову позицію, розмір вікна та розміщення графічних елементів.
     */
    public GUI() {
        super("Лабораторна робота №5 (2-й рівень) - Продукти");
        this.setBounds(400, 250, 520, 420);
        this.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        Container container = this.getContentPane();
        container.setLayout(new BorderLayout(10, 10));

        // Верхня панель із полями вводу, кнопкою та лічильником JLabel (GridLayout)
        JPanel formPanel = new JPanel(new GridLayout(6, 2, 8, 8));
        formPanel.setBorder(BorderFactory.createEmptyBorder(10, 10, 5, 10));

        // Додавання елементів на форму
        formPanel.add(labelProductionDate);
        formPanel.add(inputProductionDate);

        formPanel.add(labelManufacturer);
        formPanel.add(inputManufacturer);

        formPanel.add(labelCity);
        formPanel.add(inputCity);

        formPanel.add(labelExpirationDate);
        formPanel.add(inputExpirationDate);

        formPanel.add(labelCountTitle);
        labelCountValue.setFont(new Font("SansSerif", Font.BOLD, 14));
        formPanel.add(labelCountValue);

        formPanel.add(new JLabel(" Дія:"));
        formPanel.add(buttonAdd);

        container.add(formPanel, BorderLayout.NORTH);

        // Нижня частина форми зі списком доданих у колекцію об'єктів
        textAreaLog.setEditable(false);
        textAreaLog.setLineWrap(true);
        textAreaLog.setWrapStyleWord(true);
        JScrollPane scrollPane = new JScrollPane(textAreaLog);
        scrollPane.setBorder(BorderFactory.createTitledBorder("Вміст колекції ArrayList<Product>:"));
        container.add(scrollPane, BorderLayout.CENTER);

        // Реєстрація слухача подій натискання на кнопку
        buttonAdd.addActionListener(new ButtonEventListener());
    }

    /**
     * Внутрішній клас обробника подій кнопки.
     * Зчитує дані з JTextField, формує новий об'єкт через конструктор,
     * додає його у колекцію та оновлює значення JLabel відповідно до довжини колекції.
     */
    class ButtonEventListener implements ActionListener {
        @Override
        public void actionPerformed(ActionEvent e) {
            // 1. Зчитуємо введені дані з 4-х JTextField
            String prodDate = inputProductionDate.getText().trim();
            String manufacturer = inputManufacturer.getText().trim();
            String city = inputCity.getText().trim();
            String expDate = inputExpirationDate.getText().trim();

            // Перевірка, щоб поля не були порожніми (за замовчуванням підставляємо значення, якщо не введено)
            if (prodDate.isEmpty() && manufacturer.isEmpty() && city.isEmpty() && expDate.isEmpty()) {
                JOptionPane.showMessageDialog(
                        GUI.this,
                        "Будь ласка, заповніть хоча б одне поле для створення об'єкта Product!",
                        "Попередження",
                        JOptionPane.WARNING_MESSAGE
                );
                return;
            }

            // 2. За допомогою конструктора формуємо новий об'єкт класу Product (1-й рівень, п. 3)
            Product newProduct = new Product(prodDate, manufacturer, city, expDate);

            // 3. Додаємо створений об'єкт у колекцію ArrayList<Product> (2-й рівень, п. 2)
            productCollection.add(newProduct);

            // 4. Оновлюємо значення JLabel так, щоб воно відповідало довжині створеної колекції (2-й рівень, п. 3)
            int collectionSize = productCollection.size();
            labelCountValue.setText(String.valueOf(collectionSize));

            // 5. Відображаємо оновлений вміст колекції у JTextArea та в консолі
            textAreaLog.append(collectionSize + ". " + newProduct.toString() + "\n");
            System.out.println("Додано об'єкт №" + collectionSize + ": " + newProduct);

            // Очищуємо поля вводу для зручності введення наступного об'єкта
            inputProductionDate.setText("");
            inputManufacturer.setText("");
            inputCity.setText("");
            inputExpirationDate.setText("");
            inputProductionDate.requestFocus();
        }
    }
}
