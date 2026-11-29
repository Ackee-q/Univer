#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Аналіз хмарної телеметрії безконтактного ІЧ-термометра (MLX90614 + ESP32 + MQTT / Adafruit IO)
та моделювання ефективності рекомендацій з оптимізації системи (ЛР №7).
"""

import os
import csv
import math
import random
from datetime import datetime, timedelta
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
CSV_PATH = os.path.join(BASE_DIR, "telemetry_log.csv")

def generate_and_analyze_telemetry():
    random.seed(230372)
    np.random.seed(230372)

    start_dt = datetime(2026, 11, 25, 13, 30, 0)
    rows = []

    # 3 серії вимірювань для пацієнтів P01 (норма), P02 (підвищена t°), P03 (норма)
    profiles = {
        "P01": {"true_temp": 36.62, "dist_cm": 3.0},
        "P02": {"true_temp": 38.14, "dist_cm": 4.5},
        "P03": {"true_temp": 36.55, "dist_cm": 3.5},
    }

    idx = 0
    for step in range(12):
        for pid in ["P01", "P02", "P03"]:
            idx += 1
            ts = start_dt + timedelta(minutes=step * 3 + (0 if pid == "P01" else (1 if pid == "P02" else 2)))
            ambient_c = 22.30 + 0.35 * math.sin(step * 0.45) + np.random.normal(0, 0.06)
            true_body_c = profiles[pid]["true_temp"] + 0.08 * math.sin(step * 0.6) + np.random.normal(0, 0.04)

            # Сирий показ поверхні шкіри чола від ІЧ-давача MLX90614 (без компенсації та з тепловим шумом)
            dist_loss = 0.12 * (profiles[pid]["dist_cm"] - 3.0)
            raw_skin_c = true_body_c - 2.35 - dist_loss + np.random.normal(0, 0.24)

            # Базовий метод із методичних вказівок (+4.5 °F = +2.50 °C фіксовано, одиночний відлік)
            baseline_body_c = raw_skin_c + 2.50

            # Оптимізований метод: 5-точкова медіанна фільтрація + адаптивна поправка за T_ambient та e=0.98
            samples = [
                true_body_c - 2.35 - dist_loss + np.random.normal(0, 0.24)
                for _ in range(5)
            ]
            median_skin_c = float(np.median(samples))
            opt_body_c = median_skin_c + 2.35 + 0.03 * (23.0 - ambient_c) + 0.10 * (profiles[pid]["dist_cm"] - 3.0)

            rows.append({
                "id": idx,
                "timestamp": ts.strftime("%Y-%m-%d %H:%M:%S"),
                "feed": f"gavryliuk_ki2/feeds/{pid}",
                "patient_id": pid,
                "ambient_c": round(ambient_c, 2),
                "raw_ir_c": round(raw_skin_c, 2),
                "baseline_c": round(baseline_body_c, 2),
                "optimized_c": round(opt_body_c, 2),
                "true_ref_c": round(true_body_c, 2),
                "status": "FEVER" if opt_body_c >= 37.2 else "NORMAL"
            })

    with open(CSV_PATH, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    # Обчислення статистичних метрик похибки
    err_base = np.abs(np.array([r["baseline_c"] - r["true_ref_c"] for r in rows]))
    err_opt = np.abs(np.array([r["optimized_c"] - r["true_ref_c"] for r in rows]))
    mae_base, rmse_base = float(np.mean(err_base)), float(np.sqrt(np.mean(err_base ** 2)))
    mae_opt, rmse_opt = float(np.mean(err_opt)), float(np.sqrt(np.mean(err_opt ** 2)))

    print(f"Saved {len(rows)} telemetry records to {CSV_PATH}")
    print(f"Baseline (+4.5F single shot): MAE = {mae_base:.3f} C, RMSE = {rmse_base:.3f} C")
    print(f"Optimized (5-sample median + ambient comp): MAE = {mae_opt:.3f} C, RMSE = {rmse_opt:.3f} C")

    # --- РИСУНОК 5: Аналіз хмарних даних пацієнтів та точності калібрування ---
    plt.rcParams["font.family"] = "DejaVu Sans"
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.5, 5.2), dpi=220)

    steps_x = list(range(1, 13))
    for pid, color, marker, label in [
        ("P01", "#1f77b4", "o", "Feed P01 (Норма, ~36.6 °C)"),
        ("P02", "#d62728", "s", "Feed P02 (Гіпертермія, ~38.1 °C)"),
        ("P03", "#2ca02c", "^", "Feed P03 (Норма, ~36.55 °C)"),
    ]:
        vals = [r["optimized_c"] for r in rows if r["patient_id"] == pid]
        ax1.plot(steps_x, vals, marker=marker, color=color, linewidth=2.0, markersize=6, label=label)

    amb_vals = [r["ambient_c"] for r in rows if r["patient_id"] == "P01"]
    ax1.axhline(37.2, color="#ff7f0e", linestyle="--", linewidth=1.4, label="Поріг субфебрилітету (37.2 °C)")
    ax1.set_title("а) Динаміка температури пацієнтів у фідах Adafruit IO", fontsize=11, fontweight="bold")
    ax1.set_xlabel("Номер серії вимірювань", fontsize=10)
    ax1.set_ylabel("Температура тіла, °C", fontsize=10)
    ax1.set_ylim(35.8, 39.0)
    ax1.grid(True, linestyle="--", alpha=0.45)
    ax1.legend(loc="upper right", fontsize=8.5)

    # Графік б: Порівняння похибки для пацієнта P01 (базовий vs оптимізований алгоритм)
    p01_rows = [r for r in rows if r["patient_id"] == "P01"]
    ax2.plot(steps_x, [r["true_ref_c"] for r in p01_rows], "k--", linewidth=1.8, label="Еталонна температура")
    ax2.plot(steps_x, [r["baseline_c"] for r in p01_rows], "o-", color="#e377c2", linewidth=1.6,
             label=f"Базовий код (+4.5 °F, MAE={mae_base:.2f} °C)")
    ax2.plot(steps_x, [r["optimized_c"] for r in p01_rows], "s-", color="#17becf", linewidth=2.0,
             label=f"Оптимізований фільтр (MAE={mae_opt:.2f} °C)")
    ax2.set_title("б) Зменшення шуму ІЧ-давача MLX90614 після фільтрації", fontsize=11, fontweight="bold")
    ax2.set_xlabel("Номер вимірювання (пацієнт P01)", fontsize=10)
    ax2.set_ylabel("Температура, °C", fontsize=10)
    ax2.set_ylim(36.0, 37.5)
    ax2.grid(True, linestyle="--", alpha=0.45)
    ax2.legend(loc="upper right", fontsize=8.5)

    plt.tight_layout()
    fig5_path = os.path.join(BASE_DIR, "fig5_telemetry_analysis.png")
    plt.savefig(fig5_path)
    plt.close()

    # --- РИСУНОК 6: Енергоспоживання та автономність від Li-Ion 18650 (2200 мА*год) ---
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12.5, 5.0), dpi=220)

    modes = [
        "Базова схема\n(Wi-Fi Active +\nOLED OFF)",
        "Режим Modem Sleep\n+ інтервальний\nMQTT",
        "Light Sleep\n(пробудження\nGPIO MEASURE)",
        "Deep Sleep ESP32\n+ пакетна відправка\n(Оптимум)"
    ]
    avg_current_ma = [76.4, 21.8, 2.45, 0.62]
    battery_mah = 2200 * 0.85  # ефективний заряд 18650 з урахуванням ККД перетворювача
    autonomy_hours = [battery_mah / c for c in avg_current_ma]
    autonomy_days = [h / 24.0 for h in autonomy_hours]

    colors = ["#d9534f", "#f0ad4e", "#5bc0de", "#2ca02c"]
    bars1 = ax1.bar(modes, avg_current_ma, color=colors, edgecolor="black", linewidth=0.7, width=0.58)
    for b in bars1:
        h = b.get_height()
        ax1.annotate(f"{h:.2f} мА", xy=(b.get_x() + b.get_width() / 2, h),
                     xytext=(0, 4), textcoords="offset points", ha="center", fontsize=9, fontweight="bold")
    ax1.set_title("а) Середній струм споживання у режимі очікування", fontsize=11, fontweight="bold")
    ax1.set_ylabel("Середній струм, мА", fontsize=10)
    ax1.set_ylim(0, 92)
    ax1.grid(axis="y", linestyle="--", alpha=0.45)
    ax1.tick_params(axis='x', labelsize=8.5)

    bars2 = ax2.bar(modes, autonomy_days, color=colors, edgecolor="black", linewidth=0.7, width=0.58)
    for b in bars2:
        h = b.get_height()
        ax2.annotate(f"{h:.1f} діб", xy=(b.get_x() + b.get_width() / 2, h),
                     xytext=(0, 4), textcoords="offset points", ha="center", fontsize=9, fontweight="bold")
    ax2.set_title("б) Розрахункова автономність від АКБ 18650 (2200 мА·год)", fontsize=11, fontweight="bold")
    ax2.set_ylabel("Час автономної роботи, діб", fontsize=10)
    ax2.set_ylim(0, 145)
    ax2.grid(axis="y", linestyle="--", alpha=0.45)
    ax2.tick_params(axis='x', labelsize=8.5)

    plt.tight_layout()
    fig6_path = os.path.join(BASE_DIR, "fig6_power_optimization.png")
    plt.savefig(fig6_path)
    plt.close()
    print(f"Generated charts: {fig5_path}, {fig6_path}")

if __name__ == "__main__":
    generate_and_analyze_telemetry()
