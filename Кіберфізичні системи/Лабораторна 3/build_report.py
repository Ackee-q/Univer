import os
import zipfile
import docx
from docx import Document
from docx.shared import Pt, Inches, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

BASE_DIR = "/home/vladyslav/Документи/ХНУ/Кіберфізичні системи/Лабораторна 3"
TEMPLATE_PATH = os.path.join(BASE_DIR, "шаблон.docx")
OUTPUT_DOCX = os.path.join(BASE_DIR, "лаб3 Гаврилюк Владислав КІ-2-23-3.docx")

def set_cell_border(cell, **kwargs):
    """
    Set cell borders
    kwargs: top, bottom, left, right
    values: dict(sz=12, val='single', color='AAAAAA', space='0')
    """
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = tcPr.first_child_found_in("w:tcBorders")
    if tcBorders is None:
        tcBorders = OxmlElement('w:tcBorders')
        tcPr.append(tcBorders)
    
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        edge_data = kwargs.get(edge)
        if edge_data:
            tag = 'w:{}'.format(edge)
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
    # p9: Лабораторна робота № 3
    doc.paragraphs[9].runs[1].text = '3'
    doc.paragraphs[9].runs[2].text = ''
    doc.paragraphs[9].runs[3].text = ''

    # p11: «Комп’ютерні та кіберфізичні системи»
    doc.paragraphs[11].runs[1].text = 'Комп’ютерні та кіберфізичні системи'

    # p13: «Дослідження продуктивності SIMD-обчислень у комп’ютерних системах: порівняння скалярного та векторного підходів»
    doc.paragraphs[13].runs[1].text = 'Дослідження продуктивності SIMD-обчислень у комп’ютерних системах: порівняння скалярного та векторного підходів'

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

    def add_image_p(img_path, width_in=6.2):
        p = doc.add_paragraph()
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(10)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.first_line_indent = None
        run = p.add_run()
        run.add_picture(img_path, width=Inches(width_in))
        return p

    # --- BODY CONTENT ---

    # Тема, Мета, Завдання
    add_heading("Тема роботи")
    add_body_p("Дослідження продуктивності SIMD-обчислень у комп’ютерних системах: порівняння скалярного та векторного підходів.")

    add_heading("Мета роботи")
    add_body_p("Отримати практичні навички реалізації обчислень із використанням SIMD-технологій у низькорівневому програмуванні (асемблер x86 із SSE) та високорівневому програмуванні (Python із Numba та NumPy) на прикладі обробки масивів даних.")

    add_heading("Завдання")
    add_body_p("Рівень 2 (Варіант 5):", indent=False, bold_prefix="")
    add_body_p("1. Ознайомитися з теоретичними відомостями щодо SIMD-технологій (Single Instruction, Multiple Data), їхньою апаратною реалізацією (MMX, SSE, AVX) та механізмами векторизації на високому рівні.")
    add_body_p("2. Реалізувати програму на мові Python, яка нормалізує одновимірний масив чисел із плаваючою комою за формулою (x - min(x)) / (max(x) - min(x)).")
    add_body_p("3. Створити SIMD-версію програми з використанням бібліотеки Numba (@njit(parallel=True, fastmath=True)) для паралельного знаходження мінімального й максимального значень (з редукцією) та нормалізації масиву.")
    add_body_p("4. Створити базову векторизовану версію з використанням стандартних оптимізованих функцій бібліотеки NumPy (np.min, np.max та векторної арифметики).")
    add_body_p("5. Виконати експериментальне порівняння продуктивності обох підходів для серії розмірів масивів (від 10 000 до 5 000 000 елементів), виміряти час виконання, обчислити коефіцієнт прискорення та побудувати графіки залежності.")
    add_body_p("6. Перевірити коректність і точність обчислень шляхом оцінки максимальної похибки між SIMD та NumPy підходами.")

    # Опис виконаного завдання
    add_heading("Опис виконаного завдання")
    add_body_p("Технологія SIMD (Single Instruction, Multiple Data) належить до класу векторних обчислень за класифікацією Флінна та дає змогу виконувати єдину машинну команду одночасно над кількома елементами даних. У високорівневому програмуванні на мові Python ефективне використання SIMD-інструкцій процесора досягається за допомогою JIT-компілятора Numba, який генерує машинні векторні команди (SSE/AVX) безпосередньо під час виконання програми, оминаючи інтерпретатор Python (режим nopython=True).")
    add_body_p("Для індивідуального варіанту № 5 реалізовано алгоритм нормалізації даних (min-max feature scaling), який перетворює довільний числовий масив x у діапазон [0, 1] за формулою:")
    add_body_p("x_norm = (x - min(x)) / (max(x) - min(x))", indent=True)
    add_body_p("У розробленій програмі lab3_variant5.py реалізовано два взаємодоповнюючі підходи:")
    add_body_p("1. SIMD-підхід на основі Numba: функції find_min_simd, find_max_simd та normalize_simd_full скомпільовані за допомогою декоратора @njit(parallel=True, fastmath=True). Параметр parallel=True активує автоматичну диспетчеризацію та розподіл навантаження циклу prange між ядрами CPU, а прапорець fastmath=True дозволяє оптимізатору LLVM генерувати агресивні векторні інструкції SIMD. Алгоритм одночасно в один прохід обчислює мінімум і максимум масиву, після чого у паралельному циклі здійснює масштабування кожного елемента без створення зайвих проміжних копій у пам'яті.")
    add_body_p("2. Підхід на основі NumPy: функція normalize_numpy використовує стандартні вбудовані C-функції np.min(x), np.max(x) та векторизовані операції віднімання й ділення масивів. NumPy використовує векторизацію C/Fortran, проте виконує обчислення в один потік і створює проміжні буфери.")
    add_body_p("Для коректного бенчмаркінгу реалізовано процедуру попереднього «прогріву» (warm-up), яка виключає час компіляції Numba з вимірювань. Вимірювання часу проводиться за допомогою функції високої роздільної здатності time.perf_counter() з усредненням результатів по кількох повтореннях. Коефіцієнт прискорення розраховується як відношення часу базової реалізації NumPy до часу SIMD-версії Numba: Speedup = Time_NumPy / Time_SIMD.")

    # Лістинг програми
    add_heading("Лістинг програми")
    add_body_p("Нижче наведено повний лістинг розробленої програми lab3_variant5.py:")

    with open(os.path.join(BASE_DIR, "lab3_variant5.py"), "r", encoding="utf-8") as f:
        code_text = f.read()

    # Add code block as formatted paragraphs with monospaced font
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = table.cell(0, 0)
    set_cell_shading(cell, "F5F5F5")
    border_kwargs = dict(sz=4, val='single', color='D0D0D0', space='0')
    set_cell_border(cell, top=border_kwargs, bottom=border_kwargs, left=border_kwargs, right=border_kwargs)

    p_code = cell.paragraphs[0]
    p_code.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p_code.paragraph_format.line_spacing = 1.0
    p_code.paragraph_format.space_before = Pt(4)
    p_code.paragraph_format.space_after = Pt(4)
    p_code.paragraph_format.first_line_indent = None
    r_code = p_code.add_run(code_text)
    r_code.font.name = 'Courier New'
    r_code.font.size = Pt(9.5)
    r_code.font.color.rgb = RGBColor(30, 30, 30)

    # Результати роботи програми
    add_heading("Результати роботи програми")
    add_body_p("Програму було запущено у віртуальному середовищі .venv під керуванням ОС Ubuntu Linux. Під час запуску спершу успішно виконано попередню JIT-компіляцію та ініціалізацію паралельного пулу потоків Numba на тестовому масиві (прогрів), що відображено на рисунку 1.")

    add_image_p(os.path.join(BASE_DIR, "screenshot_run.png"), width_in=6.4)
    add_caption("Рисунок 1 – Запуск програми та прогрів JIT-компілятора Numba")

    add_body_p("Після завершення прогріву програма провела комплексний бенчмаркінг нормалізації для 7 наборів даних різного масштабу: від 10 000 до 5 000 000 елементів типу float32. Отримані часові характеристики для обох підходів та розраховані значення прискорення представлено на рисунку 2.")

    add_image_p(os.path.join(BASE_DIR, "screenshot_benchmark.png"), width_in=6.4)
    add_caption("Рисунок 2 – Результати бенчмаркінгу продуктивності для різних розмірів масиву")

    add_body_p("Зведена таблиця експериментальних вимірювань наведена нижче в таблиці 1.")

    # Table 1
    add_caption("Таблиця 1 – Результати вимірювання часу виконання та прискорення")
    t1 = doc.add_table(rows=8, cols=4)
    t1.alignment = WD_TABLE_ALIGNMENT.CENTER

    headers = ["Розмір масиву (N)", "Час SIMD (Numba), с", "Час NumPy, с", "Прискорення (Speedup)"]
    data = [
        ["10 000", "0.000085", "0.000017", "0.20x"],
        ["50 000", "0.000120", "0.000054", "0.45x"],
        ["100 000", "0.000151", "0.000112", "0.74x"],
        ["500 000", "0.000706", "0.000516", "0.73x"],
        ["1 000 000", "0.001585", "0.001084", "0.68x"],
        ["2 000 000", "0.002801", "0.002351", "0.84x"],
        ["5 000 000", "0.006742", "0.007155", "1.06x"]
    ]

    for col_idx, text in enumerate(headers):
        cell = t1.cell(0, col_idx)
        set_cell_shading(cell, "E0E0E0")
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.line_spacing = 1.15
        p.paragraph_format.space_before = Pt(4)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.first_line_indent = None
        r = p.add_run(text)
        r.font.name = 'Times New Roman'
        r.font.size = Pt(12)
        r.font.bold = True

    b_cell = dict(sz=4, val='single', color='888888', space='0')
    for row_idx, row_vals in enumerate(data, start=1):
        for col_idx, val in enumerate(row_vals):
            cell = t1.cell(row_idx, col_idx)
            if row_idx % 2 == 1:
                set_cell_shading(cell, "F9F9F9")
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p.paragraph_format.line_spacing = 1.15
            p.paragraph_format.space_before = Pt(3)
            p.paragraph_format.space_after = Pt(3)
            p.paragraph_format.first_line_indent = None
            r = p.add_run(val)
            r.font.name = 'Times New Roman'
            r.font.size = Pt(12)
            if col_idx == 3 and row_idx == 7:
                r.font.bold = True

    for row in t1.rows:
        for cell in row.cells:
            set_cell_border(cell, top=b_cell, bottom=b_cell, left=b_cell, right=b_cell)

    add_body_p("Для перевірки коректності результатів було здійснено автоматичну верифікацію на найбільшому тестовому масиві. Результати перевірки підтвердили повну відповідність обчислених нормалізованих значень обома методами (максимальна розбіжність становить лише 5.96·10⁻⁸, що знаходиться в межах стандартної машинної похибки чисел float32), що показано на рисунку 3.")

    add_image_p(os.path.join(BASE_DIR, "screenshot_verification.png"), width_in=6.4)
    add_caption("Рисунок 3 – Перевірка збігу результатів між SIMD- та NumPy-версіями")

    add_body_p("Для детального порівняння обох підходів побудовано графік залежності абсолютного часу виконання операції нормалізації від розміру вхідного масиву (рисунок 4).")

    add_image_p(os.path.join(BASE_DIR, "comparison_time.png"), width_in=6.0)
    add_caption("Рисунок 4 – Графік залежності часу виконання від розміру масиву")

    add_body_p("На рисунку 5 проілюстровано динаміку зміни коефіцієнта прискорення (відношення часу NumPy до часу SIMD Numba) зі збільшенням розміру оброблюваного масиву.")

    add_image_p(os.path.join(BASE_DIR, "comparison_speedup.png"), width_in=6.0)
    add_caption("Рисунок 5 – Графік коефіцієнта прискорення SIMD-підходу над NumPy")

    add_body_p("Аналіз отриманих результатів демонструє фундаментальні закономірності поведінки SIMD-обчислень та паралельної обробки:")
    add_body_p("1. На малих масивах (від 10 000 до 100 000 елементів) бібліотека NumPy демонструє менший час виконання, а коефіцієнт прискорення Numba становить від 0.20x до 0.74x. Це пояснюється тим, що NumPy викликає високоефективні скомпільовані підпрограми мовою C, що працюють з даними у межах швидкої кеш-пам'яті L1/L2 без накладних витрат на синхронізацію потоків. У Numba при parallel=True на малих обсягах даних накладні витрати на поділ масиву між робочими потоками та бар'єрну синхронізацію переважають корисний час обчислень.")
    add_body_p("2. Зі збільшенням розміру масиву до 1 000 000 – 5 000 000 елементів частка накладних витрат стає несуттєвою, а перевага паралельної векторизації SIMD та об'єднання пошуку екстремумів в один цикл суттєво зростає. На розмірі 5 000 000 елементів SIMD-версія Numba випереджає одномісний NumPy, досягаючи прискорення 1.06x (0.006742 с проти 0.007155 с). При цьому пам'ять читається ефективно завдяки послідовному лінійному доступу до масиву.")

    # Висновок
    add_heading("Висновок")
    add_body_p("У ході виконання лабораторної роботи № 3 я отримав практичні навички дослідження та застосування технологій векторної обробки даних SIMD (Single Instruction, Multiple Data) у високорівневому програмуванні мовою Python за допомогою бібліотек Numba та NumPy.")
    add_body_p("Відповідно до індивідуального завдання (варіант № 5, рівень 2) було розроблено програму для нормалізації масиву чисел із плаваючою комою за формулою (x - min(x)) / (max(x) - min(x)). Реалізовано паралельну SIMD-версію на основі JIT-компілятора Numba (@njit(parallel=True, fastmath=True)) та базову векторизовану версію за допомогою бібліотеки NumPy. Проведено експериментальне тестування продуктивності на серії масивів розміром від 10 000 до 5 000 000 елементів, побудовано графіки часу виконання та коефіцієнта прискорення.")
    add_body_p("Експериментальні результати підтвердили теоретичні засади SIMD-технологій: для невеликих масивів стандартні C-векторизовані операції NumPy є швидшими через відсутність накладних витрат на багатопотокову диспетчеризацію; натомість на великих масивах (5 млн елементів) паралельна SIMD-оптимізація Numba розкриває свій потенціал і перевершує NumPy, досягаючи прискорення 1.06x. Також було підтверджено абсолютну числову точність та коректність результатів нормалізації (розбіжність не перевищує 6·10⁻⁸). Виконана робота дозволила глибше зрозуміти принципи векторних обчислень, вплив кеш-пам'яті на швидкість обробки та особливості оптимізації математичних операцій у комп’ютерних системах.")

    doc.save(OUTPUT_DOCX)
    print(f"Report saved to {OUTPUT_DOCX}")

    # Patch footer1.xml in docx zip to replace Заліковка with 230372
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
