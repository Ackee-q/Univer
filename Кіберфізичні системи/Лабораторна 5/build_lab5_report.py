import os
import shutil
import zipfile
import docx
from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
TEMPLATE_SRC = os.path.join(os.path.dirname(BASE_DIR), "Лабораторна 4", "шаблон.docx")
TEMPLATE_PATH = os.path.join(BASE_DIR, "шаблон.docx")
OUTPUT_DOCX = os.path.join(BASE_DIR, "лаб5 Гаврилюк Владислав КІ-2-23-3.docx")

if not os.path.exists(TEMPLATE_PATH) and os.path.exists(TEMPLATE_SRC):
    shutil.copyfile(TEMPLATE_SRC, TEMPLATE_PATH)


def set_cell_border(cell, **kwargs):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = tcPr.first_child_found_in("w:tcBorders")
    if tcBorders is None:
        tcBorders = OxmlElement('w:tcBorders')
        tcPr.append(tcBorders)

    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        edge_data = kwargs.get(edge)
        if edge_data:
            tag = f'w:{edge}'
            element = tcBorders.find(qn(tag))
            if element is None:
                element = OxmlElement(tag)
                tcBorders.append(element)
            for key, attr in [("val", "w:val"), ("color", "w:color"), ("sz", "w:sz"), ("space", "w:space")]:
                if key in edge_data:
                    element.set(qn(attr), str(edge_data[key]))


def set_cell_shading(cell, color_hex):
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading)


