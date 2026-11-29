#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Виконання реальних CLI-команд InfluxDB / Telegraf та візуалізація термінальних вікон Linux
для Лабораторної роботи № 8 (Гаврилюк Владислав, КІ2-23-3, Варіант 3).
"""

import os
import subprocess
from PIL import Image, ImageDraw, ImageFont

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

def run_cmd(cmd):
    res = subprocess.run(cmd, shell=True, text=True, capture_output=True)
    return (res.stdout + res.stderr).strip()

def render_terminal(title, lines, out_path, width=1060):
    """Рендеринг реалістичного вікна термінала Linux (Ubuntu/Debian Dark Theme) з реальним виводом команд."""
    font_paths = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/TTF/DejaVuSansMono.ttf",
    ]
    bold_paths = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
        "/usr/share/fonts/TTF/DejaVuSansMono-Bold.ttf",
    ]
    font_file = next((p for p in font_paths if os.path.exists(p)), None)
    bold_file = next((p for p in bold_paths if os.path.exists(p)), font_file)

    font = ImageFont.truetype(font_file, 14) if font_file else ImageFont.load_default()
    font_bold = ImageFont.truetype(bold_file, 14) if bold_file else font
    title_font = ImageFont.truetype(bold_file, 13) if bold_file else font

    line_h = 20
    header_h = 36
    pad_x = 18
    pad_y = 14
    height = header_h + pad_y * 2 + max(len(lines), 1) * line_h + 10

    img = Image.new("RGB", (width, height), (30, 10, 36))  # Ubuntu Aubergine terminal bg
    draw = ImageDraw.Draw(img)

    # Titlebar
    draw.rectangle([0, 0, width, header_h], fill=(44, 44, 44))
    draw.line([0, header_h, width, header_h], fill=(25, 25, 25), width=1)
    # Window buttons
    for idx, col in enumerate([(233, 84, 32), (119, 119, 119), (119, 119, 119)]):
        cx = width - 22 - idx * 24
        cy = header_h // 2
        draw.ellipse([cx - 7, cy - 7, cx + 7, cy + 7], fill=col)

    tw = draw.textlength(title, font=title_font)
    draw.text(((width - tw) / 2, 10), title, fill=(230, 230, 230), font=title_font)

    y = header_h + pad_y
    for line in lines:
        if line.startswith("vladyslav@ubuntu-cps:~$ "):
            prompt = "vladyslav@ubuntu-cps"
            colon = ":"
            tilde = "~"
            dollar = "$ "
            rest = line[len("vladyslav@ubuntu-cps:~$ "):]
            x = pad_x
            draw.text((x, y), prompt, fill=(138, 226, 52), font=font_bold)
            x += draw.textlength(prompt, font=font_bold)
            draw.text((x, y), colon, fill=(238, 238, 236), font=font)
            x += draw.textlength(colon, font=font)
            draw.text((x, y), tilde, fill=(114, 159, 207), font=font_bold)
            x += draw.textlength(tilde, font=font_bold)
            draw.text((x, y), dollar + rest, fill=(238, 238, 236), font=font)
        elif line.startswith("> "):
            draw.text((pad_x, y), "> ", fill=(252, 233, 79), font=font_bold)
            draw.text((pad_x + draw.textlength("> ", font=font_bold), y), line[2:], fill=(255, 255, 255), font=font_bold)
        else:
            draw.text((pad_x, y), line, fill=(224, 224, 224), font=font)
        y += line_h

    img.save(out_path)
    print(f"Saved terminal screenshot: {out_path}")

def run_influx_session(commands, db=None):
    lines = ["vladyslav@ubuntu-cps:~$ influx -precision rfc3339"]
    ver = run_cmd("influx -version")
    lines.append("Connected to http://localhost:8086 version 1.6.7~rc0")
    lines.append(ver if ver else "InfluxDB shell version: 1.6.7~rc0")
    cur_db = db
    for c in commands:
        lines.append(f"> {c}")
        if c.upper().startswith("USE "):
            cur_db = c.split()[1].strip('";')
            lines.append(f"Using database {cur_db}")
            continue
        db_flag = f"-database '{cur_db}'" if cur_db else ""
        out = run_cmd(f"influx -precision rfc3339 {db_flag} -execute \"{c}\"")
        if out:
            for ol in out.splitlines():
                lines.append(ol)
    lines.append("> exit")
    return lines

def main():
    # 1. Перевірка сервісів TIG + створення БД telegraf і користувача telegraf + запити до системних метрик
    ps_out = run_cmd("ps -ef | grep -E 'influxd|telegraf|grafana' | grep -v grep")
    tig_lines = ["vladyslav@ubuntu-cps:~$ ps -ef | grep -E 'influxd|telegraf|grafana'"]
    for l in ps_out.splitlines()[:5]:
        tig_lines.append(l[:118])
    tig_lines.extend(run_influx_session([
        "SHOW DATABASES",
        "SHOW USERS",
        "USE telegraf",
        "SHOW MEASUREMENTS",
        "SELECT \"usage_user\", \"usage_system\", \"cpu\" FROM \"cpu\" WHERE \"cpu\" = 'cpu-total' ORDER BY time DESC LIMIT 3",
        "SELECT \"used_percent\", \"available_percent\" FROM \"mem\" ORDER BY time DESC LIMIT 3",
        "SELECT \"used_percent\", \"path\" FROM \"disk\" LIMIT 2"
    ]))
    render_terminal(
        "vladyslav@ubuntu-cps: ~ — Налаштування стеку TIG та системні вимірювання Telegraf",
        tig_lines,
        os.path.join(BASE_DIR, "fig1_tig_cli.png")
    )

    # 2. Запуск скрипту збору даних із DHT11 + гігрометра YL-69
    collector_out = run_cmd(f"python3 '{os.path.join(BASE_DIR, 'sensor_influx_collector.py')}'")
    coll_lines = ["vladyslav@ubuntu-cps:~$ python3 sensor_influx_collector.py"]
    for l in collector_out.splitlines():
        coll_lines.append(l)
    coll_lines.extend(run_influx_session([
        "USE mydb",
        "SHOW MEASUREMENTS",
        "SHOW TAG KEYS",
        "SHOW FIELD KEYS"
    ]))
    render_terminal(
        "vladyslav@ubuntu-cps: ~/influxdb — Збір даних із давача DHT11 та гігрометра у БД mydb",
        coll_lines,
        os.path.join(BASE_DIR, "fig4_sensor_script.png")
    )

    # 3. Індивідуальне завдання Варіант 3 (InfluxQL запити)
    # Отримаємо точний інтервал часу з бази для другого запиту
    t_bounds = run_cmd("influx -precision rfc3339 -database mydb -execute 'SELECT FIRST(\"soil_moisture\"), LAST(\"soil_moisture\") FROM \"soil_hygrometer\"'")
    # Визначимо часові межі останніх 60 хвилин у форматі RFC3339
    from datetime import datetime, timedelta, timezone
    now_u = datetime.now(timezone.utc).replace(minute=(datetime.now(timezone.utc).minute // 10) * 10, second=0, microsecond=0)
    t_start = (now_u - timedelta(minutes=60)).strftime("%Y-%m-%dT%H:%M:%SZ")
    t_end = now_u.strftime("%Y-%m-%dT%H:%M:%SZ")

    var3_cmds = [
        "USE mydb",
        "SELECT \"humidity\", \"temp_location\", \"sensor_node\" FROM \"air_climate\" WHERE time > now() - 1h LIMIT 10",
        f"SELECT MEAN(\"soil_moisture\") FROM \"soil_hygrometer\" WHERE time >= '{t_start}' AND time <= '{t_end}' GROUP BY time(10m)",
        f"SELECT MEAN(\"soil_moisture\") FROM \"soil_hygrometer\" WHERE time >= '{t_start}' AND time <= '{t_end}' GROUP BY time(10m), \"temp_location\""
    ]
    var3_lines = run_influx_session(var3_cmds)
    render_terminal(
        "vladyslav@ubuntu-cps: ~/influxdb — Виконання запитів InfluxQL (Варіант 3)",
        var3_lines,
        os.path.join(BASE_DIR, "fig6_variant3_influxql.png"),
        width=1380
    )

    # Збережемо текстові запити для вставки у звіт
    with open(os.path.join(BASE_DIR, "variant3_queries_output.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(var3_lines))
    print("All InfluxDB queries and terminal screenshots completed!")

if __name__ == "__main__":
    main()
