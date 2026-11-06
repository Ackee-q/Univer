[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml.Linq
Add-Type -AssemblyName System.Drawing

$baseDir = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
$srcDocx = Join-Path (Split-Path $baseDir -Parent) "Лабораторна 4\лаб4 Гаврилюк Владислав КІ-2-23-3.docx"
$outDocx = Join-Path $baseDir "лаб5 Гаврилюк Владислав КІ-2-23-3.docx"

if (Test-Path $outDocx) { Remove-Item $outDocx -Force }
Copy-Item $srcDocx $outDocx -Force

$wNsStr = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
$rNsStr = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
$wpNsStr = "http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
$aNsStr = "http://schemas.openxmlformats.org/drawingml/2006/main"
$picNsStr = "http://schemas.openxmlformats.org/drawingml/2006/picture"
$w = [System.Xml.Linq.XNamespace]$wNsStr

function Escape-Xml($s) {
    return [System.Security.SecurityElement]::Escape($s)
}

function New-HeadingXml($text) {
    $esc = Escape-Xml $text
    $xml = @"
<w:p xmlns:w="$wNsStr">
  <w:pPr>
    <w:spacing w:line="360" w:lineRule="auto" w:before="240" w:after="120" />
    <w:jc w:val="left" />
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" />
      <w:b />
      <w:sz w:val="28" />
      <w:szCs w:val="28" />
    </w:rPr>
    <w:t>$esc</w:t>
  </w:r>
</w:p>
"@
    return [System.Xml.Linq.XElement]::Parse($xml)
}

function New-BodyXml($text, $indent = $true, $bold = $false) {
    $esc = Escape-Xml $text
    $indXml = if ($indent) { '<w:ind w:firstLine="709" />' } else { '' }
    $bXml = if ($bold) { '<w:b />' } else { '' }
    $xml = @"
<w:p xmlns:w="$wNsStr">
  <w:pPr>
    <w:spacing w:line="360" w:lineRule="auto" w:after="120" />
    $indXml
    <w:jc w:val="both" />
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" />
      $bXml
      <w:sz w:val="28" />
      <w:szCs w:val="28" />
    </w:rPr>
    <w:t xml:space="preserve">$esc</w:t>
  </w:r>
</w:p>
"@
    return [System.Xml.Linq.XElement]::Parse($xml)
}

function New-CaptionXml($text) {
    $esc = Escape-Xml $text
    $xml = @"
<w:p xmlns:w="$wNsStr">
  <w:pPr>
    <w:spacing w:line="360" w:lineRule="auto" w:before="120" w:after="240" />
    <w:jc w:val="center" />
  </w:pPr>
  <w:r>
    <w:rPr>
      <w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" />
      <w:sz w:val="28" />
      <w:szCs w:val="28" />
    </w:rPr>
    <w:t>$esc</w:t>
  </w:r>
</w:p>
"@
    return [System.Xml.Linq.XElement]::Parse($xml)
}

function New-CodeBlockXml($codeText) {
    $lines = $codeText.Trim() -split "`r?`n"
    $pList = New-Object System.Text.StringBuilder
    foreach ($line in $lines) {
        $esc = Escape-Xml $line
        [void]$pList.Append(@"
      <w:p>
        <w:pPr>
          <w:spacing w:line="240" w:lineRule="auto" w:before="0" w:after="0" />
          <w:jc w:val="left" />
        </w:pPr>
        <w:r>
          <w:rPr>
            <w:rFonts w:ascii="Courier New" w:hAnsi="Courier New" w:cs="Courier New" />
            <w:sz w:val="19" />
            <w:szCs w:val="19" />
          </w:rPr>
          <w:t xml:space="preserve">$esc</w:t>
        </w:r>
      </w:p>
"@)
    }
    $xml = @"
<w:tbl xmlns:w="$wNsStr">
  <w:tblPr>
    <w:tblW w:w="9350" w:type="dxa" />
    <w:jc w:val="center" />
    <w:tblBorders>
      <w:top w:val="single" w:sz="6" w:space="0" w:color="BBBBBB" />
      <w:left w:val="single" w:sz="6" w:space="0" w:color="BBBBBB" />
      <w:bottom w:val="single" w:sz="6" w:space="0" w:color="BBBBBB" />
      <w:right w:val="single" w:sz="6" w:space="0" w:color="BBBBBB" />
    </w:tblBorders>
    <w:tblCellMar>
      <w:top w:w="100" w:type="dxa" />
      <w:left w:w="140" w:type="dxa" />
      <w:bottom w:w="100" w:type="dxa" />
      <w:right w:w="140" w:type="dxa" />
    </w:tblCellMar>
  </w:tblPr>
  <w:tblGrid>
    <w:gridCol w:w="9350" />
  </w:tblGrid>
  <w:tr>
    <w:tc>
      <w:tcPr>
        <w:tcW w:w="9350" w:type="dxa" />
        <w:shd w:val="clear" w:color="auto" w:fill="F5F5F5" />
      </w:tcPr>
$($pList.ToString())
    </w:tc>
  </w:tr>
</w:tbl>
"@
    return [System.Xml.Linq.XElement]::Parse($xml)
}

function New-ImageXml($imgPath, $rId, $picId, $widthIn = 6.0) {
    $img = [System.Drawing.Image]::FromFile($imgPath)
    $ratio = [double]$img.Height / [double]$img.Width
    $img.Dispose()
    $cx = [int]($widthIn * 914400)
    $cy = [int]($cx * $ratio)
    $xml = @"
<w:p xmlns:w="$wNsStr" xmlns:wp="$wpNsStr" xmlns:a="$aNsStr" xmlns:pic="$picNsStr" xmlns:r="$rNsStr">
  <w:pPr>
    <w:spacing w:before="200" w:after="80" />
    <w:jc w:val="center" />
  </w:pPr>
  <w:r>
    <w:drawing>
      <wp:inline distT="0" distB="0" distL="0" distR="0">
        <wp:extent cx="$cx" cy="$cy" />
        <wp:effectExtent l="0" t="0" r="0" b="0" />
        <wp:docPr id="$picId" name="Picture $picId" />
        <wp:cNvGraphicFramePr>
          <a:graphicFrameLocks noChangeAspect="1" />
        </wp:cNvGraphicFramePr>
        <a:graphic>
          <a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">
            <pic:pic>
              <pic:nvPicPr>
                <pic:cNvPr id="$picId" name="Picture $picId" />
                <pic:cNvPicPr>
                  <a:picLocks noChangeAspect="1" noChangeArrowheads="1" />
                </pic:cNvPicPr>
              </pic:nvPicPr>
              <pic:blipFill>
                <a:blip r:embed="$rId" />
                <a:stretch>
                  <a:fillRect />
                </a:stretch>
              </pic:blipFill>
              <pic:spPr bwMode="auto">
                <a:xfrm>
                  <a:off x="0" y="0" />
                  <a:ext cx="$cx" cy="$cy" />
                </a:xfrm>
                <a:prstGeom prst="rect">
                  <a:avLst />
                </a:prstGeom>
                <a:noFill />
              </pic:spPr>
            </pic:pic>
          </a:graphicData>
        </a:graphic>
      </wp:inline>
    </w:drawing>
  </w:r>
</w:p>
"@
    return [System.Xml.Linq.XElement]::Parse($xml)
}

$zip = [System.IO.Compression.ZipFile]::Open($outDocx, [System.IO.Compression.ZipArchiveMode]::Update)

# 1. Replace media images with our 4 images
$oldMedia = @($zip.Entries | Where-Object { $_.FullName -like "word/media/*" })
foreach ($m in $oldMedia) { $m.Delete() }

$images = @(
    @{ File = (Join-Path $baseDir "1.png"); Target = "media/image1.png"; rId = "rId11" },
    @{ File = (Join-Path $baseDir "2.png"); Target = "media/image2.png"; rId = "rId12" },
    @{ File = (Join-Path $baseDir "2 рівень.png"); Target = "media/image3.png"; rId = "rId13" },
    @{ File = (Join-Path $baseDir "2 рівень HiveMQ.png"); Target = "media/image4.png"; rId = "rId14" }
)

foreach ($imgInfo in $images) {
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $imgInfo.File, "word/" + $imgInfo.Target) | Out-Null
}

# 2. Update word/_rels/document.xml.rels
$relsEntry = $zip.GetEntry("word/_rels/document.xml.rels")
$relsEntry.Delete()
$newRelsEntry = $zip.CreateEntry("word/_rels/document.xml.rels")
$relsXmlStr = @"
<?xml version='1.0' encoding='UTF-8' standalone='yes'?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId8" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
  <Relationship Id="rId7" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml" Target="../customXml/item1.xml"/>
  <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/endnotes" Target="endnotes.xml"/>
  <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footnotes" Target="footnotes.xml"/>
  <Relationship Id="rId10" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/webSettings" Target="webSettings.xml"/>
  <Relationship Id="rId9" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable" Target="fontTable.xml"/>
  <Relationship Id="rId11" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image1.png"/>
  <Relationship Id="rId12" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image2.png"/>
  <Relationship Id="rId13" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image3.png"/>
  <Relationship Id="rId14" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image4.png"/>
</Relationships>
"@
$swRels = New-Object System.IO.StreamWriter($newRelsEntry.Open(), (New-Object System.Text.UTF8Encoding($false)))
$swRels.Write($relsXmlStr)
$swRels.Close()

# 3. Load and update word/document.xml
$docEntry = $zip.GetEntry("word/document.xml")
$srDoc = New-Object System.IO.StreamReader($docEntry.Open(), [System.Text.Encoding]::UTF8)
$xdoc = [System.Xml.Linq.XDocument]::Load($srDoc)
$srDoc.Close()

$body = $xdoc.Root.Element($w + "body")
$elements = @($body.Elements())
$sectPr = $elements[-1]

# Update Title Page: paragraph 9 -> "5", paragraph 13 -> Lab 5 title
$p9Runs = @($elements[9].Elements($w + "r"))
$p9Runs[1].Element($w + "t").Value = "5"

$p13Runs = @($elements[13].Elements($w + "r"))
$p13Runs[1].Element($w + "t").Value = "Організація передачі даних між ESP32 за допомогою протоколу MQTT. Використання одноплатної комп’ютерної системи Raspberry Pi в якості брокера передачі повідомлень"

# Remove all elements from index 29 onwards (including sectPr, which we re-add at the end)
for ($i = 29; $i -lt $elements.Count; $i++) {
    $elements[$i].Remove()
}

$codeLevel1 = @'
#include <WiFi.h>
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
  Serial.println("\nWiFi connected");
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
}
'@

