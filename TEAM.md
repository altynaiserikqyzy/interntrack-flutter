# InternTrack Team and Ownership

**Submission mode:** individual / solo project

**Student and owner:** Altynai Rgalbekova (`altynaiserikqyzy`)

## Feature owners

| Area | Owner | Responsibilities |
| --- | --- | --- |
| `lib/core/` | Altynai Rgalbekova | API client and exceptions, environment, secure and preference storage, themes, shared state views, cross-feature contracts |
| `lib/features/auth/` | Altynai Rgalbekova | Auth session and repository, session notifier, login screen and auth gate |
| `lib/features/catalogue/` | Altynai Rgalbekova | Internship model and repositories, search/filter state, file cache, catalogue and detail screens |
| `lib/features/applications/` | Altynai Rgalbekova | Application model and repositories, submit/status state, list and form sheet |
| `lib/features/profile/` | Altynai Rgalbekova | Student profile/settings repositories, profile state, profile editing and About |
| `test/`, `tool/`, and documentation | Altynai Rgalbekova | Unit/widget/integration tests, layer script, proposal, decisions, release notes |

## API endpoints

The HTTP repositories use the configured `API_BASE_URL` and `ApiClient`:

| Resource | Method and path | Purpose |
| --- | --- | --- |
| Catalogue | `GET /internships?search={query}` | Fetch or server-search the catalogue list |
| Catalogue item | `GET /internships/{id}` | Fetch a listing detail |
| Applications | `GET /applications` | Read the signed-in user's tracked applications |
| Applications | `POST /applications` | Create an application |
| Profile | `GET /profile` | Read student profile |
| Profile | `PUT /profile` | Update student profile |

The current `API_BASE_URL` default points to MockAPI. `Env.remotiveBaseUrl` records the public Remotive service URL, but the current repository implementation expects the normalized `/internships` API contract above. Configure a compatible backend before using live mode.

## Storage

| Data | Storage |
| --- | --- |
| Auth token | `flutter_secure_storage` via `SecureStore` |
| Theme mode, default stage, avatar path | `shared_preferences` via `PrefsStore` |
| Last catalogue response and timestamp | App documents directory via `CatalogueFileCache` |
| Fake repositories | In-memory only; reset when the app process restarts |

## Git contribution summary

Run `git shortlog -sn` before the defence and update this section from the repository history. Current checkout result:

```text
8  Алтынай
```

This repository is configured as a solo submission; all listed implementation and documentation areas have one owner.
