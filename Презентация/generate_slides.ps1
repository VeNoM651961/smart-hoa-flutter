Add-Type -AssemblyName System.Drawing

$outputDir = "C:\android studio project\Curs_project_Antigravity\Презентация\Slides"
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
}

$width = 1920
$height = 1080

$slides = @(
    @{ Title = "Smart HOA (Умное ОСИ)"; Bullets = @("Мобильное приложение для цифровизации ЖК", "Взаимодействие жильцов и администрации", "Курсовой проект") },
    @{ Title = "Актуальность проблемы"; Bullets = @("Бумажная волокита и потеря заявок", "Непрозрачность работы КСК/ОСИ", "Отсутствие оперативной связи и информирования", "Сложность проведения легитимных голосований") },
    @{ Title = "Решение — Smart HOA"; Bullets = @("Единая экосистема для нужд дома", "Подача и трекинг заявок онлайн", "Интерактивная 3D-карта ЖК", "Электронные голосования и push-новости") },
    @{ Title = "Технологический стек"; Bullets = @("Frontend: Flutter, Dart 3.x", "Backend: Firebase (Auth, Firestore, Storage)", "State Management: Provider & StreamBuilder", "Maps API: Google Maps SDK / Yandex MapKit") },
    @{ Title = "Архитектура базы данных"; Bullets = @("NoSQL Cloud Firestore", "Коллекция users: профили и роли", "Коллекция requests: заявки с геометками", "Коллекция request_logs: аудит статусов", "news и polls: контент и голосования") },
    @{ Title = "Ролевая модель доступа (RBAC)"; Bullets = @("Житель (Resident):", "  - Создает заявки, читает новости, голосует", "Администратор (Admin):", "  - Меняет статусы заявок всего дома", "  - Публикует новости, создает опросы") },
    @{ Title = "Real-time взаимодействие"; Bullets = @("Мгновенное обновление UI без перезагрузки", "Использование технологии StreamBuilder", "Смена статуса заявки админом моментально", "отображается на экране жителя") },
    @{ Title = "Интерактивная 3D-Карта"; Bullets = @("Интеграция настоящих GPS-карт", "Отображение 3D-моделей зданий", "Точное позиционирование заявки на карте", "Визуальный контроль территории для ОСИ") },
    @{ Title = "Уникальный UI/UX Дизайн"; Bullets = @("Отказ от шаблонного Material Design", "Премиальный стиль Glassmorphism", "Глубокие анимированные градиенты", "Skeleton Loaders при загрузке данных") },
    @{ Title = "Опросы и Голосования"; Bullets = @("Проведение электронных голосований онлайн", "Защита от накруток: 1 жилец = 1 голос", "Подсчет результатов в реальном времени", "Решение проблемы отсутствия кворума") },
    @{ Title = "Безопасность и Валидация"; Bullets = @("Firebase Authentication для защиты аккаунтов", "Строгая валидация полей ввода", "Custom Snackbars вместо системных ошибок", "Разделение прав доступа на уровне БД") },
    @{ Title = "Тестирование и Сборка"; Bullets = @("Функциональное тестирование на Android 14", "Обработка потери сети и неверных данных", "Кодовая база: более 180,000 символов", "Готово к публикации в формате APK/AAB") },
    @{ Title = "Интеллектуальная собственность"; Bullets = @("Полностью авторская разработка логики и дизайна", "Код задокументирован для регистрации ИС", "Собран единый архив исходного кода", "Оригинальная архитектура БД") },
    @{ Title = "Заключение"; Bullets = @("Smart HOA делает жизнь комфортнее", "Работа ОСИ становится прозрачной и быстрой", "Готовый коммерческий продукт", "Планы: внедрение онлайн-оплаты и интеграция", "с умными шлагбаумами") },
    @{ Title = "Вопросы и ответы"; Bullets = @("Спасибо за внимание!", "Буду рад ответить на ваши вопросы", "и продемонстрировать работу приложения.") }
)

$bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 15, 14, 46))
$purpleBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 123, 44, 191))
$textBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
$bulletBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 230, 230, 240))
$footerBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::DarkGray)

$titleFont = New-Object System.Drawing.Font("Arial", 70, [System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font("Arial", 45, [System.Drawing.FontStyle]::Regular)
$footerFont = New-Object System.Drawing.Font("Arial", 25, [System.Drawing.FontStyle]::Regular)

for ($i = 0; $i -lt $slides.Length; $i++) {
    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

    # Background
    $graphics.FillRectangle($bgBrush, 0, 0, $width, $height)
    $graphics.FillRectangle($purpleBrush, 0, 0, $width, 20)
    $graphics.FillRectangle($purpleBrush, 0, $height - 60, $width, 60)

    # Title
    $title = $slides[$i].Title
    $graphics.DrawString($title, $titleFont, $textBrush, 100, 100)
    $graphics.FillRectangle($purpleBrush, 100, 230, 1720, 5)

    # Bullets
    $y = 330
    foreach ($bullet in $slides[$i].Bullets) {
        $graphics.DrawString("• $bullet", $bodyFont, $bulletBrush, 120, $y)
        $y += 100
    }

    # Footer
    $num = $i + 1
    $graphics.DrawString("Smart HOA | Слайд $num из 15", $footerFont, $footerBrush, 100, $height - 45)

    $filename = "Slide_{0:D2}.png" -f $num
    $filepath = Join-Path $outputDir $filename
    $bitmap.Save($filepath, [System.Drawing.Imaging.ImageFormat]::Png)

    $graphics.Dispose()
    $bitmap.Dispose()
}

$bgBrush.Dispose()
$purpleBrush.Dispose()
$textBrush.Dispose()
$bulletBrush.Dispose()
$footerBrush.Dispose()
$titleFont.Dispose()
$bodyFont.Dispose()
$footerFont.Dispose()

Write-Host "15 slides generated in $outputDir"
