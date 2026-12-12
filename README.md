# InternTrack

InternTrack is a Flutter mobile internship catalogue and application tracker. Students can browse and filter internships, submit applications, review their application status, and manage a profile and display preferences.

## Architecture

The codebase uses Feature-First organization with Clean Architecture layers:

- `lib/core/` contains shared networking, storage, theme, reusable state widgets, and cross-feature contracts.
- `lib/features/<feature>/domain/` contains models and repository contracts.
- `lib/features/<feature>/data/` contains repository implementations and persistence details.
- `lib/features/<feature>/presentation/` contains screens and `ChangeNotifier` state.

Feature state is shared through small contracts in `lib/core/domain/`: `ApplicationActions`, `AuthActions`, `CatalogueCacheActions`, and `InternshipReference`. Features do not reach into other features' implementation files. `tool/check_layers.sh` checks the core and UI import boundaries.

## Run

Install dependencies and start with realistic in-memory demo repositories:

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

For backend mode, provide the API root URL. The backend should expose `/internships`, `/applications`, and `/profile` endpoints with the JSON fields represented by the feature models:

```sh
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/api/v1/
```

`API_BASE_URL` defaults to the configured MockAPI root. Auth uses the local fake repository in this project; `USE_FAKES` selects fake catalogue, applications, and profile repositories.

## Build

```sh
flutter build apk --dart-define=USE_FAKES=true
```

For a connected backend, pass `--dart-define=API_BASE_URL=...` and omit `USE_FAKES=true`.

## Verify

```sh
bash tool/check_layers.sh
flutter analyze
flutter test
```
