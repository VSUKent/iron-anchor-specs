# Iron Anchor Cross-Repository Traceability Audit

Status: Evidence revalidated  
Date: 2026-12-09

## Scope and authority

This audit now reads all implementation repositories, not specifications only:

- `iron-anchor-specs`
- `iron-anchor-api`
- `iron-anchor-web`
- `iron-anchor-android`

The code wins for implementation questions. Specifications remain the requirements baseline, with `analysis/business-logic.md` (v1.1) current and `business-logic-v1.0.md` retained for historical traceability.

## Current implementation baseline

| Area | Verified implementation |
|---|---|
| Specifications | API reference, v1.0/v1.1 business logic, SQL snapshot, forward sync migration, web design draft, and Android prompt are present. |
| API | Flask application in `app.py` and `iron_anchor/`; Supabase service adapter, stub bearer auth, feature routes, table registry, and generic sync routes are implemented. |
| Web | Nuxt 3 landing/compliance pages and a server-side API proxy are implemented. There is no marketplace browse/list/detail UI. |
| Android | Compose listing browse → detail journey is implemented with a lifecycle-retained state holder, HTTP repository, API models, public catalog/listing reads, and loading/empty/error/retry states. No authentication, persistence, maps, or image loading is implemented. |

## Requirements-to-code matrix

| Requirement | Verified API location | Verified web location | Verified Android location | Existing tests |
|---|---|---|---|---|
| Public browse/search/filter | `GET /api/listings` and `public_listing_search` in `features/listings.py`/`services.py` | Proxy allowlist only in `server/api/[...path].ts`; no browse UI | Browse, server filters, paging, and local title filter in `ui/listings/ListingsScreen.kt` and `data/ListingsRepository.kt` | API public list/detail/compare and route-contract tests; Android unit and instrumented listing tests |
| Map/list/detail/compare | Public compare/detail/list routes; public view coarsens location | Proxy allowlist only | Browse and listing detail implemented; map and compare are not implemented | Compare and public detail tests; Android browse/detail journey tests; no map UI test |
| Guest privacy | Public view excludes exact coordinate/private/detail fields; signed-in detail adds private details | Proxy forwards API data; no marketplace UI | Public reads only; no bearer credentials sent; exact coordinates and storage paths are not rendered | Public detail test checks no private details; Android tests assert public request behavior |
| Auth | Temporary `SESSION_TOKENS_JSON` bearer map; no Google/Supabase sign-in verification | Proxy forwards Authorization and drops browser Origin | No auth implementation | Stub bearer, unauthorized, role tests |
| Listing create/update/delete | `features/listings.py`; `create_listing` in `services.py` | Proxy allowlist only | Not implemented | Listing replay test; no owner-update/status test |
| Photos/documents | Photo metadata embedded in listing create; document metadata routes | Proxy allowlist only | Not implemented | Document owner/read/soft-delete tests; no object upload/download test |
| Favorites | `features/favorites.py` and registry sync table | Proxy allowlist only | Not implemented | Limited feature and sync coverage |
| Alerts | `features/alerts.py`; pull feed in `alerts.py` | Proxy allowlist only | Not implemented | Pull-feed/auth test |
| Inquiries/messages | `features/inquiries.py` | Proxy allowlist only | Not implemented | Close-thread and closed-message tests |
| Reports/moderation | `features/moderation.py` | Proxy allowlist only | Not implemented | Route registration; limited feature coverage |
| Admin/catalog/settings/metrics/roles | Admin feature modules | Proxy allowlist only | Not implemented | Metrics and role assignment tests |
| Offline sync | `registry.py`, `sync.py`, migration function | Proxy allowlist only | Not implemented | Registry, stale, orphan, tombstone, batch, scope, and admin tests |
| Privacy/compliance | API envelope, proxy guard, public/private route checks | Regulatory pages and local cookie consent | Android INTERNET-only networking; no auth/session, exact-coordinate, or storage-path UI | Cookie consent and proxy-key tests; Android accessibility and no-Authorization-header checks |

## Contract locations

