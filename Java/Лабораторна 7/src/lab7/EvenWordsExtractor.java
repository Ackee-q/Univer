package lab7;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Semaphore;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Середній рівень (2-й рівень), Задача 1:
 * Багатопоточний додаток, що реалізує виведення всіх парних слів зі списку файлів.
 * Для кожного файлу створюється окремий потік, але загальне число одночасно
 * працюючих потоків не перевищує 10 (MAX_CONCURRENT_THREADS = 10).
 */
public class EvenWordsExtractor {

    public static final int MAX_CONCURRENT_THREADS = 10;

    private final Semaphore threadLimiter = new Semaphore(MAX_CONCURRENT_THREADS, true);
    private final AtomicInteger activeCount = new AtomicInteger(0);
    private final AtomicInteger peakActiveCount = new AtomicInteger(0);
    private final Object printLock = new Object();

    public int getPeakActiveCount() {
        return peakActiveCount.get();
    }

    /**
     * Запускає обробку списку файлів у окремих потоках з обмеженням <= 10 активних потоків.
     */
    public void processFiles(List<File> files) throws InterruptedException {
        List<Thread> startedThreads = new ArrayList<>();

        for (int i = 0; i < files.size(); i++) {
            final File file = files.get(i);
            final String threadName = String.format("FileThread-%02d", i + 1);

            // Чекаємо дозволу семафора перед створенням і запуском нового потоку,
            // щоб загальна кількість активних потоків ніколи не перевищувала 10
            threadLimiter.acquire();

            Thread worker = new Thread(() -> {
                int currentActive = activeCount.incrementAndGet();
                peakActiveCount.accumulateAndGet(currentActive, Math::max);

                try {
                    List<String> evenWords = extractEvenWords(file);
                    Thread.sleep(25); // невелика пауза для наочної конкурентної роботи потоків

                    synchronized (printLock) {
                        System.out.printf("  [%s | активних: %2d/%d] %-12s -> парні слова: %s%n",
                                Thread.currentThread().getName(),
                                currentActive,
                                MAX_CONCURRENT_THREADS,
                                file.getName(),
                                evenWords);
                    }
                } catch (IOException | InterruptedException e) {
                    synchronized (printLock) {
                        System.err.println("Помилка обробки файлу " + file.getName() + ": " + e.getMessage());
                    }
                } finally {
                    activeCount.decrementAndGet();
                    threadLimiter.release();
                }
            }, threadName);

            startedThreads.add(worker);
            worker.start();
        }

        for (Thread t : startedThreads) {
            t.join();
        }
    }

    /**
     * Зчитує всі слова з файлу та повертає парні слова (на позиціях 2, 4, 6, ...).
     */
    private List<String> extractEvenWords(File file) throws IOException {
        List<String> evenWords = new ArrayList<>();
        int wordIndex = 0;

        try (BufferedReader reader = new BufferedReader(
                new InputStreamReader(new FileInputStream(file), StandardCharsets.UTF_8))) {
            String line;
            while ((line = reader.readLine()) != null) {
                String[] tokens = line.trim().split("[\\s,;:.!?()\"«»—\\-]+");
                for (String token : tokens) {
                    if (!token.isEmpty()) {
                        wordIndex++;
                        if (wordIndex % 2 == 0) {
                            evenWords.add(token);
                        }
                    }
                }
            }
        }
        return evenWords;
    }
}
