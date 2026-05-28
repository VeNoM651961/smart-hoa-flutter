"""
Скрипт для создания PowerPoint презентации из PNG слайдов.
Каждый PNG вставляется на отдельный слайд на весь экран (16:9).
"""
from pptx import Presentation
from pptx.util import Inches, Emu
import os

# Путь к папке со слайдами
SLIDES_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_FILE = os.path.join(SLIDES_DIR, "Smart_HOA_Presentation_KZ.pptx")

# Список слайдов по порядку
slides = [
    "slide_01_kz.png",
    "slide_02_kz.png",
    "slide_03_kz.png",
    "slide_04_kz.png",
    "slide_05_kz.png",
    "slide_06_kz.png",
    "slide_07_kz.png",
    "slide_08_kz.png",
    "slide_09_kz.png",
    "slide_10_kz.png",
    "slide_11_kz.png",
    "slide_12_kz.png",
    "slide_13_kz.png",
    "slide_14_kz.png",
    "slide_15_kz.png",
]

# Создаём презентацию 16:9
prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

# Пустой макет (blank)
blank_layout = prs.slide_layouts[6]

count = 0
for slide_file in slides:
    slide_path = os.path.join(SLIDES_DIR, slide_file)
    if not os.path.exists(slide_path):
        print("[SKIP] " + slide_file)
        continue

    slide = prs.slides.add_slide(blank_layout)

    # Вставляем изображение на весь слайд
    slide.shapes.add_picture(
        slide_path,
        left=Emu(0),
        top=Emu(0),
        width=prs.slide_width,
        height=prs.slide_height
    )
    count += 1
    print("[OK] " + slide_file)

prs.save(OUTPUT_FILE)
print("")
print("Done! Presentation saved: " + OUTPUT_FILE)
print("Total slides: " + str(count))
