# Iron Anchor Cross-Repository Traceability Audit

Status: Evidence revalidated (v3 + Cloud Sync + Public Web Browse + Moderation + Full R8 + Physical-Device QA)  
Date: 2026-12-16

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
| Specifications | Business logic v1.1, updated API reference, SQL snapshot `v1.0.0.sql`, forward migrations `v1.0.1` through `v1.0.7`, web design tokens, retroactive W46–W50 `<en-US>` release notes, ISO/IEC 25010 & 25019 forms, Physical-Device QA Report (`testing/physical-device-qa-report-2026-12-16.md`), and Android handoff. |
| API | Flask application (`app.py`, `iron_anchor/`) with real Supabase JWT verification (`auth.py` with `SESSION_TOKENS_JSON` test fallback), server-side `q` search + combined price/area filters, ordered photos attached to public listings, hardened feature/moderation routes, table registry, and generic sync routes (135 pytest tests passing). |
| Web | Nuxt 3 site deployed on Vercel (`https://iron-anchor-web.vercel.app`) with Landsome v3 branding, compliance pages (`/privacy`, `/terms`, `/cookies`, `/data-deletion`), auth landing pages (`/reset-password`, `/confirm-email`), public listings browse/detail/compare (`/listings`, `/listings/[id]`, `/compare`), server-side API proxy, and role-gated Moderator Console (`/moderation`). |
| Android | Full Landsome v3 Jetpack Compose app (`com.ironanchor.landsome`, `versionCode 1`, `1.0.0`) with Tarsier mascot onboarding, Light/Dark/System theme, live Google Sign-In & Supabase Email/Password + Forgot Password, Keystore AES-GCM token encryption, 92 Baybay barangays, maximizable OSMDroid Street/Satellite maps + map-link validation, camera/gallery photo uploads, private Land Title / Tax Dec document uploads (`listing-documents`) + `pending` verification sync, direct seller contact (Phone/Messenger), cloud-synced favorites/alerts/reports, interactive Updates, real server-side Account Deletion (`delete-account` Edge Function), full R8 release optimization (`proguard-rules.pro`, PR #1 `886f7af`), physical-device QA passed on HONOR LGN-LX2 (Android 15), and Play Console Internal Testing `AIA.01.0.003` published for 32 testers. |

## Intentional Product Decisions (Superseding Early Draft Notes)

- **Direct Seller Contact replaces in-app chat**: Signed-in buyers view the seller's Phone and Facebook/Messenger contact directly on listing details (one-tap call/open/copy); guests are prompted to sign in first.
- **For Sale & For Rent only**: Lease terminology was removed across UI copy and seeded listings.
- **Authenticated Android write path**: Android reads public catalogs/search through `iron-anchor-api` (`GET /api/listings`, `/api/barangays`, `/api/land-types`) and writes authenticated seller/buyer mutations directly to Supabase PostgREST + Storage (`listing-photos`, private `listing-documents`) and the `delete-account` Edge Function under strict RLS (`v1.0.4`–`v1.0.6`). `iron-anchor-api` also supports real Supabase JWT verification and enforced route validations.
- **Web-first Moderator Console**: Document review, Verified badge approval/rejection, fraud report resolution, and team role management live at `/moderation` on `iron-anchor-web.vercel.app` (role-gated by `public.user_roles`).

## Requirements-to-code matrix

| Requirement | Verified API location | Verified web location | Verified Android location | Existing tests |
|---|---|---|---|---|
| Public browse/search/filter | `GET /api/listings` (`q` + combined price/area filters + ordered photos) in `features/listings.py`/`services.py` | Public browse UI in `pages/listings/index.vue` + proxy in `server/api/[...path].ts` | Browse, server filters, 92-barangay picker, and paging in `ui/buyer/BuyerScreens.kt`, `ui/listings/ListingsScreen.kt`, and `data/ListingsRepository.kt` | API public list/detail/compare & route tests; Web `listings.test.ts` & `api-url.test.ts`; Android unit, instrumented, and physical-device QA |
| Map/list/detail/compare | Public compare/detail/list routes; public view coarsens location | Detail (`pages/listings/[id].vue`) and side-by-side compare (`pages/compare.vue`) | Listing detail + maximizable OSMDroid Street/Satellite map in `ui/components/LiveBaybayMap.kt` | API compare/detail tests; Web `listings.test.ts`; Android physical-device QA verified OSMDroid under R8 |
| Guest privacy | Public view excludes exact coordinate/private/detail fields; `v1.0.6` tightens `listing_locations` RLS | Public browse renders public fields only; no exact coordinates or private docs | Guest browse hides seller contact, exact coordinates, and private storage paths | API public detail tests; Android instrumented & physical-device QA |
| Auth | Real Supabase JWT validation in `iron_anchor/auth.py` (with `SESSION_TOKENS_JSON` test fallback) | `/reset-password`, `/confirm-email`, and Moderator sign-in on `/moderation` | Credential Manager Google Sign-In (`GoogleAuthManager.kt`), Supabase email auth (`SupabaseAuthManager.kt`), Keystore AES-GCM vault (`SecureTokenStore.kt`) | API auth/role tests; Android unit tests & physical-device QA (Google Sign-In + account isolation) |
| Listing create/update/delete | `features/listings.py` & `services.py` enforce owner `draft|active` and required active fields | Proxy allowlist; moderator visibility controls in `pages/moderation.vue` | Seller create/edit/delete & map-link validation in `ui/seller/SellerScreens.kt`, `data/SupabaseListingsSyncService.kt`, `data/MapLinkValidator.kt` | API validation/replay tests; Android `MapLinkValidatorTest`, `SupabaseSyncUnitTest`, and physical-device QA |
| Photos/documents | Public ordered photos attached to listing responses; document metadata routes | Signed 5-min private document previews in `pages/moderation.vue` | Camera/gallery photo uploads (`LocalPhotoManager.kt`), private PDF/image Land Title & Tax Dec uploads (`LocalDocumentManager.kt` -> `listing-documents`) | API document tests; end-to-end Android -> Supabase Storage -> Web `/moderation` signed preview verified (`HTTP 200`) |
| Favorites & Alerts | `features/favorites.py` & `features/alerts.py` validate active listings & active barangays | Proxy allowlist | Cloud-synced Favorites, Barangay Alerts, and Updates Center in `ui/app/LandsomeAppStateHolder.kt` & `SupabaseListingsSyncService.kt` | API feature/sync tests; Android `LandsomeAppStateHolderTest` & physical-device QA |
| Seller contact (replaces in-app chat) | Seller contact columns added in `v1.0.4`–`v1.0.7`; legacy inquiry routes retained in `features/inquiries.py` | Public browse & detail pages | Direct Phone / Facebook / Messenger seller contact behind sign-in | API inquiry/contact tests; Android physical-device QA |
| Reports/moderation & roles | `features/moderation.py` & admin role routes; active-listing report check enforced | Role-gated Moderator Console (`pages/moderation.vue`) for verifications, fraud reports, and team roles | Fraud report submission (`SupabaseListingsSyncService.kt`) and seller verification status/notes display | API moderation/role tests; end-to-end Android report & verification approval verified on live `/moderation` |
| Offline sync & resilience | `registry.py`, `sync.py`, `v1.0.1_sync_merge_rows.sql` | Proxy allowlist | Per-account local workspace (`LocalWorkspaceStore.kt`), bounded Coil/OSMDroid caches, offline error/retry UX | API sync suite (stale/orphan/tombstone/100-row cap); Android physical airplane-mode QA |
| Privacy/compliance & deletion | Proxy guard, 2 MiB body cap, CORS allowlist; `delete-account` Supabase Edge Function | `/privacy`, `/terms`, `/cookies`, `/data-deletion` + `CookieConsent.vue` | Confirmed `DELETE` Account calling `delete-account` Edge Function; `backup_rules.xml` & `data_extraction_rules.xml` exclusions | Web `cookie-consent.test.ts` & `proxy-key.test.ts`; Android disposable-account `DELETE` QA & `logcat` audit |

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

1. **Resolved — Specification baseline:** v1.1 is the current baseline; `v1.0.1`–`v1.0.7` migrations applied to live Supabase `iron-anchor-db`.
2. **Resolved — Owner listing status drift:** `PATCH /api/listings/<listing_uuid>` in `iron-anchor-api` and `listings_update_owner_or_moderator` RLS in `v1.0.6` now strictly restrict owner-writable statuses to `draft|active`.
3. **Resolved — Active publish validation drift:** `POST /api/listings` and `PATCH /api/listings/<listing_uuid>` explicitly validate required core fields, public map coordinates, and at least one photo before DB write (returning HTTP 400).
4. **Resolved — Favorite route validation drift:** `POST /api/favorites` now verifies every target listing exists, is `active`, and is not archived.
5. **Resolved — Alert route validation drift:** `POST /api/alerts` now verifies every target barangay exists, is `is_active = true`, and is not archived.
6. **Resolved — Report route validation drift:** `POST /api/reports` (`services.report()`) now verifies the target listing exists, is `active`, and is not archived.
7. **Resolved — Combined price + area range filter bug:** `services.listings()` now combines both ranges inside a single PostgREST `and=(...)` clause and supports server-side `q` title search.
8. **Resolved — Production authentication:** `iron-anchor-api/iron_anchor/auth.py` validates real Supabase JWTs via `/auth/v1/user` (keeping `SESSION_TOKENS_JSON` as a test fallback); Android uses real Credential Manager Google Sign-In + Supabase Auth with Keystore AES-GCM token encryption and Google Cloud OAuth SHA-1 clients registered for Debug, Upload Key, and Play App Signing.
9. **Resolved — Storage & private document verification:** `listing-photos` (public read, owner write) and private `listing-documents` (owner upload + owner/moderator read via short-lived 5-minute signed URLs in `/moderation`) are wired and verified end-to-end (`HTTP 200`) with `listing_verifications` (`pending` → `verified`/`rejected`).
10. **Resolved — Exact coordinate privacy:** `v1.0.6` tightened `listing_locations_read_members` RLS so exact coordinates are readable only by the listing owner and moderators/admins.
11. **Resolved — Server-side Account Deletion & Android backup exclusions:** Deployed Supabase Edge Function `delete-account` (`verify_jwt: true`) verified from Android Profile Delete Account; `backup_rules.xml` and `data_extraction_rules.xml` exclude `landsome_local_workspace.xml`, `landsome_secure_tokens.xml`, `listing_photos/`, and `listing_documents/`.
12. **Resolved — R8 Release Startup Crash (`DEF-001`):** Replaced AGP 9 partial `packageScope` R8 optimization with full R8 + `proguard-rules.pro` (`iron-anchor-android` PR #1 `886f7af`), verified via 4-pass physical-device QA on HONOR LGN-LX2 (Android 15) and published to Play Console Internal Testing (`AIA.01.0.003`, 32 testers).
13. **Open / Next-Phase Items:** Final Play-signed store install check after initial Draft app propagation, collecting ISO/IEC 25010 & 25019 tester feedback, FCM push notification delivery beyond pull-based Updates, and Room DB migration for large offline catalogs.

### Historical route-drift notes (all resolved except documented idempotency exception)

- Owner listing status, active-publish validation, favorite active-listing validation, alert active-barangay validation, and report active-listing validation were resolved in `iron-anchor-api` (`cd3e10b`) and RLS (`v1.0.6`).
- `DELETE /api/admin/users/<user_uuid>/roles/<role>` remains repeat-safe via soft-archive without requiring `Idempotency-Key` (documented exception).

## Remaining post-MVP endpoints & capabilities

- Push-notification registration and delivery endpoints (FCM).
- Self-service data export endpoint (server-side account deletion is live via `delete-account` Edge Function).
- No Android-specific BFF is required as a present-day contract: Android reads public catalogs/search via `iron-anchor-api` and performs authenticated user/seller mutations directly against Supabase PostgREST, Storage, and Edge Functions under RLS.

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
| `ironAnchorApiBaseUrl` | Not used | Not used | `gradle.properties` → debug `BuildConfig` | Non-secret Gradle property (`https://iron-anchor-api.vercel.app`); release `BuildConfig` explicitly targets `https://iron-anchor-api.vercel.app` |
| `googleWebClientId` / `supabaseUrl` / `supabasePublishableKey` | Not used | Runtime config (Supabase URL/key) | `gradle.properties` (with `local.properties` overrides) | Public non-secret client identifiers; release signing passwords (`RELEASE_STORE_PASSWORD`, `RELEASE_KEY_PASSWORD`) live in user-level Gradle properties only |

Android's release `BuildConfig.API_BASE_URL` targets `https://iron-anchor-api.vercel.app`, and public Supabase/Google Web Client IDs are non-secret client identifiers. Private API/service-role keys, signing passwords, and keystores are never committed to source.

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
- `api-url.test.ts` & `listings.test.ts`: public API URL normalization and listings browse/detail/compare behavior.

Web `/moderation` end-to-end verification (signed private document preview, verification approval, and fraud report resolution) was verified live during the 2026-12-16 QA pass.

### Android

- Unit tests (`:app:testDebugUnitTest`): `BaybayBarangaysTest`, `ListingApiContractTest`, `MapLinkValidatorTest`, `SupabaseSyncUnitTest`, `LandsomeAppStateHolderTest`, `PriceRangeValidationTest`, `ExampleUnitTest` — passing.
- Instrumented tests (`ListingsJourneyTest`, `ExampleInstrumentedTest`): cover onboarding, login, browse/detail, error/retry, malformed/unauthorized handling, accessibility, and Activity recreation.
- Physical-device release QA (`2026-12-16`, HONOR LGN-LX2, Android 15 / API 35): full 4-pass QA verified signed R8 `app-release.apk` (`2.67 MB`, cold launch `961 ms`, 0 crashes), OSMDroid maps, live Google Sign-In, Seller posting + denied Camera permission + private document upload, Web `/moderation` verification & report resolution, physical Airplane Mode + recovery, denied Android 15 Notifications, per-account isolation, and disposable-account `DELETE` Edge Function. Full report in [physical-device-qa-report-2026-12-16.md](../testing/physical-device-qa-report-2026-12-16.md).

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
10. Loading, empty, validation, retry, server-failure, physical Airplane Mode offline/recovery, lifecycle-recreation, malformed-response, unauthorized-response, and accessibility states are covered by deterministic Android tests and 2026-12-16 physical-device QA.
11. Primary screens have accessible names, visible focus, readable contrast, and touch targets.
12. Bearer tokens, proxy keys, signing credentials, and storage credentials are absent from source/logs. A non-secret API base URL may be supplied through the Gradle property and is never logged.
13. `minSdk=26`, `targetSdk=36`, `compileSdk=36`, application ID `com.ironanchor.landsome`, and package `com.ironanchor.landsome` remain correct unless a later approved milestone changes them.
14. Storage/photo/document operations enforce private access, MIME/size limits, and `<listing_uuid>/` object paths.

## Remaining post-LE3 items for later discussion

- Push notification delivery (FCM) to complement the pull-based Updates Center.
- Self-service data export and formal long-term retention policy for archived exact-location/document/report records.
- Room DB offline cache migration for larger offline catalogs.
- Whether native Android moderator/admin surfaces will ever be added beyond the live Web Moderator Console (`/moderation`).
