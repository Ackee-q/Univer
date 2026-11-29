/*
 * Автоматизована система безконтактного вимірювання температури
 * на базі ESP32, ІЧ-давача MLX90614 та OLED-дисплея SSD1306
 * з передачею даних у хмару по протоколу MQTT (Adafruit IO / HiveMQ)
 */

#include <WiFi.h>
#include <Wire.h>
#include <EEPROM.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include <Adafruit_MLX90614.h>
#include <Fonts/FreeSerif9pt7b.h>
#include <Fonts/FreeSerif12pt7b.h>
#include <PubSubClient.h>

// Параметри Wi-Fi та хмарного MQTT-брокера (Adafruit IO / HiveMQ)
#define WIFI_SSID     "Wokwi-GUEST"
#define WIFI_PASS     ""
#define MQTT_SERVER   "broker.mqttdashboard.com"
#define MQTT_PORT     1883
#define IO_USERNAME   "gavryliuk_ki2"
#define IO_KEY        ""

// Параметри OLED-дисплея SSD1306 (128x64, I2C 0x3C)
#define SCREEN_WIDTH  128
#define SCREEN_HEIGHT 64
#define OLED_RESET    -1

// Піни керування (4 тактові кнопки + лазерний цілевказівник + ІЧ-канал)
#define MENU_PIN      18
#define UP_PIN        19
#define DOWN_PIN      23
#define MEASURE_PIN   4
#define LASER_PIN     2
#define IR_SIM_PIN    34

Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);
Adafruit_MLX90614 mlx = Adafruit_MLX90614();
WiFiClient espClient;
PubSubClient mqtt(espClient);

bool mlxHardwarePresent = false;
int menu = 0;
int celcius = 1;
int wifi = 1;
int body_temp = 1;
int patient_id = 3;
int display_on = 1;

unsigned long time_count = 0;
unsigned long last_button_ms = 0;
const unsigned long DEBOUNCE_MS = 180;
const unsigned long SLEEP_TIMEOUT_MS = 50000;

// Медіанна/усереднююча фільтрація показів ІЧ-давача MLX90614
void readFilteredTemperatures(float &bodyC, float &ambientC, float &bodyF, float &ambientF) {
  if (mlxHardwarePresent) {
    float sumObjF = 0.0f;
    float sumAmbF = 0.0f;
    const int samples = 5;
    for (int i = 0; i < samples; i++) {
      sumObjF += mlx.readObjectTempF();
      sumAmbF += mlx.readAmbientTempF();
      delay(10);
    }
    ambientF = sumAmbF / samples;
    // Калібрування ІЧ-випромінювання шкіри (емісійність e = 0.98)
    bodyF = (sumObjF / samples) + 4.5f;
    bodyC = (bodyF - 32.0f) / 1.8f;
    ambientC = (ambientF - 32.0f) / 1.8f;
  } else {
    // Режим емуляції шини MLX90614 у середовищі Wokwi (діапазон 35.0..40.0 °C)
    int adc = analogRead(IR_SIM_PIN);
    ambientC = 22.40f;
    bodyC = 35.20f + (adc / 4095.0f) * 4.30f;
    bodyF = bodyC * 1.8f + 32.0f;
    ambientF = ambientC * 1.8f + 32.0f;
  }
}

void connectCloudMQTT() {
  if (WiFi.status() != WL_CONNECTED) {
    WiFi.mode(WIFI_STA);
    WiFi.begin(WIFI_SSID, WIFI_PASS);
    unsigned long startAttempt = millis();
    while (WiFi.status() != WL_CONNECTED && (millis() - startAttempt < 10000)) {
      delay(250);
      Serial.print(".");
    }
    Serial.println();
  }

  if (WiFi.status() == WL_CONNECTED && !mqtt.connected()) {
    Serial.print("Connecting to Cloud MQTT (Adafruit IO feed structure)...");
    String clientId = "ESP32-MLX90614-" + String(random(1000, 9999));
    // Виправлена умова очікування з таймаутом (замість помилкового || у базовому коді)
    unsigned long entering_time = millis();
    while (!mqtt.connected() && (millis() - entering_time < 8000)) {
      if (mqtt.connect(clientId.c_str(), IO_USERNAME, IO_KEY)) {
        Serial.println(" connected!");
        break;
      }
      Serial.print(".");
      delay(500);
    }
  }
}