- API route assembly: [app.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/app.py)
- Auth: [auth.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/auth.py)
- Table and access registry: [registry.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/registry.py)
- Listing/report services: [services.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/services.py)
- Sync implementation: [sync.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/sync.py)
- Response envelope/codes: [responses.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/responses.py), [codes.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/codes.py)
- Web proxy: [server/api/[...path].ts](/C:/repos/iron-anchor-ecosystem/iron-anchor-web/server/api/[...path].ts)
- Web runtime config: [nuxt.config.ts](/C:/repos/iron-anchor-ecosystem/iron-anchor-web/nuxt.config.ts)
- Schema: [v1.0.0.sql](/C:/repos/iron-anchor-ecosystem/iron-anchor-specs/design/db-schema/v1.0.0.sql)
- Sync migration: [v1.0.1_sync_merge_rows.sql](/C:/repos/iron-anchor-ecosystem/iron-anchor-specs/development/migration/v1.0.1_sync_merge_rows.sql)
- Android manifest/build: [AndroidManifest.xml](/C:/repos/iron-anchor-ecosystem/iron-anchor-android/app/src/main/AndroidManifest.xml), [app/build.gradle.kts](/C:/repos/iron-anchor-ecosystem/iron-anchor-android/app/build.gradle.kts)

## Verified security behavior

- The API has a 2 MiB JSON request limit.
- Browser requests with `Origin` are rejected on Vercel unless `CODE_NAME_WEB_PROXY_KEY` matches.
- CORS is granted only for exact `CORS_ORIGINS` entries.
- The web proxy allowlists methods/routes, removes browser Origin, and verifies the API response proxy key.
- Supabase service-role access bypasses RLS, so application route and registry checks are security-critical.
- Public browse uses the public listing/photo views and coarsened public coordinates.
- Signed-in listing detail adds private details but does not return exact coordinates or document paths.
- Mutations generally stamp/discard actor, owner, submitter, recipient, and review fields.
- Feature and sync writes use soft-delete tombstones and UUID identities.
- Sync batches are capped at 100 rows; pull/count pagination is bounded.

## Code-backed drift and contradictions

1. **Resolved specification drift:** v1.1 is now explicitly the current Android planning baseline; v1.0 is historical.
2. **Owner listing status drift:** [features/listings.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/listings.py) accepts every key in a broad `allowed` set, including `status`, and does not restrict values. The API reference says owner-writable statuses are `draft|active`; moderation statuses belong to moderator routes. This is an implementation/contract gap.
3. **Active publish validation drift:** Sync push validates active listings in `sync.py`, while feature creation and update rely on database publish triggers. The feature route should return an explicit validation result and must not depend on an upstream 502 for publishability violations.
4. **Favorite route validation drift:** [features/favorites.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/favorites.py) inserts listing UUIDs without checking that the listing exists and is active. Sync write validation checks active listings, creating cross-path behavior drift.
5. **Alert route validation drift:** [features/favorites.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/favorites.py) inserts barangay alerts without checking that the barangay is active and archived. Sync write validation checks both.
6. **Report route validation drift:** [features/moderation.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/moderation.py) delegates to `report()` in [services.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/services.py), which validates reason/UUID but does not verify the listing is active and not archived. Sync report creation validates the listing.
7. **Role revoke idempotency exception:** [features/admin_roles.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/admin_roles.py) requires an idempotency key for role assignment but not role revocation. The revoke operation is repeat-safe because later requests find no live matching row, although this differs from the general feature-mutation convention.
8. **Authentication contradiction:** business requirements specify Google/Supabase sign-in, while `SESSION_TOKENS_JSON` is the only implementation and is explicitly a stub.
9. **Storage contradiction:** private storage buckets and document/photo metadata exist in SQL/API code, but no signed upload/download/lifecycle endpoint is implemented.
10. **Alert contradiction:** the API exposes pull feed `GET /api/alerts/new-listings`; no push registration or delivery implementation exists.
11. **Android live-verification risk:** the configured listing endpoint currently returns HTTP 502 (`IA-502`); successful live browse/detail behavior remains unverified.
12. **Android theme drift:** Android uses the template purple/dynamic Material theme; it does not implement Landsome web tokens.
13. **Android backup drift:** `android:allowBackup=true` and backup rules exist, but no Android secret/token/document backup exclusions are defined.
14. **Test gap:** API tests use `FakeDB`; no live Supabase/RLS/migration test is present.
15. **Web scope gap:** the web proxy allowlists all API/sync routes, but the web UI implements only compliance and cookie consent pages.
16. **Schema/migration gap:** only SQL snapshot and forward migration are present; no migration runner or applied-migration history exists in the repositories.

### API route drift and Android journey impact

