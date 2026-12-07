# Users — Practice 14: Ship It

The users app from Practices 11–13, ready to leave the laptop: its own
`applicationId` (`kz.zere.users`), version `1.0.1+2`, a release signed with my
own upload key, environments baked in at build time, an icon, a splash and an
About screen that says which build you are holding.

## Four ways to run

```bash
flutter run
```
Defaults: `ENV=local`, host `jsonplaceholder.typicode.com`.

```bash
flutter run --dart-define=USE_FAKES=true
```
No network at all: two users from `FakeUserRepository`.

```bash
flutter run --dart-define-from-file=env/local.json
```
Local environment from a file.

```bash
flutter build apk --release --dart-define-from-file=env/prod.json
```
Production release (needs `android/key.properties`, see below).

## Signing (not in git)

`android/key.properties` (gitignored):

```properties
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=/absolute/path/upload-keystore.jks
```

## The release

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Archive `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` and
`build/symbols/` together in `releases/1.0.1+2/` (the symbols are gitignored).

## Pre-release checklist

- [x] **applicationId** is mine and reverse-domain — `kz.zere.users` in `build.gradle.kts`
- [x] **Version** comes from pubspec, bumped — `1.0.1+2`, `flutter.versionCode`
- [ ] **Release signed with my key**, not debug — `keytool -printcert` in NOTES.md
- [x] **No secret in git** — `.gitignore` (`*.jks`, `key.properties`); `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` empty
- [ ] **Key backed up** off this laptop — NOTES.md
- [x] **Environment baked in at build time** — `lib/core/env.dart`, `env/prod.json`
- [x] **Dev-only switches gated** — `DevHostTile` behind `kDebugMode`
- [x] **INTERNET permission** in the main manifest — `AndroidManifest.xml`
- [x] **App name** — "Users" (`android:label`, `CFBundleDisplayName`)
- [ ] **Icon and splash** checked on a device (Android 12 included) — screenshot
- [ ] **Obfuscated build, symbols archived** — `releases/1.0.1+2/`
- [ ] **Installed from the file on a real phone, over mobile data** — `screenshot_about_release.png`
- [ ] **Offline launch, denied permission, rotation** tried on that phone
- [ ] **GitHub Release v1.0.1 with the APK** — `screenshot_release_page.png`

> Compare these fourteen with the lecture's list and rename any box that differs.

## Quality checklist

```
$ flutter analyze
Analyzing week_14...
No issues found!

$ dart format .
Formatted 41 files (0 changed).

$ flutter test
+10: All tests passed!

$ ./tool/check_layers.sh
(nothing printed — layers are clean)
```