$codeLevel2 = @'
#include <WiFi.h>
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
  Serial.println("\nWiFi connected, IP: " + WiFi.localIP().toString());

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
}
'@

# Append Lab 5 content
$body.Add((New-HeadingXml "Тема роботи"))
$body.Add((New-BodyXml "Організація передачі даних між ESP32 за допомогою протоколу MQTT. Використання одноплатної комп’ютерної системи Raspberry Pi в якості брокера передачі повідомлень."))

$body.Add((New-HeadingXml "Мета роботи"))
$body.Add((New-BodyXml "Набути теоретичних та практичних навичок по обміну даними із використанням протоколу MQTT; використанню одноплатної комп’ютерної системи Raspberry Pi та хмарних сервісів (HiveMQ) в якості брокера передачі повідомлень."))

$body.Add((New-HeadingXml "Завдання до лабораторної роботи (Рівень 1 та Рівень 2, Варіант 5)"))
$body.Add((New-BodyXml "Рівень 1:" $true $true))
$body.Add((New-BodyXml "1. Сформувати звіт, у якому дати відповідь на контрольні питання."))
$body.Add((New-BodyXml "2. Виконати приклад із пункту 6 методичних вказівок у середовищі Wokwi (підписка на керування світлодіодом у топіку topicName/led та публікація даних температури і вологості з датчика DHT22 у топік topicName/tempAndhum через брокер HiveMQ). Додати у звіт код програми та схеми з’єднання компонентів."))
$body.Add((New-BodyXml "Рівень 2 (Варіант 5):" $true $true))
$body.Add((New-BodyXml "Модифікувати проєкт у середовищі Wokwi згідно з індивідуальним варіантом № 5: використати датчик руху PIR Motion Sensor для публікації даних у топік «topic/dataSensor», підключити символьний дисплей LCD 16x2 (інтерфейс I2C) та 3 RGB-світлодіоди. Реалізувати підписку ESP32 на топік керування з форматом повідомлення (red,green,blue): при отриманні повідомлення здійснювати його виведення на LCD-дисплей та підсвітку кожного з трьох RGB-світлодіодів у відповідний колір."))

