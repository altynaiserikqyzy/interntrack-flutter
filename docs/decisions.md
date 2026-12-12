# Architecture Decisions

1. **Owner: Altynai Rgalbekova.** Use Feature-First folders with domain, data, and presentation layers; rejected a single app-wide data/UI folder because feature boundaries would be harder to maintain.
2. **Owner: Altynai Rgalbekova.** Keep domain and data free of Flutter UI imports; rejected widget-dependent models because they cannot be tested or reused as plain Dart.
3. **Owner: Altynai Rgalbekova.** Use repository interfaces in each feature domain; rejected direct HTTP calls from screens because UI would own transport and parsing concerns.
4. **Owner: Altynai Rgalbekova.** Use `ChangeNotifier` with Provider for presentation state; rejected multiple state-management frameworks because one predictable mechanism is enough for this solo app.
5. **Owner: Altynai Rgalbekova.** Map transport and payload failures into sealed `ApiException` types; rejected raw status strings because callers need exhaustive, actionable handling.
6. **Owner: Altynai Rgalbekova.** Inject an `http.Client` through `ApiClient`; rejected global static requests because they prevent deterministic HTTP tests.
7. **Owner: Altynai Rgalbekova.** Persist auth tokens in secure storage; rejected shared preferences because tokens require protected platform storage.
8. **Owner: Altynai Rgalbekova.** Persist user display preferences in `SharedPreferences`; rejected secure storage because theme and avatar paths are not secrets.
9. **Owner: Altynai Rgalbekova.** Cache catalogue JSON in the app documents directory and label stale results; rejected silent network-only behavior because catalogue browsing should remain useful offline.
10. **Owner: Altynai Rgalbekova.** Keep fake repositories deterministic and selectable through `USE_FAKES`; rejected live-only tests because network availability must not decide test results.
11. **Owner: Altynai Rgalbekova.** Bridge cross-feature behavior through small contracts in `lib/core/domain/`; rejected direct feature imports because they create feature-to-feature dependency cycles.
12. **Owner: Altynai Rgalbekova.** Use `LayoutBuilder` at a 600 px breakpoint for catalogue and applications; rejected a fixed phone-only layout because the same app should use tablet width effectively.
