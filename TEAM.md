# Team & Ownership Contract

**Mode:** Individual (Solo) Submission — approved in Week 12/13 practice.  
**Student:** Altynai Rgalbekova (`altynaiserikqyzy`)

## 1. Backend Configuration
- **Catalogue API (Read-Only):** Remotive Public Jobs API — `https://remotive.com/api`
- **Collection API (CRUD):** MockAPI.io — `https://6b18154f130972d84bdcfc96.mockapi.io/api/v1` (resource: `/applications`)

## 2. Folder & Area Owners
| Area / Path | Owner | Scope |
| :--- | :--- | :--- |
| `lib/core/api/` | Altynai Rgalbekova | `ApiClient`, `ApiException` sealed hierarchy, `Env` |
| `lib/core/storage/` | Altynai Rgalbekova | `SecureStore`, `PrefsStore`, `CatalogueFileCache` |
| `lib/features/auth/` | Altynai Rgalbekova | Auth model, repository (`Http` + `Fake`), `AuthNotifier`, `LoginScreen` |
| `lib/features/catalogue/` | Altynai Rgalbekova | `RemoteJob` model, repository (`Http` + `Fake`), `CatalogueNotifier`, list & detail screens |
| `lib/features/applications/` | Altynai Rgalbekova | `JobApplication` & join models, CRUD repository (`Http` + `Fake`), `ApplicationsNotifier`, list & form screens |
| `lib/features/settings/` | Altynai Rgalbekova | `SettingsNotifier`, `SettingsScreen`, `AboutScreen`, permissions & photo flow |
| `test/` & `tool/` | Altynai Rgalbekova | Unit/widget tests (15+), `tool/check_layers.sh` |
| Releases & Docs | Altynai Rgalbekova | `PROPOSAL.md`, `CHANGELOG.md`, `docs/decisions.md`, signed APKs (`v1.0.0`, `v1.1.0`) |

## 3. Git Workflow
- Feature branches (`feature/core-setup`, `feature/auth`, `feature/catalogue`, `feature/applications`, `feature/release-v1`) merged into `main` with descriptive commit messages (`add offline file cache for jobs`, never `fix`/`wip`).
- Layer boundary check (`./tool/check_layers.sh`) and `flutter analyze` verified before every merge.

## 4. Contributions (`git shortlog -sn`)
*(To be pasted before the final defence)*
