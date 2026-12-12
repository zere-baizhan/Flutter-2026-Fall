# Proposal — Ward Round: medication rounds for hospital nurses


## The user and the sentence
A ward nurse on shift **sees the medication tasks for their patients, marks each dose as given or skipped, and checks the drug's warnings before giving it**.

All patient data is fictional (MockAPI seed + fakes). The app stores no real medical data.

## Features (each a folder under `lib/features/`, one owner each)
| Feature | What it does | Owner |
|---|---|---|
| `drugs` | catalogue: search-as-you-type with debounce + paging against openFDA, drug detail, file cache for offline | A |
| `rounds` | collection CRUD: medication tasks (patient, room, drug, dose, time, status), mark given / skipped; join with `drugs` | B |
| `auth` | nurse login → token in secure storage → gated app; sign out; 401 → login | B |
| `settings` | theme (light/dark/system), ward + default status filter, About (version, mode, env, host) | A |

## Screens (8)
| Screen | Shows | States |
|---|---|---|
| Login | username + password, validation beside fields | idle · submitting · error |
| Empty round / onboarding | first-launch explanation, "Add first task" action | — |
| My round | today's tasks sorted by time, status chips (planned · given · skipped), overdue highlighted | loading · data · empty · error / offline |
| Task detail | patient, room, dose, time **+ the drug's purpose and warnings from openFDA**; Given / Skip / Delete (asks first) | loading · data · error (404 → "gone, go back") |
| Task form | patient, room, drug (picked from search), dose, due time, note?; dose/time validated beside fields | idle · saving · field errors |
| Drug search | growing list of drugs, debounced query, paging | loading · data · empty · error (+ stale banner offline) |
| Drug detail | brand / generic name, manufacturer, purpose, warnings, dosage | loading · data · error |
| Settings + About | theme, ward, filter, sign out (asks), version/mode/env/host | — |

Adaptive (≥ 600 px via `LayoutBuilder`): **My round** and **Drug search** become list + detail side by side (tablet at the nurses' station).

## Data
- **Catalogue (public):** openFDA drug labels: `https://api.fda.gov/drug/label.json?search=openfda.brand_name:"<q>"&limit=20&skip=<n>`. No key needed, with server-side search and `skip` paging (F4).
- **Collection (CRUD):** MockAPI.io: `https://<project>.mockapi.io/api/v1/tasks` (GET/POST/PUT/DELETE).
- **Auth:** DummyJSON: `POST https://dummyjson.com/auth/login` with `{username, password}` returns `accessToken`; `GET /auth/me` returns 401 for a bad or expired token (F3).
- **Models:**
  - `Drug(id, brandName, genericName, manufacturer?, purpose?, warnings?, dosage?)`: names come from the **nested** `openfda.brand_name[]` / `generic_name[]` arrays; four fields are **nullable**.
  - `MedTask(id, patientName, room, drugId, drugName, dose, dueAt, status: planned|given|skipped, givenAt?, note?, photoPath?)`: `drugId` references `Drug.id`.
- **Join (F5):** `RoundEntry(task, drug)` is built in the rounds model from both repositories, so task detail shows the drug's warnings. It has a unit test.

## Storage and device
- token → `flutter_secure_storage`
- theme + ward + default status filter → `shared_preferences`
- last drug search results + timestamp → JSON file (`path_provider`), used for the offline catalogue and stale banner
- **Device feature:** camera (`image_picker`), a photo of the medication package attached to a task when it is given.

## Risks
1. **openFDA returns 404 for a search with no matches, is rate-limited without a key, or is slow on the exam network:** in the drugs repository, 404 on search becomes an empty list (tested), and only 404 on detail means "gone". `USE_FAKES=true` uses a deterministic `FakeDrugRepository`, and the file cache covers the real build offline.
2. **MockAPI free tier limits, or the project gets reset:** the same schema lives in a local Mockoon file, `docs/mockoon.json`, and the base URL is switched via `--dart-define`.

## Changes
- **Local mock server:** `tool/mock_server.dart` (Dart only) instead of `docs/mockoon.json`.
- **Offline catalogue:** the file keeps the last 100 drugs seen, not only the last search, so a saved dose can show its warnings offline.
- **Welcome screen** is a screen of its own, before login.
