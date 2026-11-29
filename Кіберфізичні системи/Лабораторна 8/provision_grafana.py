#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Автоматичне налаштування джерел даних InfluxDB (telegraf та mydb)
і створення двох інформаційних панелей (Dashboards) у Grafana через HTTP API:
1) Telegraf - System Metrics (Ubuntu TIG Stack)
2) Давачі DHT11 та Гігрометр ґрунту (3 графіки: температура повітря, вологість повітря, вологість ґрунту)
"""

import json
import time
import urllib.request

GRAFANA_URL = "http://127.0.0.1:3000"

def api_call(method, path, payload=None):
    url = GRAFANA_URL + path
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Content-Type", "application/json")
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))

def wait_grafana():
    for _ in range(30):
        try:
            r = api_call("GET", "/api/health")
            if r.get("database") == "ok":
                return True
        except Exception:
            pass
        time.sleep(1)
    raise RuntimeError("Grafana did not start on :3000")

def create_or_get_ds(name, db_name, uid):
    payload = {
        "uid": uid,
        "name": name,
        "type": "influxdb",
        "access": "proxy",
        "url": "http://localhost:8086",
        "database": db_name,
        "user": "telegraf",
        "basicAuth": False,
        "isDefault": (db_name == "telegraf"),
        "jsonData": {"httpMode": "GET"},
        "secureJsonData": {"password": "1"}
    }
    try:
        res = api_call("POST", "/api/datasources", payload)
        print(f"Created datasource {name} (uid={uid})")
        return uid
    except Exception as e:
        print(f"Datasource {name} note: {e}")
        return uid

def main():
    wait_grafana()
    ds_tig = create_or_get_ds("InfluxDB", "telegraf", "ds_telegraf")
    ds_mydb = create_or_get_ds("InfluxDB_mydb", "mydb", "ds_mydb")

    # Dashboard 1: Telegraf - system metrics
    dash_tig = {
        "dashboard": {
            "id": None,
            "uid": "tig-system-metrics",
            "title": "Telegraf - system metrics",
            "tags": ["TIG", "Ubuntu", "Telegraf", "InfluxDB"],
            "timezone": "browser",
            "schemaVersion": 38,
            "version": 1,
            "refresh": "5s",
            "time": {"from": "now-5m", "to": "now"},
            "panels": [
                {
                    "id": 1,
                    "type": "timeseries",
                    "title": "CPU Usage (%)",
                    "gridPos": {"x": 0, "y": 0, "w": 12, "h": 9},
                    "datasource": {"type": "influxdb", "uid": ds_tig},
                    "fieldConfig": {"defaults": {"unit": "percent", "custom": {"lineWidth": 2, "fillOpacity": 18}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_tig},
                            "rawQuery": True,
                            "query": "SELECT mean(\"usage_user\") AS \"user\", mean(\"usage_system\") AS \"system\", mean(\"usage_iowait\") AS \"iowait\" FROM \"cpu\" WHERE \"cpu\" = 'cpu-total' AND $timeFilter GROUP BY time(2s) fill(previous)",
                            "resultFormat": "time_series"
                        }
                    ]
                },
                {
                    "id": 2,
                    "type": "timeseries",
                    "title": "Memory Usage (%)",
                    "gridPos": {"x": 12, "y": 0, "w": 12, "h": 9},
                    "datasource": {"type": "influxdb", "uid": ds_tig},
                    "fieldConfig": {"defaults": {"unit": "percent", "custom": {"lineWidth": 2, "fillOpacity": 18}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_tig},
                            "rawQuery": True,
                            "query": "SELECT mean(\"used_percent\") AS \"RAM Used %\", mean(\"available_percent\") AS \"RAM Available %\" FROM \"mem\" WHERE $timeFilter GROUP BY time(2s) fill(previous)",
                            "resultFormat": "time_series"
                        }
                    ]
                },
                {
                    "id": 3,
                    "type": "timeseries",
                    "title": "System Load Average (1m / 5m / 15m)",
                    "gridPos": {"x": 0, "y": 9, "w": 12, "h": 8},
                    "datasource": {"type": "influxdb", "uid": ds_tig},
                    "fieldConfig": {"defaults": {"custom": {"lineWidth": 2, "fillOpacity": 12}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_tig},
                            "rawQuery": True,
                            "query": "SELECT mean(\"load1\") AS \"load1\", mean(\"load5\") AS \"load5\", mean(\"load15\") AS \"load15\" FROM \"system\" WHERE $timeFilter GROUP BY time(2s) fill(previous)",
                            "resultFormat": "time_series"
                        }
                    ]
                },
                {
                    "id": 4,
                    "type": "gauge",
                    "title": "Disk Used (%) & Free Inodes",
                    "gridPos": {"x": 12, "y": 9, "w": 12, "h": 8},
                    "datasource": {"type": "influxdb", "uid": ds_tig},
                    "fieldConfig": {"defaults": {"unit": "percent", "min": 0, "max": 100}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_tig},
                            "rawQuery": True,
                            "query": "SELECT last(\"used_percent\") AS \"Disk / Used\" FROM \"disk\" WHERE $timeFilter GROUP BY \"path\"",
                            "resultFormat": "time_series"
                        }
                    ]
                }
            ]
        },
        "overwrite": True
    }
    r1 = api_call("POST", "/api/dashboards/db", dash_tig)
    print("Created TIG dashboard:", r1)

    # Dashboard 2: 3 Graphs for DHT11 (air_climate: temperature, humidity) & Soil Hygrometer (soil_hygrometer: soil_moisture)
    dash_sensors = {
        "dashboard": {
            "id": None,
            "uid": "cps-sensors-lab8",
            "title": "Моніторинг давачів DHT11 та Гігрометра ґрунту (mydb)",
            "tags": ["DHT11", "Hygrometer", "InfluxDB", "Lab8"],
            "timezone": "browser",
            "schemaVersion": 38,
            "version": 1,
            "refresh": "10s",
            "time": {"from": "now-90m", "to": "now"},
            "panels": [
                {
                    "id": 1,
                    "type": "timeseries",
                    "title": "1. Температура повітря — давач DHT11 (вимірювання air_climate)",
                    "gridPos": {"x": 0, "y": 0, "w": 12, "h": 9},
                    "datasource": {"type": "influxdb", "uid": ds_mydb},
                    "fieldConfig": {"defaults": {"unit": "celsius", "custom": {"lineWidth": 2, "fillOpacity": 15}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_mydb},
                            "rawQuery": True,
                            "query": "SELECT mean(\"temperature\") FROM \"air_climate\" WHERE $timeFilter GROUP BY time(1m), \"temp_location\", \"sensor_node\" fill(linear)",
                            "alias": "$tag_temp_location ($tag_sensor_node) — T повітря",
                            "resultFormat": "time_series"
                        }
                    ]
                },
                {
                    "id": 2,
                    "type": "timeseries",
                    "title": "2. Вологість повітря — давач DHT11 (вимірювання air_climate)",
                    "gridPos": {"x": 12, "y": 0, "w": 12, "h": 9},
                    "datasource": {"type": "influxdb", "uid": ds_mydb},
                    "fieldConfig": {"defaults": {"unit": "percent", "custom": {"lineWidth": 2, "fillOpacity": 15}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_mydb},
                            "rawQuery": True,
                            "query": "SELECT mean(\"humidity\") FROM \"air_climate\" WHERE $timeFilter GROUP BY time(1m), \"temp_location\", \"sensor_node\" fill(linear)",
                            "alias": "$tag_temp_location ($tag_sensor_node) — Вологість повітря",
                            "resultFormat": "time_series"
                        }
                    ]
                },
                {
                    "id": 3,
                    "type": "timeseries",
                    "title": "3. Вологість ґрунту — Гігрометр YL-69 (вимірювання soil_hygrometer)",
                    "gridPos": {"x": 0, "y": 9, "w": 24, "h": 9},
                    "datasource": {"type": "influxdb", "uid": ds_mydb},
                    "fieldConfig": {"defaults": {"unit": "percent", "custom": {"lineWidth": 2, "fillOpacity": 20}}},
                    "targets": [
                        {
                            "refId": "A",
                            "datasource": {"type": "influxdb", "uid": ds_mydb},
                            "rawQuery": True,
                            "query": "SELECT mean(\"soil_moisture\") FROM \"soil_hygrometer\" WHERE $timeFilter GROUP BY time(1m), \"temp_location\", \"sensor_node\" fill(linear)",
                            "alias": "$tag_temp_location ($tag_sensor_node) — Вологість ґрунту",
                            "resultFormat": "time_series"
                        }
                    ]
                }
            ]
        },
        "overwrite": True
    }
    r2 = api_call("POST", "/api/dashboards/db", dash_sensors)
    print("Created Sensors dashboard:", r2)

if __name__ == "__main__":
    main()
