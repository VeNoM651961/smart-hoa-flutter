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

# Define 11 slides
slides_data = [
    {
        "type": "title",
        "title": "Smart HOA (Homeowner Association) / Умное ОСИ",
        "subtitle": "Цифровизация управления жилыми комплексами\nКурсовой проект по мобильной разработке"
    },
    {
        "type": "content_image",
        "title": "1. Проблематика",
        "points": [
            "Традиционные ОСИ/КСК сталкиваются с бюрократией и потерей бумажных заявок.",
            "Низкая прозрачность процессов: жильцы не знают, на каком этапе их обращение.",
            "Проблема кворума: невозможность собрать жильцов для голосований.",
            "Информационный вакуум: важные новости теряются в чатах WhatsApp."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Главный_экран.png"
    },
    {
        "type": "content_image",
        "title": "2. Цели и Задачи проекта",
        "points": [
            "Цель: Разработка единой мобильной платформы для управления ОСИ.",
            "Создать архитектуру с поддержкой ролевой модели (Житель / Админ).",
            "Реализовать систему прозрачных заявок с привязкой к карте.",
            "Внедрить инструмент легитимных электронных голосований.",
            "Разработать премиальный, современный UI/UX интерфейс."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "3. Выбор технологий (Стек)",
        "points": [
            "Frontend: Flutter (Dart 3.x) — высокая производительность и кроссплатформенность.",
            "Backend: Firebase (Auth, Cloud Firestore, Storage).",
            "База данных: NoSQL в реальном времени (StreamBuilder).",
            "State Management: Использование паттерна Provider для управления состоянием.",
            "API Карт: Интеграция Yandex MapKit и Google Maps SDK."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "4. Архитектура программного обеспечения",
        "points": [
            "Использована слоистая архитектура (Layered Architecture).",
            "Разделение UI (Screens/Widgets), бизнес-логики (Providers) и данных (Services).",
            "Все запросы к БД изолированы в 5 сервисах: Auth, Request, Log, News, Poll.",
            "Структура БД состоит из 5 коллекций: users, requests, request_logs, news, polls."
        ],
        "image": None
    },
    {
        "type": "content_image",
        "title": "5. Ролевая модель: Профиль жителя",
        "points": [
            "Модуль жителя позволяет управлять своим профилем.",
            "Доступны функции создания заявок и участия в голосованиях.",
            "Чтение новостной ленты и просмотр общей карты.",
            "Интерфейс динамически скрывает админские функции для безопасности."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Профиль.png"
    },
    {
        "type": "content_image",
        "title": "6. Управление заявками (Real-Time)",
        "points": [
            "Создание заявок с прикреплением фото прямо с камеры или галереи.",
            "Фиксация точной геолокации проблемы на карте.",
            "Смена статусов (Новая -> В работе -> Решено) администратором.",
            "Мгновенное обновление у всех пользователей благодаря Cloud Firestore."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Создание_заявки.png"
    },
    {
        "type": "content_image",
        "title": "7. Интерактивная 3D-Карта ЖК",
        "points": [
            "Внедрение полноценной 3D-карты с отображением зданий.",
            "Визуализация заявок на карте с помощью разноцветных маркеров.",
            "Связь гео-метки с детальной информацией о проблеме.",
            "Возможность переключения между Google Maps и Yandex."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Карта.png"
    },
    {
        "type": "content_image",
        "title": "8. Система Электронных Голосований",
        "points": [
            "Решение проблемы кворума ОСИ через онлайн-участие.",
            "Безопасность: система проверяет, чтобы 1 квартира = 1 голос.",
            "Автоматический подсчет голосов в процентах.",
            "Прозрачный архив всех завершенных опросов."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Опросы.png"
    },
    {
        "type": "content_image",
        "title": "9. Дизайн-Система (Glassmorphism)",
        "points": [
            "Полностью кастомный дизайн, отказ от стандартного Material UI.",
            "Эффект матового стекла (blur), глубокие градиентные фоны.",
            "Skeleton Loaders (скелетные экраны) во время загрузки данных.",
            "Микро-анимации карточек и Haptic Feedback (виброотклик)."
        ],
        "image": r"C:\Users\Castom\Pictures\Screenshots\Главный_экран.png"
    },
    {
        "type": "content_image",
        "title": "10. Заключение",
        "points": [
            "Реализован MVP (13 экранов), готовый к эксплуатации ОСИ.",
            "Обеспечена надежная защита данных (Firebase Security Rules).",
            "Высокая производительность приложения.",
            "Код оптимизирован и подготовлен для регистрации интеллектуальной собственности."
        ],
        "image": None
    },
    {
        "type": "title",
        "title": "Спасибо за внимание!",
        "subtitle": "Smart HOA - Ваш дом в Вашем смартфоне."
    }
]

# Generate Presentation
for slide_data in slides_data:
    if slide_data["type"] == "title":
        add_title_slide(prs, slide_data["title"], slide_data["subtitle"])
    elif slide_data["type"] == "content_image":
        add_slide_with_image(prs, slide_data["title"], slide_data["points"], slide_data.get("image"))

prs.save("Smart_HOA_12_Slides.pptx")
print("Presentation saved as Smart_HOA_12_Slides.pptx (12 slides)")