$body.Add((New-HeadingXml "Короткі теоретичні відомості"))
$body.Add((New-BodyXml "Модуль ESP32 DevKit V1 побудований на базі двоядерного мікроконтролера ESP-WROOM-32 компанії Espressif Systems (архітектура Tensilica Xtensa LX6 із тактовою частотою від 80 до 240 МГц) з інтегрованими контролерами Wi-Fi (802.11 b/g/n) та Bluetooth (v4.2 BR/EDR і BLE). Наявність вбудованого радіомодуля, багатої периферії (UART, SPI, I2C, I2S, ШІМ, АЦП, ЦАП) та режимів глибокого енергозбереження (Deep Sleep зі споживанням до 20 мкА) робить ESP32 оптимальною платформою для побудови вузлів кіберфізичних систем та Інтернету речей (IoT)."))
$body.Add((New-BodyXml "Протокол MQTT (Message Queuing Telemetry Transport) — це легковагий мережевий протокол прикладного рівня (поверх TCP/IP), що працює за асинхронною моделлю «Публікація / Підписка» (Publish / Subscribe). Усіма комунікаціями керує центральний вузол — MQTT-брокер (наприклад, локальний Mosquitto на Raspberry Pi або публічний брокер HiveMQ «broker.mqttdashboard.com»). Пристрої-клієнти не потребують знання IP-адрес один одного: видавець (Publisher) надсилає повідомлення у визначений іменований канал — топік (Topic), а брокер автоматично фільтрує і доставляє це повідомлення усім клієнтам-підписникам (Subscribers), які підписані на цей топік."))
$body.Add((New-BodyXml "Топіки у протоколі MQTT являють собою ієрархічні UTF-8 рядки, рівні яких розділяються прямим слешем «/» (наприклад, «topicName/led», «topicName/tempAndhum», «topic/dataSensor»). Назви топіків є чутливими до регістру символів."))

