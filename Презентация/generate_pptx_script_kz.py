import collections 
import collections.abc
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.enum.shapes import MSO_SHAPE
import os

# Create presentation
prs = Presentation()

# Screen size: 16:9
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)

# Add custom colors
PRIMARY_COLOR = RGBColor(124, 58, 237) # Purple
SECONDARY_COLOR = RGBColor(79, 70, 229) # Indigo
TEXT_COLOR = RGBColor(17, 24, 39)
SUBTEXT_COLOR = RGBColor(107, 114, 128)
BG_COLOR = RGBColor(249, 250, 251)

def add_slide_with_image(prs, title_text, bullet_points, image_path=None):
    blank_slide_layout = prs.slide_layouts[6]
    slide = prs.slides.add_slide(blank_slide_layout)
    
    # Background
    bg = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, prs.slide_height)
    bg.fill.solid()
    bg.fill.fore_color.rgb = BG_COLOR
    bg.line.fill.background()
    
    # Title
    title_box = slide.shapes.add_textbox(Inches(0.5), Inches(0.5), Inches(12), Inches(1))
    tf = title_box.text_frame
    p = tf.add_paragraph()
    p.text = title_text
    p.font.size = Pt(36)
    p.font.bold = True
    p.font.color.rgb = PRIMARY_COLOR
    
    # Adjust Content Box based on whether there's an image
    if image_path and os.path.exists(image_path):
        content_box = slide.shapes.add_textbox(Inches(0.5), Inches(1.8), Inches(7.5), Inches(5))
        slide.shapes.add_picture(image_path, Inches(8.5), Inches(1.5), height=Inches(5.5))
    else:
        content_box = slide.shapes.add_textbox(Inches(0.5), Inches(1.8), Inches(11.5), Inches(5))
        
    tf = content_box.text_frame
    tf.word_wrap = True
    
    for point in bullet_points:
        p = tf.add_paragraph()
        p.text = "• " + point
        p.font.size = Pt(22)
        p.font.color.rgb = TEXT_COLOR
        p.space_after = Pt(14)

def add_title_slide(prs, title_text, subtitle_text):
    blank_slide_layout = prs.slide_layouts[6]
    slide = prs.slides.add_slide(blank_slide_layout)
    
    # Background
    bg = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, prs.slide_height)
    bg.fill.solid()
    bg.fill.fore_color.rgb = PRIMARY_COLOR
    bg.line.fill.background()
    
    # Title
    title_box = slide.shapes.add_textbox(Inches(1), Inches(2.5), Inches(11.33), Inches(1.5))
    tf = title_box.text_frame
    p = tf.add_paragraph()
    p.text = title_text
    p.font.size = Pt(54)
    p.font.bold = True
    p.font.color.rgb = RGBColor(255, 255, 255)
    p.alignment = PP_ALIGN.CENTER
    
    # Subtitle
    subtitle_box = slide.shapes.add_textbox(Inches(1), Inches(4), Inches(11.33), Inches(1))
    tf = subtitle_box.text_frame
    p = tf.add_paragraph()
    p.text = subtitle_text
    p.font.size = Pt(28)
    p.font.color.rgb = RGBColor(230, 230, 250)
    p.alignment = PP_ALIGN.CENTER