| Route drift | Current code | Android journey impact |
|---|---|---|
| `PATCH /api/listings/<listing_uuid>` accepts `status` and does not restrict owner values | Broad allowed-field set includes `status`; no draft/active validation in this route | **Blocks core ownership journey risk:** Android must not rely on owner status validation and must treat moderation statuses as moderator-only. Owner create/edit may be accepted or rejected inconsistently. |
| Feature listing create/update and publishability | [create_listing](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/services.py) checks basic fields; active publish constraints depend on database triggers | **Blocks active-publish journey until fixed:** an Android active-listing form can receive an upstream/validation inconsistency instead of a deterministic field-level error. |
| `POST /api/favorites` skips listing existence/activity checks | [features/favorites.py](/C:/repos/iron-anchor-ecosystem/iron-anchor-api/iron_anchor/features/favorites.py) creates favorite rows for supplied listing UUIDs; sync route separately validates active parents | **Does not block normal active-list favorites:** it does block data-integrity correctness for deleted, draft, or missing listings and can desynchronize feature/sync behavior. |
| `POST /api/alerts` skips active barangay checks | Feature route inserts supplied barangay UUIDs; sync route validates active barangays | **Does not block normal alert setup for active barangays:** invalid/inactive barangays can produce subscriptions that fail to behave consistently. |
| `POST /api/reports` skips active-listing verification | Feature route validates reason/listing UUID shape but not active/archived state; sync report creation separately validates active listings | **Does not block reporting of a normally active listing:** it weakens moderation integrity and can allow reports on listings Android should no longer present. |
| `DELETE /api/admin/users/<user_uuid>/roles/<role>` lacks `Idempotency-Key` | Repeated live-row updates archive on first call and match no live row on later calls | **Does not block Android user/owner journeys:** it blocks or complicates a strict universal-mutation policy, but is operationally repeat-safe. Android moderator/admin setup may document it as an exception. |

## Missing endpoints

- Production sign-in, refresh, logout, and revoke-session endpoints.
- Object upload endpoints and signed photo/document download URLs.
- Object deletion/lifecycle endpoints.
- Push-notification registration and delivery endpoints.
- Account deletion/export and server-side retention workflow.
No Android-specific BFF is required as a present-day contract: native Android may use the existing API routes directly, subject to a later security decision.

## Schema and migration findings

1. The SQL snapshot declares 17 public tables, public listing views, private storage buckets, RLS, constraints, triggers, and metrics.
2. Active listings require core fields and at least one photo through deferred constraint triggers.
3. Public listing search intentionally exposes coarsened pins and verification status only.
4. The forward migration defines `sync_merge_rows` with bounded batch and last-write-wins behavior.
5. Migration and schema application state are not recorded by a migration runner or deployed environment test.
6. RLS policies exist, but API handlers use the service key and depend on route/registry checks.
7. Live foreign-key, tombstone, unique constraint, and orphan behavior is not proven by FakeDB tests.
8. The metrics function suppresses values below 10.
9. Data retention, account deletion, and exact-location/document retention periods are unspecified.
10. Public photo `storage_path` is exposed but object URL/signed download behavior is unspecified.

## Environment variable audit

| Variable | API | Web | Android | Status |
|---|---|---|---|---|
| `SUPABASE_URL` | `supabase_client.py` | Not used | Not used | Documented in API `.env.example` |
| `SUPABASE_KEY` | `supabase_client.py` | Not used | Not used | Server secret; `.env.example` present |
| `SESSION_TOKENS_JSON` | `auth.py` | Not used | Not used | Stub; documented in API `.env.example` |
| `CORS_ORIGINS` | `app.py` | Not used | Not used | Documented |
| `CODE_NAME_WEB_PROXY_KEY` | Guard | Runtime config/proxy | Not used | Documented |
| `CODE_NAME_API_PROXY_KEY` | Response header | Runtime config/verification | Not used | Documented |
| `CODE_NAME_API_BASE` | Not used | Runtime config/proxy | Not used | Documented |
| `LOG_LEVEL` | `app.py` | Not used | Not used | Now in API `.env.example` |
| `PORT` | `app.py` | Not used | Not used | Now in API `.env.example` |
| `ironAnchorApiBaseUrl` | Not used | Not used | `gradle.properties` → debug `BuildConfig` | Non-secret Gradle property; Android release value remains empty |

Android's debug base URL is supplied by the non-secret `ironAnchorApiBaseUrl` Gradle property (`https://iron-anchor-api.vercel.app`); the release BuildConfig value is empty. The app does not configure API credentials or runtime secrets.

## Existing test evidence

### API

