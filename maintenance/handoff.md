# Iron Anchor Android Handoff

Status: Landsome v3, Cloud Sync, Private Verification Documents, Web Public Browse & Moderation Console, Server-Side Account Deletion, Full R8 Release Build, and Physical-Device QA shipped & verified  
Date: 2026-12-16

## Purpose

This document tracks cross-repository status across `iron-anchor-specs`, `iron-anchor-api`, `iron-anchor-web`, and `iron-anchor-android` for CSIT 105 Internal Testing and subsequent iterations.

## Repository baseline

| Repository | Observed baseline (2026-12-16) |
|---|---|
| Specifications (`iron-anchor-specs`) | Business logic v1.1, updated API reference, SQL snapshot `v1.0.0.sql`, applied migrations `v1.0.1`–`v1.0.7`, retroactive W46–W50 `<en-US>` release notes, ISO/IEC 25010 & 25019 evaluation forms, Physical-Device QA Report (`testing/physical-device-qa-report-2026-12-16.md`), and updated traceability audit. |
| Android (`iron-anchor-android`) | Full Landsome v3 Compose app (`com.ironanchor.landsome`, `minSdk=26`, `compileSdk=36`, `targetSdk=36`, `versionCode=1`, `versionName=1.0.0`): Tarsier onboarding, Light/Dark/System theme, live Google Sign-In & Supabase Auth/Forgot Password, Keystore AES-GCM token vault, 92 Baybay barangays, maximizable OSMDroid maps, camera/gallery photo uploads, private Land Title / Tax Dec document uploads + `pending` verification sync, direct seller contact, cloud-synced favorites/alerts/reports, server-side `delete-account` Edge Function integration, Coil/OSMDroid caching, backup exclusions, full R8 release minification (`proguard-rules.pro`, PR #1 `886f7af`), 4-pass physical-device QA passed on HONOR LGN-LX2 (Android 15), and Play Console Internal Testing release `AIA.01.0.003` published for 32 testers. |
| API (`iron-anchor-api`) | Flask/Supabase API deployed on Vercel (`https://iron-anchor-api.vercel.app`) with real Supabase JWT validation, server-side `q` search, combined price+area filters, hardened owner/favorite/alert/report validation, ordered photos attached to public listings, and 135 passing pytest tests. |
| Web (`iron-anchor-web`) | Nuxt 3 site deployed on Vercel (`https://iron-anchor-web.vercel.app`) with Landsome v3 branding, compliance pages, `/reset-password`, `/confirm-email`, public listings browse (`/listings`, `/listings/[id]`, `/compare`, PR #1), API proxy, and role-gated Moderator Console (`/moderation`). |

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
- `minSdk=26`, `targetSdk=36`, `compileSdk=36`, `versionCode=1`, `versionName="1.0.0"`.
- Java compatibility: `17` (Oracle JDK `25.0.2` Gradle daemon); AGP `9.5.3`, Kotlin `2.2.10`, Compose BOM `2026.02.01`, Gradle `9.6.0`.
- Release build uses full R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) with `app/proguard-rules.pro` keeping `org.osmdroid.**` and `kotlin.sequences.**` (fixing AGP 9 partial `packageScope` startup `IllegalAccessError`, PR #1 `886f7af`).
- Manifest declares `INTERNET`, `ACCESS_NETWORK_STATE`, `POST_NOTIFICATIONS`, optional `android.hardware.camera`, and `FileProvider` (`${applicationId}.fileprovider`).
- Backup exclusions (`res/xml/backup_rules.xml` and `res/xml/data_extraction_rules.xml`) explicitly exclude `landsome_local_workspace.xml`, `landsome_secure_tokens.xml`, `listing_photos/`, and `listing_documents/`.
- Non-secret client identifiers (`ironAnchorApiBaseUrl`, `googleWebClientId`, `supabaseUrl`, `supabasePublishableKey`, `passwordResetRedirectUrl`, `emailConfirmRedirectUrl`) live in `gradle.properties` (with `local.properties` overrides); signing passwords are supplied via user-level Gradle properties only.
- Google Cloud (`landsome-517613`, Audience `In production`) has Android OAuth clients registered for Debug (`A4:C5:B8:...`), Upload Key (`7A:4F:A1:...`), and Play App Signing (`31:F9:79:...`).

The cross-repository audit is [traceability-audit.md](./traceability-audit.md), and the physical-device QA report is [physical-device-qa-report-2026-12-16.md](../testing/physical-device-qa-report-2026-12-16.md).

## Remaining post-LE3 roadmap items

- Complete final Play-signed install verification once Play Console's initial Internal Testing propagation finishes, and address ISO/IEC 25010 & 25019 feedback from the 32-tester cohort.
- Cut ISO 2026-W51 release tags (`AIA.01.0.003`, `BIA.01.0.004`, `WIA.01.0.004`, `SIA.01.0.005`) after Friday `2026-12-18 17:00` local time.
- Push notification delivery (FCM) to complement the live pull-based Updates Center.
- Room DB offline cache migration for larger offline catalogs.

