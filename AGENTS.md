# AGENTS.md — входная точка для агентов

Этот файл — единственная точка входа для любого агента (человека или ИИ),
впервые открывшего репозиторий. Прочитай его целиком — и можно работать, не
изучая проект заново. После завершения задачи **обязательно** добавь отчёт в
`docs/AGENT_WORKLOG.md` по шаблону из раздела «Отчётность».

## Что это за проект

**Kvanteval / «Кванториум Оценка»** — кроссплатформенное Flutter-приложение
(Android, Web, Windows/Linux/macOS) для оценивания проектов в детских
технопарках «Кванториум». Приложение **планшет-first**, local-first, без сервера.
Язык интерфейса — русский.

- Пакет: `kvanteval` (Android: `com.example.flutter_kvant_app`), версия `1.0.0+1`.
- Стек: Flutter 3.44.1 / Dart 3.12.1, Material 3 только как база — весь UI
  собственный (дизайн-система «Изумруд Q»), без внешних пакетов и шрифтов.
- Зависимости: только `cupertino_icons`, `flutter_lints` (dev).

## Команды

```bash
flutter pub get
flutter analyze                 # должно быть 0 issues
flutter test                    # unit + widget тесты
flutter build web               # проверка веб-сборки
flutter build apk --debug --target-platform android-arm64
```

Окружение этого ПК (Windows, всё вынесено на D:):
`ANDROID_HOME=D:\Android\Sdk`, `ANDROID_USER_HOME=D:\Android\.android`,
`GRADLE_USER_HOME=D:\Android\gradle`; кеш Flutter (`C:\Users\Kirill\flutter\bin\cache`)
и Pub Cache — junction-ссылки на `D:\flutter-cache` и `D:\pub-cache`.
adb: `D:\Android\Sdk\platform-tools\adb.exe`.

### Запуск и проверка на Android — только Tinydroid

Глобальное правило: для мобильных приложений использовать лёгкий эмулятор
**Tinydroid** (`C:\Program Files\Tinydroid\tinydroid-v0.11.5.exe`, команда
`tinydroid`), а не Android Studio Emulator.

```powershell
Start-Process 'C:\Program Files\Tinydroid\tinydroid-v0.11.5.exe' -ArgumentList '--app','build\app\outputs\flutter-apk\app-debug.apk','--no-stats'
& 'D:\Android\Sdk\platform-tools\adb.exe' connect localhost:5555
& 'D:\Android\Sdk\platform-tools\adb.exe' -s localhost:5555 logcat -d
& 'D:\Android\Sdk\platform-tools\adb.exe' -s localhost:5555 shell screencap -p /sdcard/s.png
```

Tinydroid = Android 11 (API 30), только `arm64-v8a`, debug-сборка для
adb-автоматизации (input/uiautomator), нет Google Play Services и JDWP.
Приложение должно работать на API 30 (minSdk 24).

## Архитектура (lib/)

| Файл | Назначение |
|---|---|
| `main.dart` | `main()`, `KvantevalApp` (MaterialApp, тема по `AppSettings`), сплэш |
| `models/kvantum.dart` | 18 квантумов: id, название, глиф, цвет, веса компетенций |
| `models/evaluation.dart` | Компетенции, `ProjectEvaluation`, веса, `calculateTotalScore(scores, kvantum: …)`, грейды |
| `models/app_settings.dart` | `AppSettings`: тема, акцент, стиль навигации, компактные карточки |
| `core/format.dart` | Форматтеры (`formatWeight`, `formatDate`, `csvCell`, `initialsOf`) |
| `theme/app_theme.dart` | `AppPalette` (ThemeExtension), 4 акцентные палитры, `AppTheme.light/dark`, `gradeColor`, `scoreSegmentColor` |
| `state/app_state.dart` | `AppState` (ChangeNotifier): проекты, эксперт, квантум, настройки; дебаунс-сохранение 350 мс; кэш агрегатов |
| `screens/app_shell.dart` | Адаптивный каркас: rail ≥840dp (расширенный ≥1200), капсульная/классическая навигация, экспорт/импорт/очистка |
| `screens/projects_tab.dart` | Профиль эксперта (квантум → имя), статистика, ленивая `SliverGrid` карточек |
| `screens/analytics_tab.dart` | Лучший проект, средние по компетенциям, рейтинг, уровни |
| `screens/data_tab.dart` | Экспорт CSV/JSON/PDF, импорт, очистка, карточка «Синхронизация (подготовка)» |
| `screens/settings_tab.dart` | Оформление (тема/акцент/навигация/компактность), профиль, KvantoScore, о приложении |
| `widgets/app_ui.dart` | `AppCard`, `AppPillButton`, `AppIconButton`, `AppTag`, `SegmentedControl`, `AppToggle`, `SectionLabel`, `showAppSnack` |
| `widgets/kvantum_logo.dart` | `KvantumLogo` (эмблема-бейдж), `BrandMark` |
| `widgets/kvantum_picker.dart` | `showKvantumPicker` — шторка выбора квантума, `kvantumFocus` |
| `widgets/nav_bars.dart` | `CapsuleBottomNav` (+FAB «+»), `ClassicBottomNav`, `AppSideRail`, `appDestinations` |
| `widgets/app_header.dart` | Шапка: заголовок, пилюля квантума, аватар эксперта |
| `widgets/project_card.dart` | Карточка проекта (без радара — 6 мини-сегментов компетенций) |
| `widgets/project_editor_dialog.dart` | Диалог оценки: поля, тип, шкала 0–4, веса квантума, итог + радар |
| `widgets/radar_chart.dart` | CustomPainter-радар; `shouldRepaint` по `mapEquals` и цветам |
| `services/storage_service_{io,web,stub}.dart` | Хранение: Android `filesDir` (MethodChannel `kvantorium_eval/storage`), Web localStorage, stub; запись атомарная |
| `services/export_service_{io,web,stub}.dart` | CSV/JSON/PDF-экспорт, выбор JSON (Android — `kvantorium_eval/export`, Kotlin) |
| `services/report_builder.dart` | Чистые функции: `buildCsv`, `buildBackupJson`, `buildReportPayload` |
| `services/cloud_service.dart` | Контракт будущего облака (`CloudConfig`, `CloudBackend`, `DisabledCloudBackend`) |
| `android/.../MainActivity.kt` | MethodChannel: `saveText`, `savePdfReport`, `pickJsonText`, `filesDir`; PDF через `PdfDocument`, MediaStore Downloads |
| `test/widget_test.dart` | Тесты модели, весов квантумов, JSON, CSV, smoke UI |

