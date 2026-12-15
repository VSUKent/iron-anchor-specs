# Iron Anchor Android Handoff

Status: Landsome v3, Cloud Sync, Private Verification Documents, Web Moderation Console, and Server-Side Account Deletion shipped & verified  
Date: 2026-12-15

## Purpose

This document tracks cross-repository status across `iron-anchor-specs`, `iron-anchor-api`, `iron-anchor-web`, and `iron-anchor-android` for CSIT 105 Internal Testing and subsequent iterations.

## Repository baseline

| Repository | Observed baseline (2026-12-15) |
|---|---|
| Specifications (`iron-anchor-specs`) | Business logic v1.1, updated API reference, SQL snapshot `v1.0.0.sql`, applied migrations `v1.0.1`–`v1.0.6`, retroactive W46–W50 `<en-US>` release notes, and updated traceability audit. |
| Android (`iron-anchor-android`) | Full Landsome v3 Compose app (`com.ironanchor.landsome`, `minSdk=26`, `compileSdk=36`, `targetSdk=36`, `versionCode=1`): Tarsier onboarding, Light/Dark/System theme, live Google Sign-In & Supabase Auth/Forgot Password, Keystore AES-GCM token vault, 92 Baybay barangays, maximizable OSMDroid maps, camera/gallery photo uploads, private Land Title / Tax Dec document uploads + `pending` verification sync, direct seller contact, cloud-synced favorites/alerts/reports, server-side `delete-account` Edge Function integration, Coil/OSMDroid caching, and backup exclusions. |
| API (`iron-anchor-api`) | Flask/Supabase API deployed on Vercel (`https://iron-anchor-api.vercel.app`) with real Supabase JWT validation, server-side `q` search, combined price+area filters, hardened owner/favorite/alert/report validation, and 135 passing pytest tests. |
| Web (`iron-anchor-web`) | Nuxt 3 site deployed on Vercel (`https://iron-anchor-web.vercel.app`) with Landsome v3 branding, compliance pages, `/reset-password`, `/confirm-email`, API proxy, and role-gated Moderator Console (`/moderation`). |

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

## Remaining post-LE3 roadmap items

- Push notification delivery (FCM) to complement the live pull-based Updates Center.
- Register Google Play App Signing SHA-1 in Google Cloud Console (`Landsome` project) once the release owner uploads the first signed `.aab` to Play Console Internal Testing.
- Complete physical-device testing (weak network/airplane mode, denied camera permission, Play-signed install) and address ISO/IEC 25010 & 25019 tester feedback.