$body.Add((New-HeadingXml "Хід виконання роботи"))
$body.Add((New-HeadingXml "1. Виконання завдання Рівня 1 (базовий проєкт із датчиком DHT22 та світлодіодом)"))
$body.Add((New-BodyXml "На першому етапі у веб-симуляторі Wokwi було створено проєкт на базі мікроконтролера ESP32 DevKit V1. До цифрового виводу GPIO 32 через струмообмежувальний резистор підключено зелений світлодіод, а до виводу GPIO 15 — цифровий датчик температури та вологості DHT22 (виводи живлення підключено до 3V3 та GND)."))
$body.Add((New-BodyXml "Для роботи з мережевим протоколом MQTT у менеджері бібліотек Wokwi підключено бібліотеку «PubSubClient», а для опитування датчика DHT22 — бібліотеку «DHT sensor library for ESPx» (заголовковий файл DHTesp.h). В якості MQTT-брокера використано публічний сервер HiveMQ за адресою «broker.mqttdashboard.com» (порт 1883)."))
$body.Add((New-BodyXml "Повний лістинг програми для завдання Рівня 1 наведено нижче:"))
$body.Add((New-CodeBlockXml $codeLevel1))
$body.Add((New-BodyXml "Після запуску симуляції мікроконтролер ESP32 успішно підключився до віртуальної точки доступу Wokwi-GUEST (отримавши IP-адресу 10.10.0.2) та встановив з’єднання з брокером HiveMQ (ідентифікатор клієнта clientId-260). Схему з’єднання компонентів у середовищі Wokwi та виведення телеметрії у монітор послідовного порту (Temp: 24.00°C, Humidity: 40.0%) наведено на рисунку 1."))
$body.Add((New-ImageXml $images[0].File $images[0].rId 1 6.0))
$body.Add((New-CaptionXml "Рисунок 1 – Схема з’єднання компонентів та робота проєкту Рівня 1 у симуляторі Wokwi"))
$body.Add((New-BodyXml "Для перевірки прийому телеметрії на стороні клієнта у веб-інтерфейсі брокера HiveMQ Websockets Client було оформлено підписку на топік «topicName/tempAndhum». Як видно на рисунку 2, веб-клієнт стабільно отримує пакети з показниками температури та вологості «24.00 40.0» у реальному часі."))
$body.Add((New-ImageXml $images[1].File $images[1].rId 2 5.8))
$body.Add((New-CaptionXml "Рисунок 2 – Отримання телеметрії у топіку topicName/tempAndhum у веб-клієнті HiveMQ (Рівень 1)"))