## Система оценивания «KvantoScore» (кратко)

- 6 компетенций (`product, tech, research, communication, independence, perspectives`), шкала 0–4.
- Веса зависят от **квантума эксперта** и всегда в сумме дают **6.5** → максимум **26.0** балла.
- Уровни: 0–7 Начинающий, 8–13 Базовый, 14–19 Продвинутый, 20–26 Экспертный.
- 18 квантумов: 16 федеральных направлений + **Нейроквантум** (нейросети, ИИ-агенты, вайбкодинг) + **Универсальный** профиль.
- Квантум выбирается экспертом **первым полем** в карточке профиля (и в настройках); новые проекты наследуют его, у существующих квантум хранится в JSON (`kvantum`), старые данные мигрируют в `universal`.
- Полная таблица весов и эмблем: `docs/KVANTUM_SCORING.md`.

## Дизайн-система «Изумруд Q» (кратко)

- Палитра: светлая `#F2FAF6` фон / `#FFFFFF` поверхность / `#0F2A22` текст; тёмная `#081C16` фон / `#0F2A22` поверхность / `#EAF7F1` текст. Акценты: `mint #1FC98E`, `sky #1BAAE3`, `lime #A2C617`, `orange #E63312` (якоря — фирменные цвета Кванториума `#00713C`, `#213A8F/#1BAAE3`, `#A2C617`, `#E63312`).
- Токены: радиусы карточек 22–28, пилюли 999, кнопки 40/50, отступы 10/12/14/16/24; мягкие тени только в светлой теме.
- Уникальные элементы: hero-градиентные карточки с кругами-сотами, эмблемы-сквирклы квантумов, капсульная навигация с центральной FAB «+», скор-пилюли, 6-сегментные индикаторы компетенций, радар в диалоге/аналитике.
- Настройки: тема (Система/Светлая/Тёмная), акцент (4), навигация (Капсульная/Классическая), компактные карточки. Хранятся в общем JSON (`settings`).

## Оптимизация — правила

- Не писать в хранилище на каждое нажатие: только через `AppState` (дебаунс 350 мс), тяжёлое — `await state.flush()`.
- Агрегаты — только через кэш `AppState` (`evaluatedCount`, `averageScore`, `rankedProjects`).
- Списки проектов — `SliverGrid`/builder (лениво); в карточке списка не рендерить радар.
- `RadarChart` перерисовывается только при смене данных/цветов (`mapEquals`), обёрнут в `RepaintBoundary`.
- Тяжёлые или анимированные поддеревья не пересоздавать в `build`; стили/темы кэшируются (`AppTheme._cache`).
- `main.dart` не должен разрастаться: новый код — в `screens/`, `widgets/`, `models/`, `services/`, `state/`.
- Kotlin: PDF и сохранение — в фоне (`Executors.newSingleThreadExecutor()`), ответ MethodChannel — в main thread; `PdfDocument.close()` в `finally`.

## Подготовка к серверу и вебу

- Приложение local-first; интерфейс к будущему API — `lib/services/cloud_service.dart`
  (`CloudConfig` читает `--dart-define=KVANTEVAL_API_URL=...`, `CloudBackend`:
  `signIn/signOut/uploadBackup/downloadBackup`).
- Контракт API, модель авторизации и файлов — `docs/SERVER_API.md`. Экраны не
  должны обращаться к сети напрямую — только через сервисы.
- Веб-сборка (`flutter build web`) должна оставаться рабочей (условные импорты).

## Отчётность агентов (обязательно)

Каждый агент после работы дописывает запись **в конец** `docs/AGENT_WORKLOG.md`:

```markdown
## YYYY-MM-DD — <роль/агент> — <короткое название задачи>
- **Сделано:** 2–4 пункта.
- **Файлы:** ключевые пути.
- **Проверки:** `flutter analyze` / `flutter test` / сборка / Tinydroid (что именно).
- **Открытые вопросы / идеи:** если есть.
```

Шаблон и примеры — в `docs/AGENT_WORKLOG.md`. Другие документы: `ARCHITECTURE.md`
(историческое описание v1), `CHANGELOG.md`, `CONTRIBUTING.md`.

## Правила для агентов

1. Сначала прочитай этот файл и `docs/AGENT_WORKLOG.md` (последние записи).
2. Меняй файлы хирургически; не переписывай без причины то, что работает.
3. Никаких новых зависимостей и внешних шрифтов без явной необходимости.
4. Сохраняй совместимость JSON-формата (старые бэкапы v3 должны импортироваться).
5. После изменений: `flutter analyze` (0 issues) → `flutter test` → сборка/проверка.
6. Никогда не коммить секреты и ключи; правки в git — только по запросу.
7. Язык UI и документации — русский; имена файлов/классов — как принято в коде.
8. Перед PR: `git fetch upstream && git checkout -b <ветка> main` (origin — форк
   `qbixtech/kvanteval_app`, upstream — `VoKiLike/kvanteval_app`).
