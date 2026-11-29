package lab7;

import java.io.File;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Queue;

/**
 * Середній рівень (2-й рівень), Задача 2:
 * Динамічний пул потоків для рекурсивного пошуку файлів у директоріях.
 * - Якщо існує вільний (сплячий) потік — він активізується для пошуку у знайденій директорії.
 * - Якщо вільних потоків немає — створюється та запускається новий потік.
 * - По завершенню пошуку в директорії потік засинає (переходить у стан очікування wait()).
 */
public class DirectorySearchPool {

    private final List<SearchWorkerThread> allWorkers = new ArrayList<>();
    private final Queue<SearchWorkerThread> freeWorkers = new ArrayDeque<>();
    private final List<File> foundFiles = Collections.synchronizedList(new ArrayList<>());

    private File rootDir;
    private int activeTasks = 0;
    private boolean searchCompleted = false;

    public List<File> searchAllFiles(File rootDirectory) throws InterruptedException {
        if (rootDirectory == null || !rootDirectory.exists() || !rootDirectory.isDirectory()) {
            throw new IllegalArgumentException("Вказана директорія не існує: " + rootDirectory);
        }
        this.rootDir = rootDirectory;

        submitDirectory(rootDirectory);

        synchronized (this) {
            while (!searchCompleted) {
                this.wait();
            }
        }

        for (SearchWorkerThread worker : allWorkers) {
            worker.join();
        }

        return new ArrayList<>(foundFiles);
    }

    /**
     * Призначає пошук у директорії вільному потоку або створює новий потік, якщо вільних немає.
     */
    public synchronized void submitDirectory(File directory) {
        activeTasks++;
        String relPath = formatRelativePath(directory);

        SearchWorkerThread freeWorker = freeWorkers.poll();
        if (freeWorker != null) {
            System.out.printf("  [АКТИВАЦІЯ] Вільний потік %s пробуджено для пошуку в '%s'%n",
                    freeWorker.getName(), relPath);
            freeWorker.assignDirectory(directory);
        } else {
            String workerName = String.format("SearchThread-%02d", allWorkers.size() + 1);
            SearchWorkerThread newWorker = new SearchWorkerThread(workerName, this, directory);
            allWorkers.add(newWorker);
            System.out.printf("  [НОВИЙ ПОТІК] Створено %s (всього потоків: %d) для пошуку в '%s'%n",
                    workerName, allWorkers.size(), relPath);
            newWorker.start();
        }
    }

    public synchronized void registerFoundFiles(SearchWorkerThread worker, File dir, List<File> files) {
        foundFiles.addAll(files);
        System.out.printf("  [ПОШУК] %s просканував '%s' -> знайдено файлів: %d%n",
                worker.getName(), formatRelativePath(dir), files.size());
    }

    public synchronized void onWorkerFinishedDirectory(SearchWorkerThread worker, File dir) {
        activeTasks--;
        System.out.printf("  [СОН] %s завершив пошук у '%s' і засинає (вільних потоків: %d)%n",
                worker.getName(), formatRelativePath(dir), freeWorkers.size() + 1);

        freeWorkers.offer(worker);

        if (activeTasks == 0) {
            searchCompleted = true;
            for (SearchWorkerThread w : allWorkers) {
                w.shutdownWorker();
            }
            this.notifyAll();
        }
    }

    public int getTotalCreatedThreads() {
        return allWorkers.size();
    }

    public List<SearchWorkerThread> getAllWorkers() {
        return new ArrayList<>(allWorkers);
    }

    private String formatRelativePath(File dir) {
        if (rootDir != null && dir.equals(rootDir)) {
            return rootDir.getName() + "/";
        }
        if (rootDir != null) {
            String rootPath = rootDir.getAbsolutePath();
            String currentPath = dir.getAbsolutePath();
            if (currentPath.startsWith(rootPath)) {
                return rootDir.getName() + currentPath.substring(rootPath.length()).replace('\\', '/');
            }
        }
        return dir.getName();
    }
}
