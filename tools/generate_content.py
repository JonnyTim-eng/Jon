# -*- coding: utf-8 -*-
"""
Генератор контента для Spanish Galaxy.

Запуск:  py -3 tools/generate_content.py
Результат: SpanishGalaxy/SpanishGalaxy/Resources/content.json

Контент описан здесь в читаемом виде, чтобы его было легко править без Xcode.
"""

import json
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "SpanishGalaxy" / "Resources" / "content.json"
OUT_WEB = ROOT / "docs" / "content.json"

# --- Словарь: категория -> [(испанский, русский), ...] -----------------------
CATEGORIES = [
    ("comida", "Еда", "Comida", "🍽️", [
        ("el pan", "хлеб"), ("la leche", "молоко"), ("el queso", "сыр"),
        ("la carne", "мясо"), ("el pescado", "рыба"), ("el arroz", "рис"),
        ("la pasta", "паста"), ("el aceite", "масло"), ("la sal", "соль"),
        ("el azúcar", "сахар"), ("el café", "кофе"), ("el té", "чай"),
        ("el agua", "вода"), ("el jugo", "сок"), ("la cerveza", "пиво"),
        ("el vino", "вино"), ("la manzana", "яблоко"), ("la naranja", "апельсин"),
        ("el plátano", "банан"), ("la ensalada", "салат"),
    ]),
    ("familia", "Семья", "Familia", "👨‍👩‍👧", [
        ("la madre", "мама"), ("el padre", "папа"), ("la hermana", "сестра"),
        ("el hermano", "брат"), ("la abuela", "бабушка"), ("el abuelo", "дедушка"),
        ("la hija", "дочь"), ("el hijo", "сын"), ("la esposa", "жена"),
        ("el marido", "муж"), ("la tía", "тётя"), ("el tío", "дядя"),
        ("la prima", "двоюродная сестра"), ("el primo", "двоюродный брат"),
        ("el bebé", "малыш"), ("la familia", "семья"), ("el amigo", "друг"),
        ("la amiga", "подруга"),
    ]),
    ("ciudad", "Город", "Ciudad", "🏙️", [
        ("la ciudad", "город"), ("la calle", "улица"), ("la plaza", "площадь"),
        ("el parque", "парк"), ("el museo", "музей"), ("el mercado", "рынок"),
        ("la tienda", "магазин"), ("el restaurante", "ресторан"),
        ("la estación", "вокзал"), ("el aeropuerto", "аэропорт"),
        ("el metro", "метро"), ("el autobús", "автобус"), ("el taxi", "такси"),
        ("el tren", "поезд"), ("el coche", "машина"), ("la bicicleta", "велосипед"),
        ("el puente", "мост"), ("la iglesia", "церковь"),
    ]),
    ("casa", "Дом", "Casa", "🏠", [
        ("la casa", "дом"), ("el piso", "квартира"), ("la habitación", "комната"),
        ("la cocina", "кухня"), ("el baño", "ванная"), ("el salón", "гостиная"),
        ("la puerta", "дверь"), ("la ventana", "окно"), ("la mesa", "стол"),
        ("la silla", "стул"), ("la cama", "кровать"), ("el armario", "шкаф"),
        ("la lámpara", "лампа"), ("el sofá", "диван"), ("la nevera", "холодильник"),
        ("la lavadora", "стиральная машина"),
    ]),
    ("ropa", "Одежда", "Ropa", "👕", [
        ("la ropa", "одежда"), ("la camisa", "рубашка"), ("la camiseta", "футболка"),
        ("el pantalón", "брюки"), ("el vestido", "платье"), ("la falda", "юбка"),
        ("el abrigo", "пальто"), ("la chaqueta", "куртка"), ("el sombrero", "шляпа"),
        ("los zapatos", "обувь"), ("las botas", "ботинки"), ("las medias", "чулки"),
        ("el cinturón", "ремень"), ("la bufanda", "шарф"), ("los guantes", "перчатки"),
        ("el bolsillo", "карман"),
    ]),
    ("trabajo", "Работа", "Trabajo", "💼", [
        ("el trabajo", "работа"), ("el jefe", "начальник"), ("el colega", "коллега"),
        ("la oficina", "офис"), ("el contrato", "контракт"), ("el salario", "зарплата"),
        ("la reunión", "совещание"), ("el proyecto", "проект"), ("la empresa", "компания"),
        ("el cliente", "клиент"), ("la herramienta", "инструмент"),
        ("el ordenador", "компьютер"), ("el teléfono", "телефон"), ("el correo", "почта"),
    ]),
    ("tiempo", "Время", "Tiempo", "⏰", [
        ("el tiempo", "время"), ("el día", "день"), ("la noche", "ночь"),
        ("la mañana", "утро"), ("la tarde", "вечер"), ("la semana", "неделя"),
        ("el mes", "месяц"), ("el año", "год"), ("la hora", "час"),
        ("el minuto", "минута"), ("el segundo", "секунда"), ("hoy", "сегодня"),
        ("mañana", "завтра"), ("ayer", "вчера"), ("siempre", "всегда"),
        ("nunca", "никогда"),
    ]),
    ("viajes", "Путешествия", "Viajes", "🧳", [
        ("el viaje", "поездка"), ("la maleta", "чемодан"), ("el pasaporte", "паспорт"),
        ("el billete", "билет"), ("el hotel", "отель"), ("la playa", "пляж"),
        ("el mar", "море"), ("la montaña", "гора"), ("el bosque", "лес"),
        ("el destino", "направление"), ("la frontera", "граница"),
        ("la aduana", "таможня"), ("el equipaje", "багаж"), ("la guía", "гид"),
    ]),
    ("salud", "Здоровье", "Salud", "🩺", [
        ("la salud", "здоровье"), ("el médico", "врач"), ("la enfermera", "медсестра"),
        ("el hospital", "больница"), ("la farmacia", "аптека"), ("la medicina", "лекарство"),
        ("la fiebre", "температура"), ("el dolor", "боль"), ("la garganta", "горло"),
        ("el estómago", "желудок"), ("el corazón", "сердце"), ("la cabeza", "голова"),
        ("el brazo", "рука"), ("la pierna", "нога"),
    ]),
    ("deporte", "Спорт", "Deporte", "⚽", [
        ("el deporte", "спорт"), ("el fútbol", "футбол"), ("el baloncesto", "баскетбол"),
        ("el tenis", "теннис"), ("la natación", "плавание"), ("correr", "бегать"),
        ("el gimnasio", "спортзал"), ("el equipo", "команда"), ("el partido", "матч"),
        ("el balón", "мяч"), ("la victoria", "победа"), ("el entrenamiento", "тренировка"),
    ]),
    ("naturaleza", "Природа", "Naturaleza", "🌿", [
        ("la naturaleza", "природа"), ("el sol", "солнце"), ("la luna", "луна"),
        ("el cielo", "небо"), ("la estrella", "звезда"), ("el río", "река"),
        ("el árbol", "дерево"), ("la flor", "цветок"), ("la hierba", "трава"),
        ("el viento", "ветер"), ("la lluvia", "дождь"), ("la nieve", "снег"),
    ]),
    ("emociones", "Эмоции", "Emociones", "💛", [
        ("la alegría", "радость"), ("la tristeza", "грусть"), ("el amor", "любовь"),
        ("el odio", "ненависть"), ("el miedo", "страх"), ("la ira", "гнев"),
        ("la sorpresa", "удивление"), ("la calma", "спокойствие"), ("el estrés", "стресс"),
        ("la esperanza", "надежда"), ("el orgullo", "гордость"), ("la vergüenza", "стыд"),
    ]),
    ("verbos", "Глаголы", "Verbos", "🔧", [
        ("ser", "быть (сущность)"), ("estar", "быть (состояние)"), ("tener", "иметь"),
        ("hacer", "делать"), ("ir", "идти"), ("venir", "приходить"),
        ("poder", "мочь"), ("querer", "хотеть"), ("saber", "знать"),
        ("ver", "видеть"), ("hablar", "говорить"), ("comer", "есть"),
        ("beber", "пить"), ("vivir", "жить"), ("trabajar", "работать"),
        ("estudiar", "учиться"),
    ]),
    ("expresiones", "Фразы", "Expresiones", "💬", [
        ("hola", "привет"), ("adiós", "до свидания"), ("buenos días", "доброе утро"),
        ("buenas noches", "спокойной ночи"), ("por favor", "пожалуйста"),
        ("gracias", "спасибо"), ("de nada", "в ответ: пожалуйста"),
        ("perdón", "простите"), ("sí", "да"), ("no", "нет"),
        ("quizá", "может быть"), ("ahora", "сейчас"), ("mañana", "завтра"),
        ("nunca", "никогда"),
    ]),
    ("numeros", "Числа", "Números", "🔢", [
        ("uno", "один"), ("dos", "два"), ("tres", "три"), ("cuatro", "четыре"),
        ("cinco", "пять"), ("seis", "шесть"), ("siete", "семь"), ("ocho", "восемь"),
        ("nueve", "девять"), ("diez", "десять"), ("cien", "сто"), ("mil", "тысяча"),
    ]),
    ("colores", "Цвета", "Colores", "🎨", [
        ("rojo", "красный"), ("azul", "синий"), ("verde", "зелёный"),
        ("amarillo", "жёлтый"), ("negro", "чёрный"), ("blanco", "белый"),
        ("gris", "серый"), ("naranja", "оранжевый"), ("morado", "фиолетовый"),
        ("rosa", "розовый"), ("marrón", "коричневый"),
    ]),
    ("animales", "Животные", "Animales", "🐾", [
        ("el perro", "собака"), ("el gato", "кошка"), ("el caballo", "лошадь"),
        ("el pájaro", "птица"), ("el pez", "рыба"), ("el toro", "бык"),
        ("la vaca", "корова"), ("la oveja", "овца"), ("el cerdo", "свинья"),
        ("el ratón", "мышь"), ("el insecto", "насекомое"), ("el animal", "животное"),
    ]),
    ("cuerpo", "Тело", "Cuerpo", "🖐️", [
        ("la mano", "рука (кисть)"), ("el pie", "стопа"), ("el ojo", "глаз"),
        ("la oreja", "ухо"), ("la nariz", "нос"), ("la boca", "рот"),
        ("el pelo", "волосы"), ("la piel", "кожа"), ("el hueso", "кость"),
        ("la sangre", "кровь"), ("el hombro", "плечо"), ("la rodilla", "колено"),
        ("el dedo", "палец"),
    ]),
    ("educacion", "Учёба", "Educación", "📚", [
        ("la escuela", "школа"), ("el colegio", "школа (исп.)"),
        ("la universidad", "университет"), ("el libro", "книга"),
        ("el cuaderno", "тетрадь"), ("el lápiz", "карандаш"),
        ("el bolígrafo", "ручка"), ("la clase", "урок/класс"),
        ("el profesor", "учитель"), ("el estudiante", "студент"),
        ("el examen", "экзамен"), ("la lección", "урок"),
    ]),
    ("compras", "Покупки", "Compras", "🛒", [
        ("el dinero", "деньги"), ("el precio", "цена"), ("la cuenta", "счёт"),
        ("el descuento", "скидка"), ("la oferta", "предложение/акция"),
        ("la bolsa", "сумка/пакет"), ("el carrito", "корзина"), ("la caja", "касса"),
        ("el vendedor", "продавец"), ("la tarjeta", "карта"), ("el efectivo", "наличные"),
        ("el recibo", "чек"),
    ]),
    ("tecnologia", "Техника", "Tecnología", "📱", [
        ("el móvil", "телефон (мобильный)"), ("la aplicación", "приложение"),
        ("internet", "интернет"), ("la página", "страница"), ("el mensaje", "сообщение"),
        ("la contraseña", "пароль"), ("la pantalla", "экран"), ("el teclado", "клавиатура"),
        ("la cámara", "камера"), ("el wifi", "вай-фай"), ("el usuario", "пользователь"),
        ("la red", "сеть"),
    ]),
]

