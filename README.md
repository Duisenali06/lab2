# Киноафиша — Lab 2: A Production-Ready REST API Client

Flutter-приложение: каталог фильмов из публичного **OMDb API** (поиск, детали,
рейтинги) и **мои брони** сеансов с полным CRUD на **MockAPI**. Вход через
**dummyjson** (настоящий JWT), настройки и фото профиля переживают перезапуск,
без сети показывается последний сохранённый список.

![Экран фильма](docs/screenshots/movie_detail.png)
![Мои брони](docs/screenshots/bookings.png)

## Запуск

```powershell
# один раз
flutter pub get
copy env\example.json env\dev.json   # и вписать свой OMDB_KEY

# с настоящими серверами
flutter run -d web-server --web-port 8080 --dart-define-from-file=env/dev.json

# без сети, на Fake-репозиториях (так идёт защита). Вход: demo / demo123
flutter run -d web-server --web-port 8080 --dart-define-from-file=env/fakes.json

# тесты и проверки
flutter test
flutter analyze
dart format --output=none --set-exit-if-changed .
bash tool/check_layers.sh            # пусто = слои чистые
```

Настоящий вход (dummyjson): демо-пользователи из документации dummyjson.com,
например `emilys`.

## Релиз (Android)

```powershell
dart run flutter_launcher_icons            # иконка, адаптивная на Android
dart run flutter_native_splash:create      # заставка, вкл. Android 12
# ключ: android/app/upload-keystore.jks + android/key.properties (оба не в git),
# образец — android/key.properties.example
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Архитектура в пяти строках

Карта «что где лежит» — [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

1. `lib/core/` — `ApiClient` (единственный, кто ходит в сеть), sealed `ApiException`, `Env`, хранилища, общие виджеты 4 состояний.
2. `lib/features/<movies|bookings|account>/` — модель → репозиторий (interface + Http + Fake) → `ChangeNotifier` → экраны.
3. Зависимости только вниз: экран знает notifier, notifier — интерфейс репозитория, репозиторий — `ApiClient`.
4. `main.dart` — composition root: выбирает Http… или Fake… по `USE_FAKES`, читает настройки и токен до `runApp`.
5. Ошибки идут одним путём: `SocketException`/таймаут/4xx/5xx/плохой JSON → подкласс `ApiException` → `switch` без `default` на экране.

## Тесты

**83 теста** (`flutter test`), все офлайн: `MockClient` для 401/404/422/500,
`SocketException`, сервер без ответа (таймаут), битый JSON; `fromJson` с верным
объектом и с неверным типом для каждой модели; по два правила на каждый
`ChangeNotifier`; виджет-тесты обоих списков (ошибка → «Повторить», пустое
состояние); офлайн-кэш; настройки «после перезапуска».

## Проверки (R37)

```
$ dart analyze
Analyzing lab2...
No issues found!

$ dart format --output=none --set-exit-if-changed .
Formatted 87 files (0 changed) in 0.20 seconds.

$ bash tool/check_layers.sh
(пусто — слои чистые)
```

Разбор стектрейса посаженной ошибки — в [docs/trace.md](docs/trace.md)
(`dart run tool/planted_crash.dart`).

## Команда

| Область | Владелец | Ревьюер |
|---|---|---|
| `features/movies`, `core/api` | Темирлан Дуйсенали | Напарник (вписать) |
| `features/bookings`, `core/storage` | Темирлан Дуйсенали | Напарник (вписать) |
| `features/account`, `core/widgets` | Напарник (вписать) | Темирлан Дуйсенали |
| `test/`, `tool/`, `docs/` | Темирлан Дуйсенали | Напарник (вписать) |

Подробно — в [TEAM.md](TEAM.md).

## Decisions

1. Каталог — OMDb: ключ выдаётся сразу, есть поиск по API, страницы и вложенный массив `Ratings`. — Темирлан
2. OMDb отвечает «не найдено» статусом 200 с `"Response": "False"`; это превращается в пустую страницу в `HttpMoviesRepository`, а не на экране. — Темирлан
3. Числа OMDb приходят строками (`"148 min"`, `"N/A"`); их разбирает `OmdbValue`, поэтому в `fromJson` нет ни одного `!`. — Темирлан
4. Брони — MockAPI: настоящие `201` на создание и `404`, без своего сервера. — Темирлан
5. После удаления брони список заново читается с сервера, а не правится локально. — Темирлан
6. Все ошибки — один sealed `ApiException` с шестью подклассами; экраны делают `switch` без `default`, поэтому новый подкласс не скомпилируется, пока его не обработают. — Темирлан
7. Таймаут 10 с задан в одной константе `ApiClient.defaultTimeout`. — Темирлан
8. Токен живёт только в `flutter_secure_storage`, заголовок `Bearer` добавляет `ApiClient`; ни экран, ни notifier токен не видят. — Темирлан
9. Настройки читаются из `shared_preferences` до `runApp`, поэтому тема не мигает. — Темирлан
10. Офлайн-кэш и фото лежат в документах приложения (на web — в localStorage), никогда во временной папке. — Темирлан
11. Приложение пока проверяется в браузере; Android-сборка и релиз отложены до установки Android SDK. — Темирлан
