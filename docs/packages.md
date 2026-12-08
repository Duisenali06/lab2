# Packages (R33)

Data from pub.dev on 2026-12-09. "Used" is the version in `pubspec.lock`
(committed); "latest" is what pub.dev shows today.

| Package | Used / latest | Publisher | Latest released | Platforms | Points | Direct dependencies |
|---|---|---|---|---|---|---|
| http | 1.6.0 / 1.6.0 | dart.dev ✓ | 2025-11-10 | all 6 | 160/160 | async, http_parser, meta, web |
| provider | 6.1.5+1 / 6.1.5+1 | dash-overflow.net ✓ | 2025-08-19 | all 6 | 150/160 | collection, flutter, nested |
| url_launcher | 6.3.3 / 6.3.3 | flutter.dev ✓ | 2026-10-02 | all 6 | 160/160 | flutter + 7 own platform packages |
| flutter_secure_storage | 11.2.0 / 11.2.0 | steenbakker.dev ✓ | 2026-09-16 | all 6 | 160/160 | flutter, meta + 5 own platform packages |
| shared_preferences | 2.5.6 / 2.5.6 | flutter.dev ✓ | 2026-10-05 | all 6 | 160/160 | flutter + 6 own platform packages |
| path_provider | 2.1.6 / 2.1.6 | flutter.dev ✓ | 2026-06-15 | android, ios, linux, macos, windows — **no web** | 160/160 | flutter + 5 own platform packages |
| image_picker | 1.2.4 / 1.2.4 | flutter.dev ✓ | 2026-10-06 | all 6 | 160/160 | flutter + 7 own platform packages |
| permission_handler | 13.0.2 / 13.1.1 | baseflow.com ✓ | 2026-12-07 | android, ios, web, windows | 160/160 | flutter, meta + 5 own platform packages |
| package_info_plus | 10.2.2 / 10.2.2 | fluttercommunity.dev ✓ | 2026-10-01 | all 6 | 150/160 | clock, ffi, flutter, flutter_web_plugins, http, meta, path, web, win32 + 1 own |
| cupertino_icons | 1.0.9 / 2.0.0 | flutter.dev ✓ | 2026-09-29 | all 6 | 160/160 | none |
| flutter_lints (dev) | 6.0.0 / 6.0.0 | flutter.dev ✓ | 2025-05-27 | all 6 | 160/160 | lints |

## Verdicts, one sentence each

- **http** — the Dart team's own client, the course's reference, and `MockClient` from `package:http/testing.dart` is what our tests are built on.
- **provider** — the state approach of the course (`watch` / `read` / `select`); stable, verified publisher, tiny dependency tree.
- **url_launcher** — official Flutter plugin for `https:`/`mailto:`/`tel:` links; `launchUrl` returns a `bool` we check (R27).
- **flutter_secure_storage** — the only package here that holds the token; Keychain / encrypted storage on phones, encrypted localStorage on the web (R29).
- **shared_preferences** — official, for small non-secret settings (theme, start query); read before `runApp` (R20); on the web it also stands in for the file cache.
- **path_provider** — official, gives `getApplicationDocumentsDirectory()` for the offline cache and the photo (R30, R32); it has no web support, so on the web `PrefsJsonCache` / `PrefsPhotoStore` are used instead.
- **image_picker** — official camera/gallery picker; resizing to 512 px keeps the stored photo small (R31).
- **permission_handler** — the de-facto standard for runtime permissions, from a verified publisher; we are one minor version behind (13.0.2 vs 13.1.1), an update is safe but not needed.
- **package_info_plus** — Flutter Community plugin for version and build number on About (R41); 150/160 points only for a documentation detail, otherwise healthy.
- **cupertino_icons** — kept from the template; 2.0.0 exists, but 1.x is enough and a major bump brings nothing to this app.
- **flutter_lints** (dev) — official lint set behind `flutter analyze` (R37).
