# TEAM.md

## Owners

| Folder | Owner | Reviewer |
|---|---|---|
| `lib/core/api`, `test/core/api` | Темирлан Дуйсенали | Напарник (вписать) |
| `lib/core/storage`, `lib/core/state`, `lib/core/widgets` | Темирлан Дуйсенали | Напарник (вписать) |
| `lib/features/movies`, `test/features/movies` | Темирлан Дуйсенали | Напарник (вписать) |
| `lib/features/bookings`, `test/features/bookings` | Темирлан Дуйсенали | Напарник (вписать) |
| `lib/features/account`, `test/features/account` | Напарник (вписать) | Темирлан Дуйсенали |
| Release (`android/`, `env/`, versions) | Напарник (вписать) | Темирлан Дуйсенали |

Split: by feature. Each person owns at least one feature end-to-end
(model, repository, ChangeNotifier, screens, tests) and one shared area.

## Workflow

- Branches: `feature/<name>`; nothing reaches `main` without the other person's review.
- At least one review comment per PR that changed something.
- The author merges after approval.

## Contributions

Paste `git shortlog -sn` here on the day of the defence.

```
     1  Duisenali06
```
(на 12.12.2026; обновить в день защиты)

## Decisions

- OMDb as the catalogue; MockAPI as the bookings backend; dummyjson for login. — Темирлан
- One sealed `ApiException`, exhaustive switches, no `default`. — Темирлан
- Token only in `flutter_secure_storage`, added by `ApiClient`. — Темирлан
- Offline cache in the documents directory (localStorage on the web). — Темирлан
- Settings in `shared_preferences`, loaded before `runApp`. — Темирлан
