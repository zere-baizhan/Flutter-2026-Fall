# Ward Round

A ward nurse on shift sees the medication tasks for their patients, marks each
dose as given or skipped, and checks the drug's warnings before giving it.

All patients are fictional. Drug labels come from openFDA and must not be used
for medical decisions.

| My round | A dose | Drugs | Offline |
|---|---|---|---|
| ![My round](docs/screenshots/my_round.png) | ![Dose](docs/screenshots/dose.png) | ![Drugs](docs/screenshots/drugs.png) | ![Offline](docs/screenshots/offline.png) |

## Run

Demo account: `emilys` / `emilyspass` (public DummyJSON test user; the login
screen fills it in for you).

```bash
flutter run --dart-define=USE_FAKES=true
```
No network at all. Add `--dart-define=FAKE_ERROR=offline` (or `401`, `404`,
`503`, `bad`) to show an error state.

```bash
flutter run --dart-define-from-file=env/local.json
```
Real APIs. `TASKS_HOST` in `env/*.json` must be your own MockAPI project.

```bash
dart run tool/mock_server.dart
flutter run --dart-define=TASKS_SCHEME=http --dart-define=TASKS_HOST=10.0.2.2:8080
```
Real openFDA and login, with a local task server (Android emulator).

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Architecture

- `lib/features/<name>/`: model, repository (interface, HTTP, fake), ChangeNotifier, screens
- `lib/core/api/`: one `ApiClient`, sealed `ApiException`, JSON helpers
- `lib/core/ui/`: shared loading, message and error views
- Storage: token in secure storage, settings in preferences, seen drugs in a file
- `lib/main.dart` picks fakes or real repositories; nothing else knows which

| Backend | Base URL |
|---|---|
| Drugs: openFDA | `https://api.fda.gov/drug/label.json` |
| Tasks: MockAPI | `https://<project>.mockapi.io/api/v1/tasks` |
| Login: DummyJSON | `https://dummyjson.com/auth` |

## Quality

`flutter test`: 47 tests, about 4 seconds, offline.
[Decisions](docs/decisions.md) · [Changelog](CHANGELOG.md) · [Report (Russian)](docs/REPORT.md)

## Pre-release checklist

- [x] applicationId is ours: `kz.zere.wardround`
- [x] Version comes from pubspec
- [ ] Version bumped between the two releases
- [ ] Release signed with the upload key (needs `android/key.properties`)
- [x] No secret in git: `.gitignore` covers `*.jks`, `key.properties`
- [ ] Key backed up off the laptop
- [x] Environment baked in at build time: `lib/core/env.dart`, `env/prod.json`
- [ ] `TASKS_HOST` points to a real MockAPI project
- [x] INTERNET permission in the main manifest
- [x] App name, icon and splash: checked on an Android 17 emulator
- [ ] Obfuscated build, symbols archived in `releases/<version>/`
- [ ] Installed from the APK on a real phone over mobile data: `docs/screenshot_about_release.png`
- [ ] Offline launch, denied permission, rotation tried on that phone
- [ ] GitHub Release with the arm64 APK

> Copied in spirit from Practice 14; compare with the fourteen boxes of the lecture.
