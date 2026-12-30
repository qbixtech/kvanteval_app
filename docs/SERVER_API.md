# Подготовка к серверу, авторизации и облачным файлам (этап 2)

Статус: **подготовлено в коде, сетевых вызовов нет**. Приложение остаётся
local-first: проекты, эксперт, квантум и настройки хранятся на устройстве
(Android — `filesDir` приложения; Web — `localStorage`; desktop — каталог
пользователя). Облако — необязательная альтернатива для резервных копий и
совместной работы.

## Что уже есть в коде

| Элемент | Файл | Назначение |
|---|---|---|
| `CloudConfig` | `lib/services/cloud_service.dart` | `baseUrl` из `--dart-define=KVANTEVAL_API_URL=...`; `isConfigured` |
| `CloudBackend` (interface) | `lib/services/cloud_service.dart` | `status()`, `signIn(email,password)`, `signOut()`, `uploadBackup(json)`, `downloadBackup()` |
| `DisabledCloudBackend` | `lib/services/cloud_service.dart` | заглушка по умолчанию; UI вкладки «Данные» показывает статус и бейджи будущих возможностей |
| JSON-бэкап | `lib/services/report_builder.dart` → `buildBackupJson` | готовый payload для загрузки на сервер (`version`, `expertName`, `expertKvantum`, `projects`) |
| Импорт JSON | `AppShell._importJson` + `ProjectEvaluation.fromJson` | единая точка входа для восстановления с сервера (тот же формат) |
| Версия формата | `AppState.toJson` → `version: 4.0-flutter` | миграции при развитии API |

## Планируемый API (черновик v1)

Базовый URL: `KVANTEVAL_API_URL`, например `https://api.kvanteval.example`.
Формат: JSON, HTTPS, Bearer-токены.

### Авторизация

```
POST /api/v1/auth/register {email, password, name}          → 201 {user, tokens}
POST /api/v1/auth/login    {email, password}                → 200 {user, accessToken, refreshToken, expiresIn}
POST /api/v1/auth/refresh  {refreshToken}                   → 200 {accessToken, refreshToken}
POST /api/v1/auth/logout   (Bearer)                         → 204
GET  /api/v1/me            (Bearer)                         → 200 {id, email, name, institution, role}
```

Роли: `expert` (оценивает), `methodist` (аналитика по учреждению),
`admin`. Хранить refresh-токен — в защищённом хранилище платформы
(Android Keystore / flutter_secure_storage при подключении этапа 2).

### Синхронизация проектов (local-first)

```
GET  /api/v1/projects?updatedSince=<iso8601>    (Bearer) → 200 {projects: [...], serverTime}
PUT  /api/v1/projects/{id}                      (Bearer) → 200 {project, updatedAt}
DELETE /api/v1/projects/{id}                    (Bearer) → 204
POST /api/v1/sync                                 (Bearer) {lastSyncAt, changes: [...]} → 200 {applied, conflicts, serverChanges}
```

- `ProjectEvaluation.toJson()` — единица синхронизации (id, kvantum, scores,
  totalScore, grade, timestamps).
- Конфликты решаются по `updatedAt` (побеждает более свежая запись) + ручной
  выбор при равенстве; оффлайн-изменения копятся в локальном журнале.
- Бэкенд может считать агрегаты (средние по квантумам/учреждениям) — для
  методистов; приложение отображает их после `GET /api/v1/analytics`.

### Файлы на сервере (альтернатива локальным экспортам)

```
POST /api/v1/files          multipart или presigned URL → {id, url, expiresAt}
GET  /api/v1/files/{id}     → 200 (бинарный/redirect)
GET  /api/v1/files?type=backup&page=1 → [{id, filename, size, createdAt}]
```

- CSV/JSON/PDF из `services/report_builder.dart` загружаются как есть;
  метаданные (filename, mime, size, sha256) — в теле запроса.
- Альтернатива multipart: `POST /api/v1/files/presign` → `{uploadUrl, fileId}`
  для прямой загрузки в S3-совместимое хранилище.

## Порядок внедрения этапа 2

1. Реализовать `HttpCloudBackend implements CloudBackend` (пакет `http` или
   `dio`) + хранение токенов; экран входа/регистрации (на базе существующих
   дизайн-компонентов «Изумруд Q»).
2. В «Данных» заменить карточку «Синхронизация · подготовка» на управление
   профилем: вход, статус, кнопки «В облако»/«Из облака».
3. Периодическая/ручная синхронизация проектов через `sync`-эндпоинт.
4. Загрузка экспортов в `POST /api/v1/files`; выбор «сохранить локально / на
   сервер» в диалогах экспорта.
5. Веб-версия: `flutter build web` на домене; CORS на API; тот же
   `CloudBackend`. Хранение на Web — localStorage + серверная копия.

## Ограничения текущего этапа

- Никаких сетевых запросов и зависимостей не добавлено: `DisabledCloudBackend`
  возвращает статус «локальный режим».
- Формат JSON-бэкапа v4 обратно совместим с импортом v3 (поля `kvantum` и
  `settings` опциональны при чтении).
