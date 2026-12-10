# Zere 23B031238

**Course:** Mobile Application Development with Flutter I, Fall 2026
**Code:** [github.com/zere-baizhan/Flutter-2026-Fall](https://github.com/zere-baizhan/Flutter-2026-Fall)

## Summary

I build mobile apps with Flutter and Dart, from layout and navigation to REST APIs, offline support, testing, and release preparation. Over the course I went from writing my first Dart classes to building an app with a feature-first architecture.

## Key Skills

| Area | Technologies and practices |
|---|---|
| **Language** | Dart: null safety, sealed classes, mixins, records, pattern matching, async/await, Streams |
| **UI** | Material 3, light and dark themes, responsive layouts, form validation |
| **State management** | `setState`, `ChangeNotifier`, Provider (`watch` / `read` / `select`) |
| **Networking** | REST, `http` package, JSON, timeouts, error handling |
| **Storage** | `shared_preferences`, `flutter_secure_storage`, file caching |
| **Device features** | Camera and gallery, runtime permissions, external links |
| **Architecture** | Feature-first structure, Repository pattern, constructor injection |
| **Quality** | Unit and widget tests, `flutter analyze`, `dart format`, stack trace analysis |
| **Release** | Android builds, signing configuration, `--dart-define` environments, versioning |
| **Tools** | Git, GitHub |

## Projects

### Users — REST API Client · [`week_14`](week_14)

A user directory app developed iteratively from week 11 to week 14.

- **Networking:** Built a single `ApiClient` with a 10-second timeout that maps HTTP and connection failures to custom exception types.
- **Offline support:** Implemented a cache that shows the last saved data, with a banner, when there is no connection.
- **Security:** Stored the token (from a mock login) in Keychain / Keystore and kept signing keys out of Git.
- **Architecture:** Placed the repository behind an interface, so a single build flag swaps the real API for a fake one. A script checks layer boundaries.
- **Testing:** Wrote 10 unit and widget tests that need no network or emulator.
- **Release:** Set up a custom `applicationId`, app icon, splash screen, and an About screen showing the version and environment.

*Stack: Provider, http, shared_preferences, flutter_secure_storage, path_provider, image_picker, permission_handler, url_launcher*

### HomeSpace — Community Events · [`lab1`](lab1)

- Built event creation, editing, and deletion, plus favorites and attendee registration.
- Added search, category filters, and sorting by date.
- Designed a responsive screen: a list on phones, a grid on wider displays.
- Implemented named routes, an unsaved-changes guard, and theme switching.

### Bookstore with Shopping Cart · [`week_9`](week_9)

- Shared one cart across multiple screens with Provider.
- Limited rebuilds with `context.select`, so the cart badge updates only when the item count changes.

### Drug Search · [`lab2_final`](lab2_final) · *in progress*

- Wrote an openFDA data model, debounced search logic that ignores outdated responses, a fake repository, and tests.

## Skills by Course Topic

| Topic | What I can do | Code |
|---|---|---|
| **Dart fundamentals** | Model data with classes, enums, and mixins; parse JSON | [`week_2`](week_2) |
| **Widgets and layout** | Compose screens from reusable widgets and configure themes | [`week_3`](week_3), [`week_5`](week_5) |
| **Widget lifecycle** | Manage `State` and dispose of timers and controllers | [`week_4`](week_4) |
| **Navigation** | Pass data between screens, return results, and intercept the Back action | [`week_6`](week_6) |
| **Forms** | Validate input, manage focus, and use date pickers | [`week_7`](week_7) |
| **Lists** | Build long scrolling lists and detail screens | [`week_8`](week_8) |
| **State management** | Keep a single source of truth and separate logic from UI | [`week_9`](week_9) |
| **Async programming** | Handle loading, data, empty, and error states; cancel subscriptions | [`week_10`](week_10) |
| **Networking** | Send GET and POST requests, parse responses safely, and isolate networking in a repository | [`week_11`](week_11) |
| **Packages, storage, and device** | Persist data between launches, use the camera, and handle denied permissions | [`week_12`](week_12) |
| **Architecture and quality** | Refactor in small steps, test with fakes, and trace bugs through stack traces | [`week_13`](week_13) |
| **Build and release** | Configure signing, versions, and environments for an APK build | [`week_14`](week_14) |

## Theoretical Knowledge

Covered in lectures, not yet applied in projects: isolates, Riverpod and BLoC, custom `InheritedWidget`, publishing an App Bundle to Google Play, and iOS release builds.
