# Changelog

All notable changes to InternTrack are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.1.0] - Unreleased

### Added
- About screen with version, demo/live mode, environment, and configured API host.
- Adaptive catalogue and applications layouts for screens at least 600 px wide.
- Debounced server-side catalogue search and per-internship application summaries.
- Release signing configuration that uses `android/key.properties` when present and falls back to debug signing when absent.
- Release readiness documentation and About/adaptive widget tests.

### Changed
- Android application ID and user-visible label now identify InternTrack.
- Updated project proposal, ownership, architecture decisions, and README for the implemented four-feature app.

## [1.0.0] - 2026-12-08

### Added
- Fake-first authentication flow with secure session restoration and sign-out.
- Internship catalogue, detail view, search, format filters, and offline cache.
- Application submission and status tracking.
- Student profile, editable details, theme preference, and application summary.
- Core API, storage, theme, shared state views, and layer-boundary checks.
