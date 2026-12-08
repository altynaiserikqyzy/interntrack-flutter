# Project Proposal: InternTrack

## 1. The User and the Sentence
A KBTU Information Systems student searches for relevant remote/tech internships in a public job catalogue, saves target roles, and tracks their application pipeline and interview stages in one place.

## 2. Features (`lib/features/`)
- **`auth`** (Owner: Altynai Rgalbekova) — Session gate with token persistence in secure storage, sign-out flow, and automatic `401` redirect to login.
- **`catalogue`** (Owner: Altynai Rgalbekova) — Public IT job search with server-side query debouncing, offline file caching with a stale banner, and external job link opening.
- **`applications`** (Owner: Altynai Rgalbekova) — Full CRUD tracker for job applications (`saved`, `applied`, `interview`, `offer`), status filtering, deadline sorting, and a joined view combining catalogue job metadata with personal application progress.

## 3. Screens (7 Screens)
1. **`LoginScreen`** — Sign-in form with field validation and in-flight button lock (`idle`, `loading`, `error`, `authenticated`).
2. **`CatalogueListScreen`** — Debounced server-side job search, adaptive 1-to-2 column grid at `600 px`, and offline stale banner (`loading`, `empty`, `error`, `data`).
3. **`JobDetailScreen`** — Full job description with nested tags, external browser link (`url_launcher`), and "Track Application" action (`loading`, `error`, `data`).
4. **`ApplicationsListScreen`** — User's CRUD application list with status filter chips, joined catalogue summary badge, adaptive `600 px` layout, and delete confirmation (`loading`, `empty`, `error`, `data`).
5. **`ApplicationFormScreen`** — Create/edit application form with `DatePicker`, stage `DropdownButtonFormField`, `PopScope` dirty-state guard, and keyboard handling (`idle`, `submitting`, `validationError`, `submitError`).
6. **`SettingsScreen`** — Dark mode toggle, default stage filter (`SharedPreferences`), profile photo picker (`permission_handler` + `image_picker`), and sign-out (`loaded`, `permissionDenied`).
7. **`AboutScreen`** — App version (`package_info_plus`), build mode, `Env.name`, and active API hosts (`loaded`).

## 4. Data & Models
- **Public Catalogue API (`https://remotive.com/api`):** `GET /remote-jobs?search={query}&limit=20`
  - `RemoteJob(id, title, companyName, category, jobType, candidateRequiredLocation, salary?, url, publicationDate, tags: List<JobTag>)` — `tags` parsed via nested `JobTag.fromJson`; `salary` is nullable.
- **CRUD Backend (`https://6b18154f130972d84bdcfc96.mockapi.io/api/v1`):** `GET / POST / PUT / DELETE /applications`
  - `JobApplication(id, jobId, jobTitle, companyName, stage, appliedDate: DateTime, salaryKzt: int, notes: String?)` — `notes` is nullable; `ApplicationOverview` model joins `JobApplication` with matching `RemoteJob` details.

## 5. Storage & Device Feature
- **Secure Storage (`flutter_secure_storage`):** Auth session token only.
- **Preferences (`shared_preferences`):** Dark theme flag, default stage filter, and saved profile image path.
- **File Cache (`getApplicationDocumentsDirectory()`):** Cached JSON list of the last fetched `RemoteJob` catalogue with timestamp for offline mode.
- **Device Feature:** Profile/certificate photo selection via `image_picker` gated by `permission_handler` (handling denied and `permanentlyDenied` states).

## 6. Split & Solo Contract
- **Solo Developer:** Altynai Rgalbekova (approved solo submission; owns `core/`, all three features under `lib/features/`, unit/widget tests, documentation, and signed releases).

## 7. Risks & Mitigations
1. **Remotive public API rate-limiting or downtime during live demo:** Mitigate via local file caching (`RemoteJob` cache with stale banner) and full deterministic coverage under `--dart-define=USE_FAKES=true`.
2. **MockAPI.io schema drift or `429` throttling:** Mitigate by enforcing strict type-safe `fromJson` parsing (throwing `BadResponseException` with field details) and maintaining a `FakeApplicationsRepository` for offline testing and exam defense.