void home_page() {
  float body_tempC, ambient_tempC, body_tempF, ambient_tempF;
  readFilteredTemperatures(body_tempC, ambient_tempC, body_tempF, ambient_tempF);

  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setTextSize(1);
  display.setFont();
  display.setCursor(0, 0);
  if (body_temp)
    display.println("Body Temperature");
  else
    display.println("Ambient Temp");

  display.setFont(&FreeSerif12pt7b);
  display.setCursor(16, 40);
  if (body_temp && celcius) display.println(body_tempC, 2);
  else if (body_temp && !celcius) display.println(body_tempF, 2);
  else if (!body_temp && !celcius) display.println(ambient_tempF, 2);
  else display.println(ambient_tempC, 2);

  display.setCursor(82, 40);
  display.drawCircle(86, 26, 3, SSD1306_WHITE);
  if (celcius) display.println(" C");
  else display.println(" F");

  display.setFont();
  display.setCursor(0, 55);
  display.print("ID: P0");
  display.print(String(patient_id));

  display.setCursor(70, 55);
  if (wifi && WiFi.status() == WL_CONNECTED) display.println("WiFi: ON");
  else display.println("WiFi: OFF");

  display.display();
}

void scale_setup_page() {
  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setFont(&FreeSerif9pt7b);
  display.setCursor(0, 13);
  display.println("Temp Scale");
  display.setFont(&FreeSerif12pt7b);
  display.drawCircle(65, 25, 3, SSD1306_WHITE);
  display.drawRect(35, 25, 15, 15, SSD1306_WHITE);
  display.setCursor(70, 39);
  display.println("C");
  display.drawCircle(65, 45, 3, SSD1306_WHITE);
  display.drawRect(35, 45, 15, 15, SSD1306_WHITE);
  display.setCursor(70, 60);
  display.println("F");
  if (celcius) display.fillRect(37, 27, 11, 11, SSD1306_INVERSE);
  else display.fillRect(37, 47, 11, 11, SSD1306_INVERSE);
  display.display();
}

void wifi_setup_page() {
  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setFont(&FreeSerif9pt7b);
  display.setCursor(0, 13);
  display.println("WiFi Setup");
  display.setFont(&FreeSerif12pt7b);
  display.drawRect(10, 25, 15, 15, SSD1306_WHITE);
  display.setCursor(40, 39);
  display.println("Enable");
  display.drawRect(10, 45, 15, 15, SSD1306_WHITE);
  display.setCursor(40, 60);
  display.println("Disable");
  if (wifi) display.fillRect(12, 27, 11, 11, SSD1306_INVERSE);
  else display.fillRect(12, 47, 11, 11, SSD1306_INVERSE);
  display.display();
}

void temp_setup_page() {
  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setFont(&FreeSerif9pt7b);
  display.setCursor(0, 13);
  display.println("Temperature");
  display.setFont(&FreeSerif12pt7b);
  display.drawRect(10, 25, 15, 15, SSD1306_WHITE);
  display.setCursor(40, 39);
  display.println("Body");
  display.drawRect(10, 45, 15, 15, SSD1306_WHITE);
  display.setCursor(40, 60);
  display.println("Ambient");
  if (body_temp) display.fillRect(12, 27, 11, 11, SSD1306_INVERSE);
  else display.fillRect(12, 47, 11, 11, SSD1306_INVERSE);
  display.display();
}

void temp_write() {
  float body_tempC, ambient_tempC, body_tempF, ambient_tempF;
  readFilteredTemperatures(body_tempC, ambient_tempC, body_tempF, ambient_tempF);

  float valueToSend = body_temp ? (celcius ? body_tempC : body_tempF)
                                : (celcius ? ambient_tempC : ambient_tempF);

  String feedTopic = String(IO_USERNAME) + "/feeds/P0" + String(patient_id);
  String jsonTopic = String(IO_USERNAME) + "/feeds/telemetry";

  String valStr = String(valueToSend, 2);
  String jsonPayload = "{\"patient\":\"P0" + String(patient_id) +
                       "\",\"body_c\":" + String(body_tempC, 2) +
                       ",\"ambient_c\":" + String(ambient_tempC, 2) +
                       ",\"unit\":\"" + String(celcius ? "C" : "F") + "\"}";

  mqtt.publish(feedTopic.c_str(), valStr.c_str(), true);
  mqtt.publish(jsonTopic.c_str(), jsonPayload.c_str(), true);

  Serial.println("=== CLOUD TELEMETRY SENT ===");
  Serial.println("Feed: " + feedTopic + " -> " + valStr + (celcius ? " °C" : " °F"));
  Serial.println("JSON: " + jsonPayload);
}

void saveConfigIfChanged() {
  bool dirty = false;
  if (EEPROM.read(0) != celcius)   { EEPROM.write(0, celcius);   dirty = true; }
  if (EEPROM.read(1) != wifi)      { EEPROM.write(1, wifi);      dirty = true; }
  if (EEPROM.read(2) != body_temp) { EEPROM.write(2, body_temp); dirty = true; }
  if (EEPROM.read(3) != 0xA5)      { EEPROM.write(3, 0xA5);      dirty = true; }
  if (dirty) EEPROM.commit();
}

