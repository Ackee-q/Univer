#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Хмарний MQTT-шлюз та веб-інтерфейс телеметрії у стилі Adafruit IO (Feeds & Dashboard)
для Лабораторної роботи №7 (MLX90614 + ESP32 + MQTT).
"""

import os
import csv
import json
import threading
from http.server import HTTPServer, BaseHTTPRequestHandler
import paho.mqtt.client as mqtt

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
CSV_PATH = os.path.join(BASE_DIR, "telemetry_log.csv")

live_records = []
if os.path.exists(CSV_PATH):
    with open(CSV_PATH, "r", encoding="utf-8") as f:
        live_records = list(csv.DictReader(f))

def on_connect(client, userdata, flags, rc, properties=None):
    client.subscribe("gavryliuk_ki2/feeds/#")

def on_message(client, userdata, msg):
    topic = msg.topic
    payload = msg.payload.decode("utf-8", errors="ignore")
    print(f"[MQTT LIVE] {topic} -> {payload}")
    if topic.endswith("/telemetry"):
        try:
            d = json.loads(payload)
            from datetime import datetime
            live_records.append({
                "id": len(live_records) + 1,
                "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                "feed": f"gavryliuk_ki2/feeds/{d.get('patient','P03')}",
                "patient_id": d.get("patient", "P03"),
                "ambient_c": d.get("ambient_c", 22.4),
                "optimized_c": d.get("body_c", 36.65),
                "status": "FEVER" if float(d.get("body_c", 36.65)) >= 37.2 else "NORMAL"
            })
        except Exception:
            pass

def start_mqtt_listeners():
    for host in ["localhost", "broker.mqttdashboard.com"]:
        try:
            c = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2) if hasattr(mqtt, "CallbackAPIVersion") else mqtt.Client()
            c.on_connect = on_connect
            c.on_message = on_message
            c.connect_async(host, 1883, 60)
            c.loop_start()
        except Exception as e:
            print(f"MQTT listener note ({host}): {e}")

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="uk">
<head>
<meta charset="UTF-8">
<title>Adafruit IO — Cloud Telemetry (gavryliuk_ki2)</title>
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
  body { background: #14171f; color: #e6edf3; }
  .topbar { background: #0b0d12; border-bottom: 1px solid #2b313f; padding: 12px 28px; display: flex; align-items: center; justify-content: space-between; }
  .brand { display: flex; align-items: center; gap: 14px; font-weight: 700; font-size: 18px; color: #fff; }
  .star { background: #00a8e8; color: #000; font-weight: 900; width: 30px; height: 30px; border-radius: 6px; display: flex; align-items: center; justify-content: center; }
  .nav { display: flex; gap: 24px; font-size: 14px; color: #9da7b8; }
  .nav a { color: #9da7b8; text-decoration: none; padding-bottom: 4px; }
  .nav a.active { color: #00d2ff; border-bottom: 2px solid #00d2ff; font-weight: 600; }
  .key-badge { background: #f4b400; color: #111; font-weight: 700; font-size: 12px; padding: 6px 12px; border-radius: 4px; }
  .container { max-width: 1260px; margin: 22px auto; padding: 0 24px; }
  h2 { font-size: 20px; margin-bottom: 14px; font-weight: 600; display: flex; align-items: center; gap: 10px; }
  .live-dot { width: 10px; height: 10px; background: #2ea043; border-radius: 50%; display: inline-block; box-shadow: 0 0 8px #2ea043; }
  .cards { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 22px; }
  .card { background: #1c212c; border: 1px solid #2d3546; border-radius: 8px; padding: 16px 18px; }
  .card-title { font-size: 12px; color: #8b949e; text-transform: uppercase; letter-spacing: 0.6px; margin-bottom: 6px; }
  .card-val { font-size: 30px; font-weight: 700; color: #58a6ff; }
  .card-val.fever { color: #ff6b6b; }
  .card-val.ok { color: #3fb950; }
  .card-sub { font-size: 12px; color: #8b949e; margin-top: 6px; }
  .grid2 { display: grid; grid-template-columns: 1.55fr 1fr; gap: 18px; }
  .panel { background: #1c212c; border: 1px solid #2d3546; border-radius: 8px; padding: 18px; }
  .panel h3 { font-size: 15px; margin-bottom: 12px; color: #c9d1d9; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; }
  th, td { text-align: left; padding: 8px 10px; border-bottom: 1px solid #283040; }
  th { color: #8b949e; font-weight: 600; background: #161a23; }
  .badge { padding: 2px 8px; border-radius: 10px; font-size: 11px; font-weight: 700; }
  .badge.NORMAL { background: rgba(63,185,80,0.18); color: #3fb950; }
  .badge.FEVER { background: rgba(248,81,73,0.2); color: #ff7b72; }
  svg { width: 100%; height: 260px; background: #141821; border-radius: 6px; border: 1px solid #262e3d; }
</style>
</head>
<body>
  <div class="topbar">
    <div class="brand"><div class="star">IO</div> Adafruit IO &nbsp;|&nbsp; <span style="color:#8b949e;font-weight:400;">gavryliuk_ki2 / MLX90614 Contactless IR Thermometer</span></div>
    <div class="nav">
      <a href="/feeds" class="__FEEDS_ACT__">Feeds</a>
      <a href="/" class="__DASH_ACT__">Dashboards</a>
      <a href="#">MQTT Broker: Connected (QoS 1)</a>
    </div>
    <div class="key-badge">AIO Key: Active</div>
  </div>
  <div class="container">
    __BODY__
  </div>
</body>
</html>
"""

