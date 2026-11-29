[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml.Linq
Add-Type -AssemblyName System.Drawing

$baseDir = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
$srcDocx = Join-Path (Split-Path $baseDir -Parent) "Лабораторна 5\Гаврилюк КІ2-23-3 Лабораторна 5.docx"
$outDocx1 = Join-Path $baseDir "Гаврилюк КІ2-23-3 Лабораторна 6.docx"
$outDocx2 = Join-Path $baseDir "лаб6 Гаврилюк Владислав КІ-2-23-3.docx"

if (Test-Path $outDocx1) { Remove-Item $outDocx1 -Force }
Copy-Item $srcDocx $outDocx1 -Force

$wNsStr = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
$rNsStr = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
$wpNsStr = "http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing"
$aNsStr = "http://schemas.openxmlformats.org/drawingml/2006/main"
$picNsStr = "http://schemas.openxmlformats.org/drawingml/2006/picture"
$w = [System.Xml.Linq.XNamespace]$wNsStr

function Escape-Xml($s) {
    return [System.Security.SecurityElement]::Escape($s)
}

function New-HeadingXml($text, $pageBreakBefore = $false) {
    $esc = Escape-Xml $text
    $pbXml = if ($pageBreakBefore) { '<w:pageBreakBefore />' } else { '' }
    $xml = @"
<w:p xmlns:w="$wNsStr">
  <w:pPr>
    $pbXml
    <w:spacing w:line="360" w:lineRule="auto" w:before="200" w:after="100" />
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
    <w:spacing w:line="360" w:lineRule="auto" w:after="100" />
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
    <w:spacing w:line="360" w:lineRule="auto" w:before="100" w:after="200" />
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

function New-ImageXml($imgPath, $rId, $picId, $widthIn = 6.2) {
    $img = [System.Drawing.Image]::FromFile($imgPath)
    $ratio = [double]$img.Height / [double]$img.Width
    $img.Dispose()
    $cx = [int]($widthIn * 914400)
    $cy = [int]($cx * $ratio)
    $xml = @"
<w:p xmlns:w="$wNsStr" xmlns:wp="$wpNsStr" xmlns:a="$aNsStr" xmlns:pic="$picNsStr" xmlns:r="$rNsStr">
  <w:pPr>
    <w:spacing w:before="180" w:after="60" />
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

$zip = [System.IO.Compression.ZipFile]::Open($outDocx1, [System.IO.Compression.ZipArchiveMode]::Update)

# 1. Replace media images with our 7 screenshots
$oldMedia = @($zip.Entries | Where-Object { $_.FullName -like "word/media/*" })
foreach ($m in $oldMedia) { $m.Delete() }

$images = @(
    @{ File = (Join-Path $baseDir "fig1_ex1_flow.png"); Target = "media/image1.png"; rId = "rId11" },
    @{ File = (Join-Path $baseDir "fig2_ex1_dash.png"); Target = "media/image2.png"; rId = "rId12" },
    @{ File = (Join-Path $baseDir "fig3_ex2_flow.png"); Target = "media/image3.png"; rId = "rId13" },
    @{ File = (Join-Path $baseDir "fig4_ex3_flow.png"); Target = "media/image4.png"; rId = "rId14" },
    @{ File = (Join-Path $baseDir "fig5_ex3_dash.png"); Target = "media/image5.png"; rId = "rId15" },
    @{ File = (Join-Path $baseDir "fig6_var3_flow.png"); Target = "media/image6.png"; rId = "rId16" },
    @{ File = (Join-Path $baseDir "fig7_var3_dash.png"); Target = "media/image7.png"; rId = "rId17" }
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
  <Relationship Id="rId15" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image5.png"/>
  <Relationship Id="rId16" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image6.png"/>
  <Relationship Id="rId17" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image7.png"/>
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

# Update Title Page: paragraph 9 -> "6", paragraph 13 -> Lab 6 title
$p9Runs = @($elements[9].Elements($w + "r"))
$p9Runs[1].Element($w + "t").Value = "6"

$p13Runs = @($elements[13].Elements($w + "r"))
$p13Runs[1].Element($w + "t").Value = "Реалізація сценаріїв автоматизації управління пристроями в Node red. Управління пристроями, під’єднаними до системи на кристалі ESP32 через протокол MQTT"

# Remove all elements from index 27 onwards (keeping title page elements 0..26, and re-adding sectPr at the end)
for ($i = 27; $i -lt $elements.Count; $i++) {
    $elements[$i].Remove()
}

$codeFnDate = @'
// створюємо об'єкт типу Date
// в аргументах пишемо мілісекунди - беруться з payload
var date1 = new Date(msg.payload);
// відображення дати у вигляді символьного рядку
msg.payload = 'Дата початку: ' + date1.toLocaleString();
return msg;
'@

$codeEsp32Ex3 = @'
#include <WiFi.h>
extern "C" {
  #include "freertos/FreeRTOS.h"
  #include "freertos/timers.h"
}
#include <AsyncMqttClient.h>
#include <OneWire.h>
#include <DallasTemperature.h>

#define WIFI_SSID "REPLACE_WITH_YOUR_SSID"
#define WIFI_PASSWORD "REPLACE_WITH_YOUR_PASSWORD"
#define MQTT_HOST IPAddress(192, 168, 1, 100)
#define MQTT_PORT 1883

AsyncMqttClient mqttClient;
TimerHandle_t mqttReconnectTimer;
TimerHandle_t wifiReconnectTimer;

unsigned long previousMillis = 0;
const long interval = 10000;
const int ledPin = 25;
int ledState = LOW;
const int oneWireBus = 27;
OneWire oneWire(oneWireBus);
DallasTemperature sensors(&oneWire);

const int buttonPin = 32;
int buttonState;
int lastButtonState = LOW;
unsigned long lastDebounceTime = 0;
unsigned long debounceDelay = 50;

void onMqttConnect(bool sessionPresent) {
  uint16_t packetIdSub = mqttClient.subscribe("esp32/led", 0);
}

void onMqttMessage(char* topic, char* payload, AsyncMqttClientMessageProperties properties, size_t len, size_t index, size_t total) {
  String messageTemp;
  for (int i = 0; i < len; i++) {
    messageTemp += (char)payload[i];
  }
  if (strcmp(topic, "esp32/led") == 0) {
    if (messageTemp == "on") {
      digitalWrite(ledPin, HIGH);
    } else if (messageTemp == "off") {
      digitalWrite(ledPin, LOW);
    }
  }
}
'@

$codeVar3Weekend = @'
var d = new Date();
var day = d.getDay(); // 0 = Неділя, 6 = Субота
var isWeekend = (day === 0 || day === 6);

// Підтримка режиму тестування вихідного дня:
if (flow.get('force_weekend') !== undefined) {
    isWeekend = flow.get('force_weekend');
}

if (isWeekend) {
    node.status({fill:'green', shape:'dot', text:'Вихідний день: сценарій активний'});
    return msg;
} else {
    node.status({fill:'yellow', shape:'ring', text:'Будній день: сценарій вимкнено'});
    return null;
}
'@

# Append Lab 6 content
$body.Add((New-HeadingXml "Тема роботи" $true))
$body.Add((New-BodyXml "Реалізація сценаріїв автоматизації управління пристроями в Node red. Управління пристроями, під’єднаними до системи на кристалі ESP32 через протокол MQTT."))

$body.Add((New-HeadingXml "Мета роботи"))
$body.Add((New-BodyXml "Оволодіти навиками розробки сценаріїв в середовищі Node red та управління пристроями, під’єднаними до системи на кристалі ESP32, через протокол MQTT."))

$body.Add((New-BodyXml "Рівень 1:" $true $true))
$body.Add((New-BodyXml "1. Сформувати звіт, у якому дати відповідь на контрольні питання."))
$body.Add((New-BodyXml "2. Виконати приклади 1–3 із лабораторної роботи у середовищі Node-RED та з використанням MQTT-брокера Mosquitto. Додати у звіт скріншоти потоків програми в Node-RED та скріншоти результатів роботи прикладів на панелі Dashboard."))

$body.Add((New-BodyXml "Рівень 2 (Варіант 3):" $true $true))
$body.Add((New-BodyXml "Реалізувати в Node-RED сценарій згідно з індивідуальним варіантом № 3: в системі автоматизації наявні датчик вимірювання освітленості, реле та димер регулювання яскравості освітлення. Передбачити виконання сценаріїв: якщо на вулиці темно, то закриваються штори (спрацьовує реле на заданий період часу) та регулюється яскравість димера. Даний сценарій активний тільки для вихідних днів. Передбачити можливість повної деактивації всіх сценаріїв."))

$body.Add((New-HeadingXml "Хід роботи"))

$body.Add((New-BodyXml "Для виконання лабораторної роботи було розгорнуто середовище Node.js, встановлено платформу візуального потокового програмування Node-RED (доступну за локальною адресою http://127.0.0.1:1880) та запущено локальний MQTT-брокер Eclipse Mosquitto на порту 1883. За допомогою менеджера палітри встановлено пакет «node-red-dashboard» для побудови веб-інтерфейсу користувача (http://127.0.0.1:1880/ui), а також додаткові пакети «node-red-contrib-loop-processing» і «node-red-contrib-counter»."))

$body.Add((New-BodyXml "На першому етапі реалізовано потік Прикладу 1 для ознайомлення з базовими вузлами Node-RED, панеллю керування Dashboard та сторожовим таймером Trigger. Вузол типу inject («Початок») кожні 5 секунд генерує мітку часу timestamp у тему topic1. Ланцюг із чотирьох вузлів затримки delay («delay 1s»...«delay 4s») та п’яти вузлів change («set1»...«set5») послідовно формує текстові повідомлення від «один» до «п’ять». Одночасно мітка часу надходить у вузол function («ДатаЧас»), який перетворює значення timestamp у локальний формат дати й часу:"))
$body.Add((New-CodeBlockXml $codeFnDate))

$body.Add((New-BodyXml "До виходу вузла «ДатаЧас» підключено вузол налагодження Debug2 та елемент веб-інтерфейсу ui_text («Дата»). Для керування температурою створено повзунок ui_slider («Задана температура», діапазон 0–100), вихід якого підключено до кругового індикатора ui_gauge («gauge»), голосового синтезатора ui_audio («audio out» через функцію перетворення числа в рядок «В текст») та логічного вузла switch. Якщо значення перебуває в межах 0..50, спрацьовує вузол change («Norma»), який встановлює текст кнопки ui_button рівним «НОРМА» та зелений колір фону (msg.color = GREEN). Якщо значення перевищує 50 (≥ 51), вузол «Alarm» змінює напис кнопки на «АВАРІЯ» та встановлює червоний колір (RED). Нижче у цьому ж потоці реалізовано сторожовий таймер на базі вузла trigger («триггер 3s»), який очікує 3 секунди після надходження повідомлення і видає «0» на панель debug 7, якщо не надійшло нове повідомлення або команда скидання msg.reset. Загальний вигляд потоку Прикладу 1 та виведені повідомлення у вікні Debug зображено на рисунку 1."))
$body.Add((New-ImageXml $images[0].File $images[0].rId 1 6.2))
$body.Add((New-CaptionXml "Рисунок 1 – Потік Прикладу 1 у редакторі Node-RED та робота вузлів ДатаЧас і Trigger у панелі Debug"))

$body.Add((New-BodyXml "Сформований веб-інтерфейс користувача на сторінці Node-RED Dashboard («Закладка 1» -> «Група 1») із поточною датою початку, заданою температурою 35 одиниць на шкалі gauge та активним зеленим індикатором стану «НОРМА» наведено на рисунку 2."))
$body.Add((New-ImageXml $images[1].File $images[1].rId 2 5.8))
$body.Add((New-CaptionXml "Рисунок 2 – Веб-інтерфейс панелі керування Dashboard для Прикладу 1 (індикатор температури та статус НОРМА)"))

$body.Add((New-BodyXml "На другому етапі розроблено потік Прикладу 2 для автоматизації освітлення на основі даних від MQTT-датчика руху («Hall Motion Sensor», топік home/state/motion), датчика вуличної освітленості («Hall Light Sensor», топік home/state/light) та димера керування яскравістю ламп («Hall Light Dimmer», топік home/command/dimmer). Повідомлення від датчика освітленості перевіряються вузлом switch («Light Threshold Selector»): якщо освітленість менша за 10 люкс (на вулиці темно), вузол change («Enable Light») записує у контекст потоку змінну flow.Light_enabled = 'yes', а якщо ≥ 10 люкс — вузол «Disable Light» записує 'no'. Для автоматичної зміни яскравості за часом доби створено два вузли inject за розкладом: о 06:00 ранку («Normal Brightness at 6 00») змінній контексту flow.Light_Brightness присвоюється значення 100 (повна потужність), а о 21:00 вечора («Reduce Brightness at 21 00») — значення 1 (режим нічного підсвічування)."))

$body.Add((New-BodyXml "В основному ланцюзі при надходженні повідомлення «open» від датчика руху вузол «movement detect?» пропускає сигнал далі на вузол «Light Enable?», який перевіряє умову flow.Light_enabled == 'yes'. Якщо на вулиці темно, вузол «Light adjustment» зчитує поточне значення flow.Light_Brightness (100 або 1) і публікує його в топік димера home/command/dimmer. Для автоматичного вимкнення світла через 8 секунд після припинення руху паралельно підключено вузол trigger («Switch off delay»), який скидається повідомленням «open», а після повідомлення «close» відраховує 8 секунд і відправляє на димер значення «0». Роботу потоку Прикладу 2 та результати тестування у панелі Debug показано на рисунку 3."))
$body.Add((New-ImageXml $images[2].File $images[2].rId 3 6.2))
$body.Add((New-CaptionXml "Рисунок 3 – Потік автоматизації освітлення (Приклад 2) та перевірка контекстних змінних і керування димером у Debug"))

$body.Add((New-BodyXml "На третьому етапі виконано Приклад 3 — інтеграцію мікроконтролера ESP32 із середовищем Node-RED через протокол MQTT. Мікроконтролер ESP32 зчитує температуру з цифрового датчика DS18B20 (шина OneWire на GPIO 27) і кожні 10 секунд публікує значення у топік «esp32/temperature». При натисканні апаратної кнопки (GPIO 32 із програмним захистом від брязкоту контактів) ESP32 публікує стан «on» або «off» у топік «esp32/led/toggle», а також підписаний на топік «esp32/led» для керування світлодіодом на контакті GPIO 25. Основний фрагмент коду прошивки ESP32 наведено нижче:"))
$body.Add((New-CodeBlockXml $codeEsp32Ex3))

$body.Add((New-BodyXml "У середовищі Node-RED імпортовано та налаштовано потік Прикладу 3: вузол mqtt in («esp32/temperature») передає отримані значення температури на графік ui_chart («Temperature») та у консоль налагодження, а вузол mqtt in («esp32/led/toggle») синхронізує стан перемикача ui_switch («LED»), який публікує команди керування у вихідний вузол mqtt out («esp32/led»). Схему потоку Прикладу 3 та отримані температурні дані (24.5 °C) у панелі Debug наведено на рисунку 4, а вигляд веб-панелі «Dashboard ESP32» із графіком температури та увімкненим перемикачем LED — на рисунку 5."))
$body.Add((New-ImageXml $images[3].File $images[3].rId 4 6.2))
$body.Add((New-CaptionXml "Рисунок 4 – Потік Прикладу 3 для взаємодії з ESP32 через MQTT у редакторі Node-RED"))

$body.Add((New-ImageXml $images[4].File $images[4].rId 5 5.8))
$body.Add((New-CaptionXml "Рисунок 5 – Відображення графіка температури DS18B20 та перемикача світлодіода LED на панелі Dashboard ESP32"))

$body.Add((New-BodyXml "Для виконання завдання Рівня 2 згідно з варіантом № 3 розроблено комплексну систему автоматизації керування шторами та димером освітлення з можливістю повної деактивації сценаріїв та перевіркою вихідного дня. На панелі керування створено головний перемикач ui_switch («Система автоматизації (Активна)»), який записує логічний стан true або false у змінну потоку flow.system_active. Усі вхідні показники освітленості від MQTT-датчика (топік home/state/light_v3) або повзунка панелі Dashboard (0–1000 люкс) спочатку проходять через блокуючий вузол switch («Система активна?»), який пропускає повідомлення лише за умови flow.system_active == true. Якщо користувач вимикає головний перемикач, усі автоматичні сценарії миттєво деактивуються."))

$body.Add((New-BodyXml "Далі повідомлення надходить у функціональний вузол «Перевірка дня тижня (Вихідні?)», який за допомогою методу Date.getDay() визначає поточний день тижня (0 — неділя, 6 — субота) та пропускає керуючий сигнал виключно у вихідні дні (також передбачено змінну flow.force_weekend для тестування сценарію у будь-який день тижня):"))
$body.Add((New-CodeBlockXml $codeVar3Weekend))

$body.Add((New-BodyXml "Якщо сценарій активний і поточний день є вихідним, вузол switch («Темно на вулиці? (< 50 лк)») перевіряє рівень освітленості. Якщо освітленість падає нижче 50 люкс (на вулиці темно), одночасно запускаються дві дії: 1) вузол trigger («Реле закриття штор (5 сек)») негайно формує команду увімкнення приводу штор «RELAY_ON» у топік home/command/curtains та на індикатор панелі Dashboard, а рівно через 5 секунд автоматично надсилає команду зупинки реле «RELAY_OFF»; 2) вузол change («Димер 80% (вечір)») встановлює вечірню яскравість освітлення на рівні 80% і публікує її в топік димера home/command/dimmer_v3. Повну схему потоку Варіанта 3 та протокол спрацювання реле штор (RELAY_ON -> 5 сек -> RELAY_OFF) і димера (80%) у вікні Debug зображено на рисунку 6, а інтерфейс керування на панелі Dashboard — на рисунку 7."))
$body.Add((New-ImageXml $images[5].File $images[5].rId 6 6.2))
$body.Add((New-CaptionXml "Рисунок 6 – Потік Рівня 2 (Варіант 3): перевірка активності системи, вихідного дня та робота реле закриття штор"))

$body.Add((New-ImageXml $images[6].File $images[6].rId 7 5.8))
$body.Add((New-CaptionXml "Рисунок 7 – Веб-панель Dashboard для Варіанта 3 під час спрацювання реле закриття штор (RELAY_ON при 25 люкс)"))

$body.Add((New-HeadingXml "Відповіді на контрольні питання"))

$body.Add((New-BodyXml "1. Що таке Node-RED?" $true $true))
$body.Add((New-BodyXml "Node-RED — це візуальне середовище потокового програмування з відкритим вихідним кодом, побудоване на базі платформи Node.js (розроблене компанією IBM), яке призначене для швидкого об’єднання апаратних пристроїв, мережевих протоколів, API та онлайн-сервісів у єдині сценарії автоматизації за допомогою браузерного графічного редактора."))

$body.Add((New-BodyXml "2. Які задачі можна вирішувати в області кіберфізичних систем та Інтернету речей із використанням Node-RED?" $true $true))
$body.Add((New-BodyXml "За допомогою Node-RED вирішуються задачі збору, фільтрації та агрегації телеметрії з розподілених сенсорних мереж (через MQTT, Modbus, CoAP, HTTP, WebSocket), реалізації логіки автоматичного керування виконавчими механізмами (реле, димерами, приводами) за розкладом або подіями, побудови операторських веб-панелей моніторингу та керування (Dashboard), інтеграції з хмарними базами даних, месенджерами та системами сповіщення про аварійні стани."))

$body.Add((New-BodyXml "3. Парадигма та принципи програмування в середовищі Node-RED." $true $true))
$body.Add((New-BodyXml "В основі Node-RED лежить парадигма потокового програмування (Flow-Based Programming, FBP) та подієво-орієнтована модель. Програма представляється у вигляді орієнтованого графа — потоку (Flow), що складається з функціональних блоків — вузлів (Nodes), з’єднаних інформаційними провідниками (Wires). Вузли обмінюються асинхронними об’єктами-повідомленнями JavaScript (msg), головною властивістю яких є корисне навантаження msg.payload та тема msg.topic. Для збереження стану між асинхронними повідомленнями використовується механізм контексту: рівня вузла (node), потоку (flow) або глобального середовища (global)."))

$body.Add((New-BodyXml "4. Нода тригер (Trigger): призначення та особливості використання." $true $true))
$body.Add((New-BodyXml "Нода Trigger призначена для формування часових затримок, імпульсів заданої тривалості та реалізації сторожових таймерів (watchdog) у потоці. При надходженні вхідного повідомлення вона може негайно відправити перше значення (наприклад, «1» або «RELAY_ON» для ввімкнення реле чи світлодіода), зачекати заданий інтервал часу і автоматично відправити друге значення («0» або «RELAY_OFF»). Якщо активувати опцію продовження затримки при надходженні нових повідомлень і початково не надсилати нічого, нода працює як сторожовий таймер (спрацьовує лише за відсутності повідомлень протягом заданого часу). Також тригер можна примусово скинути у вихідний стан повідомленням із властивістю msg.reset або заданим значенням msg.payload."))

$body.Add((New-BodyXml "5. Відомі аналоги Node-RED." $true $true))
$body.Add((New-BodyXml "Серед найвідоміших аналогів та суміжних платформ автоматизації IoT і кіберфізичних систем виділяють: Home Assistant (зокрема вбудований конструктор автоматизацій та ESPHome), OpenHAB, Domoticz, ThingsBoard (має власний візуальний Rule Engine на основі ланцюгів вузлів), Apache NiFi (для масштабних потоків даних), ioBroker, а також хмарні платформи автоматизації n8n, Zapier, Make (Integromat) та IFTTT."))

$body.Add((New-BodyXml "6. Поняття про системи на кристалі (SoC)." $true $true))
$body.Add((New-BodyXml "Система на кристалі (System-on-a-Chip, SoC) — це електронна схема, яка інтегрує на одному напівпровідниковому кристалі (мікросхемі) всі або більшість компонентів повноцінної обчислювальної чи керуючої системи: одне або кілька процесорних ядер (наприклад, Xtensa LX6 у ESP32 або ARM Cortex у Raspberry Pi), оперативну та постійну пам’ять, контролери бездротового зв’язку (Wi-Fi, Bluetooth), цифро-аналогові та аналого-цифрові перетворювачі, таймери та інтерфейси вводу-виводу (GPIO, UART, I2C, SPI, PWM). Використання SoC забезпечує мінімальні габарити, низьке енергоспоживання та високу надійність вузлів кіберфізичних систем."))

$body.Add((New-HeadingXml "Висновок"))
$body.Add((New-BodyXml "У ході виконання лабораторної роботи № 6 я оволодів практичними навичками розробки сценаріїв автоматизації у візуальному середовищі потокового програмування Node-RED, побудови операторських веб-інтерфейсів за допомогою модуля node-red-dashboard та організації керування пристроями й мікроконтролером ESP32 через протокол MQTT за участю брокера Mosquitto."))
$body.Add((New-BodyXml "Було послідовно реалізовано та досліджено три базові приклади: побудовано панель відображення дати й температури з круговою шкалою gauge, голосовим супроводом, індикацією аварійного перевищення порогу та сторожовим таймером Trigger; створено багаторівневий сценарій автоматизації вуличного та внутрішнього освітлення за датчиками руху й освітленості з використанням контекстних змінних потоку (flow.Light_enabled, flow.Light_Brightness) та розкладу за часом доби; налаштовано двосторонній обмін даними з мікроконтролером ESP32 для побудови графіка температури з датчика DS18B20 і дистанційного керування світлодіодом. У межах індивідуального завдання Рівня 2 (Варіант 3) розроблено та протестовано сценарій автоматичного закриття штор із ввімкненням реле на 5 секунд та регулюванням димера при настанні темряви (< 50 люкс), який активується виключно у вихідні дні та має головний вимикач для миттєвої повної деактивації всіх сценаріїв."))

# Re-add sectPr at the very end
$body.Add($sectPr)

$docEntry.Delete()
$newDocEntry = $zip.CreateEntry("word/document.xml")
$swDoc = New-Object System.IO.StreamWriter($newDocEntry.Open(), (New-Object System.Text.UTF8Encoding($false)))
$xdoc.Save($swDoc)
$swDoc.Close()

$zip.Dispose()

Copy-Item $outDocx1 $outDocx2 -Force
Write-Output "Successfully generated: $outDocx1 and $outDocx2"