# --- Уроки: (level, titleRu, titleEs, theoryRu, theoryEs, formula, [категории]) ---
LESSONS = [
    ("A0", "Приветствия", "Saludos",
     "Presentarse es muy fácil: di hola y tu nombre.",
     "Знакомиться просто: скажи «hola» и своё имя.",
     "Hola, soy + имя", ["expresiones"]),
    ("A0", "Кто это?", "¿Quién es?",
     "Usamos ser para decir quién es alguien.",
     "Глагол ser нужен, чтобы сказать, кто это.",
     "Él / Ella es + существительное", ["familia"]),
    ("A0", "Я и ты", "Yo y tú",
     "Los pronombres personales son la base de la frase.",
     "Личные местоимения — основа предложения.",
     "yo / tú / él / ella / nosotros", ["verbos"]),
    ("A0", "Где ты?", "¿Dónde estás?",
     "Usamos estar para decir dónde está alguien o algo.",
     "Глагол estar нужен для местоположения и состояния.",
     "estoy en + место", ["casa", "ciudad"]),
    ("A0", "У меня есть", "Tengo...",
     "El verbo tener sirve para decir qué tienes.",
     "Глагол tener означает «иметь».",
     "tengo + существительное", ["familia", "comida"]),
    ("A0", "Что это?", "¿Qué es?",
     "Para preguntar por cosas usamos qué.",
     "Чтобы спросить о предмете, используй qué.",
     "¿Qué es? — Es un/una...", ["comida", "casa"]),
    ("A0", "Сколько стоит?", "¿Cuánto cuesta?",
     "Los números ayudan a preguntar el precio.",
     "Числа помогают спросить цену.",
     "¿Cuánto cuesta? — Cuesta + число", ["numeros", "compras"]),
    ("A0", "Еда и питьё", "Comer y beber",
     "Querer + infinitivo expresa lo que quieres hacer.",
     "querer + инфинитив выражает желание.",
     "quiero + глагол", ["comida", "verbos"]),
    ("A0", "Семья", "La familia",
     "Mi, tu, su indican a quién pertenece algo.",
     "Притяжательные местоимения mi/tu/su показывают принадлежность.",
     "mi + существительное", ["familia"]),
    ("A0", "Первый диалог", "Primer diálogo",
     "Ya puedes mantener una conversación sencilla.",
     "Ты уже можешь вести простой диалог.",
     "Hola → ¿Cómo estás? → Gracias", ["expresiones", "salud"]),

    ("A1", "Presente: -ar", "Presente: -ar",
     "Los verbos en -ar terminan en -o, -as, -a, -amos, -áis, -an.",
     "Глаголы на -ar спрягаются: -o, -as, -a, -amos, -áis, -an.",
     "hablar → hablo, hablas, habla", ["verbos", "trabajo"]),
    ("A1", "Presente: -er / -ir", "Presente: -er / -ir",
     "Los verbos en -er e -ir tienen terminaciones parecidas.",
     "Глаголы на -er и -ir спрягаются похоже.",
     "comer → como, comes, come", ["verbos", "comida"]),
    ("A1", "Ser или estar", "Ser o estar",
     "Ser es esencia; estar es estado o lugar.",
     "ser — сущность, estar — состояние или место.",
     "soy de... / estoy en...", ["ciudad", "emociones"]),
    ("A1", "Множественное число", "Plural",
     "Añade -s al sustantivo para formar el plural.",
     "Для множественного числа добавь -s.",
     "la casa → las casas", ["casa", "familia"]),
    ("A1", "Артикли", "Artículos",
     "El/la son artículos definidos; un/una, indefinidos.",
     "el/la — определённые артикли, un/una — неопределённые.",
     "el libro / una mesa", ["casa", "comida"]),
    ("A1", "Вопросы", "Preguntas",
     "¿Qué?, ¿Quién?, ¿Dónde?, ¿Cuándo?, ¿Cómo?, ¿Por qué?",
     "Основные вопросительные слова испанского.",
     "¿Dónde está...?", ["tiempo", "ciudad"]),
    ("A1", "Отрицание", "Negación",
     "Para negar, pon no delante del verbo.",
     "Для отрицания поставь no перед глаголом.",
     "no quiero / no es", ["verbos"]),
    ("A1", "Глагол ir", "El verbo ir",
     "Ir significa «идти/ехать» y es muy frecuente.",
     "ir — один из самых частых глаголов: «идти, ехать».",
     "voy a + место", ["ciudad", "viajes"]),
    ("A1", "Глагол poder", "El verbo poder",
     "Poder + infinitivo significa «мочь что-то делать».",
     "poder + инфинитив значит «мочь».",
     "puedo + глагол", ["verbos", "trabajo"]),
    ("A1", "Хотеть + глагол", "Querer + infinitivo",
     "Después de querer, el verbo va en infinitivo.",
     "После querer глагол остаётся в инфинитиве.",
     "quiero aprender", ["verbos", "educacion"]),
    ("A1", "Прилагательные", "Adjetivos",
     "El adjetivo normalmente va después del sustantivo.",
     "Прилагательное обычно стоит после существительного.",
     "un coche rojo", ["colores", "casa"]),
    ("A1", "Порядок слов", "Orden de las palabras",
     "La frase sigue: sujeto + verbo + complemento.",
     "Порядок: подлежащее + глагол + дополнение.",
     "Yo como pan", ["comida", "verbos"]),
    ("A1", "Предлоги", "Preposiciones",
     "En, de, con son las preposiciones más usadas.",
     "en, de, con — самые употребительные предлоги.",
     "en la casa / con amigos", ["casa", "familia"]),
    ("A1", "Который час", "La hora",
     "Para decir la hora usa ser + número.",
     "Чтобы назвать время, используй ser + число.",
     "Es la una / Son las dos", ["tiempo", "numeros"]),
    ("A1", "Дни недели", "Días de la semana",
     "Los días de la semana no llevan mayúscula.",
     "Названия дней пишутся со строчной буквы.",
     "lunes, martes, miércoles...", ["tiempo"]),
    ("A1", "Месяцы и даты", "Meses y fechas",
     "La fecha va con el día primero y después el mes.",
     "В дате сначала идёт число, потом месяц.",
     "el 5 de mayo", ["tiempo"]),
    ("A1", "Мне нравится", "Me gusta",
     "Me gusta + sustantivo; me gustan + plural.",
     "me gusta + ед. ч., me gustan + мн. ч.",
     "me gusta el café", ["comida", "emociones"]),
    ("A1", "Профессии", "Profesiones",
     "Para decir la profesión usa ser sin artículo.",
     "Профессию называют с ser без артикля.",
     "Soy médico", ["trabajo"]),
    ("A1", "Город и транспорт", "Ciudad y transporte",
     "Para moverte por la ciudad usa ir en + транспорт.",
     "Для передвижения используй ir en + транспорт.",
     "voy en metro", ["ciudad", "viajes"]),
    ("A1", "Покупки", "De compras",
     "Quiero comprar... es la frase clave en la tienda.",
     "Главная фраза в магазине: quiero comprar...",
     "quiero comprar + вещь", ["compras", "ropa"]),

    ("A2", "Прошедшее: perfecto", "Pretérito perfecto",
     "He comido: acción reciente, resultado en el presente.",
     "he + причастие: недавнее действие с результатом сейчас.",
     "he / has / ha + -ado/-ido", ["verbos", "comida"]),
    ("A2", "Прошедшее: indefinido", "Pretérito indefinido",
     "Acción terminada en un momento concreto del pasado.",
     "Действие, завершённое в конкретный момент прошлого.",
     "ayer comí", ["tiempo", "verbos"]),
    ("A2", "Будущее: ir a", "Futuro próximo",
     "Voy a + infinitivo expresses planes cercanos.",
     "voy a + инфинитив — ближайшие планы.",
     "voy a viajar", ["viajes", "verbos"]),
    ("A2", "Будущее простое", "Futuro simple",
     "El futuro simple se forma con el infinitivo + terminaciones.",
     "Простое будущее: инфинитив + окончания.",
     "hablaré, comerás", ["verbos", "tiempo"]),
    ("A2", "Условное", "Condicional",
     "El condicional sirve para hipótesis y peticiones suaves.",
     "Условное наклонение — для гипотез и вежливых просьб.",
     "quisiera + инфинитив", ["verbos", "expresiones"]),
    ("A2", "Причастия", "Participios",
     "Los participios se usan con haber y ser.",
     "Причастия используются с haber и ser.",
     "-ado / -ido", ["verbos"]),
    ("A2", "Gerundio", "Gerundio",
     "El gerundio expresa una acción simultánea.",
     "Gerundio обозначает одновременное действие.",
     "estoy leyendo", ["verbos", "educacion"]),
    ("A2", "Сравнения", "Comparaciones",
     "Más/menos + adjetivo + que sirven para comparar.",
     "Для сравнения: más/menos + прилагательное + que.",
     "más grande que", ["colores", "casa"]),
    ("A2", "Наречия", "Adverbios",
     "Los adverbios modifican al verbo, no al sustantivo.",
     "Наречия изменяют глагол, не существительное.",
     "hablo despacio", ["verbos", "tiempo"]),
    ("A2", "Возвратные глаголы", "Verbos reflexivos",
     "Con se, la acción recae sobre el propio sujeto.",
     "с se действие направлено на самого субъекта.",
     "me levanto / se llama", ["cuerpo", "verbos"]),
    ("A2", "Perfecto o indefinido", "Perfecto vs indefinido",
     "Hoy → perfecto; ayer → indefinido.",
     "Сегодня → perfecto; вчера → indefinido.",
     "hoy he ido / ayer fui", ["tiempo"]),
    ("A2", "Сослагательное", "Subjuntivo",
     "El subjuntivo expresa deseo, duda o emoción.",
     "Subjuntivo выражает желание, сомнение, эмоцию.",
     "quiero que vengas", ["emociones", "verbos"]),
    ("A2", "Желания", "Deseos",
     "Quiero que + subjuntivo para hablar de deseos ajenos.",
     "quiero que + subjuntivo — желание, чтобы кто-то сделал.",
     "espero que estés bien", ["emociones", "salud"]),
    ("A2", "Придаточные", "Oraciones subordinadas",
     "Cuando + subjuntivo para acciones futuras.",
     "cuando + subjuntivo для будущих действий.",
     "cuando llegues...", ["tiempo", "viajes"]),
    ("A2", "Условные предложения", "Oraciones condicionales",
     "Si + presente, presente; si + imperfecto, condicional.",
     "si + настоящее → настоящее; si + прошедшее → условное.",
     "si tengo tiempo, voy", ["verbos", "tiempo"]),
    ("A2", "Пассивный залог", "Voz pasiva",
     "Ser + participio describe lo que se hace al sujeto.",
     "ser + причастие: действие направлено на подлежащее.",
     "la carta fue escrita", ["trabajo", "compras"]),
    ("A2", "Косвенная речь", "Estilo indirecto",
     "Dijo que... para repetir lo que alguien dijo.",
     "dijo que... — передача чужой речи.",
     "dijo que venía", ["verbos", "expresiones"]),
    ("A2", "Местоимения", "Pronombres relativos",
     "Que, quien, donde unen dos frases.",
     "que, quien, donde связывают части предложения.",
     "el libro que leo", ["educacion", "casa"]),
    ("A2", "В поездке", "De viaje",
     "Frases útiles para hotel, aeropuerto y direcciones.",
     "Полезные фразы для отеля, аэропорта и дороги.",
     "¿Dónde está la estación?", ["viajes", "ciudad"]),
    ("A2", "Итоговый диалог", "Diálogo final",
     "Repite todo lo aprendido в живом диалоге.",
     "Повтори всё выученное в живом диалоге.",
     "Hola → viaje → planes → adiós", ["expresiones", "viajes", "familia"]),
]

