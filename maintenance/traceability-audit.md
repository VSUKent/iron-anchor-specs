# Iron Anchor Cross-Repository Traceability Audit

Status: Evidence revalidated (v3 + Cloud Sync + Moderation + Security Hardening)  
Date: 2026-12-15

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
| Specifications | Business logic v1.1, updated API reference, SQL snapshot `v1.0.0.sql`, forward migrations `v1.0.1` through `v1.0.6`, web design tokens, retroactive W46–W50 `<en-US>` release notes, and Android handoff. |
| API | Flask application (`app.py`, `iron_anchor/`) with real Supabase JWT verification (`auth.py` with `SESSION_TOKENS_JSON` test fallback), server-side `q` search + combined price/area filters, hardened feature/moderation routes, table registry, and generic sync routes (135 pytest tests passing). |
| Web | Nuxt 3 site deployed on Vercel (`https://iron-anchor-web.vercel.app`) with Landsome v3 branding, compliance pages (`/privacy`, `/terms`, `/cookies`, `/data-deletion`), auth landing pages (`/reset-password`, `/confirm-email`), server-side API proxy, and role-gated Moderator Console (`/moderation`). |
| Android | Full Landsome v3 Jetpack Compose app (`com.ironanchor.landsome`) with Tarsier mascot onboarding, Light/Dark/System theme, live Google Sign-In & Supabase Email/Password + Forgot Password, Keystore AES-GCM token encryption, 92 Baybay barangays, maximizable OSMDroid Street/Satellite maps, camera/gallery photo uploads, private Land Title / Tax Dec document uploads (`listing-documents`) + `pending` verification sync, direct seller contact (Phone/Messenger), cloud-synced favorites/alerts/reports, interactive Updates, and real server-side Account Deletion (`delete-account` Edge Function). |

## Intentional Product Decisions (Superseding Early Draft Notes)

- **Direct Seller Contact replaces in-app chat**: Signed-in buyers view the seller's Phone and Facebook/Messenger contact directly on listing details (one-tap call/open/copy); guests are prompted to sign in first.
- **For Sale & For Rent only**: Lease terminology was removed across UI copy and seeded listings.
- **Authenticated Android write path**: Android reads public catalogs/search through `iron-anchor-api` (`GET /api/listings`, `/api/barangays`, `/api/land-types`) and writes authenticated seller/buyer mutations directly to Supabase PostgREST + Storage (`listing-photos`, private `listing-documents`) and the `delete-account` Edge Function under strict RLS (`v1.0.4`–`v1.0.6`). `iron-anchor-api` also supports real Supabase JWT verification and enforced route validations.
- **Web-first Moderator Console**: Document review, Verified badge approval/rejection, fraud report resolution, and team role management live at `/moderation` on `iron-anchor-web.vercel.app` (role-gated by `public.user_roles`).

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

## Code-backed drift and resolution status (2026-12-15)

1. **Resolved — Specification baseline:** v1.1 is the current baseline; `v1.0.1`–`v1.0.6` migrations applied to live Supabase `iron-anchor-db`.
2. **Resolved — Owner listing status drift:** `PATCH /api/listings/<listing_uuid>` in `iron-anchor-api` and `listings_update_owner_or_moderator` RLS in `v1.0.6` now strictly restrict owner-writable statuses to `draft|active`.
3. **Resolved — Active publish validation drift:** `POST /api/listings` and `PATCH /api/listings/<listing_uuid>` explicitly validate required core fields, public map coordinates, and at least one photo before DB write (returning HTTP 400).
4. **Resolved — Favorite route validation drift:** `POST /api/favorites` now verifies every target listing exists, is `active`, and is not archived.
5. **Resolved — Alert route validation drift:** `POST /api/alerts` now verifies every target barangay exists, is `is_active = true`, and is not archived.
6. **Resolved — Report route validation drift:** `POST /api/reports` (`services.report()`) now verifies the target listing exists, is `active`, and is not archived.
7. **Resolved — Combined price + area range filter bug:** `services.listings()` now combines both ranges inside a single PostgREST `and=(...)` clause and supports server-side `q` title search.
8. **Resolved — Production authentication:** `iron-anchor-api/iron_anchor/auth.py` validates real Supabase JWTs via `/auth/v1/user` (keeping `SESSION_TOKENS_JSON` as a test fallback); Android uses real Credential Manager Google Sign-In + Supabase Auth with Keystore AES-GCM token encryption.
9. **Resolved — Storage & private document verification:** `listing-photos` (public read, owner write) and private `listing-documents` (owner upload + owner/moderator read via short-lived signed URLs in `/moderation`) are wired end-to-end with `listing_verifications` (`pending` → `verified`/`rejected`).
10. **Resolved — Exact coordinate privacy:** `v1.0.6` tightened `listing_locations_read_members` RLS so exact coordinates are readable only by the listing owner and moderators/admins.
11. **Resolved — Server-side Account Deletion & Android backup exclusions:** Deployed Supabase Edge Function `delete-account` (`verify_jwt: true`) invoked from Android Profile Delete Account; `backup_rules.xml` and `data_extraction_rules.xml` exclude `landsome_local_workspace.xml`, `landsome_secure_tokens.xml`, `listing_photos/`, and `listing_documents/`.
12. **Open / Next-Phase Items:** Push notification delivery (FCM) beyond pull-based Updates, Room DB migration for large offline catalogs, and physical-device Play-signed Internal Testing verification (after registering Play App Signing SHA-1 in Google Cloud).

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
