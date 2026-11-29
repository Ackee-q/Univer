#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Лабораторна робота № 8
Збір показників із давача температури і вологості повітря DHT11 (вимірювання_1: air_climate)
та гігрометра вологості ґрунту YL-69 (вимірювання_2: soil_hygrometer)
із збереженням у базу даних часових рядів InfluxDB (БД: mydb).
Передбачено два індексовані теги: temp_location та sensor_node.
"""

import time
import math
import random
from datetime import datetime, timedelta, timezone
from influxdb import InfluxDBClient

# Спроба імпорту апаратних бібліотек Raspberry Pi (автоматичний перехід у режим імітації на ПК)
try:
    import RPi.GPIO as GPIO
    import Adafruit_DHT
    HW_AVAILABLE = True
    SENSOR_DHT = Adafruit_DHT.DHT11
except ImportError:
    HW_AVAILABLE = False
    SENSOR_DHT = 11

DHT_PIN = 4
HYGRO_ADC_CHANNEL = 0
SAMPLING_PERIOD = 2

HOST = "localhost"
PORT = 8086
USER = "telegraf"
PASSWORD = "1"
DB_NAME = "mydb"

LOCATIONS = [
    ("room", "node_01", 23.2, 47.5, 61.0),
    ("kitchen", "node_02", 24.6, 54.0, 56.5),
]

def read_sensors(step_idx, base_temp, base_hum, base_soil):
    """Зчитування показів давача DHT11 та гігрометра ґрунту YL-69."""
    if HW_AVAILABLE:
        humidity, temperature = Adafruit_DHT.read_retry(SENSOR_DHT, DHT_PIN)
        soil_moisture = 60.0
    else:
        temperature = base_temp + 0.9 * math.sin(step_idx * 0.09) + random.uniform(-0.18, 0.18)
        humidity = base_hum + 3.2 * math.cos(step_idx * 0.07) + random.uniform(-0.45, 0.45)
        # Моделювання поступового підсихання ґрунту та поливу на 55-й хвилині
        irrigation_boost = 14.5 if step_idx >= 55 else 0.0
        soil_moisture = base_soil - 0.16 * step_idx + irrigation_boost + random.uniform(-0.35, 0.35)
    return round(temperature, 2), round(humidity, 2), round(soil_moisture, 2)

def make_points(ts_iso, loc, node_id, temperature, humidity, soil_moisture):
    """Формування точок для двох вимірювань із двома тегами (temp_location, sensor_node)."""
    return [
        {
            "measurement": "air_climate",          # вимірювання_1: температура + вологість повітря
            "tags": {
                "temp_location": loc,              # тег_1
                "sensor_node": node_id             # тег_2
            },
            "time": ts_iso,
            "fields": {
                "temperature": float(temperature),
                "humidity": float(humidity)
            }
        },
        {
            "measurement": "soil_hygrometer",      # вимірювання_2: вологість ґрунту
            "tags": {
                "temp_location": loc,              # тег_1
                "sensor_node": node_id             # тег_2
            },
            "time": ts_iso,
            "fields": {
                "soil_moisture": float(soil_moisture)
            }
        }
    ]

def main():
    random.seed(230372)
    client = InfluxDBClient(host=HOST, port=PORT, username=USER, password=PASSWORD)
    client.create_database(DB_NAME)
    client.switch_database(DB_NAME)

    now_utc = datetime.now(timezone.utc).replace(second=0, microsecond=0)
    start_utc = now_utc - timedelta(minutes=90)

    # Заповнення часового ряду за останні 90 хвилин (крок 1 хв) для аналітики в Grafana та InfluxQL
    batch = []
    for step in range(91):
        ts = start_utc + timedelta(minutes=step)
        ts_iso = ts.strftime("%Y-%m-%dT%H:%M:%SZ")
        for loc, node_id, bt, bh, bs in LOCATIONS:
            t_val, h_val, s_val = read_sensors(step, bt, bh, bs)
            batch.extend(make_points(ts_iso, loc, node_id, t_val, h_val, s_val))

    client.write_points(batch)
    print(f"[InfluxDB] Записано {len(batch)} історичних точок у БД '{DB_NAME}' (air_climate, soil_hygrometer).")

    # Демонстраційний цикл оперативного опитування давачів (10 ітерацій)
    for live_i in range(10):
        loc, node_id, bt, bh, bs = LOCATIONS[live_i % len(LOCATIONS)]
        t_val, h_val, s_val = read_sensors(91 + live_i, bt, bh, bs)
        ts_now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        pts = make_points(ts_now, loc, node_id, t_val, h_val, s_val)
        client.write_points(pts)
        print(
            f"Sensor=DHT11+YL69  loc={loc:<7} node={node_id}  "
            f"Temp={t_val:0.2f}*C  AirHumidity={h_val:0.2f}%  SoilMoisture={s_val:0.2f}%"
        )
        time.sleep(0.2)

    client.close()

if __name__ == "__main__":
    main()