LEVELS_META = [
    ("A0", "A0 — Начало", "A0 — Inicio", "С нуля: первые слова и фразы", "Desde cero: primeras palabras"),
    ("A1", "A1 — Базовый", "A1 — Básico", "Уверенное общение на простые темы", "Comunicación sobre temas sencillos"),
    ("A2", "A2 — Продвинутый", "A2 — Avanzado", "Сложные времена и живая речь", "Tiempos complejos y conversación"),
]


def stable_rng(seed_text):
    seed = 0
    for ch in seed_text:
        seed = (seed * 131 + ord(ch)) % (2 ** 32)
    return random.Random(seed)


def build():
    rng_global = random.Random(42)
    words = []
    categories = []
    word_id = {}

    for cat_id, title_ru, title_es, icon, entries in CATEGORIES:
        ids = []
        for es, ru in entries:
            wid = f"w_{cat_id}_{len(ids) + 1:02d}"
            words.append({"id": wid, "es": es, "ru": ru, "categoryId": cat_id})
            word_id[wid] = {"es": es, "ru": ru, "categoryId": cat_id}
            ids.append(wid)
        categories.append({
            "id": cat_id, "titleRu": title_ru, "titleEs": title_es,
            "icon": icon, "wordIds": ids,
        })

    by_category = {c["id"]: c["wordIds"] for c in categories}

    lessons = []
    exercises = []
    levels = []

    for level_id, title_ru, title_es, desc_ru, desc_es in LEVELS_META:
        level_lesson_ids = []
        for idx, (lv, t_ru, t_es, th_es, th_ru, formula, cats) in enumerate(
            [l for l in LESSONS if l[0] == level_id], start=1
        ):
            lid = f"{level_id.lower()}_{idx:02d}"
            r = stable_rng(lid)
            picked = []
            for cat in cats:
                pool = list(by_category[cat])
                r.shuffle(pool)
                picked.extend(pool[:3])
            # добираем до 5 слов
            if len(picked) < 5:
                extra = [w["id"] for w in words if w["id"] not in picked]
                r.shuffle(extra)
                picked.extend(extra[:5 - len(picked)])
            picked = picked[:5]

            ex_ids = []
            all_words = [w["id"] for w in words]

            # 1. es -> ru
            for kind in ("choose", "reverse", "listen", "build"):
                for n, target in enumerate(picked):
                    if kind == "build" and n > 0:
                        continue
                    ex_id = f"{lid}_{kind}_{n}"
                    tw = word_id[target]
                    distract = [w for w in all_words if w != target and word_id[w]["ru"] != tw["ru"]]
                    r.shuffle(distract)
                    opts = [target] + distract[:3]
                    r.shuffle(opts)
                    if kind == "choose":
                        ex = {
                            "id": ex_id, "lessonId": lid, "kind": "choose",
                            "promptRu": f"Переведи: {tw['es']}",
                            "promptEs": f"Traduce: {tw['es']}",
                            "wordId": target,
                            "options": opts, "answerId": target,
                        }
                    elif kind == "reverse":
                        ex = {
                            "id": ex_id, "lessonId": lid, "kind": "reverse",
                            "promptRu": f"Как будет по-испански: {tw['ru']}?",
                            "promptEs": f"¿Cómo se dice en español: {tw['ru']}?",
                            "wordId": target,
                            "options": opts, "answerId": target,
                        }
                    elif kind == "listen":
                        ex = {
                            "id": ex_id, "lessonId": lid, "kind": "listen",
                            "promptRu": "Послушай и выбери перевод",
                            "promptEs": "Escucha y elige la traducción",
                            "audioEs": tw["es"], "wordId": target,
                            "options": opts, "answerId": target,
                        }
                    else:
                        tokens = tw["es"].split()
                        if len(tokens) == 1:
                            alt = [x["es"] for x in words if x["ru"] == tw["ru"] and x["es"] != tw["es"]]
                            tokens = (tokens + alt[:1]) if alt else tokens + ["?"]
                        shuffled = list(tokens)
                        r.shuffle(shuffled)
                        ex = {
                            "id": ex_id, "lessonId": lid, "kind": "build",
                            "promptRu": f"Собери фразу: {tw['ru']}",
                            "promptEs": f"Ordena la frase: {tw['ru']}",
                            "wordId": target,
                            "tokens": shuffled, "answer": tw["es"],
                        }
                    exercises.append(ex)
                    ex_ids.append(ex_id)

            # 2. Составление предложений: по два шаблона на каждое слово урока
            templates_noun = [
                ("Quiero", "я хочу"),
                ("Tengo", "у меня есть"),
                ("Me gusta", "мне нравится"),
                ("Veo", "я вижу"),
                ("Es", "это"),
            ]
            templates_verb = [
                ("Quiero", "я хочу"),
                ("Puedo", "я могу"),
                ("Voy a", "я собираюсь"),
            ]
            templates_other = [
                ("Digo", "я говорю"),
                ("Veo", "я вижу"),
                ("Tengo", "у меня есть"),
            ]

            for n, target in enumerate(picked):
                tw = word_id[target]
                cat = tw["categoryId"]
                if cat == "verbos":
                    tmpl = templates_verb
                elif cat in ("expresiones", "numeros", "colores", "emociones"):
                    tmpl = templates_other
                else:
                    tmpl = templates_noun
                for j, (head_es, head_ru) in enumerate(tmpl[:2]):
                    answer = f"{head_es} {tw['es']}"
                    tokens = answer.split()
                    shuffled = list(tokens)
                    r.shuffle(shuffled)
                    if len(shuffled) > 1 and shuffled == tokens:
                        shuffled[0], shuffled[1] = shuffled[1], shuffled[0]
                    ex_id = f"{lid}_sentence_{n}_{j}"
                    ex = {
                        "id": ex_id, "lessonId": lid, "kind": "build",
                        "promptRu": f"Собери предложение: {head_ru} {tw['ru']}",
                        "promptEs": f"Ordena la frase: {head_ru} {tw['ru']}",
                        "wordId": target,
                        "tokens": shuffled, "answer": answer,
                    }
                    exercises.append(ex)
                    ex_ids.append(ex_id)

            lessons.append({
                "id": lid, "levelId": level_id, "index": idx,
                "titleRu": t_ru, "titleEs": t_es,
                "theoryRu": th_ru, "theoryEs": th_es,
                "formula": formula,
                "wordIds": picked, "exerciseIds": ex_ids,
            })
            level_lesson_ids.append(lid)

        levels.append({
            "id": level_id, "titleRu": title_ru, "titleEs": title_es,
            "descRu": desc_ru, "descEs": desc_es,
            "lessonIds": level_lesson_ids,
        })

    content = {
        "meta": {
            "title": "Spanish Galaxy",
            "version": 1,
            "uiLanguages": ["ru", "es"],
            "targetLanguages": ["es"],
            "note": "Теория на русском, примеры и аудио — на испанском.",
        },
        "levels": levels,
        "categories": categories,
        "words": words,
        "lessons": lessons,
        "exercises": exercises,
    }

    payload = json.dumps(content, ensure_ascii=False, indent=2)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(payload, encoding="utf-8")
    OUT_WEB.parent.mkdir(parents=True, exist_ok=True)
    OUT_WEB.write_text(payload, encoding="utf-8")
    print(f"OK: {OUT}")
    print(f"OK: {OUT_WEB}")
    print(f"levels={len(levels)} lessons={len(lessons)} words={len(words)} exercises={len(exercises)}")


if __name__ == "__main__":
    build()