$body.Add((New-HeadingXml "2. Виконання завдання Рівня 2 (Варіант 5)"))
$body.Add((New-BodyXml "Відповідно до індивідуального варіанта № 5 (таблиця завдань Рівня 2), було розроблено розширену кіберфізичну систему на базі ESP32, яка включає:"))
$body.Add((New-BodyXml "1) Піроелектричний інфрачервоний датчик руху PIR Motion Sensor, підключений сигнальним виводом OUT до контакту GPIO 15."))
$body.Add((New-BodyXml "2) Символьний рідкокристалічний дисплей LCD 1602 з I2C-адаптером (адреса 0x27), підключений лініями SDA до GPIO 21 та SCL до GPIO 22."))
$body.Add((New-BodyXml "3) Три повноколірні RGB-світлодіоди зі спільним катодом (COM підключено до GND): RGB #1 підключено до контактів GPIO 13 (R), GPIO 12 (G), GPIO 14 (B); RGB #2 — до контактів GPIO 27 (R), GPIO 26 (G), GPIO 25 (B); RGB #3 — до контактів GPIO 33 (R), GPIO 32 (G), GPIO 4 (B)."))
$body.Add((New-BodyXml "Алгоритм роботи програми передбачає періодичне опитування датчика руху PIR та публікацію його стану («Motion detected (1)» або «No motion (0)») у топік «topic/dataSensor». Одночасно мікроконтролер підписаний на топіки керування «topicName/led» та «topic/color». При надходженні рядка колірної комбінації у форматі «red,green,blue» функція зворотного виклику callback() виводить отриманий текст на екран LCD 16x2, парсить кольори для кожного з трьох індикаторів та встановлює відповідні рівні на виводах R, G, B."))
$body.Add((New-BodyXml "Повний код програми для завдання Рівня 2 (Варіант 5):"))
$body.Add((New-CodeBlockXml $codeLevel2))
$body.Add((New-BodyXml "Результати моделювання схеми Рівня 2 у середовищі Wokwi зображено на рисунку 3. Після відправлення MQTT-повідомлення «red,green,blue» у консолі зафіксовано рядок «Message arrived on topic: topicName/led. Message: red,green,blue», текст повідомлення відобразився на LCD-дисплеї 16x2, а три RGB-світлодіоди засвітилися відповідно червоним, зеленим та синім кольорами. При активації датчика руху PIR у консоль та брокер передається повідомлення «PIR Sensor: Motion detected (1)»."))
$body.Add((New-ImageXml $images[2].File $images[2].rId 3 6.0))
$body.Add((New-CaptionXml "Рисунок 3 – Робота схеми Рівня 2 (Варіант 5) у Wokwi: виведення повідомлення на LCD 16x2 та світіння трьох RGB-світлодіодів"))
$body.Add((New-BodyXml "На рисунку 4 показано вікно веб-клієнта HiveMQ під час виконання завдання Рівня 2: виконано публікацію повідомлення «red,green,blue» та отримано потік повідомлень «Motion detected (1)» за підпискою на топік «topic/dataSensor»."))
$body.Add((New-ImageXml $images[3].File $images[3].rId 4 5.8))
$body.Add((New-CaptionXml "Рисунок 4 – Взаємодія через веб-клієнт HiveMQ для Рівня 2 (публікація кольорів та підписка на topic/dataSensor)"))

