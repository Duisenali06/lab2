# Changelog

## 1.1.0+3 — 2026-12-12

- Own app icon (adaptive on Android) and a splash screen, including the Android 12 splash API.
- Release builds are signed with our own key from `android/key.properties` (not in git).
- `tool/planted_crash.dart` and its read stack trace in `docs/trace.md`.

## 1.0.1+2 — 2026-12-09

- Sign-in through dummyjson; token in secure storage; the first screen depends on it.
- Profile tab: theme, start query, profile photo (camera permission flow), sign out.
- Offline cache of the last movie list with a banner.
- About screen: version, build mode, environment, hosts, licences.
- `tool/check_layers.sh`, `docs/packages.md`.

## 1.0.0+1 — 2026-12-08

- Movie catalogue from OMDb: search with debounce, paging, grid from 600 px, details with ratings and an IMDb link.
- Bookings on MockAPI: list, create, edit, delete with confirmation; form with validators and PopScope.
- Sealed `ApiException`, `ApiClient` with timeout and status mapping, Fake repositories for `USE_FAKES=true`.
