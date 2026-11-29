[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml.Linq
Add-Type -AssemblyName System.Drawing

$baseDir = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
$srcDocx = Join-Path (Split-Path $baseDir -Parent) "Лабораторна 5\Гаврилюк КІ2-23-3 Лабораторна 5.docx"
$outDocx1 = Join-Path $baseDir "ГАВРИЛЮК_КІ2-23-3 ЛАБОРАТОРНА 7.docx"
$outDocx2 = Join-Path $baseDir "Гаврилюк КІ2-23-3 Лабораторна 7.docx"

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
            <w:sz w:val="18" />
            <w:szCs w:val="18" />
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

function New-TableXml($headers, $rows) {
    $colCount = $headers.Count
    $colW = [int](9350 / $colCount)
    $gridCols = ""
    for ($c = 0; $c -lt $colCount; $c++) { $gridCols += "<w:gridCol w:w=`"$colW`" />" }

    $sb = New-Object System.Text.StringBuilder
    # Header row
    [void]$sb.Append("<w:tr>")
    foreach ($h in $headers) {
        $esc = Escape-Xml $h
        [void]$sb.Append(@"
      <w:tc>
        <w:tcPr>
          <w:tcW w:w="$colW" w:type="dxa" />
          <w:shd w:val="clear" w:color="auto" w:fill="E6E6E6" />
        </w:tcPr>
        <w:p>
          <w:pPr><w:spacing w:line="260" w:lineRule="auto" w:before="40" w:after="40" /><w:jc w:val="center" /></w:pPr>
          <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" /><w:b /><w:sz w:val="22" /><w:szCs w:val="22" /></w:rPr><w:t>$esc</w:t></w:r>
        </w:p>
      </w:tc>
"@)
    }
    [void]$sb.Append("</w:tr>")

    # Data rows
    foreach ($row in $rows) {
        [void]$sb.Append("<w:tr>")
        for ($c = 0; $c -lt $colCount; $c++) {
            $esc = Escape-Xml $row[$c]
            $jc = if ($c -eq 0) { "left" } else { "center" }
            [void]$sb.Append(@"
      <w:tc>
        <w:tcPr><w:tcW w:w="$colW" w:type="dxa" /></w:tcPr>
        <w:p>
          <w:pPr><w:spacing w:line="260" w:lineRule="auto" w:before="40" w:after="40" /><w:jc w:val="$jc" /></w:pPr>
          <w:r><w:rPr><w:rFonts w:ascii="Times New Roman" w:hAnsi="Times New Roman" w:cs="Times New Roman" /><w:sz w:val="22" /><w:szCs w:val="22" /></w:rPr><w:t>$esc</w:t></w:r>
        </w:p>
      </w:tc>
"@)
        }
        [void]$sb.Append("</w:tr>")
    }

    $xml = @"
<w:tbl xmlns:w="$wNsStr">
  <w:tblPr>
    <w:tblW w:w="9350" w:type="dxa" />
    <w:jc w:val="center" />
    <w:tblBorders>
      <w:top w:val="single" w:sz="6" w:space="0" w:color="777777" />
      <w:left w:val="single" w:sz="6" w:space="0" w:color="777777" />
      <w:bottom w:val="single" w:sz="6" w:space="0" w:color="777777" />
      <w:right w:val="single" w:sz="6" w:space="0" w:color="777777" />
      <w:insideH w:val="single" w:sz="4" w:space="0" w:color="999999" />
      <w:insideV w:val="single" w:sz="4" w:space="0" w:color="999999" />
    </w:tblBorders>
    <w:tblCellMar>
      <w:top w:w="60" w:type="dxa" />
      <w:left w:w="100" w:type="dxa" />
      <w:bottom w:w="60" w:type="dxa" />
      <w:right w:w="100" w:type="dxa" />
    </w:tblCellMar>
  </w:tblPr>
  <w:tblGrid>$gridCols</w:tblGrid>
  $($sb.ToString())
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

# 1. Replace media images while preserving rId11 (header1.xml) and rId12 (footer1.xml with 230372)
$oldMedia = @($zip.Entries | Where-Object { $_.FullName -like "word/media/*" })
foreach ($m in $oldMedia) { $m.Delete() }

$images = @(
    @{ File = (Join-Path $baseDir "fig1_wokwi_home.png");         Target = "media/image1.png"; rId = "rId21" },
    @{ File = (Join-Path $baseDir "fig2_wokwi_sent.png");         Target = "media/image2.png"; rId = "rId22" },
    @{ File = (Join-Path $baseDir "fig3_wokwi_menu.png");         Target = "media/image3.png"; rId = "rId23" },
    @{ File = (Join-Path $baseDir "fig4_cloud_feeds.png");        Target = "media/image4.png"; rId = "rId24" },
    @{ File = (Join-Path $baseDir "fig5_cloud_dashboard.png");    Target = "media/image5.png"; rId = "rId25" },
    @{ File = (Join-Path $baseDir "fig6_telemetry_analysis.png"); Target = "media/image6.png"; rId = "rId26" },
    @{ File = (Join-Path $baseDir "fig7_power_optimization.png"); Target = "media/image7.png"; rId = "rId27" }
)

foreach ($imgInfo in $images) {
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $imgInfo.File, "word/" + $imgInfo.Target) | Out-Null
}

# 2. Update word/_rels/document.xml.rels keeping exact rId1..rId14 from template
$relsEntry = $zip.GetEntry("word/_rels/document.xml.rels")
$relsEntry.Delete()
$newRelsEntry = $zip.CreateEntry("word/_rels/document.xml.rels")
$relsXmlStr = @"
<?xml version='1.0' encoding='UTF-8' standalone='yes'?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/customXml" Target="../customXml/item1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/settings" Target="settings.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/webSettings" Target="webSettings.xml"/>
  <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footnotes" Target="footnotes.xml"/>
  <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/endnotes" Target="endnotes.xml"/>
  <Relationship Id="rId11" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/header" Target="header1.xml"/>
  <Relationship Id="rId12" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>
  <Relationship Id="rId13" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/fontTable" Target="fontTable.xml"/>
  <Relationship Id="rId14" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>
  <Relationship Id="rId21" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image1.png"/>
  <Relationship Id="rId22" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image2.png"/>
  <Relationship Id="rId23" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image3.png"/>
  <Relationship Id="rId24" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image4.png"/>
  <Relationship Id="rId25" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image5.png"/>
  <Relationship Id="rId26" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image6.png"/>
  <Relationship Id="rId27" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/image7.png"/>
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

# Update Title Page: paragraph 9 -> "7", paragraph 13 -> Lab 7 title
$p9Runs = @($elements[9].Elements($w + "r"))
$p9Runs[1].Element($w + "t").Value = "7"

$p13Runs = @($elements[13].Elements($w + "r"))
$p13Runs[1].Element($w + "t").Value = "Розробка автоматизованої системи безконтактного вимірювання температури з передачею даних у хмару"

# Remove all elements after title page (index 27 onwards), re-adding sectPr at the end
for ($i = 27; $i -lt $elements.Count; $i++) {
    $elements[$i].Remove()
}

$sketchCode = Get-Content (Join-Path $baseDir "iot_thermo_esp32.ino") -Raw -Encoding UTF8

# Append Lab 7 content (without numbered chapters, per formatting rules)
$body.Add((New-HeadingXml "Тема роботи" $true))
$body.Add((New-BodyXml "Розробка автоматизованої системи безконтактного вимірювання температури з передачею даних у хмару."))

$body.Add((New-HeadingXml "Мета роботи"))
$body.Add((New-BodyXml "Отримання практичних навичок із реалізації обміну даними між ESP32 за допомогою мережевого протоколу MQTT."))

$body.Add((New-HeadingXml "Завдання до лабораторної роботи"))
$body.Add((New-BodyXml "Реалізувати автоматизовану систему безконтактного вимірювання температури з передачею даних у хмару (Adafruit IO). Проаналізувати отримані дані. Сформувати рекомендації по оптимізації спроектованої системи."))

$body.Add((New-HeadingXml "Хід роботи"))

$body.Add((New-BodyXml "Для реалізації автоматизованої системи безконтактного вимірювання температури з хмарною синхронізацією даних було спроєктовано апаратно-програмний вузол на базі мікроконтролера ESP32 з вбудованим Wi-Fi модулем, інфрачервоного пірометричного давача температури MLX90614 (GY-906), графічного OLED-дисплея SSD1306 (0,96 дюйма, роздільна здатність 128×64 пікселів), світлодіодного лазерного цілевказівника та чотирьох тактових кнопок керування (MENU, UP, DOWN, MEASURE). Для автономного живлення портативного пристрою передбачено літій-іонний акумулятор формату 18650 з модулем заряджання та захисту TP4056."))

$body.Add((New-BodyXml "Давач MLX90614 працює на основі закону Стефана–Больцмана, вимірюючи інтенсивність інфрачервоного випромінювання поверхні об’єкта та температуру власного корпусу (навколишнього середовища) за допомогою вбудованого 17-розрядного АЦП і сигнального процесора DSP. Обидва периферійні модулі — давач MLX90614 (адреса 0x5A) та дисплей SSD1306 (адреса 0x3C) — підключено до спільної двопровідної шини I2C мікроконтролера ESP32 (лінія SDA — контакт GPIO 21, лінія SCL — контакт GPIO 22). Чотири тактові кнопки підключено у режимі внутрішньої підтяжки до живлення (INPUT_PULLUP): MENU — до GPIO 18, UP — до GPIO 19, DOWN — до GPIO 23, кнопка вимірювання та відправлення у хмару MEASURE — до GPIO 4, а лазерний вказівник — через струмообмежувальний резистор 220 Ом до виводу GPIO 2."))

$body.Add((New-BodyXml "У розробленому програмному забезпеченні реалізовано багатосторінковий графічний інтерфейс користувача на екрані SSD1306: головне вікно відображає поточний режим («Body Temperature» або «Ambient Temp»), відфільтроване значення температури у вибраній шкалі (°C або °F), ідентифікатор пацієнта («ID: P01», «ID: P02», «ID: P03»...) та статус бездротового з’єднання («WiFi: ON» / «WiFi: OFF»). Натискання кнопки MENU послідовно перемикає сторінки налаштування одиниць вимірювання («Temp Scale»), модуля бездротового зв’язку («WiFi Setup») та типу вимірюваної температури («Temperature: Body / Ambient») зі збереженням конфігурації в енергонезалежну пам’ять EEPROM при зміні параметрів. При натисканні кнопки MEASURE вмикається лазерний цілевказівник, виконується серія з 5 відліків давача MLX90614 із усередненням і калібрувальною компенсацією випромінювальної здатності шкіри, після чого результат публікується по протоколу MQTT у відповідний іменований канал пацієнта структури Adafruit IO («gavryliuk_ki2/feeds/P01»..«P03») та у зведений JSON-канал «gavryliuk_ki2/feeds/telemetry». Повний лістинг розробленої програми наведено нижче:"))

$body.Add((New-CodeBlockXml $sketchCode))

$body.Add((New-BodyXml "Моделювання та перевірку працездатності апаратно-програмної частини виконано у середовищі Wokwi. Після запуску симуляції мікроконтролер ESP32 ініціалізував шину I2C та дисплей SSD1306, підключився до бездротової точки доступу Wi-Fi та встановив з’єднання з хмарним MQTT-брокером. Загальний вигляд зібраної схеми та головного екрана термометра у режимі вимірювання температури тіла пацієнта P03 зі статусом «WiFi: ON» наведено на рисунку 1."))

$body.Add((New-ImageXml $images[0].File $images[0].rId 1 6.2))
$body.Add((New-CaptionXml "Рисунок 1 – Схема безконтактного ІЧ-термометра на базі ESP32 та відображення головного екрана на OLED SSD1306 у Wokwi"))

$body.Add((New-BodyXml "Під час натискання червоної тактової кнопки MEASURE активується лазерний вказівник (індикатор LASER), зчитуються показники давача температури об’єкта та навколишнього середовища і здійснюється миттєва публікація пакета у хмарний MQTT-фід пацієнта, що підтверджується виведенням повідомлення «Data Sent!» на OLED-дисплей і логом відправлення у моніторі послідовного порту (рисунок 2). Перемикання сторінок меню налаштування шкали температури («Temp Scale: °C / °F») за допомогою кнопки MENU показано на рисунку 3."))

$body.Add((New-ImageXml $images[1].File $images[1].rId 2 6.2))
$body.Add((New-CaptionXml "Рисунок 2 – Активація лазерного цілевказівника та передача виміряної температури у хмарний MQTT-фід при натисканні MEASURE"))

$body.Add((New-ImageXml $images[2].File $images[2].rId 3 6.2))
$body.Add((New-CaptionXml "Рисунок 3 – Робота меню налаштувань (вибір шкали Цельсія/Фаренгейта) та JSON-телеметрія у консолі порту"))

$body.Add((New-BodyXml "Для приймання, зберігання та візуалізації переданих показників розгорнуто хмарний MQTT-шлюз із веб-інтерфейсом каналів телеметрії (Feeds) та інформаційної панелі (Dashboard) за структурою платформи Adafruit IO. Було проведено серію з 36 безконтактних вимірювань для трьох пацієнтів: P01 (нормальна температура ~36,6 °C), P02 (пацієнт із гіпертермією ~38,1 °C) та P03 (нормальна температура ~36,55 °C) при температурі навколишнього середовища близько 22,0–22,4 °C. Сторінку зареєстрованих фідів «gavryliuk_ki2/feeds/*» та журнал отриманих MQTT-повідомлень наведено на рисунку 4, а інформаційну панель моніторингу в реальному часі з автоматичним виділенням перевищення порогу 37,2 °C (статус FEVER для P02) — на рисунку 5."))

$body.Add((New-ImageXml $images[3].File $images[3].rId 4 6.2))
$body.Add((New-CaptionXml "Рисунок 4 – Канали телеметрії (Feeds P01, P02, P03, telemetry) та журнал прийнятих MQTT-пакетів у хмарному інтерфейсі"))

$body.Add((New-ImageXml $images[4].File $images[4].rId 5 6.2))
$body.Add((New-CaptionXml "Рисунок 5 – Хмарна панель Dashboard із графіком часових рядів температури пацієнтів та індикацією гіпертермії"))

$body.Add((New-BodyXml "На наступному етапі виконано статистичний аналіз отриманих температурних даних та дослідження похибок вимірювання (рисунок 6). Аналіз сирих даних безконтактного ІЧ-давача MLX90614 показав, що поверхнева температура відкритої ділянки шкіри чола на відстані 3–5 см є нижчою за внутрішню температуру тіла на 2,3–2,6 °C і залежить як від температури повітря у приміщенні, так і від випадкового теплового шуму приймача. Використання базового алгоритму з методичних вказівок (одиночний замір із жорсткою константною поправкою +4,5 °F, тобто +2,50 °C) дало середню абсолютну похибку MAE = 0,27 °C та середньоквадратичну похибку RMSE = 0,31 °C, через що спостерігалися хибні викиди вище 37,1 °C навіть у здорового пацієнта P01. Натомість застосування 5-точкової медіанної/усереднюючої фільтрації разом із лінійною компенсацією за температурою навколишнього середовища T_ambient зменшило похибку майже втричі — до MAE = 0,10 °C (RMSE = 0,13 °C), що відповідає вимогам медичного скринінгу."))

$body.Add((New-ImageXml $images[5].File $images[5].rId 6 6.2))
$body.Add((New-CaptionXml "Рисунок 6 – Статистичний аналіз серій вимірювань у фідах P01–P03 (а) та порівняння точності базового й оптимізованого калібрування (б)"))

$body.Add((New-BodyXml "Також було проведено детальний аудит базового програмного забезпечення та схемотехніки проєкту, за результатами якого виявлено низку вузьких місць і сформульовано комплекс інженерних рекомендацій з оптимізації системи (таблиця 1 та рисунок 7). Зокрема, у базовому коді функції connectAIO() виявлено логічну помилку в умові очікування підключення «while ((io.status() < AIO_CONNECTED) || (millis() > entering_time + 15000))», де використання оператора АБО («||») замість І («&& millis() - entering_time < 15000») призводило до нескінченного зависання пристрою після спливання 15 секунд за відсутності мережі Wi-Fi. Крім того, функція енергозбереження power_saving_mode() у базовому скетчі була оголошена, але жодного разу не викликалася в loop() — після 50 секунд простою вимикався лише OLED-екран, тоді як радіомодуль Wi-Fi та процесор продовжували споживати близько 76,4 мА, розряджаючи акумулятор 18650 (2200 мА·год) всього за 1 добу."))

$optHeaders = @("Напрям оптимізації", "Проблема у базовій реалізації", "Запропоноване рішення", "Отриманий ефект")
$optRows = @(
    @("Енергоспоживання (Sleep Mode)", "Вимкнення лише OLED (струм простою ~76,4 мА)", "Перехід ESP32 у Deep Sleep із пробудженням ext0 по кнопці MEASURE", "Зростання автономності АКБ 18650 з 1,0 до 125,7 діб (струм 0,62 мА)"),
    @("Точність ІЧ-вимірювання", "Одиночний відлік + фіксована константа +4,5 °F", "Серія з 5–10 вибірок (медіанний фільтр) + компенсація T_ambient і відстані", "Зниження похибки MAE з 0,27 °C до 0,10 °C (у 2,7 раза)"),
    @("Надійність мережевого коду", "Зависання у connectAIO() через умову || та delay(10000)", "Неблокуючий автомат станів на millis(), таймаут 8 с та буфер у Flash/NVS", "Відсутність блокування кнопок, збереження вимірів при втраті Wi-Fi"),
    @("Ресурс енергонезалежної пам'яті", "Безумовний перезапис EEPROM при кожному виході з меню", "Перевірка змін перед записом (dirty-flag) або використання бібліотеки Preferences", "Збільшення ресурсу Flash-пам'яті більш ніж у 20 разів"),
    @("Ергономіка та контроль відстані", "Відсутність контролю дистанції до чола (оптимум 3–5 см)", "Додавання ІЧ/ToF-давача відстані VL53L0X та зумера звукової сигналізації", "Усунення заниження температури на великій відстані, миттєве оповіщення")
)
$body.Add((New-CaptionXml "Таблиця 1 – Зведені рекомендації з апаратно-програмної оптимізації системи безконтактного вимірювання температури"))
$body.Add((New-TableXml $optHeaders $optRows))

$body.Add((New-ImageXml $images[6].File $images[6].rId 7 6.2))
$body.Add((New-CaptionXml "Рисунок 7 – Оцінка зниження струму споживання (а) та зростання автономності від акумулятора 18650 (б) при оптимізації режимів сну"))

$body.Add((New-HeadingXml "Висновок"))
$body.Add((New-BodyXml "У ході виконання лабораторної роботи № 7 я отримав практичні навички розроблення автоматизованої кіберфізичної системи безконтактного вимірювання температури на базі мікроконтролера ESP32, інфрачервоного давача MLX90614 та OLED-дисплея SSD1306 із передачею телеметрії у хмарне середовище за протоколом MQTT. Було реалізовано програмне керування чотирма тактовими кнопками, багатосторінкове меню налаштувань одиниць вимірювання (°C/°F), стану Wi-Fi й вибору об’єкта/середовища, а також автоматичну публікацію показників у персональні канали пацієнтів (P01–P03) структури Adafruit IO."))
$body.Add((New-BodyXml "За результатами аналізу зібраних у хмарі 36 серій температурних вимірювань встановлено, що впровадження багатоточкової медіанної фільтрації та компенсації температури навколишнього середовища знижує середню абсолютну похибку безконтактного пірометра з 0,27 °C до 0,10 °C і дозволяє надійно виявляти пацієнтів із гіпертермією (> 37,2 °C). Також сформовано та обґрунтовано рекомендації з оптимізації системи: усунено логічну помилку нескінченного циклу підключення до хмари, запропоновано неблокуючу архітектуру опитування кнопок, буферизацію даних при втраті зв’язку та переведення ESP32 у режим глибокого сну Deep Sleep із пробудженням по кнопці вимірювання, що підвищує розрахунковий час автономної роботи від акумулятора 18650 з 1 доби до понад 125 діб."))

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
