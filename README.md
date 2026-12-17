# Spanish Galaxy

Нативный iOS-аналог **German Galaxy** для испанского языка.

## Принятые решения

| Вопрос | Ответ |
| --- | --- |
| Платформа | iOS сначала |
| Стек | Нативный SwiftUI (Swift 5.9, iOS 16+) |
| Объём | Сразу как German Galaxy: курс A0–A2, словарь, аудио, сертификаты, Premium |
| Язык интерфейса | Русский + испанский (переключатель в Профиле) |
| Сборка | GitHub Actions на macOS-раннере (облачный Mac) |

## Что уже сделано

### Контент
- `tools/generate_content.py` — генератор контента (правится вручную, без Xcode).
- `SpanishGalaxy/Resources/content.json`:
  - **3 уровня** A0 / A1 / A2
  - **50 уроков** с теорией-формулой (RU) и примером (ES)
  - **296 слов** в **20 категориях**
  - **1300 упражнений**: перевод, обратный перевод, аудирование, сборка фраз и предложений

### Приложение (SwiftUI)
- `App/SpanishGalaxyApp.swift` — точка входа.
- `Models/Models.swift` — модели контента и состояния пользователя.
- `Services/`
  - `ContentService` — загрузка `content.json`, индексы слов/уроков.
  - `SpeechService` — озвучка через `AVSpeechSynthesizer`, голос `es-ES` (без аудиофайлов).
  - `ProgressStore` — уроки, слова, жизни, подсказки, язык, Premium (UserDefaults).
  - `StoreService` — StoreKit 2: покупки и восстановление.
- `Views/`
  - `CourseView` — список уровней и уроков с прогрессом.
  - `LessonView` — теория + 4 типа упражнений (включая составление предложений), жизни, безлимитные подсказки, завершение.
  - `DictionaryView` — поиск, категории, избранное, озвучка.
  - `ProfileView` — статистика, язык UI, сертификаты, сброс прогресса.
  - `CertificateView` — именной сертификат + экспорт картинкой.
  - `PaywallView` — 3 тарифа (1 мес / 12 мес / навсегда).

### Инфраструктура
- `project.yml` — описание проекта для **XcodeGen** (собирает `.xcodeproj`).
- `SpanishGalaxy/Supporting/Info.plist` — локализации ru/es, SwiftUI-жизненный цикл.
- `SpanishGalaxyTests/ContentTests.swift` — проверки контента.
- `.github/workflows/ios.yml` — сборка и тесты в GitHub Actions на `macos-14`.

## Как запустить сборку

1. Создай репозиторий на GitHub и залей папку `SpanishGalaxy` целиком.
2. В репозитории открой **Actions** → workflow **iOS Build & Tests** → **Run workflow**.
3. Лог сборки покажет ошибки компиляции (если есть) и результат тестов.

Локально (если появится Mac):

```bash
brew install xcodegen
xcodegen generate --spec project.yml
open SpanishGalaxy.xcodeproj
```

## Важно про оплату

Тарифы в `StoreService` используют product ID вида `spanishgalaxy.premium.month`.
Чтобы реально принимать платежи, нужно завести эти ID в **App Store Connect**
(подписки) и подписать соглашение. До этого покупки нельзя протестировать в Sandbox.

## Пересборка контента

```powershell
py -3 tools/generate_content.py
```

## Статус

Каркас приложения и контент готовы. Дальше — прогон сборки в GitHub Actions
и исправление ошибок компиляции по логам, затем подключение StoreKit-продуктов.
