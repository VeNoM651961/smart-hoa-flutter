const pptxgen = require("pptxgenjs");

let pptx = new pptxgen();

pptx.layout = "LAYOUT_16x9"; // 10.0 x 5.625 inches

// Определение мастера (общий стиль для всех слайдов)
pptx.defineSlideMaster({
  title: "MASTER_SLIDE",
  background: { fill: "0B0914" },
  objects: [
    // Декоративные элементы (градиенты и свечения сложно сделать в чистом pptx, 
    // поэтому сделаем красивые фиолетовые фигуры для эстетики "Glassmorphism")
    { rect: { x: 0, y: 0, w: "100%", h: 0.2, fill: { color: "8A2BE2" } } },
    { rect: { x: 0, y: 5.425, w: "100%", h: 0.2, fill: { color: "FF007F" } } },
  ],
  slideNumber: { x: 9.5, y: 5.2, color: "A09FB1", fontSize: 10 }
});

const slideData = [
  {
    title: "Smart HOA\nНовый уровень управления домом",
    desc: "Кроссплатформенное приложение для полной цифровизации взаимодействия между жильцами и администрацией ОСИ.",
    bullets: ["Заявки в один клик с трекингом статуса", "Легитимные онлайн-голосования", "Интерактивная 3D-карта территории ЖК"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Главный_экран.png"
  },
  {
    title: "Функционал: Роли\nУмное разделение прав доступа",
    desc: "Приложение автоматически адаптирует интерфейс под роль пользователя, обеспечивая безопасность данных.",
    bullets: ["Житель: Читает новости, создает заявки, голосует", "Админ: Видит все заявки дома, меняет статусы", "Админ: Публикует новости и создает новые опросы"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Профиль.png"
  },
  {
    title: "Функционал: Заявки\nОтслеживание проблем в Real-time",
    desc: "Жильцы могут моментально сообщить о проблеме, прикрепив фотографию, а администрация — принять её в работу.",
    bullets: ["Прикрепление фото проблемы", "Отметка точного местоположения на карте", "Мгновенные статусы: «Новая» ➔ «В работе»"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Создание_заявки.png"
  },
  {
    title: "Функционал: Карты\nИнтерактивная 3D-карта ЖК",
    desc: "Мы интегрировали нативные карты (Google Maps / Yandex) для визуального контроля всей территории дома.",
    bullets: ["Реальные 3D-модели зданий и улиц", "Маркеры активных проблем с цветовой индикацией", "Быстрый переход к деталям заявки по клику"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Карта.png"
  },
  {
    title: "Функционал: Голосования\nРешение проблемы кворума",
    desc: "Легитимные электронные опросы решают главную боль любого ОСИ — сбор жильцов для принятия решений.",
    bullets: ["Защита от накруток: 1 квартира = 1 голос", "Подсчет процентов в реальном времени", "Удобный архив завершенных голосований"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Опросы.png"
  },
  {
    title: "Дизайн и UX\nПремиальный интерфейс Glassmorphism",
    desc: "Полный отказ от скучных стандартных шаблонов в пользу современного стеклянного интерфейса.",
    bullets: ["Сложные эффекты размытия (Blur)", "Плавные Skeleton Loaders вместо зависаний", "Продвинутые микро-анимации карточек"],
    imgPath: "C:/Users/Castom/Pictures/Screenshots/Главный_экран.png"
  }
];

slideData.forEach((data, index) => {
  let slide = pptx.addSlide({ masterName: "MASTER_SLIDE" });

  // Заголовок
  slide.addText(data.title, {
    x: 0.5, y: 0.5, w: 6.0, h: 1.2,
    fontSize: 32, bold: true, color: "FFFFFF",
    fontFace: "Arial"
  });

  // Описание
  slide.addText(data.desc, {
    x: 0.5, y: 2.0, w: 5.5, h: 1.0,
    fontSize: 16, color: "A09FB1",
    fontFace: "Arial"
  });

  // Буллиты
  let bulletOpts = {
    x: 0.5, y: 3.2, w: 5.5, h: 2.0,
    color: "FFFFFF", fontSize: 18, fontFace: "Arial",
    bullet: { type: "number" },
    lineSpacing: 32
  };
  slide.addText(data.bullets.join("\n"), bulletOpts);

  // Скриншот (мокап телефона)
  // Мы рисуем серый фон "телефона", а поверх накладываем скриншот
  slide.addShape(pptx.ShapeType.rect, {
    x: 6.75, y: 0.5, w: 2.5, h: 4.8,
    fill: { color: "1A1A1A" },
    line: { color: "333333", width: 3 },
    roundness: 0.2
  });

  slide.addImage({
    path: data.imgPath,
    x: 6.85, y: 0.6, w: 2.3, h: 4.6,
    sizing: { type: "cover", w: 2.3, h: 4.6 }
  });
});

pptx.writeFile({ fileName: "Smart_HOA_Presentation.pptx" }).then(fileName => {
  console.log("PPTX created: " + fileName);
});
