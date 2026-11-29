package lab7;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

/**
 * Робочий потік пошуку файлів у директорії (Середній рівень, Задача 2).
 * Після завершення пошуку в поточній директорії потік засинає (wait()),
 * а при появі нової піддиректорії може бути знову активований (notify()).
 */
public class SearchWorkerThread extends Thread {

    private final DirectorySearchPool pool;
    private File assignedDirectory;
    private boolean running = true;
    private int processedDirectoriesCount = 0;

    public SearchWorkerThread(String name, DirectorySearchPool pool, File initialDirectory) {
        super(name);
        this.pool = pool;
        this.assignedDirectory = initialDirectory;
    }

    /**
     * Активізує сплячий потік для виконання пошуку в новій директорії.
     */
    public synchronized void assignDirectory(File directory) {
        this.assignedDirectory = directory;
        this.notify();
    }

    /**
     * Завершує життєвий цикл потоку після закінчення всього пошуку.
     */
    public synchronized void shutdownWorker() {
        this.running = false;
        this.notify();
    }

    public int getProcessedDirectoriesCount() {
        return processedDirectoriesCount;
    }

    @Override
    public void run() {
        while (true) {
            File currentDir;
            synchronized (this) {
                while (assignedDirectory == null && running) {
                    try {
                        // По завершенню пошуку потік засинає до наступної активації
                        this.wait();
                    } catch (InterruptedException e) {
                        Thread.currentThread().interrupt();
                        return;
                    }
                }
                if (!running && assignedDirectory == null) {
                    break;
                }
                currentDir = assignedDirectory;
                assignedDirectory = null;
            }

            scanDirectory(currentDir);
            processedDirectoriesCount++;

            // Повідомляємо пул про завершення пошуку в поточній директорії та перехід до сну
            pool.onWorkerFinishedDirectory(this, currentDir);
        }
    }

    private void scanDirectory(File dir) {
        File[] entries = dir.listFiles();
        if (entries == null) {
            return;
        }

        List<File> localFiles = new ArrayList<>();
        List<File> subDirs = new ArrayList<>();

        for (File entry : entries) {
            if (entry.isDirectory()) {
                subDirs.add(entry);
            } else if (entry.isFile()) {
                localFiles.add(entry);
            }
        }

        // Невелика імітація тривалості вводу/виводу для наочної паралельної роботи
        try {
            Thread.sleep(20);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }

        pool.registerFoundFiles(this, dir, localFiles);

        // Для кожної знайденої піддиректорії запускається новий потік або активізується вільний
        for (File subDir : subDirs) {
            pool.submitDirectory(subDir);
        }
    }
}
