import numpy as np
from numba import njit, prange
import time
import matplotlib.pyplot as plt


# ===================================================
# SIMD-версія з Numba: нормалізація масиву
# (x - min(x)) / (max(x) - min(x))
# ===================================================

@njit(fastmath=True)
def find_min_simd(x):
    """Обчислення мінімуму з SIMD-оптимізацією (Numba JIT)."""
    min_val = x[0]
    for i in range(1, len(x)):
        if x[i] < min_val:
            min_val = x[i]
    return min_val


@njit(fastmath=True)
def find_max_simd(x):
    """Обчислення максимуму з SIMD-оптимізацією (Numba JIT)."""
    max_val = x[0]
    for i in range(1, len(x)):
        if x[i] > max_val:
            max_val = x[i]
    return max_val


@njit(parallel=True, fastmath=True)
def normalize_array_simd(x, min_val, max_val):
    """Паралельна нормалізація масиву (Numba SIMD + багатопотоковість)."""
    range_val = max_val - min_val
    result = np.empty_like(x)
    for i in prange(len(x)):
        result[i] = (x[i] - min_val) / range_val
    return result


@njit(parallel=True, fastmath=True)
def normalize_simd_full(x):
    """
    Повна SIMD-нормалізація: знаходження min, max та нормалізація.
    Використовує Numba JIT для компіляції в машинний код із SIMD-інструкціями.
    """
    # Знаходження мінімуму та максимуму (з редукцією)
    min_val = x[0]
    max_val = x[0]
    for i in range(1, len(x)):
        if x[i] < min_val:
            min_val = x[i]
        if x[i] > max_val:
            max_val = x[i]

    # Паралельна нормалізація
    range_val = max_val - min_val
    result = np.empty_like(x)
    for i in prange(len(x)):
        result[i] = (x[i] - min_val) / range_val
    return result


# ===================================================
# NumPy-версія: нормалізація масиву
# ===================================================

def normalize_numpy(x):
    """Нормалізація за допомогою стандартних функцій NumPy."""
    min_val = np.min(x)
    max_val = np.max(x)
    return (x - min_val) / (max_val - min_val)


# ===================================================
# Основна програма: бенчмарк та порівняння
# ===================================================

if __name__ == "__main__":
    # Розміри масивів для тестування
    sizes = [10_000, 50_000, 100_000, 500_000, 1_000_000, 2_000_000, 5_000_000]
    simd_times = []
    numpy_times = []

    # Прогрів Numba JIT-компілятора (перша компіляція)
    warmup_data = np.random.rand(1000).astype(np.float32)
    _ = normalize_simd_full(warmup_data)
    print("JIT-компіляція завершена (прогрів)\n")

    print("=" * 72)
    print("  Нормалізація масиву: (x - min) / (max - min)")
    print("  SIMD (Numba) vs NumPy")
    print("=" * 72)
    print(f"{'Розмір':>12} | {'SIMD (Numba)':>14} | {'NumPy':>14} | {'Прискорення':>12}")
    print("-" * 72)

    for size in sizes:
        # Створення масиву випадкових чисел float32
        x = np.random.rand(size).astype(np.float32) * 100.0

        # Кількість повторів для точнішого вимірювання
        n_repeats = max(3, 50_000 // size + 1) if size < 500_000 else 3

        # --- SIMD (Numba) ---
        start = time.perf_counter()
        for _ in range(n_repeats):
            result_simd = normalize_simd_full(x)
        simd_time = (time.perf_counter() - start) / n_repeats
        simd_times.append(simd_time)

        # --- NumPy ---
        start = time.perf_counter()
        for _ in range(n_repeats):
            result_numpy = normalize_numpy(x)
        numpy_time = (time.perf_counter() - start) / n_repeats
        numpy_times.append(numpy_time)

        # Обчислення прискорення
        speedup = numpy_time / simd_time if simd_time > 0 else 0

        print(f"{size:>12,} | {simd_time:>12.6f} с | {numpy_time:>12.6f} с | {speedup:>10.2f}x")

    # Перевірка коректності результатів
    print("\n" + "=" * 72)
    print("  Перевірка коректності (останній масив)")
    print("=" * 72)
    max_diff = np.max(np.abs(result_simd - result_numpy))
    print(f"  Максимальна різниця між SIMD та NumPy: {max_diff:.10f}")
    print(f"  Мін SIMD:  {np.min(result_simd):.6f}, Макс SIMD:  {np.max(result_simd):.6f}")
    print(f"  Мін NumPy: {np.min(result_numpy):.6f}, Макс NumPy: {np.max(result_numpy):.6f}")

    if max_diff < 1e-5:
        print("  ✓ Результати збігаються!")
    else:
        print("  ✗ Результати відрізняються (різниця > 1e-5)!")

    # Обчислення прискорень для графіка
    speedups = [ns / s if s > 0 else 0 for ns, s in zip(numpy_times, simd_times)]

    # ===================================================
    # Графік 1: Порівняння часу виконання
    # ===================================================
    plt.figure(figsize=(10, 6))
    plt.plot(sizes, simd_times, 'o-', label='SIMD (Numba)', linewidth=2,
             markersize=8, color='blue')
    plt.plot(sizes, numpy_times, 's-', label='NumPy', linewidth=2,
             markersize=8, color='orange')
    plt.xlabel("Розмір масиву", fontsize=12)
    plt.ylabel("Час виконання (секунди)", fontsize=12)
    plt.title("Порівняння продуктивності: нормалізація (x - min) / (max - min)",
              fontsize=14)
    plt.legend(fontsize=12)
    plt.grid(True, alpha=0.3)
    plt.tight_layout()
    plt.savefig("comparison_time.png", dpi=150)
    plt.close()

    # ===================================================
    # Графік 2: Прискорення SIMD над NumPy
    # ===================================================
    plt.figure(figsize=(10, 6))
    plt.plot(sizes, speedups, 'D-', color='purple', linewidth=2, markersize=8)
    plt.xlabel("Розмір масиву", fontsize=12)
    plt.ylabel("Прискорення (разів)", fontsize=12)
    plt.title("Прискорення SIMD (Numba) над NumPy", fontsize=14)
    plt.grid(True, alpha=0.3)
    plt.axhline(y=1, color='red', linestyle='--', alpha=0.7,
                label='Базова лінія (1x)')
    plt.legend(fontsize=12)
    plt.tight_layout()
    plt.savefig("comparison_speedup.png", dpi=150)
    plt.close()

    print("\nГрафіки збережено: comparison_time.png, comparison_speedup.png")