# Define 12 slides in Kazakh
slides_data = [
    {
        "type": "title",
        "title": "Smart HOA (Homeowner Association) / Ақылды МИБ",
        "subtitle": "Тұрғын үй кешендерін басқаруды цифрландыру\nМобильді әзірлеу бойынша курстық жоба"
    },
    {
        "type": "content_image",
        "title": "1. Мәселелер",
        "points": [
            "Дәстүрлі МИБ/ПИК қағазбастылық пен өтінімдердің жоғалуына жиі тап болады.",
            "Процестердің ашық еместігі: тұрғындар өз өтінішінің қай кезеңде екенін білмейді.",
            "Кворум мәселесі: дауыс беру үшін тұрғындарды жинау мүмкін емес.",
            "Ақпараттық вакуум: маңызды жаңалықтар WhatsApp чаттарында жоғалып кетеді."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Главный_экран.png"
    },
    {
        "type": "content_image",
        "title": "2. Жобаның Мақсаттары мен Міндеттері",
        "points": [
            "Мақсаты: МИБ басқаруға арналған бірыңғай мобильді платформаны әзірлеу.",
            "Рөлдік модельді (Тұрғын / Әкімші) қолдайтын архитектура құру.",
            "Картаға байланыстырылған ашық өтінімдер жүйесін іске асыру.",
            "Заңды электрондық дауыс беру құралын енгізу.",
            "Премиум деңгейдегі, заманауи UI/UX интерфейсін әзірлеу."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "3. Технологияларды таңдау (Стек)",
        "points": [
            "Frontend: Flutter (Dart 3.x) — жоғары өнімділік және кросс-платформалық.",
            "Backend: Firebase (Auth, Cloud Firestore, Storage).",
            "Дерекқор: Нақты уақыттағы NoSQL (StreamBuilder).",
            "State Management: Күйді басқару үшін Provider паттернін пайдалану.",
            "Карталар API: Yandex MapKit және Google Maps SDK біріктіру."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "4. Бағдарламалық архитектура",
        "points": [
            "Қабатты архитектура (Layered Architecture) пайдаланылды.",
            "UI (Screens/Widgets), бизнес-логика (Providers) және деректерді (Services) бөлу.",
            "ДБ-ға барлық сұраныстар 5 сервисте оқшауланған: Auth, Request, Log, News, Poll.",
            "ДБ құрылымы 5 топтамадан тұрады: users, requests, request_logs, news, polls."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "5. Рөлдік модель: Тұрғын профилі",
        "points": [
            "Тұрғын модулі өз профилін басқаруға мүмкіндік береді.",
            "Өтінімдер жасау және дауыс беруге қатысу функциялары қолжетімді.",
            "Жаңалықтар таспасын оқу және жалпы картаны қарау.",
            "Интерфейс қауіпсіздік үшін әкімшілік функцияларды динамикалық түрде жасырады."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Профиль.png"
    },
    {
        "type": "content_image",
        "title": "6. Өтінімдерді басқару (Real-Time)",
        "points": [
            "Тікелей камерадан немесе галереядан фотосуреттер тіркеу арқылы өтінімдер жасау.",
            "Картада мәселенің нақты геолокациясын бекіту.",
            "Әкімші арқылы күйлерді (Жаңа -> Жұмыста -> Шешілді) өзгерту.",
            "Cloud Firestore арқасында барлық пайдаланушыларда лезде жаңарту."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Создание_заявки.png"
    },
    {
        "type": "content_image",
        "title": "7. ТҮК интерактивті 3D Картасы",
        "points": [
            "Ғимараттарды көрсететін толыққанды 3D картасын енгізу.",
            "Әртүрлі түсті маркерлердің көмегімен картада өтінімдерді визуалдау.",
            "Гео-белгіні мәселе туралы толық ақпаратпен байланыстыру.",
            "Google Maps пен Yandex арасында ауысу мүмкіндігі."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Карта.png"
    },
    {
        "type": "content_image",
        "title": "8. Электрондық Дауыс беру жүйесі",
        "points": [
            "Онлайн-қатысу арқылы МИБ кворумы мәселесин шешу.",
            "Қауіпсіздік: жүйе 1 пәтер = 1 дауыс екенін тексереді.",
            "Дауыстарды пайызбен автоматты түрде есептеу.",
            "Барлық аяқталған сауалнамалардың ашық мұрағаты."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Опросы.png"
    },
    {
        "type": "content_image",
        "title": "9. Дизайн-Жүйесі (Glassmorphism)",
        "points": [
            "Стандартты Material UI-ден бас тарту, толығымен кастомды дизайн.",
            "Күңгірт шыны әсері (blur), терең градиентті фондар.",
            "Деректерді жүктеу кезіндегі Skeleton Loaders (қаңқалық экрандар).",
            "Карточкалардың микро-анимациялары және Haptic Feedback (виброотклик)."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Главный_экран.png"
    },
    {
        "type": "content_image",
        "title": "10. Қорытынды",
        "points": [
            "МИБ пайдалануға дайын MVP (13 экран) іске асырылды.",
            "Деректерді сенімді қорғау қамтамасыз етілді (Firebase Security Rules).",
            "Қосымшаның жоғары өнімділігі.",
            "Код оңтайландырылған және зияткерлік меншікті тіркеуге дайындалған."
        ],
        "image": None
    },
    {
        "type": "title",
        "title": "Назарларыңызға рақмет!",
        "subtitle": "Smart HOA - Сіздің үйіңіз смартфоныңызда."
    }
]

# Generate Presentation
for slide_data in slides_data:
    if slide_data["type"] == "title":
        add_title_slide(prs, slide_data["title"], slide_data["subtitle"])
    elif slide_data["type"] == "content_image":
        add_slide_with_image(prs, slide_data["title"], slide_data["points"], slide_data.get("image"))

prs.save("Smart_HOA_12_Slides_KZ_v2.pptx")
print("Presentation saved as Smart_HOA_12_Slides_KZ_v2.pptx (12 slides)")
