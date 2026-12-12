# InternTrack

InternTrack helps students discover internships, submit applications, and follow each application through its status in one offline-aware Flutter app.

## Screenshots and demo

The release brief asks for four screenshots and a two-minute screen recording in `docs/`. These device/release captures still need to be recorded and added before the defence; no screenshots are represented as real-device captures in this repository.

## Architecture in five lines

1. Feature-First modules live under `lib/features/<feature>/`.
2. Each feature separates `domain/`, `data/`, and `presentation/` responsibilities.
3. Domain owns models and repository contracts; data implements APIs and persistence.
4. Presentation uses Provider and `ChangeNotifier`; shared features communicate through `lib/core/domain/` contracts.
5. `tool/check_layers.sh` enforces import boundaries and `ApiException` types carry network failures to the UI.

Cross-feature contracts are `ApplicationActions`, `AuthActions`, `CatalogueCacheActions`, and `InternshipReference`. Core infrastructure does not import feature implementations.

## Run

Start the deterministic fake-backed demo:

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true --dart-define=ENV_NAME=development
```

For a compatible backend, set its API root with `API_BASE_URL`:

```sh
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api/v1/ --dart-define=ENV_NAME=production
```

The HTTP repositories expect `GET /internships?search={query}`, `GET /internships/{id}`, `GET /applications`, `POST /applications`, `GET /profile`, and `PUT /profile`. The catalogue sends debounced search terms to the backend; fake repositories apply the same query deterministically. `USE_FAKES=true` selects deterministic in-memory feature repositories for the demo.

## Android release APK

Create `android/key.properties` locally with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword` for release signing. The file and keystore extensions are ignored by Git. When the properties file is absent, release builds use the debug signing configuration for local/CI buildability; that fallback is not a store-ready release signature.

```sh
flutter build apk --release --target-platform android-arm64 --dart-define=ENV_NAME=production --dart-define=API_BASE_URL=https://your-api.example.com/api/v1/ --obfuscate --split-debug-info=build/symbols/1.1.0
```

Archive `build/symbols/<version>/` with each release and keep it private with the matching APK. For the exam demo APK, add `--dart-define=USE_FAKES=true`. Tag and publish both `v1.0.0` and `v1.1.0` with their arm64 APKs and matching changelog entries after signing and device verification.

## Checks

```sh
dart format .
flutter analyze
flutter test
bash tool/check_layers.sh
```

Green tests: **39**. The latest full test run completed in 14 seconds.

## Team

| Area | Owner |
| --- | --- |
| `lib/core/` and release configuration | Altynai Rgalbekova |
| `auth`, `catalogue`, `applications`, and `profile` | Altynai Rgalbekova |
| Tests, tooling, and documentation | Altynai Rgalbekova |

See [TEAM.md](TEAM.md) for endpoint and storage details.

## Decisions

See [the 12 architecture decisions](docs/decisions.md).

## Final release checklist

- [x] Four owned Feature-First modules, eight reachable screens/views, unique app ID, InternTrack label, and custom launcher/splash branding.
- [x] Auth gate restores and clears the secure session; API 401 handling returns to login.
- [x] Catalogue supports debounced API search, format filters, and visible offline cache.
- [x] Catalogue cards show per-internship application totals composed through a tested core summary model.
- [x] Catalogue and applications adapt at 600 px; theme switching is wired.
- [x] Forms validate, long submits disable controls, and sign-out/cache removal require confirmation.
- [ ] A public catalogue API and a separate CRUD backend are both connected and documented in `TEAM.md` (the current catalogue client uses the configured backend contract).
- [x] Lists have loading, empty, error, retry, and stale/offline states.
- [x] Typed API exceptions reach user-facing messages; fake-first mode supports offline demo.
- [x] At least 15 tests pass offline in under 15 seconds, including each feature and auth-gate widget coverage (39 tests passed in 14 seconds).
- [x] Format, analyzer, and layer checks pass; no forbidden prints, long builds, or empty catches.
- [x] `docs/decisions.md` contains 12 owner-attributed decisions and rejected alternatives.
- [ ] `v1.0.0` and `v1.1.0` GitHub releases include arm64 APKs, changelog entries, and version progression.
- [ ] A store-ready signature and release symbols accompany the published APK; About is verified on a real phone and the required screenshots, API captures, and two-minute demo are archived in `docs/`.
