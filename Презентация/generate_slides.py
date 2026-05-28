import os
from PIL import Image, ImageDraw, ImageFont

def create_slide(slide_num, title, bullets, output_dir="Slides"):
    width, height = 1920, 1080
    
    # Create background (Dark Gradient)
    img = Image.new('RGB', (width, height), color=(15, 14, 46))
    draw = ImageDraw.Draw(img)
    
    # Try to load a nice font, fallback to default
    try:
        title_font = ImageFont.truetype("arial.ttf", 80)
        body_font = ImageFont.truetype("arial.ttf", 55)
        footer_font = ImageFont.truetype("arial.ttf", 30)
    except:
        title_font = ImageFont.load_default()
        body_font = ImageFont.load_default()
        footer_font = ImageFont.load_default()
    
    # Draw simple gradient/accent shapes
    draw.rectangle([(0, 0), (width, 20)], fill=(123, 44, 191)) # Purple top bar
    draw.rectangle([(0, height-60), (width, height)], fill=(45, 27, 105)) # Purple bottom bar
    
    # Title
    draw.text((100, 100), title, font=title_font, fill=(255, 255, 255))
    draw.line([(100, 200), (1820, 200)], fill=(123, 44, 191), width=4)
    
    # Bullets
    y = 300
    for bullet in bullets:
        draw.text((120, y), f"• {bullet}", font=body_font, fill=(230, 230, 240))
        y += 100
        
    # Footer
    draw.text((100, height - 45), f"Smart HOA | Слайд {slide_num} из 15", font=footer_font, fill=(200, 200, 200))
    
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        
    img.save(os.path.join(output_dir, f"Slide_{slide_num:02d}.png"))

slides_data = [
    {
        "title": "Smart HOA (Умное ОСИ)",
        "bullets": [
            "Мобильное приложение для цифровизации ЖК",
            "Взаимодействие жильцов и администрации",
            "Дипломный / Курсовой проект"
        ]
    },
    {
        "title": "Актуальность проблемы",
        "bullets": [
            "Бумажная волокита и потеря заявок",
            "Непрозрачность работы КСК/ОСИ",
            "Отсутствие оперативной связи и информирования",
            "Сложность проведения легитимных голосований"
        ]
    },
    {
        "title": "Решение — Smart HOA",
        "bullets": [
            "Единая экосистема для нужд дома",
            "Подача и трекинг заявок онлайн",
            "Интерактивная 3D-карта ЖК",
            "Электронные голосования и push-новости"
        ]
    },
    {
        "title": "Технологический стек",
        "bullets": [
            "Frontend: Flutter, Dart 3.x",
            "Backend: Firebase (Auth, Firestore, Storage)",
            "State Management: Provider & StreamBuilder",
            "Maps API: Google Maps SDK / Yandex MapKit"
        ]
    },
    {
        "title": "Архитектура базы данных",
        "bullets": [
            "NoSQL Cloud Firestore",
            "Коллекция users: профили и роли",
            "Коллекция requests: заявки с геометками",
            "Коллекция request_logs: аудит статусов",
            "news и polls: контент и голосования"
        ]
    },
    {
        "title": "Ролевая модель доступа (RBAC)",
        "bullets": [
            "Житель (Resident):",
            "  - Создает заявки, читает новости, голосует",
            "Администратор (Admin):",
            "  - Меняет статусы заявок всего дома",
            "  - Публикует новости, создает опросы"
        ]
    },
    {
        "title": "Real-time взаимодействие",
        "bullets": [
            "Мгновенное обновление UI без перезагрузки",
            "Использование технологии StreamBuilder",
            "Смена статуса заявки админом моментально",
            "отображается на экране жителя"
        ]
    },
    {
        "title": "Интерактивная 3D-Карта",
        "bullets": [
            "Интеграция настоящих GPS-карт",
            "Отображение 3D-моделей зданий",
            "Точное позиционирование заявки на карте",
            "Визуальный контроль территории для ОСИ"
        ]
    },
    {
        "title": "Уникальный UI/UX Дизайн",
        "bullets": [
            "Отказ от шаблонного Material Design",
            "Премиальный стиль Glassmorphism",
            "Глубокие анимированные градиенты",
            "Skeleton Loaders при загрузке данных"
        ]
    },
    {
        "title": "Опросы и Голосования",
        "bullets": [
            "Проведение электронных голосований онлайн",
            "Защита от накруток: 1 жилец = 1 голос",
            "Подсчет результатов в реальном времени",
            "Решение проблемы отсутствия кворума"
        ]
    },
    {
        "title": "Безопасность и Валидация",
        "bullets": [
            "Firebase Authentication для защиты аккаунтов",
            "Строгая валидация полей ввода",
            "Custom Snackbars вместо системных ошибок",
            "Разделение прав доступа на уровне БД"
        ]
    },
    {
        "title": "Тестирование и Сборка",
        "bullets": [
            "Функциональное тестирование на Android 14",
            "Обработка потери сети и неверных данных",
            "Кодовая база: более 180,000 символов",
            "Готово к публикации в формате APK/AAB"
        ]
    },
    {
        "title": "Интеллектуальная собственность",
        "bullets": [
            "Полностью авторская разработка логики и дизайна",
            "Код задокументирован для регистрации ИС",
            "Собран единый архив исходного кода",
            "Оригинальная архитектура БД"
        ]
    },
    {
        "title": "Заключение",
        "bullets": [
            "Smart HOA делает жизнь комфортнее",
            "Работа ОСИ становится прозрачной и быстрой",
            "Готовый коммерческий продукт",
            "Планы: внедрение онлайн-оплаты и интеграция",
            "с умными шлагбаумами"
        ]
    },
    {
        "title": "Вопросы и ответы",
        "bullets": [
            "Спасибо за внимание!",
            "Буду рад ответить на ваши вопросы",
            "и продемонстрировать работу приложения."
        ]
    }
]

print("Generating 15 slides...")
for i, data in enumerate(slides_data):
    create_slide(i + 1, data["title"], data["bullets"], output_dir=r"c:\android studio project\Curs_project_Antigravity\Презентация\Slides")
print("Done!")
