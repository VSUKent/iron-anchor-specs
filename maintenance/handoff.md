# Iron Anchor Android Handoff

Status: Planning complete; implementation not authorized  
Date: 2026-12-09

## Purpose

This document records the baseline for later Android procedures. It does not authorize implementation. The next milestone must provide explicit scope and approval before repository files or dependencies are changed.

## Repository baseline

| Repository | Observed baseline |
|---|---|
| Specifications | Business logic, API reference, database schema, forward sync migration, design tokens, and development guidance are present. |
| Android | Jetpack Compose scaffold only. One `MainActivity`, theme files, Gradle 9.6 wrapper, and example tests are present. No feature screens, navigation, networking, persistence, maps, authentication, or API models exist. |
| API | Flask/Supabase API with registered feature routes and generic sync routes. The service-role key bypasses RLS and route logic enforces access. |
| Web | Nuxt 3 proxy and regulatory-compliance pages. API proxy allowlist and cookie consent are implemented; marketplace UI is not present. |

## Required Android milestone sequence

1. **Foundation:** API configuration, authenticated session, envelope/error models, navigation, repository interfaces, and reproducible test configuration.
2. **Discovery:** catalog, public browse/list/map, listing detail, filters, comparison, loading/empty/error/retry states.
3. **Ownership:** create/edit/delete/draft listings, photos, private details, exact location, and server-enforced listing rules.
4. **Participation:** profile, favorites, alerts, inquiries, thread messages, and reports.
5. **Operations:** moderator and administrator surfaces only if explicitly included in the approved milestone.
6. **Offline sync:** last-write-wins merge, tombstones, pagination, orphan handling, UUID deduplication, and conflict presentation.
7. **Release:** storage integration, privacy/accessibility, screen-size/device checks, build, tests, and deployment approval.

## Source-of-truth order

1. Approved milestone procedure.
2. `analysis/business-logic.md` and `business-logic-v1.0.md`.
3. `design/api/reference.md`.
4. `design/db-schema/v1.0.0.sql` and forward migrations.
5. API implementation.
6. Web behavior and design system.
7. Android implementation, tests, and build configuration.

Do not invent contracts when artifacts disagree. Record the discrepancy and resolve it through specifications or repository owners.

## Repository and build facts

- Android namespace/application ID/package: `com.ironanchor.landsome`.
- `minSdk=26`, `targetSdk=37`, `compileSdk=37`.
- Java compatibility: 11.
- AGP `9.5.3`, Kotlin `2.2.10`, Compose BOM `2026.02.01`, Gradle `9.6.0`.
- Android manifest currently has no `android.permission.INTERNET` declaration.
- The manifest enables backup, but no Android-specific backup exclusions or secret-handling policy are documented.
- No API base URL, bearer-token store, Supabase client, Google Sign-In, or storage SDK configuration exists.

The cross-repository audit is [traceability-audit.md](./traceability-audit.md). It now records code-backed findings for API, web, Android, schema, tests, and environment behavior.

## Handoff blockers

- No approved feature scope or screen inventory.
- Authentication is a temporary local bearer-token map, not real sign-in.
- Storage object upload/download URLs and lifecycle endpoints do not exist.
- Push notification behavior is absent; the API provides a pull feed only.
- No Android map provider or map dependency is selected.
- No Android API environment configuration is established.
- No product metrics/telemetry provider is specified.
- No account deletion or document retention workflow is specified.
- The Android app has no implementation inventory beyond the template, so UI behavior cannot be validated from source.

