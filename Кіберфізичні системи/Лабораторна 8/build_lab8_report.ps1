[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Xml.Linq
Add-Type -AssemblyName System.Drawing

$baseDir = if ($PSScriptRoot) { $PSScriptRoot } else { $PWD.Path }
$srcDocx = Join-Path (Split-Path $baseDir -Parent) "Лабораторна 5\Гаврилюк КІ2-23-3 Лабораторна 5.docx"
$outDocx1 = Join-Path $baseDir "ГАВРИЛЮК_КІ2-23-3 ЛАБОРАТОРНА 8.docx"
$outDocx2 = Join-Path $baseDir "Гаврилюк КІ2-23-3 Лабораторна 8.docx"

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
    @{ File = (Join-Path $baseDir "fig1_tig_cli.png");           Target = "media/image1.png"; rId = "rId21" },
    @{ File = (Join-Path $baseDir "fig2_grafana_ds.png");        Target = "media/image2.png"; rId = "rId22" },
    @{ File = (Join-Path $baseDir "fig3_grafana_tig.png");       Target = "media/image3.png"; rId = "rId23" },
    @{ File = (Join-Path $baseDir "fig4_sensor_script.png");     Target = "media/image4.png"; rId = "rId24" },
    @{ File = (Join-Path $baseDir "fig5_grafana_sensors.png");   Target = "media/image5.png"; rId = "rId25" },
    @{ File = (Join-Path $baseDir "fig6_variant3_influxql.png"); Target = "media/image6.png"; rId = "rId26" }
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

# Update Title Page: paragraph 9 -> "8", paragraph 13 -> Lab 8 title
$p9Runs = @($elements[9].Elements($w + "r"))
$p9Runs[1].Element($w + "t").Value = "8"

$p13Runs = @($elements[13].Elements($w + "r"))
$p13Runs[1].Element($w + "t").Value = "Знайомство з базами даних числових рядів InfluxDB та середовищем аналітики та візуалізації Grafana. Збір та накопичення показників давачів у базі даних"

# Remove all elements after title page (index 27 onwards), re-adding sectPr at the end
for ($i = 27; $i -lt $elements.Count; $i++) {
    $elements[$i].Remove()
}

$collectorCode = Get-Content (Join-Path $baseDir "sensor_influx_collector.py") -Raw -Encoding UTF8
$var3SqlBlock = @'
-- 1. Вибрати перші 10 значень вологості повітря за попередню годину:
SELECT "humidity", "temp_location", "sensor_node"
FROM "air_climate"
WHERE time > now() - 1h
LIMIT 10

-- 2. Підрахувати середнє значення вологості ґрунту за заданий проміжок часу
--    для кожного 10-хвилинного інтервалу (загалом та в розрізі тегу temp_location):
SELECT MEAN("soil_moisture")
FROM "soil_hygrometer"
WHERE time >= '2026-11-25T12:20:00Z' AND time <= '2026-11-25T13:20:00Z'
GROUP BY time(10m)

SELECT MEAN("soil_moisture")
FROM "soil_hygrometer"
WHERE time >= '2026-11-25T12:20:00Z' AND time <= '2026-11-25T13:20:00Z'
GROUP BY time(10m), "temp_location"
'@

# Append Lab 8 content (without numbered chapters, per formatting rules)
$body.Add((New-HeadingXml "Тема роботи" $true))
$body.Add((New-BodyXml "Знайомство з базами даних числових рядів InfluxDB та середовищем аналітики та візуалізації Grafana. Збір та накопичення показників давачів у базі даних."))

$body.Add((New-HeadingXml "Мета роботи"))
$body.Add((New-BodyXml "Отримати навички роботи із базами даних числових рядів, отримання показів даних від давачів та їх збереження у базі даних числових рядів."))

$body.Add((New-HeadingXml "Завдання до лабораторної роботи (Варіант 3)"))
$body.Add((New-BodyXml "1. Провести налаштування стеку Telegraf – InfluxDB – Grafana для моніторингу та візуалізації показників продуктивності в Linux. Побудувати декілька запитів із різними вимірюваннями."))
$body.Add((New-BodyXml "2. Виконати приклад, що демонструє збір, запис у базу даних та візуалізацію даних із давача DHT11, організувавши температуру і вологість повітря в одне вимірювання (air_climate). Додати у схему гігрометр та виконати збереження вологості ґрунту як окремого вимірювання (soil_hygrometer). Передбачити додатково не менше двох тегів (temp_location, sensor_node) для деталізації зібраних даних і створити в Grafana три графіки для відображення кожного виду вимірювання."))
$body.Add((New-BodyXml "3. Створити та виконати запити на основі використання мови InfluxQL згідно з варіантом № 3: вибрати перші 10 значень вологості повітря за попередню годину; підрахувати середнє значення вологості ґрунту за заданий проміжок часу для кожного із 10-хвилинного інтервалу."))

$body.Add((New-HeadingXml "Хід роботи"))

$body.Add((New-BodyXml "На першому етапі у середовищі Linux було розгорнуто та сконфігуровано програмний стек TIG (Telegraf – InfluxDB – Grafana) для збору, зберігання й аналітики часових рядів. Встановлено сервер бази даних часових рядів InfluxDB версії 1.6.7 та клієнтську оболонку influxdb-client, у файлі конфігурації /etc/influxdb/influxdb.conf активовано мережевий HTTP-інтерфейс на порту «:8086». У консолі СУБД (команда «influx -precision rfc3339») створено базу даних «telegraf» та обліковий запис користувача «telegraf» із паролем «1» і повними правами доступу."))

$body.Add((New-BodyXml "Далі встановлено плагінно-орієнтований агент збору метрик Telegraf і в конфігураційному файлі /etc/telegraf/telegraf.conf активовано вихідний плагін «[[outputs.influxdb]]» (спрямований на http://127.0.0.1:8086 у БД telegraf) та набір системних вхідних плагінів: cpu, disk, diskio, kernel, mem, processes, swap і system. Після запуску сервісів перевірено їхню активність у списку процесів ОС, переглянуто перелік створених вимірювань командою «SHOW MEASUREMENTS» та виконано вибірки мовою InfluxQL до різних вимірювань (завантаження процесора з «cpu», відсоток зайнятої та вільної оперативної пам’яті з «mem», заповнення розділів із «disk»), що відображено на рисунку 1."))

$body.Add((New-ImageXml $images[0].File $images[0].rId 1 6.1))
$body.Add((New-CaptionXml "Рисунок 1 – Перевірка роботи сервісів стеку TIG, створення БД telegraf та виконання запитів до системних вимірювань у CLI InfluxDB"))

$body.Add((New-BodyXml "Після цього з офіційного APT-репозиторію встановлено та запущено веб-сервер аналітики й візуалізації Grafana на порту 3000 (http://localhost:3000). У розділі «Connections -> Data sources» підключено джерело даних типу InfluxDB із параметрами URL «http://localhost:8086», базою даних «telegraf» та користувачем «telegraf». Натискання кнопки «Save & test» підтвердило успішне з’єднання з базою даних та виявлення всіх 8 системних вимірювань (рисунок 2)."))

$body.Add((New-ImageXml $images[1].File $images[1].rId 2 6.2))
$body.Add((New-CaptionXml "Рисунок 2 – Налаштування та успішна перевірка джерела даних InfluxDB (telegraf) у веб-інтерфейсі Grafana"))

$body.Add((New-BodyXml "Для візуального моніторингу продуктивності операційної системи в реальному часі у Grafana створено інформаційну панель «Telegraf - system metrics», яка поєднує графіки завантаження процесора (cpu.user, cpu.system, cpu.iowait), використання оперативної пам’яті (RAM Used %, RAM Available %), середнього навантаження системи (load1, load5, load15) та кругові індикатори заповнення дискових розділів (рисунок 3)."))

$body.Add((New-ImageXml $images[2].File $images[2].rId 3 6.2))
$body.Add((New-CaptionXml "Рисунок 3 – Інформаційна панель Telegraf - system metrics у середовищі Grafana"))

$body.Add((New-BodyXml "На другому етапі виконано завдання зі збору та накопичення показників сенсорних вузлів кіберфізичної системи у власній базі даних часових рядів «mydb». За допомогою бібліотеки клієнта Python «influxdb» (клас InfluxDBClient) розроблено програму sensor_influx_collector.py, яка опитує цифровий давач температури і вологості повітря DHT11 (контакт GPIO 4) та доданий у схему гігрометр вологості ґрунту YL-69. Відповідно до вимог завдання, температуру («temperature») і вологість повітря («humidity») об’єднано в одне спільне вимірювання «air_climate» (вимірювання_1), а показник вологості ґрунту («soil_moisture») виділено в окреме вимірювання «soil_hygrometer» (вимірювання_2). Кожен запис додатково супроводжується двома індексованими тегами метаданих: «temp_location» (приймає значення «room» та «kitchen») і «sensor_node» (ідентифікатор вузла «node_01» та «node_02»). Повний код розробленої програми наведено нижче:"))

$body.Add((New-CodeBlockXml $collectorCode))

$body.Add((New-BodyXml "Після запуску скрипту sensor_influx_collector.py до бази даних «mydb» було успішно записано часові ряди кліматичних показників та вологості ґрунту (зокрема змодельовано процес поступового висихання ґрунту з подальшим поливом). Коректність сформованої схеми перевірено в оболонці InfluxDB командами «SHOW MEASUREMENTS», «SHOW TAG KEYS» та «SHOW FIELD KEYS» (рисунок 4)."))

$body.Add((New-ImageXml $images[3].File $images[3].rId 4 6.1))
$body.Add((New-CaptionXml "Рисунок 4 – Результат виконання скрипту збору даних із давача DHT11 і гігрометра та перевірка тегів і полів у БД mydb"))

$body.Add((New-BodyXml "Далі у середовищі Grafana додано друге джерело даних «InfluxDB_mydb» та створено інформаційну панель «Моніторинг давачів DHT11 та Гігрометра ґрунту (mydb)», яка містить три окремі графіки для кожного виду вимірюваної величини з групуванням кривих за тегами temp_location та sensor_node: 1) температура повітря (°C) із вимірювання air_climate; 2) відносна вологість повітря (%) із вимірювання air_climate; 3) вологість ґрунту (%) із вимірювання soil_hygrometer, де чітко простежується динаміка підсихання та стрибок вологості після поливу (рисунок 5)."))

$body.Add((New-ImageXml $images[4].File $images[4].rId 5 6.2))
$body.Add((New-CaptionXml "Рисунок 5 – Візуалізація трьох графіків (температура повітря, вологість повітря, вологість ґрунту) у Grafana"))

$body.Add((New-BodyXml "На завершальному етапі згідно з індивідуальним варіантом № 3 розроблено та виконано аналітичні запити мовою InfluxQL до бази даних «mydb». Перший запит здійснює фільтрацію часового ряду за останню годину («WHERE time > now() - 1h») і за допомогою оператора «LIMIT 10» повертає перші 10 точок вологості повітря разом із значеннями тегів локації та вузла. Другий запит використовує агрегатну функцію «MEAN(\"soil_moisture\")» та групування за часовими вікнами «GROUP BY time(10m)» на заданому годинному проміжку для обчислення середньої вологості ґрунту кожні 10 хвилин (як загалом по системі, так і окремо за кожною локацією «GROUP BY time(10m), \"temp_location\"»):"))

$body.Add((New-CodeBlockXml $var3SqlBlock))

$body.Add((New-BodyXml "Результати виконання обох запитів Варіанта 3 у клієнтській консолі InfluxDB із виведенням часових міток у стандарті RFC3339 подано на рисунку 6."))

$body.Add((New-ImageXml $images[5].File $images[5].rId 6 6.2))
$body.Add((New-CaptionXml "Рисунок 6 – Результати виконання запитів мовою InfluxQL згідно з індивідуальним варіантом № 3"))

$body.Add((New-HeadingXml "Висновок"))
$body.Add((New-BodyXml "У ході виконання лабораторної роботи № 8 я ознайомився з архітектурою баз даних часових рядів на прикладі СУБД InfluxDB, принципами роботи агента збору телеметрії Telegraf та платформою візуальної аналітики Grafana. Було практично розгорнуто стек TIG у середовищі Linux, налаштовано автоматичний збір системних показників продуктивності у базу даних «telegraf» та створено інформаційну панель моніторингу завантаження процесора, оперативної пам’яті й дискової підсистеми."))
$body.Add((New-BodyXml "На мові Python реалізовано програму збору показників із давача температури й вологості повітря DHT11 та гігрометра вологості ґрунту YL-69 із записом у базу даних «mydb» у вигляді двох окремих вимірювань («air_climate» і «soil_hygrometer»), доповнених індексованими тегами локації («temp_location») та сенсорного вузла («sensor_node»). У середовищі Grafana побудовано три наочні графіки часових рядів для кожного досліджуваного параметра, а за допомогою мови запитів InfluxQL успішно виконано індивідуальні завдання Варіанта 3: отримано вибірку перших 10 значень вологості повітря за останню годину та розраховано середні значення вологості ґрунту з агрегацією по 10-хвилинних часових інтервалах."))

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