def create_report():
    doc = Document(TEMPLATE_PATH)

    # 1. Update Title Page
    # p9: Лабораторна робота № 5
    doc.paragraphs[9].runs[1].text = '5'
    doc.paragraphs[9].runs[2].text = ''
    doc.paragraphs[9].runs[3].text = ''

    # p11: «Комп’ютерні та кіберфізичні системи»
    doc.paragraphs[11].runs[1].text = 'Комп’ютерні та кіберфізичні системи'

    # p13: назва роботи
    doc.paragraphs[13].runs[1].text = (
        'Організація передачі даних між ESP32 за допомогою протоколу MQTT. '
        'Використання одноплатної комп’ютерної системи Raspberry Pi в якості брокера передачі повідомлень'
    )

    # p20: Перевірив: Лисенко С. М.
    doc.paragraphs[20].runs[4].text = 'Лисенко С. М.'

    # Remove paragraph 29 ('Мета:\nЗавдання:')
    p29 = doc.paragraphs[29]
    p29._p.getparent().remove(p29._p)

    def add_heading(text, space_before=12, space_after=6):
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.line_spacing = 1.5
        p.paragraph_format.space_before = Pt(space_before)
        p.paragraph_format.space_after = Pt(space_after)
        p.paragraph_format.first_line_indent = None
        run = p.add_run(text)
        run.font.name = 'Times New Roman'
        run.font.size = Pt(14)
        run.font.bold = True
        return p

    def add_body_p(text, indent=True, space_after=6, bold_prefix=None):
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        p.paragraph_format.line_spacing = 1.5
        p.paragraph_format.space_after = Pt(space_after)
        if indent:
            p.paragraph_format.first_line_indent = Cm(1.25)
        else:
            p.paragraph_format.first_line_indent = None

        if bold_prefix:
            r_pre = p.add_run(bold_prefix)
            r_pre.font.name = 'Times New Roman'
            r_pre.font.size = Pt(14)
            r_pre.font.bold = True

        run = p.add_run(text)
        run.font.name = 'Times New Roman'
        run.font.size = Pt(14)
        return p

    def add_code_block(code_text):
        t = doc.add_table(rows=1, cols=1)
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        cell = t.cell(0, 0)
        set_cell_shading(cell, "F5F5F5")
        b_code = dict(sz=6, val='single', color='CCCCCC', space='0')
        set_cell_border(cell, top=b_code, bottom=b_code, left=b_code, right=b_code)
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.line_spacing = 1.05
        p.paragraph_format.space_before = Pt(4)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.first_line_indent = None
        r = p.add_run(code_text.strip())
        r.font.name = 'Courier New'
        r.font.size = Pt(9.5)
        doc.add_paragraph().paragraph_format.space_after = Pt(2)

    def add_caption(text):
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.line_spacing = 1.5
        p.paragraph_format.space_before = Pt(6)
        p.paragraph_format.space_after = Pt(12)
        p.paragraph_format.first_line_indent = None
        run = p.add_run(text)
        run.font.name = 'Times New Roman'
        run.font.size = Pt(14)
        run.font.bold = False
        return p

    def add_image_p(img_path, width_in=6.0):
        if not os.path.exists(img_path):
            print(f"Warning: Image not found {img_path}")
            return None
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(10)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.first_line_indent = None
        run = p.add_run()
        run.add_picture(img_path, width=Inches(width_in))
        return p

    # --- BODY CONTENT ---

    add_heading("Тема роботи")
    add_body_p(
        "Організація передачі даних між ESP32 за допомогою протоколу MQTT. "
        "Використання одноплатної комп’ютерної системи Raspberry Pi в якості брокера передачі повідомлень."
    )

    add_heading("Мета роботи")
    add_body_p(
        "Набути теоретичних та практичних навичок по обміну даними із використанням протоколу MQTT; "
        "використанню одноплатної комп’ютерної системи Raspberry Pi та хмарних сервісів (HiveMQ) в якості брокера передачі повідомлень."
    )

    add_heading("Завдання до лабораторної роботи (Рівень 1 та Рівень 2, Варіант 5)")
    add_body_p("Рівень 1:", bold_prefix="")
    add_body_p("1. Сформувати звіт, у якому дати відповідь на контрольні питання.")
    add_body_p("2. Виконати приклад із пункту 6 методичних вказівок у середовищі Wokwi (підписка на керування світлодіодом у топіку topicName/led та публікація даних температури і вологості з датчика DHT22 у топік topicName/tempAndhum через брокер HiveMQ). Додати у звіт код програми та схеми з’єднання компонентів.")
    add_body_p("Рівень 2 (Варіант 5):", bold_prefix="")
    add_body_p(
        "Модифікувати проєкт у середовищі Wokwi згідно з індивідуальним варіантом № 5: "
        "використати датчик руху PIR Motion Sensor для публікації даних у топік «topic/dataSensor», "
        "підключити символьний дисплей LCD 16x2 (інтерфейс I2C) та 3 RGB-світлодіоди. "
        "Реалізувати підписку ESP32 на топік керування з форматом повідомлення (red,green,blue): "
        "при отриманні повідомлення здійснювати його виведення на LCD-дисплей та підсвітку кожного з трьох RGB-світлодіодів у відповідний колір."
    )

    add_heading("Короткі теоретичні відомості")
    add_body_p(
        "Модуль ESP32 DevKit V1 побудований на базі двоядерного мікроконтролера ESP-WROOM-32 компанії Espressif Systems "
        "(архітектура Tensilica Xtensa LX6 із тактовою частотою від 80 до 240 МГц) з інтегрованими контролерами Wi-Fi (802.11 b/g/n) "
        "та Bluetooth (v4.2 BR/EDR і BLE). Наявність вбудованого радіомодуля, багатої периферії (UART, SPI, I2C, I2S, ШІМ, АЦП, ЦАП) "
        "та режимів глибокого енергозбереження (Deep Sleep зі споживанням до 20 мкА) робить ESP32 оптимальною платформою для побудови вузлів кіберфізичних систем та Інтернету речей (IoT)."
    )
    add_body_p(
        "Протокол MQTT (Message Queuing Telemetry Transport) — це легковагий мережевий протокол прикладного рівня (поверх TCP/IP), "
        "що працює за асинхронною моделлю «Публікація / Підписка» (Publish / Subscribe). "
        "Усіма комунікаціями керує центральний вузол — MQTT-брокер (наприклад, локальний Mosquitto на Raspberry Pi або публічний брокер HiveMQ «broker.mqttdashboard.com»). "
        "Пристрої-клієнти не потребують знання IP-адрес один одного: видавець (Publisher) надсилає повідомлення у визначений іменований канал — топік (Topic), "
        "а брокер автоматично фільтрує і доставляє це повідомлення усім клієнтам-підписникам (Subscribers), які підписані на цей топік."
    )
    add_body_p(
        "Топіки у протоколі MQTT являють собою ієрархічні UTF-8 рядки, рівні яких розділяються прямим слешем «/» "
        "(наприклад, «topicName/led», «topicName/tempAndhum», «topic/dataSensor»). Назви топіків є чутливими до регістру символів."
    )

    add_heading("Хід виконання роботи")
    add_heading("1. Виконання завдання Рівня 1 (базовий проєкт із датчиком DHT22 та світлодіодом)")
    add_body_p(
        "На першому етапі у веб-симуляторі Wokwi було створено проєкт на базі мікроконтролера ESP32 DevKit V1. "
        "До цифрового виводу GPIO 32 (або GPIO 2) через струмообмежувальний резистор підключено світлодіод, "
        "а до виводу GPIO 15 — цифровий датчик температури та вологості DHT22 (виводи живлення підключено до 3V3 та GND)."
    )
    add_body_p(
        "Для роботи з мережевим протоколом MQTT у менеджері бібліотек Wokwi підключено бібліотеку «PubSubClient», "
        "а для опитування датчика DHT22 — бібліотеку «DHT sensor library for ESPx» (заголовковий файл DHTesp.h). "
        "В якості MQTT-брокера використано публічний сервер HiveMQ за адресою «broker.mqttdashboard.com» (порт 1883)."
    )
    add_body_p("Повний лістинг програми для завдання Рівня 1 наведено нижче:")

    code_level1 = """#include <WiFi.h>
#include "PubSubClient.h"
#include "DHTesp.h"

const char* ssid = "Wokwi-GUEST";
const char* password = "";
const char* mqttServer = "broker.mqttdashboard.com";
int port = 1883;

const int ledPin = 32;
const int DHT_PIN = 15;

DHTesp dhtSensor;
WiFiClient espClient;
PubSubClient client(espClient);

void wifiConnect() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
}

void callback(char* topic, byte* message, unsigned int length) {
  Serial.print("Message arrived on topic: ");
  Serial.print(topic);
  Serial.print(". Message: ");
  String stMessage;

  for (int i = 0; i < length; i++) {
    Serial.print((char)message[i]);
    stMessage += (char)message[i];
  }
  Serial.println();

  if (String(topic) == "topicName/led") {
    Serial.print("Changing output to ");
    if (stMessage == "on") {
      Serial.println("on");
      digitalWrite(ledPin, HIGH);
    } else if (stMessage == "off") {
      Serial.println("off");
      digitalWrite(ledPin, LOW);
    }
  }
}

void mqttReconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    long r = random(1000);
    char clientId[50];
    sprintf(clientId, "clientId-%ld", r);
    if (client.connect(clientId)) {
      Serial.print(clientId);
      Serial.println(" connected");
      client.subscribe("topicName/led");
    } else {
      delay(5000);
    }
  }
}

void setup() {
  Serial.begin(115200);
  wifiConnect();
  Serial.println("\\nWiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());

  dhtSensor.setup(DHT_PIN, DHTesp::DHT22);
  client.setServer(mqttServer, port);
  client.setCallback(callback);
  pinMode(ledPin, OUTPUT);
}

void loop() {
  if (!client.connected()) {
    mqttReconnect();
  }
  TempAndHumidity data = dhtSensor.getTempAndHumidity();
  Serial.println("Temp: " + String(data.temperature, 2) + "°C");
  Serial.println("Humidity: " + String(data.humidity, 1) + "%");

  String dataForPublishing = String(data.temperature, 2) + " " + String(data.humidity, 1);
  client.publish("topicName/tempAndhum", dataForPublishing.c_str());
  client.loop();
  delay(1000);
}"""
    add_code_block(code_level1)

    add_body_p(
        "Після запуску симуляції мікроконтролер ESP32 успішно підключився до віртуальної точки доступу Wokwi-GUEST "
        "(отримавши IP-адресу 10.10.0.2) та встановив з’єднання з брокером HiveMQ (ідентифікатор клієнта clientId-260). "
        "Схему з’єднання компонентів у середовищі Wokwi та виведення телеметрії у монітор послідовного порту (Temp: 24.00°C, Humidity: 40.0%) наведено на рисунку 1."
    )

    add_image_p(os.path.join(BASE_DIR, "1.png"), width_in=6.0)
    add_caption("Рисунок 1 – Схема з’єднання компонентів та робота проєкту Рівня 1 у симуляторі Wokwi")

    add_body_p(
        "Для перевірки прийому телеметрії на стороні клієнта у веб-інтерфейсі брокера HiveMQ Websockets Client "
        "було оформлено підписку на топік «topicName/tempAndhum». Як видно на рисунку 2, веб-клієнт стабільно отримує пакети "
        "з показниками температури та вологості «24.00 40.0» у реальному часі."
    )

    add_image_p(os.path.join(BASE_DIR, "2.png"), width_in=5.8)
    add_caption("Рисунок 2 – Отримання телеметрії у топіку topicName/tempAndhum у веб-клієнті HiveMQ (Рівень 1)")

    add_heading("2. Виконання завдання Рівня 2 (Варіант 5)")
    add_body_p(
        "Відповідно до індивідуального варіанта № 5 (таблиця завдань Рівня 2), було розроблено розширену кіберфізичну систему на базі ESP32, яка включає:"
    )
    add_body_p("1) Піроелектричний інфрачервоний датчик руху PIR Motion Sensor, підключений сигнальним виводом OUT до контакту GPIO 15.")
    add_body_p("2) Символьний рідкокристалічний дисплей LCD 1602 з I2C-адаптером (адреса 0x27), підключений лініями SDA до GPIO 21 та SCL до GPIO 22.")
    add_body_p(
        "3) Три повноколірні RGB-світлодіоди зі спільним катодом (COM підключено до GND): "
        "RGB #1 підключено до контактів GPIO 13 (R), GPIO 12 (G), GPIO 14 (B); "
        "RGB #2 — до контактів GPIO 27 (R), GPIO 26 (G), GPIO 25 (B); "
        "RGB #3 — до контактів GPIO 33 (R), GPIO 32 (G), GPIO 4 (B)."
    )
    add_body_p(
        "Алгоритм роботи програми передбачає періодичне опитування датчика руху PIR та публікацію його стану "
        "(«Motion detected (1)» або «No motion (0)») у топік «topic/dataSensor». Одночасно мікроконтролер підписаний на топіки керування "
        "«topicName/led» та «topic/color». При надходженні рядка колірної комбінації у форматі «red,green,blue» функція зворотного виклику callback() "
        "виводить отриманий текст на екран LCD 16x2, парсить кольори для кожного з трьох індикаторів та встановлює відповідні рівні на виводах R, G, B."
    )
    add_body_p("Повний код програми для завдання Рівня 2 (Варіант 5):")

    code_level2 = """#include <WiFi.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include "PubSubClient.h"

const char* ssid = "Wokwi-GUEST";
const char* password = "";
const char* mqttServer = "broker.mqttdashboard.com";
int port = 1883;

const int PIR_PIN = 15;

// Піни для 3-х RGB світлодіодів (R, G, B)
const int rgbPins[3][3] = {
  {13, 12, 14}, // RGB #1
  {27, 26, 25}, // RGB #2
  {33, 32, 4}   // RGB #3
};

LiquidCrystal_I2C lcd(0x27, 16, 2);
WiFiClient espClient;
PubSubClient client(espClient);

unsigned long lastMsg = 0;

void setRgbColor(int idx, String color) {
  color.trim();
  color.toLowerCase();
  int r = LOW, g = LOW, b = LOW;

  if (color == "red" || color == "r") {
    r = HIGH;
  } else if (color == "green" || color == "g") {
    g = HIGH;
  } else if (color == "blue" || color == "b") {
    b = HIGH;
  } else if (color == "yellow") {
    r = HIGH; g = HIGH;
  } else if (color == "cyan") {
    g = HIGH; b = HIGH;
  } else if (color == "magenta" || color == "purple") {
    r = HIGH; b = HIGH;
  } else if (color == "white") {
    r = HIGH; g = HIGH; b = HIGH;
  }

  digitalWrite(rgbPins[idx][0], r);
  digitalWrite(rgbPins[idx][1], g);
  digitalWrite(rgbPins[idx][2], b);
}

void wifiConnect() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
}

void callback(char* topic, byte* message, unsigned int length) {
  String stMessage;
  for (int i = 0; i < length; i++) {
    stMessage += (char)message[i];
  }
  stMessage.trim();

  Serial.print("Message arrived on topic: ");
  Serial.print(topic);
  Serial.print(". Message: ");
  Serial.println(stMessage);

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("MQTT Message:");
  lcd.setCursor(0, 1);
  lcd.print(stMessage);

  String cleanMsg = stMessage;
  cleanMsg.replace("(", "");
  cleanMsg.replace(")", "");

  int firstComma = cleanMsg.indexOf(',');
  if (firstComma != -1) {
    int secondComma = cleanMsg.indexOf(',', firstComma + 1);
    String c1 = cleanMsg.substring(0, firstComma);
    String c2 = (secondComma != -1) ? cleanMsg.substring(firstComma + 1, secondComma) : cleanMsg.substring(firstComma + 1);
    String c3 = (secondComma != -1) ? cleanMsg.substring(secondComma + 1) : "off";

    setRgbColor(0, c1);
    setRgbColor(1, c2);
    setRgbColor(2, c3);
  } else {
    if (cleanMsg == "red") {
      setRgbColor(0, "red"); setRgbColor(1, "off"); setRgbColor(2, "off");
    } else if (cleanMsg == "green") {
      setRgbColor(0, "off"); setRgbColor(1, "green"); setRgbColor(2, "off");
    } else if (cleanMsg == "blue") {
      setRgbColor(0, "off"); setRgbColor(1, "off"); setRgbColor(2, "blue");
    } else {
      setRgbColor(0, cleanMsg); setRgbColor(1, cleanMsg); setRgbColor(2, cleanMsg);
    }
  }
}

void mqttReconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    long r = random(10000);
    char clientId[50];
    sprintf(clientId, "clientId-v5-%ld", r);
    if (client.connect(clientId)) {
      Serial.print(clientId);
      Serial.println(" connected");
      client.subscribe("topic/color");
      client.subscribe("topicName/led");
    } else {
      delay(5000);
    }
  }
}

void setup() {
  Serial.begin(115200);
  pinMode(PIR_PIN, INPUT);

  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      pinMode(rgbPins[i][j], OUTPUT);
      digitalWrite(rgbPins[i][j], LOW);
    }
  }

  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("ESP32 MQTT Ready");

  wifiConnect();
  Serial.println("\\nWiFi connected, IP: " + WiFi.localIP().toString());

  client.setServer(mqttServer, port);
  client.setCallback(callback);
}

void loop() {
  if (!client.connected()) {
    mqttReconnect();
  }
  client.loop();

  unsigned long now = millis();
  if (now - lastMsg > 3000) {
    lastMsg = now;
    int motion = digitalRead(PIR_PIN);
    String payload = (motion == HIGH) ? "Motion detected (1)" : "No motion (0)";
    Serial.println("PIR Sensor: " + payload);
    client.publish("topic/dataSensor", payload.c_str());
  }
}"""
    add_code_block(code_level2)

    add_body_p(
        "Результати моделювання схеми Рівня 2 у середовищі Wokwi зображено на рисунку 3. "
        "Після відправлення MQTT-повідомлення «red,green,blue» у консолі зафіксовано рядок «Message arrived on topic: topicName/led. Message: red,green,blue», "
        "текст повідомлення відобразився на LCD-дисплеї 16x2, а три RGB-світлодіоди засвітилися відповідно червоним, зеленим та синім кольорами. "
        "При активації датчика руху PIR у консоль та брокер передається повідомлення «PIR Sensor: Motion detected (1)»."
    )

    add_image_p(os.path.join(BASE_DIR, "2 рівень.png"), width_in=6.0)
    add_caption("Рисунок 3 – Робота схеми Рівня 2 (Варіант 5) у Wokwi: виведення повідомлення на LCD 16x2 та світіння трьох RGB-світлодіодів")

    add_body_p(
        "На рисунку 4 показано вікно веб-клієнта HiveMQ під час виконання завдання Рівня 2: "
        "виконано публікацію повідомлення «red,green,blue» та отримано потік повідомлень «Motion detected (1)» за підпискою на топік «topic/dataSensor»."
    )

    add_image_p(os.path.join(BASE_DIR, "2 рівень HiveMQ.png"), width_in=5.8)
    add_caption("Рисунок 4 – Взаємодія через веб-клієнт HiveMQ для Рівня 2 (публікація кольорів та підписка на topic/dataSensor)")

    add_heading("Відповіді на контрольні питання")

    add_body_p("1. Структура, призначення та особливості застосування ESP32.", bold_prefix="")
    add_body_p(
        "ESP32 — це високоінтегрована система на кристалі (SoC) компанії Espressif Systems із низьким енергоспоживанням, "
        "призначена для побудови пристроїв Інтернету речей (IoT), переносної електроніки та систем автоматизації. "
        "До структури модуля ESP-WROOM-32 входять: двоядерний 32-бітний процесор Tensilica Xtensa LX6 (тактова частота 80–240 МГц), "
        "оперативна пам’ять SRAM (520 КБ), зовнішня Flash-пам’ять, радіомодулі Wi-Fi (802.11 b/g/n до 150 Мбіт/с) і Bluetooth (v4.2 BR/EDR та BLE), "
        "співпроцесор наднизького споживання (ULP), а також широкий набір периферійних інтерфейсів: GPIO, UART, SPI, I2C, I2S, АЦП, ЦАП, ШІМ та сенсорні входи. "
        "На платі розробника ESP32 DevKit V1 також розташований USB-UART конвертер CP2102 та стабілізатор напруги 3.3 В (до 800 мА). "
        "Особливістю є підтримка гнучких режимів сну (зокрема Deep Sleep зі споживанням до 20 мкА)."
    )

    add_body_p("2. MQTT протокол, його призначення та особливості обміну повідомленнями. Поле QoS.", bold_prefix="")
    add_body_p(
        "MQTT (Message Queuing Telemetry Transport) — це легковагий мережевий протокол прикладного рівня поверх TCP/IP, "
        "створений для обміну даними та телеметрією між пристроями з обмеженими обчислювальними ресурсами та в каналах із низькою пропускною здатністю. "
        "Обмін базується на чотирьох концептах: Публікація/Підписка (Publish/Subscribe), Повідомлення (Message), Топіки (Topics) та Брокер (Broker). "
        "Поле QoS (Quality of Service — рівень якості обслуговування) визначає гарантію доставки повідомлення між клієнтом і брокером і має 3 рівні: "
        "QoS 0 (At most once — щонайбільше один раз, без підтвердження доставки); "
        "QoS 1 (At least once — щонайменше один раз, доставка гарантується з підтвердженням PUBACK, можливі дублікати); "
        "QoS 2 (Exactly once — рівно один раз, найвищий рівень надійності через чотириетапне рукостискання без дублювання пакетів)."
    )

    add_body_p("3. Яким чином здійснюється підписка/публікація повідомлень за допомогою MQTT протокола.", bold_prefix="")
    add_body_p(
        "Усі клієнти встановлюють TCP-з’єднання з центральним MQTT-брокером (за замовчуванням порт 1883 без шифрування або 8883 через TLS). "
        "Клієнт-одержувач надсилає брокеру пакет SUBSCRIBE, вказуючи ієрархічну назву топіка (наприклад, «topicName/led» або «esp32/temperature») та бажаний рівень QoS. "
        "Клієнт-відправник формує пакет PUBLISH із назвою топіка, прапорцями (QoS, Retain) та корисним навантаженням (Payload) і передає його брокеру. "
        "Брокер приймає повідомлення, звіряє топік зі списком активних підписок і пересилає пакет усім підписаним на цей топік клієнтам."
    )

    add_body_p("4. Характеристики шини I2C. Обмін даними через I2C.", bold_prefix="")
    add_body_p(
        "I2C (Inter-Integrated Circuit) — це синхронна послідовна двопровідна шина передачі даних, розроблена компанією Philips для зв’язку інтегральних схем. "
        "Використовує дві двонаправлені лінії з відкритим стоком (підтягнуті резисторами до живлення): SDA (Serial Data — лінія даних) та SCL (Serial Clock — лінія тактування). "
        "Працює за архітектурою Master–Slave (ведучий–ведений), де кожен ведений пристрій має унікальну 7-бітну (або 10-бітну) адресу (наприклад, 0x27 для дисплея LCD1602). "
        "Стандартні швидкості передачі: 100 кбіт/с (Standard Mode), 400 кбіт/с (Fast Mode), до 1–3.4 Мбіт/с. "
        "Обмін починається умовою START від ведучого, передачею адреси веденого та біта операції (Читання/Запис), підтвердженням ACK від веденого, побайтовою передачею даних із підтвердженням кожного байта та завершується умовою STOP."
    )

    add_body_p("5. Бібліотека AsyncMqttClient.h, її призначення. Функції зворотного виклику (callback).", bold_prefix="")
    add_body_p(
        "Бібліотека AsyncMqttClient.h призначена для реалізації повністю асинхронного (неблокуючого) MQTT-клієнта на мікроконтролерах ESP32 та ESP8266 поверх бібліотеки AsyncTCP. "
        "Завдяки асинхронній архітектурі мережеві операції не блокують основний цикл програми loop() та підтримують обмін на всіх рівнях QoS (0, 1, 2). "
        "Робота бібліотеки побудована на функціях зворотного виклику (callbacks), які реєструються у setup() і викликаються автоматично при настанні відповідної події: "
        "onMqttConnect() — при успішному підключенні до брокера (використовується для оформлення підписок subscribe()); "
        "onMqttDisconnect() — при втраті зв’язку з брокером; "
        "onMqttSubscribe() та onMqttUnsubscribe() — при підтвердженні підписки/відписки брокером; "
        "onMqttPublish() — при підтвердженні публікації повідомлення; "
        "onMqttMessage() — при надходженні нового повідомлення у підписаний топік (містить назву топіка, масив даних payload, довжину len та властивості пакета)."
    )

    add_heading("Висновок")
    add_body_p(
        "У ході виконання лабораторної роботи № 5 я набув теоретичних і практичних навичок організації обміну даними для мікроконтролера ESP32 за допомогою протоколу MQTT. "
        "Було досліджено архітектуру системи «Публікація / Підписка», роль MQTT-брокера (на прикладі Mosquitto на Raspberry Pi та хмарного брокера HiveMQ), "
        "принципи адресації топіків та рівні якості обслуговування QoS."
    )
    add_body_p(
        "У середовищі симуляції Wokwi успішно реалізовано та протестовано два рівні завдань. "
        "У межах першого рівня розроблено систему дистанційного керування світлодіодом за підпискою на топік «topicName/led» та періодичної публікації показників температури і вологості з датчика DHT22 у топік «topicName/tempAndhum». "
        "У межах другого рівня (Варіант 5) спроєктовано та налагоджено комплексну схему з датчиком руху PIR Motion Sensor, I2C-дисплеєм LCD 16x2 та трьома RGB-світлодіодами, "
        "яка публікує дані про виявлення руху в топік «topic/dataSensor» та здійснює індикацію колірних команд формату (red,green,blue) на LCD-екрані й трьох RGB-світлодіодах."
    )

    doc.save(OUTPUT_DOCX)
    print(f"Report saved to {OUTPUT_DOCX}")

    # Patch footer1.xml to ensure student record book 230372 is set
    temp_zip = OUTPUT_DOCX + ".tmp"
    with zipfile.ZipFile(OUTPUT_DOCX, 'r') as zin:
        with zipfile.ZipFile(temp_zip, 'w', compression=zipfile.ZIP_DEFLATED) as zout:
            for item in zin.infolist():
                data = zin.read(item.filename)
                if item.filename == "word/footer1.xml":
                    xml_str = data.decode('utf-8')
                    xml_str = xml_str.replace("Заліковка", "230372")
                    data = xml_str.encode('utf-8')
                    print(f"Patched {item.filename}: replaced Заліковка with 230372")
                zout.writestr(item, data)
    os.replace(temp_zip, OUTPUT_DOCX)
    print("Footer successfully patched in docx!")


if __name__ == "__main__":
    create_report()