$body.Add((New-HeadingXml "Відповіді на контрольні питання"))
$body.Add((New-BodyXml "1. Структура, призначення та особливості застосування ESP32." $true $true))
$body.Add((New-BodyXml "ESP32 — це високоінтегрована система на кристалі (SoC) компанії Espressif Systems із низьким енергоспоживанням, призначена для побудови пристроїв Інтернету речей (IoT), переносної електроніки та систем автоматизації. До структури модуля ESP-WROOM-32 входять: двоядерний 32-бітний процесор Tensilica Xtensa LX6 (тактова частота 80–240 МГц), оперативна пам’ять SRAM (520 КБ), зовнішня Flash-пам’ять, радіомодулі Wi-Fi (802.11 b/g/n до 150 Мбіт/с) і Bluetooth (v4.2 BR/EDR та BLE), співпроцесор наднизького споживання (ULP), а також широкий набір периферійних інтерфейсів: GPIO, UART, SPI, I2C, I2S, АЦП, ЦАП, ШІМ та сенсорні входи. На платі розробника ESP32 DevKit V1 також розташований USB-UART конвертер CP2102 та стабілізатор напруги 3.3 В (до 800 мА). Особливістю є підтримка гнучких режимів сну (зокрема Deep Sleep зі споживанням до 20 мкА)."))

$body.Add((New-BodyXml "2. MQTT протокол, його призначення та особливості обміну повідомленнями. Поле QoS." $true $true))
$body.Add((New-BodyXml "MQTT (Message Queuing Telemetry Transport) — це легковагий мережевий протокол прикладного рівня поверх TCP/IP, створений для обміну даними та телеметрією між пристроями з обмеженими обчислювальними ресурсами та в каналах із низькою пропускною здатністю. Обмін базується на чотирьох концептах: Публікація/Підписка (Publish/Subscribe), Повідомлення (Message), Топіки (Topics) та Брокер (Broker). Поле QoS (Quality of Service — рівень якості обслуговування) визначає гарантію доставки повідомлення між клієнтом і брокером і має 3 рівні: QoS 0 (At most once — щонайбільше один раз, без підтвердження доставки); QoS 1 (At least once — щонайменше один раз, доставка гарантується з підтвердженням PUBACK, можливі дублікати); QoS 2 (Exactly once — рівно один раз, найвищий рівень надійності через чотириетапне рукостискання без дублювання пакетів)."))

$body.Add((New-BodyXml "3. Яким чином здійснюється підписка/публікація повідомлень за допомогою MQTT протокола." $true $true))
$body.Add((New-BodyXml "Усі клієнти встановлюють TCP-з’єднання з центральним MQTT-брокером (за замовчуванням порт 1883 без шифрування або 8883 через TLS). Клієнт-одержувач надсилає брокеру пакет SUBSCRIBE, вказуючи ієрархічну назву топіка (наприклад, «topicName/led» або «esp32/temperature») та бажаний рівень QoS. Клієнт-відправник формує пакет PUBLISH із назвою топіка, прапорцями (QoS, Retain) та корисним навантаженням (Payload) і передає його брокеру. Брокер приймає повідомлення, звіряє топік зі списком активних підписок і пересилає пакет усім підписаним на цей топік клієнтам."))