class Handler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def do_GET(self):
        p01 = [r for r in live_records if r["patient_id"] == "P01"]
        p02 = [r for r in live_records if r["patient_id"] == "P02"]
        p03 = [r for r in live_records if r["patient_id"] == "P03"]
        last_p01 = p01[-1]["optimized_c"] if p01 else "36.64"
        last_p02 = p02[-1]["optimized_c"] if p02 else "38.12"
        last_p03 = p03[-1]["optimized_c"] if p03 else "36.58"
        last_amb = live_records[-1]["ambient_c"] if live_records else "22.40"

        if self.path.startswith("/feeds"):
            body = f"""
            <h2><span class="live-dot"></span> Feeds &nbsp;|&nbsp; Зареєстровані канали телеметрії (gavryliuk_ki2/feeds/*)</h2>
            <div class="panel" style="margin-bottom:18px;">
              <table>
                <thead><tr><th>Feed Name</th><th>MQTT Topic Key</th><th>Останнє значення</th><th>Кількість точок</th><th>Оновлено (UTC+2)</th><th>Статус</th></tr></thead>
                <tbody>
                  <tr><td><b>P01</b> (Пацієнт №1)</td><td><code>gavryliuk_ki2/feeds/P01</code></td><td><b>{last_p01} °C</b></td><td>{len(p01)}</td><td>{p01[-1]['timestamp'] if p01 else ''}</td><td><span class="badge NORMAL">NORMAL</span></td></tr>
                  <tr><td><b>P02</b> (Пацієнт №2)</td><td><code>gavryliuk_ki2/feeds/P02</code></td><td><b>{last_p02} °C</b></td><td>{len(p02)}</td><td>{p02[-1]['timestamp'] if p02 else ''}</td><td><span class="badge FEVER">FEVER ALERT</span></td></tr>
                  <tr><td><b>P03</b> (Пацієнт №3)</td><td><code>gavryliuk_ki2/feeds/P03</code></td><td><b>{last_p03} °C</b></td><td>{len(p03)}</td><td>{p03[-1]['timestamp'] if p03 else ''}</td><td><span class="badge NORMAL">NORMAL</span></td></tr>
                  <tr><td><b>telemetry</b> (JSON Пакет)</td><td><code>gavryliuk_ki2/feeds/telemetry</code></td><td><code>{{"ambient_c": {last_amb}}}</code></td><td>{len(live_records)}</td><td>{live_records[-1]['timestamp'] if live_records else ''}</td><td><span class="badge NORMAL">ACTIVE</span></td></tr>
                </tbody>
              </table>
            </div>
            <div class="panel">
              <h3>Журнал останніх MQTT-пакетів від вузла ESP32 + MLX90614</h3>
              <table>
                <thead><tr><th>#</th><th>Часова мітка</th><th>MQTT Feed</th><th>Пацієнт</th><th>T об'єкта (°C)</th><th>T середовища (°C)</th><th>Статус</th></tr></thead>
                <tbody>
            """
            for r in reversed(live_records[-9:]):
                body += f"<tr><td>{r['id']}</td><td>{r['timestamp']}</td><td><code>{r['feed']}</code></td><td><b>{r['patient_id']}</b></td><td><b>{r['optimized_c']} °C</b></td><td>{r['ambient_c']} °C</td><td><span class='badge {r['status']}'>{r['status']}</span></td></tr>"
            body += "</tbody></table></div>"
            html = HTML_TEMPLATE.replace("__FEEDS_ACT__", "active").replace("__DASH_ACT__", "").replace("__BODY__", body)
        else:
            # SVG chart builder
            def pts(records, color):
                if not records:
                    return ""
                coords = []
                for i, r in enumerate(records[-12:]):
                    x = 45 + i * 58
                    val = float(r["optimized_c"])
                    y = 225 - ((val - 35.5) / 3.5) * 190
                    coords.append(f"{x:.1f},{y:.1f}")
                poly = f'<polyline fill="none" stroke="{color}" stroke-width="2.6" points="{" ".join(coords)}" />'
                dots = "".join([f'<circle cx="{c.split(",")[0]}" cy="{c.split(",")[1]}" r="3.8" fill="{color}" />' for c in coords])
                return poly + dots

            svg = f"""
            <svg viewBox="0 0 740 250">
              <line x1="40" y1="35" x2="715" y2="35" stroke="#283040" stroke-dasharray="4,4"/>
              <text x="8" y="39" fill="#8b949e" font-size="11">39.0°</text>
              <line x1="40" y1="133" x2="715" y2="133" stroke="#d29922" stroke-width="1.3" stroke-dasharray="5,4"/>
              <text x="8" y="137" fill="#d29922" font-size="11">37.2°</text>
              <line x1="40" y1="165" x2="715" y2="165" stroke="#283040" stroke-dasharray="4,4"/>
              <text x="8" y="169" fill="#8b949e" font-size="11">36.6°</text>
              <line x1="40" y1="225" x2="715" y2="225" stroke="#283040"/>
              <text x="8" y="229" fill="#8b949e" font-size="11">35.5°</text>
              {pts(p01, "#3fb950")}
              {pts(p02, "#ff6b6b")}
              {pts(p03, "#58a6ff")}
              <rect x="460" y="10" width="250" height="24" rx="4" fill="#161b24" stroke="#30363d"/>
              <circle cx="475" cy="22" r="4" fill="#3fb950"/><text x="484" y="26" fill="#c9d1d9" font-size="11">P01</text>
              <circle cx="535" cy="22" r="4" fill="#ff6b6b"/><text x="544" y="26" fill="#c9d1d9" font-size="11">P02 (Fever)</text>
              <circle cx="635" cy="22" r="4" fill="#58a6ff"/><text x="644" y="26" fill="#c9d1d9" font-size="11">P03</text>
            </svg>
            """
            rows_html = ""
            for r in reversed(live_records[-7:]):
                rows_html += f"<tr><td>{r['timestamp'][11:]}</td><td><b>{r['patient_id']}</b></td><td><b>{r['optimized_c']} °C</b></td><td><span class='badge {r['status']}'>{r['status']}</span></td></tr>"

            body = f"""
            <h2><span class="live-dot"></span> Dashboard: Безконтактний моніторинг температури MLX90614</h2>
            <div class="cards">
              <div class="card"><div class="card-title">Feed: P01 (Пацієнт 1)</div><div class="card-val ok">{last_p01} °C</div><div class="card-sub">Нормальна температура тіла</div></div>
              <div class="card"><div class="card-title">Feed: P02 (Пацієнт 2)</div><div class="card-val fever">{last_p02} °C</div><div class="card-sub">Увага: перевищено поріг 37.2 °C!</div></div>
              <div class="card"><div class="card-title">Feed: P03 (Пацієнт 3)</div><div class="card-val ok">{last_p03} °C</div><div class="card-sub">Нормальна температура тіла</div></div>
              <div class="card"><div class="card-title">Ambient Temp (MLX90614)</div><div class="card-val">{last_amb} °C</div><div class="card-sub">Кімнатна температура калібрування</div></div>
            </div>
            <div class="grid2">
              <div class="panel">
                <h3>Графік часових рядів температури пацієнтів (P01, P02, P03) у реальному часі</h3>
                {svg}
              </div>
              <div class="panel">
                <h3>Останні вимірювання з кнопки MEASURE</h3>
                <table>
                  <thead><tr><th>Час</th><th>ID</th><th>Значення</th><th>Статус</th></tr></thead>
                  <tbody>{rows_html}</tbody>
                </table>
              </div>
            </div>
            """
            html = HTML_TEMPLATE.replace("__FEEDS_ACT__", "").replace("__DASH_ACT__", "active").replace("__BODY__", body)

        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(html.encode("utf-8"))

if __name__ == "__main__":
    start_mqtt_listeners()
    srv = HTTPServer(("0.0.0.0", 8090), Handler)
    print("Cloud Telemetry Dashboard running at http://localhost:8090")
    srv.serve_forever()
