# Карта проекта «Киноафиша»

Шпаргалка к защите: что где лежит. Ссылки кликабельны в VS Code
(Ctrl+Shift+V — предпросмотр). Номера строк — на 12.12.2026.

## 1. Слои (зависимости только вниз)

```
Экран (Widget)          movies_list_screen.dart, booking_form_screen.dart …
   │ context.watch / read
ChangeNotifier          movies_notifier.dart, bookings_notifier.dart, auth_notifier.dart
   │ знает только интерфейс
Репозиторий (interface) movies_repository.dart, bookings_repository.dart, auth_repository.dart
   ├─ Http…Repository   ходит в сеть через ApiClient
   └─ Fake…Repository   данные в памяти (USE_FAKES=true, тесты)
ApiClient               lib/core/api/api_client.dart — единственный, кто вызывает http
```

Кто что создаёт — только [main.dart](../lib/main.dart#L35) (composition root).

## 2. Папки

| Папка | Что внутри |
|---|---|
| `lib/main.dart` | старт: настройки, токен, выбор Http/Fake, провайдеры |
| `lib/app.dart` | `MaterialApp`, тема, маршруты, «не вошёл → экран входа» |
| `lib/home_screen.dart` | 3 вкладки: Афиша / Мои брони / Профиль |
| `lib/core/api/` | сеть: `ApiClient`, ошибки, разбор JSON |
| `lib/core/state/` | `LoadState`: Loading / Failed / Loaded |
| `lib/core/storage/` | токен, кэш JSON (файл / localStorage / память) |
| `lib/core/widgets/` | общие виджеты: загрузка, ошибка, пусто, баннер, диалог |
| `lib/core/env.dart` | ключи и хосты из `--dart-define` |
| `lib/features/movies/` | каталог OMDb: поиск, страницы, детали |
| `lib/features/bookings/` | брони на MockAPI: CRUD, форма |
| `lib/features/account/` | вход, настройки, фото профиля, «О приложении» |
| `test/` | тесты, та же структура, что `lib/` |
| `env/` | `dev.json` (ключ, не в git), `fakes.json`, примеры |
| `tool/` | `check_layers.sh`, `planted_crash.dart` |
| `docs/` | этот файл, `trace.md`, `packages.md`, скриншоты |

## 3. «Где это?» — быстрый поиск

### Сеть и ошибки
| Вопрос | Где |
|---|---|
| Единственный HTTP-клиент | [api_client.dart](../lib/core/api/api_client.dart) — `get / post / put / delete` |
| Таймаут 10 с | [api_client.dart:28](../lib/core/api/api_client.dart#L28) `defaultTimeout`, применяется в :82 |
| Токен `Bearer` в заголовок | [api_client.dart:76](../lib/core/api/api_client.dart#L76) |
| Статус → исключение (401/404/4xx/5xx) | [api_client.dart:98](../lib/core/api/api_client.dart#L98) `_check` |
| Битый JSON → `BadResponseException` | [api_client.dart:110](../lib/core/api/api_client.dart#L110) `_decode` |
| Лог запросов (только debug) | [api_client.dart:120](../lib/core/api/api_client.dart#L120) `_log` |
| Все виды ошибок (sealed) | [api_exception.dart](../lib/core/api/api_exception.dart) — 6 подклассов |
| Текст ошибки на экране, `switch` без `default` | [error_view.dart:14](../lib/core/widgets/error_view.dart#L14) `messageFor` |
| Безопасное чтение полей JSON | [json_field.dart](../lib/core/api/json_field.dart) `string / number / date …` |
| Ошибка «не то поле» | [json_field_exception.dart](../lib/core/api/json_field_exception.dart) |
| `http` создаётся не в main | [http_client_factory.dart](../lib/core/api/http_client_factory.dart) |

### Фильмы (OMDb)
| Вопрос | Где |
|---|---|
| Модели | `movie_summary.dart`, `movie_details.dart`, `rating.dart`, `movie_page.dart` |
| `fromJson` / `toJson` / `copyWith` | в каждой модели; пример [movie_details.dart:25](../lib/features/movies/movie_details.dart#L25) |
| `"N/A"`, `"148 min"`, `"2,345,678"` | [omdb_value.dart](../lib/features/movies/omdb_value.dart) |
| Запрос поиска и деталей | [http_movies_repository.dart:30](../lib/features/movies/http_movies_repository.dart#L30) `search`, :91 `getById` |
| «Movie not found!» → пустой список | [http_movies_repository.dart:56](../lib/features/movies/http_movies_repository.dart#L56) |
| Офлайн-кэш последнего списка | [http_movies_repository.dart:79](../lib/features/movies/http_movies_repository.dart#L79) `_readCache` + [stale_banner.dart](../lib/core/widgets/stale_banner.dart) |
| Debounce 500 мс, минимум 3 буквы | [movies_notifier.dart:50](../lib/features/movies/movies_notifier.dart#L50) `onQueryChanged`, :18, :22 |
| Старый ответ не перетирает новый | [movies_notifier.dart:97](../lib/features/movies/movies_notifier.dart#L97) `_load`, счётчик `_requestId` |
| Подгрузка страниц, без двойного запроса | [movies_notifier.dart:71](../lib/features/movies/movies_notifier.dart#L71) `loadMore` |
| Повторить / pull-to-refresh | [movies_notifier.dart](../lib/features/movies/movies_notifier.dart#L67) `retry`, `refresh` |
| 4 состояния экрана | [movies_list_screen.dart](../lib/features/movies/movies_list_screen.dart) |
| Список на телефоне, сетка от 600 px | [movie_results_view.dart:17](../lib/features/movies/movie_results_view.dart#L17) `LayoutBuilder` |
| `context.select` (счётчик «N найдено») | [results_count.dart:14](../lib/features/movies/results_count.dart#L14) |
| Экран фильма, ссылка IMDb | [movie_detail_view.dart:17](../lib/features/movies/movie_detail_view.dart#L17) `_openImdb` |
| Кнопка «Забронировать» | [movie_detail_view.dart:27](../lib/features/movies/movie_detail_view.dart#L27) `_book` |

### Брони (MockAPI, CRUD)
| Вопрос | Где |
|---|---|
| Модель брони, `total`, `daysLeft` | [booking.dart](../lib/features/bookings/booking.dart) (`fromJson` :21) |
| Формат 2D/3D/IMAX, статус | `booking_format.dart`, `booking_status.dart` |
| GET / POST / PUT / DELETE | [http_bookings_repository.dart](../lib/features/bookings/http_bookings_repository.dart) |
| Логика списка, создание, удаление | [bookings_notifier.dart](../lib/features/bookings/bookings_notifier.dart) — `load`, `create`, `update`, `delete` (:64) |
| После удаления — перечитать с сервера | [bookings_notifier.dart:64](../lib/features/bookings/bookings_notifier.dart#L64) |
| Удаление с подтверждением | [bookings_list_view.dart:33](../lib/features/bookings/bookings_list_view.dart#L33) + [confirm_dialog.dart](../lib/core/widgets/confirm_dialog.dart) |
| Форма создания/редактирования | [booking_form_screen.dart](../lib/features/bookings/booking_form_screen.dart) — `_save` :72 |
| «Есть несохранённые изменения» | [booking_form_screen.dart:105](../lib/features/bookings/booking_form_screen.dart#L105) `PopScope` |
| Валидация полей | [booking_validators.dart](../lib/features/bookings/booking_validators.dart) |
| Выбор даты и времени | [session_date_field.dart](../lib/features/bookings/session_date_field.dart) |

### Аккаунт
| Вопрос | Где |
|---|---|
| Вход (dummyjson), токен в хранилище | [http_auth_repository.dart:20](../lib/features/account/http_auth_repository.dart#L20) |
| Состояние входа, кнопка блокируется | [auth_notifier.dart:24](../lib/features/account/auth_notifier.dart#L24) `signIn` |
| Экран входа, валидация | [login_screen.dart:33](../lib/features/account/login_screen.dart#L33) `_submit` |
| Не вошёл → экран входа | [app.dart:22](../lib/app.dart#L22) `_route` |
| Где хранится токен | [flutter_secure_store.dart](../lib/core/storage/flutter_secure_store.dart) |
| Тема, стартовый запрос (shared_preferences) | [settings_notifier.dart](../lib/features/account/settings_notifier.dart) |
| Фото профиля, разрешение камеры | [profile_photo_tile.dart:42](../lib/features/account/profile_photo_tile.dart#L42) `_cameraAllowed` |
| Отказ навсегда → открыть настройки | [profile_photo_tile.dart:60](../lib/features/account/profile_photo_tile.dart#L60) |
| Где сохраняется фото | `file_photo_store.dart` (телефон), `prefs_photo_store.dart` (web) |
| Версия, режим сборки, лицензии | [about_screen.dart](../lib/features/account/about_screen.dart) |
| Выход | [settings_screen.dart:14](../lib/features/account/settings_screen.dart#L14) `_signOut` |

### Запуск, настройки, релиз
| Вопрос | Где |
|---|---|
| Выбор Http или Fake | [main.dart:44](../lib/main.dart#L44) `if (Env.useFakes)` |
| Кэш: файл на телефоне, localStorage в web | [main.dart:52](../lib/main.dart#L52) |
| Ключ OMDb, хосты | [env.dart](../lib/core/env.dart) ← `env/dev.json` |
| Маршруты | [routes.dart](../lib/core/routes.dart) |
| Вкладки сохраняют состояние | [home_screen.dart:25](../lib/home_screen.dart#L25) `IndexedStack` |
| Разрешения Android | `android/app/src/main/AndroidManifest.xml` |
| Подпись релиза | `android/app/build.gradle.kts` + `android/key.properties` (не в git) |
| Иконка и заставка | `assets/icon/`, настройки в `pubspec.yaml` |
| Проверка слоёв | `tool/check_layers.sh` |
| Посаженная ошибка и стектрейс | `tool/planted_crash.dart`, [trace.md](trace.md) |

## 4. Тесты

| Файл | Что проверяет |
|---|---|
| `test/core/api/api_client_test.dart` | 401/404/422/500, нет сети, таймаут, битый JSON, токен |
| `test/features/movies/http_movies_repository_test.dart` | OMDb-ответы и страницы, «не найдено», неверный тип, 401 |
| `test/features/movies/movie_details_test.dart` | `fromJson` верный и с неверным типом |
| `test/features/movies/movies_notifier_test.dart` | debounce, устаревшие ответы, retry, короткий запрос |
| `test/features/movies/movies_cache_test.dart` | офлайн-кэш |
| `test/features/movies/movies_list_screen_test.dart` | ошибка → «Повторить», пусто, сетка |
| `test/features/bookings/*` | модель, репозиторий, notifier, валидаторы, экран списка |
| `test/features/account/*` | вход, токен, настройки «после перезапуска» |

## 5. Путь одного запроса (пример: поиск)

1. Пользователь печатает → [movie_search_field.dart](../lib/features/movies/movie_search_field.dart) вызывает `onQueryChanged`.
2. Через 500 мс `MoviesNotifier.search` → `_load` ставит `Loading`.
3. `HttpMoviesRepository.search` → `ApiClient.get('/', query)`.
4. `ApiClient`: таймаут, `_check` статуса, `_decode` JSON.
5. Репозиторий → `MoviePage.fromJson`; ошибка поля → `BadResponseException`.
6. Notifier ставит `Loaded(page)` или `Failed(e)` → `notifyListeners()`.
7. [movies_list_screen.dart](../lib/features/movies/movies_list_screen.dart) делает `switch` по состоянию и рисует список / ошибку / пусто.