$body.Add((New-BodyXml "4. Характеристики шини I2C. Обмін даними через I2C." $true $true))
$body.Add((New-BodyXml "I2C (Inter-Integrated Circuit) — це синхронна послідовна двопровідна шина передачі даних, розроблена компанією Philips для зв’язку інтегральних схем. Використовує дві двонаправлені лінії з відкритим стоком (підтягнуті резисторами до живлення): SDA (Serial Data — лінія даних) та SCL (Serial Clock — лінія тактування). Працює за архітектурою Master–Slave (ведучий–ведений), де кожен ведений пристрій має унікальну 7-бітну (або 10-бітну) адресу (наприклад, 0x27 для дисплея LCD1602). Стандартні швидкості передачі: 100 кбіт/с (Standard Mode), 400 кбіт/с (Fast Mode), до 1–3.4 Мбіт/с. Обмін починається умовою START від ведучого, передачею адреси веденого та біта операції (Читання/Запис), підтвердженням ACK від веденого, побайтовою передачею даних із підтвердженням кожного байта та завершується умовою STOP."))

$body.Add((New-BodyXml "5. Бібліотека AsyncMqttClient.h, її призначення. Функції зворотного виклику (callback)." $true $true))
$body.Add((New-BodyXml "Бібліотека AsyncMqttClient.h призначена для реалізації повністю асинхронного (неблокуючого) MQTT-клієнта на мікроконтролерах ESP32 та ESP8266 поверх бібліотеки AsyncTCP. Завдяки асинхронній архітектурі мережеві операції не блокують основний цикл програми loop() та підтримують обмін на всіх рівнях QoS (0, 1, 2). Робота бібліотеки побудована на функціях зворотного виклику (callbacks), які реєструються у setup() і викликаються автоматично при настанні відповідної події: onMqttConnect() — при успішному підключенні до брокера (використовується для оформлення підписок subscribe()); onMqttDisconnect() — при втраті зв’язку з брокером; onMqttSubscribe() та onMqttUnsubscribe() — при підтвердженні підписки/відписки брокером; onMqttPublish() — при підтвердженні публікації повідомлення; onMqttMessage() — при надходженні нового повідомлення у підписаний топік (містить назву топіка, масив даних payload, довжину len та властивості пакета)."))

$body.Add((New-HeadingXml "Висновок"))
$body.Add((New-BodyXml "У ході виконання лабораторної роботи № 5 я набув теоретичних і практичних навичок організації обміну даними для мікроконтролера ESP32 за допомогою протоколу MQTT. Було досліджено архітектуру системи «Публікація / Підписка», роль MQTT-брокера (на прикладі Mosquitto на Raspberry Pi та хмарного брокера HiveMQ), принципи адресації топіків та рівні якості обслуговування QoS."))
$body.Add((New-BodyXml "У середовищі симуляції Wokwi успішно реалізовано та протестовано два рівні завдань. У межах першого рівня розроблено систему дистанційного керування світлодіодом за підпискою на топік «topicName/led» та періодичної публікації показників температури і вологості з датчика DHT22 у топік «topicName/tempAndhum». У межах другого рівня (Варіант 5) спроєктовано та налагоджено комплексну схему з датчиком руху PIR Motion Sensor, I2C-дисплеєм LCD 16x2 та трьома RGB-світлодіодами, яка публікує дані про виявлення руху в топік «topic/dataSensor» та здійснює індикацію колірних команд формату (red,green,blue) на LCD-екрані й трьох RGB-світлодіодах."))

# Re-add sectPr at the very end
$body.Add($sectPr)

$docEntry.Delete()
$newDocEntry = $zip.CreateEntry("word/document.xml")
$swDoc = New-Object System.IO.StreamWriter($newDocEntry.Open(), (New-Object System.Text.UTF8Encoding($false)))
$xdoc.Save($swDoc)
$swDoc.Close()

$zip.Dispose()
Write-Output "Successfully generated: $outDocx"
