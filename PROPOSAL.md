# InternTrack Project Proposal

InternTrack helps KBTU students find suitable internships and keep each application and its interview progress in one place. It turns a scattered search across job boards, email, and notes into a small, offline-aware workflow.

## Features and ownership

| Feature | Owner | Scope |
| --- | --- | --- |
| `auth` | Altynai Rgalbekova | Login, secure token storage, session restore, sign-out, and 401 handling |
| `catalogue` | Altynai Rgalbekova | Internship search, format filters, details, and offline file cache |
| `applications` | Altynai Rgalbekova | Submit and track internship applications and their statuses |
| `profile` | Altynai Rgalbekova | Student profile, theme settings, application summary, and About screen |

## Reachable screens and views

1. `LoginScreen` — validates credentials and reports idle, submitting, and error states.
2. `CatalogueScreen` — searches and filters internships, showing loading, empty, error, cached, and loaded states.
3. `InternshipDetailScreen` — shows a selected listing and its apply action.
4. `ApplicationFormSheet` — validates and submits an optional cover letter while preventing duplicate submissions.
5. `ApplicationsScreen` — lists applications with status, date, refresh, and empty/error states.
6. `ProfileScreen` — shows student details, application counts, theme settings, cache controls, and sign-out.
7. `ProfileEditSheet` — edits profile fields and skills with save/error feedback.
8. `AboutScreen` — shows application version, demo/live mode, environment, and API host.

## APIs and data

| Use | Base URL | Endpoints | Data |
| --- | --- | --- | --- |
| Catalogue service contract | Configured `API_BASE_URL` (currently MockAPI-compatible) | `GET /internships?search={query}`, `GET /internships/{id}` | `Internship(id, title, company, location, format, stipend, deadline, description, skills, isSaved)` |
| Application collection | `https://6b18154f130972d84bdcfc96.mockapi.io/api/v1` | `GET /applications`, `POST /applications` | `InternshipApplication(id, internshipId, internshipTitle, company, status, appliedAt, coverLetter?)` |
| Student profile | Same configured `API_BASE_URL` | `GET /profile`, `PUT /profile` | `StudentProfile(id, fullName, email, university, major, graduationYear, skills, githubUrl?, resumeUrl?)` |

Application statuses are `submitted`, `under_review`, `interview`, `accepted`, and `rejected`. Optional fields are marked with `?`; profile skills are a list of strings.

## Storage and device capability

- `flutter_secure_storage`: auth token only.
- `shared_preferences`: theme mode, default application stage, and avatar path.
- Application documents directory: cached catalogue JSON and its timestamp for offline display.
- Device capability: selecting a profile image from the photo library through `image_picker` with permission handling.

The app is fake-first for deterministic offline demos. `USE_FAKES=true` uses in-memory repositories; live mode uses the configured HTTP API and the catalogue cache. A separate public catalogue API has not yet been integrated; the current catalogue service contract uses `API_BASE_URL` and this scope gap is tracked in the release checklist.

## Risks and mitigations

1. Public job API downtime or rate limits: retain and show the last catalogue file cache with a stale banner; use the fake repository for the exam demo.
2. CRUD backend schema changes or throttling: validate every payload, show typed API errors, and keep deterministic fake applications available.