- `test_app.py`: envelopes, public browse/detail, listing replay, CORS, proxy guard, bearer stub, mutation key behavior.
- `test_features.py`: profile, compare, pull alerts, metrics, role assignment, documents, inquiry close/message.
- `test_route_contracts.py`: route registration and unauthorized envelope checks.
- `test_sync.py`: registry pull/count/push routes, stale rows, UUID repeats, orphans, archive ties, 100-row cap, and admin full sync.
- `test_supabase_client.py`: missing variables and invalid server-key rejection.

Coverage does not include live Supabase, RLS, SQL migrations, file objects, or all feature-route validation paths.

### Web

- `proxy-key.test.ts`: matching/missing/wrong API proxy response key.
- `cookie-consent.test.ts`: documented local-storage key, necessary-only choice, malformed JSON handling.

No web integration test calls the proxy route or live API.

### Android

- Unit tests: API URL/endpoint/error contract and price-range validation, plus the example smoke test (13 total).
- `ListingsJourneyTest` plus `ExampleInstrumentedTest`: 12 instrumented tests cover the browse/detail outcome, loading, empty data, invalid input (no request), API failure/retry, simulated network failure/retry, synthetic HTTP 401/no Authorization header, malformed successful JSON, missing configuration, accessibility semantics, and slow-detail Activity recreation.
- The final instrumentation run passed on API 26 and a physical Android 12/API 31 device. The full suite also passed on API 36; the primary journey passed on API 36 small (320×640 dp) and large (1280×800 dp) display profiles.
- Build, unit-test, Android-test compile, connected instrumentation, and lint tasks completed. Lint reported 21 findings and no errors. No separate Gradle integration-test task exists.
- Live reads: listings returned HTTP 502 (`IA-502`); barangay and land-type catalogs returned HTTP 200. No response bodies or production listing data were used in tests. Live browse/detail verification remains pending.
- Runtime-permission denial is not applicable because Android requests only normal install-time `INTERNET`. Network loss was simulated with an injected `IOException`; physical airplane-mode testing was not performed. Unauthorized and malformed responses were synthetic. Upgrade from the prior scaffold succeeded on API 26; there is no local database or persisted user data to migrate.

## Measurable later Android acceptance criteria

1. Feature mutations send `Authorization` and `Idempotency-Key` where required; replay produces no duplicate server row. `/api/sync/<table>` writes use UUID and `updated_at` LWW instead of `Idempotency-Key`. Role revoke is safe by repeated soft-archive exception.
2. Guest browse/detail expose only public fields, coarsened coordinates, and public photo metadata.
3. Active listings cannot be created or updated without complete core fields and at least one active photo.
4. Owner updates can set only `draft|active`; hidden/rejected/removed/closed are moderator-only.
5. Favorite and alert writes reject missing/inactive listings or barangays.
6. Report writes reject inactive, missing, or archived listings.
7. Role revoke remains system-administrator-only and is repeat-safe without `Idempotency-Key`; role assignment requires the key.
8. Sync pulls deduplicate UUIDs, apply inclusive `since`, cap pages, and never resurrect tombstones.
9. Sync pushes treat stale writes as stored rows, archive-on-timestamp-tie wins, and return per-row orphan/invalid/forbidden status.
10. Loading, empty, validation, retry, server-failure, simulated offline, lifecycle-recreation, malformed-response, unauthorized-response, and accessibility states are covered by deterministic Android tests; a physical network-loss test remains outstanding.
11. Primary screens have accessible names, visible focus, readable contrast, and touch targets.
12. Bearer tokens, proxy keys, signing credentials, and storage credentials are absent from source/logs. A non-secret API base URL may be supplied through the Gradle property and is never logged.
13. `minSdk=26`, `targetSdk=36`, `compileSdk=36`, application ID `com.ironanchor.landsome`, and package `com.ironanchor.landsome` remain correct unless a later approved milestone changes them.
14. Storage/photo/document operations enforce private access, MIME/size limits, and `<listing_uuid>/` object paths.

## Unresolved items for later discussion

- Production auth provider, Android SDK, role provisioning, token refresh/revoke, and session lifecycle.
- Android API base URL/build variants and secure secret distribution.
- Map provider, API key/build configuration, location permission, exact-coordinate handling, and public pin UX.
- Storage upload/download endpoints, signed URLs, MIME/size limits, and Android object lifecycle.
- Push notification provider and alert semantics.
- Account deletion/export, exact-location/document retention, report/moderation evidence retention, and privacy consent.
- Live Supabase migration application, RLS verification, seed data, backup/restore, and rollback.
- Android data-backup exclusions, release signing, and signing identity.
- Whether moderator/admin Android surfaces are MVP scope or deferred.
