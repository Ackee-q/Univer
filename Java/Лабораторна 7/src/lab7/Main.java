package lab7;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStreamWriter;
import java.io.Writer;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/**
 * Головний клас лабораторної роботи №7 (2-й рівень / Середній рівень).
 * Тема: «Багатопотокові додатки».
 */
public class Main {

    public static void main(String[] args) {
        System.out.println("======================================================================================");
        System.out.println("                 ЛАБОРАТОРНА РОБОТА №7: БАГАТОПОТОКОВІ ДОДАТКИ В JAVA                 ");
        System.out.println("                           ЗАВДАННЯ 2-Й РІВЕНЬ (СЕРЕДНІЙ)                             ");
        System.out.println("======================================================================================");

        try {
            File baseDir;
            List<File> textFilesForTask1;

            if (args.length > 0 && !args[0].startsWith("--")) {
                baseDir = new File(args[0]);
                textFilesForTask1 = new ArrayList<>();
                for (int i = 1; i < args.length; i++) {
                    File f = new File(args[i]);
                    if (f.exists() && f.isFile()) {
                        textFilesForTask1.add(f);
                    }
                }
                if (textFilesForTask1.isEmpty() && baseDir.isDirectory()) {
                    File[] files = baseDir.listFiles((d, name) -> name.endsWith(".txt"));
                    if (files != null) {
                        for (File f : files) {
                            textFilesForTask1.add(f);
                        }
                    }
                }
            } else {
                baseDir = prepareDemoDirectoryTree();
                textFilesForTask1 = collectDemoTextFiles(new File(baseDir, "texts"));
            }

            // ---------------------------------------------------------------------------------
            // ЗАДАЧА 1 (Середній рівень): Виведення парних слів зі списку файлів (<= 10 потоків)
            // ---------------------------------------------------------------------------------
            System.out.println("\n>>> [Задача 1, Середній рівень] Парні слова зі списку 12 файлів (ліміт <= 10 потоків):");
            EvenWordsExtractor extractor = new EvenWordsExtractor();
            extractor.processFiles(textFilesForTask1);
            System.out.printf("[ПІДСУМОК ЗАДАЧІ 1] Оброблено файлів: %d | Пікова кількість одночасних потоків: %d (ліміт: %d)%n",
                    textFilesForTask1.size(), extractor.getPeakActiveCount(), EvenWordsExtractor.MAX_CONCURRENT_THREADS);

            // ---------------------------------------------------------------------------------
            // ЗАДАЧА 2 (Середній рівень): Багатопотоковий пошук файлів у директоріях із пулом потоків
            // ---------------------------------------------------------------------------------
            System.out.println("\n>>> [Задача 2, Середній рівень] Рекурсивний пошук файлів із активацією та сном потоків:");
            System.out.println("Вхідна директорія: " + baseDir.getAbsolutePath());

            DirectorySearchPool searchPool = new DirectorySearchPool();
            List<File> allFoundFiles = searchPool.searchAllFiles(baseDir);

            System.out.println("\n[ПІДСУМОК ЗАДАЧІ 2] Пошук успішно завершено:");
            System.out.println("  - Знайдено файлів у дереві директорій : " + allFoundFiles.size());
            System.out.println("  - Створено робочих потоків у пулі     : " + searchPool.getTotalCreatedThreads());
            System.out.print("  - Розподіл директорій між потоками    : ");
            List<SearchWorkerThread> workers = searchPool.getAllWorkers();
            for (int i = 0; i < workers.size(); i++) {
                SearchWorkerThread w = workers.get(i);
                System.out.printf("%s=%d дир.%s", w.getName(), w.getProcessedDirectoriesCount(),
                        (i < workers.size() - 1) ? ", " : "\n");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Формує демонстраційне дерево директорій і текстових файлів для перевірки багатопоточності.
     */
    private static File prepareDemoDirectoryTree() throws IOException {
        File root = new File("sample_data");
        File textsDir = new File(root, "texts");
        File docsDir = new File(root, "docs");
        File reportsDir = new File(docsDir, "reports");
        File archiveDir = new File(docsDir, "archive");
        File logsDir = new File(root, "logs");
        File logs2026Dir = new File(logsDir, "2026");

        textsDir.mkdirs();
        reportsDir.mkdirs();
        archiveDir.mkdirs();
        logs2026Dir.mkdirs();

        String[] sampleSentences = {
                "Багатопоточність дозволяє виконувати декілька задач одночасно",
                "Клас Thread запускає новий потік виконання",
                "Інтерфейс Runnable визначає єдиний метод run",
                "Ключове слово synchronized захищає спільний ресурс",
                "Метод wait переводить потік у режим очікування",
                "Виклик notify пробуджує призупинений робочий потік",
                "Семафор обмежує максимальну кількість активних потоків",
                "Потік демон працює у фоновому режимі додатку",
                "Метод join очікує повного завершення потоку",
                "Пріоритет потоку встановлюється методом setPriority Java",
                "Синхронізація запобігає взаємному блокуванню спільних даних",
                "Кросплатформне програмування ефективно використовує багатоядерні процесори"
        };

        for (int i = 0; i < sampleSentences.length; i++) {
            File f = new File(textsDir, String.format("file_%02d.txt", i + 1));
            writeTextFile(f, sampleSentences[i]);
        }

        writeTextFile(new File(docsDir, "readme.txt"), "Опис структури каталогів тестового проєкту");
        writeTextFile(new File(reportsDir, "report_q1.txt"), "Звіт за перший квартал роботи системи");
        writeTextFile(new File(reportsDir, "report_q2.txt"), "Звіт за другий квартал роботи системи");
        writeTextFile(new File(archiveDir, "backup_info.txt"), "Архівна копія конфігурації серверного вузла");
        writeTextFile(new File(logsDir, "system.log"), "Старт головного потоку керування пулом");
        writeTextFile(new File(logs2026Dir, "audit_11.log"), "Успішне сканування вкладених директорій завершено");

        return root;
    }

    private static List<File> collectDemoTextFiles(File textsDir) {
        List<File> list = new ArrayList<>();
        File[] files = textsDir.listFiles((d, name) -> name.endsWith(".txt"));
        if (files != null) {
            java.util.Arrays.sort(files);
            for (File f : files) {
                list.add(f);
            }
        }
        return list;
    }

    private static void writeTextFile(File file, String content) throws IOException {
        try (Writer writer = new OutputStreamWriter(new FileOutputStream(file), StandardCharsets.UTF_8)) {
            writer.write(content + System.lineSeparator());
        }
    }
}