void setup() {
  Serial.begin(115200);
  pinMode(MENU_PIN, INPUT_PULLUP);
  pinMode(UP_PIN, INPUT_PULLUP);
  pinMode(DOWN_PIN, INPUT_PULLUP);
  pinMode(MEASURE_PIN, INPUT_PULLUP);
  pinMode(LASER_PIN, OUTPUT);
  digitalWrite(LASER_PIN, LOW);

  EEPROM.begin(64);
  if (EEPROM.read(3) == 0xA5) {
    celcius   = EEPROM.read(0);
    wifi      = EEPROM.read(1);
    body_temp = EEPROM.read(2);
  }

  Wire.begin(21, 22);
  Wire.beginTransmission(0x5A);
  if (Wire.endTransmission() == 0) {
    mlxHardwarePresent = mlx.begin();
  }
  Serial.println(mlxHardwarePresent ? "MLX90614 I2C sensor initialized (0x5A)"
                                    : "MLX90614 virtual sensor active (ADC GPIO34)");

  display.begin(SSD1306_SWITCHCAPVCC, 0x3C);
  mqtt.setServer(MQTT_SERVER, MQTT_PORT);

  home_page();

  if (wifi) {
    connectCloudMQTT();
    if (!mqtt.connected()) {
      display.clearDisplay();
      display.setTextColor(SSD1306_WHITE);
      display.setTextSize(1);
      display.setFont();
      display.setCursor(0, 20);
      display.println("No Internet Access!");
      display.display();
      delay(1500);
    }
  }
  time_count = millis();
  Serial.println("Contactless IR Thermometer Ready!");
}

void loop() {
  unsigned long now = millis();

  if (wifi) {
    if (WiFi.status() != WL_CONNECTED || !mqtt.connected()) {
      connectCloudMQTT();
    }
    mqtt.loop();
  } else if (WiFi.getMode() != WIFI_OFF) {
    WiFi.disconnect(true);
    WiFi.mode(WIFI_OFF);
  }

  if (now - last_button_ms > DEBOUNCE_MS) {
    if (!digitalRead(MENU_PIN)) {
      last_button_ms = now;
      time_count = now;
      if (!display_on) { display.ssd1306_command(SSD1306_DISPLAYON); display_on = 1; }
      menu++;
      if (menu > 3) {
        menu = 0;
        saveConfigIfChanged();
      }
      Serial.println("Menu switched to page: " + String(menu));
    } else if (!digitalRead(UP_PIN)) {
      last_button_ms = now;
      time_count = now;
      if (menu == 0) patient_id++;
      else if (menu == 1) celcius = 1;
      else if (menu == 2) wifi = 1;
      else if (menu == 3) body_temp = 1;
    } else if (!digitalRead(DOWN_PIN)) {
      last_button_ms = now;
      time_count = now;
      if (menu == 0 && patient_id > 1) patient_id--;
      else if (menu == 1) celcius = 0;
      else if (menu == 2) wifi = 0;
      else if (menu == 3) body_temp = 0;
    } else if (!digitalRead(MEASURE_PIN)) {
      last_button_ms = now;
      time_count = now;
      display.ssd1306_command(SSD1306_DISPLAYON);
      display_on = 1;
      digitalWrite(LASER_PIN, HIGH);
      Serial.println("Button MEASURE pressed -> Laser ON, reading MLX90614...");
      delay(400);
      digitalWrite(LASER_PIN, LOW);

      if (wifi && mqtt.connected()) {
        temp_write();
        display.clearDisplay();
        display.setTextColor(SSD1306_WHITE);
        display.setTextSize(1);
        display.setFont(&FreeSerif9pt7b);
        display.setCursor(18, 28);
        display.println("Data Sent!");
        display.setFont();
        display.setCursor(16, 46);
        display.print("Feed: io/P0" + String(patient_id));
        display.display();
        delay(1500);
      } else if (wifi) {
        display.clearDisplay();
        display.setTextColor(SSD1306_WHITE);
        display.setTextSize(1);
        display.setFont();
        display.setCursor(0, 20);
        display.println("No Internet access!");
        display.display();
        delay(1500);
      }
    }
  }

  if (display_on) {
    if (menu == 0) home_page();
    else if (menu == 1) scale_setup_page();
    else if (menu == 2) wifi_setup_page();
    else if (menu == 3) temp_setup_page();
  }

  if ((now - time_count >= SLEEP_TIMEOUT_MS) && display_on == 1) {
    display.ssd1306_command(SSD1306_DISPLAYOFF);
    display_on = 0;
    Serial.println("Entering power-saving standby (OLED OFF)");
  }

  delay(80);
}
