# Physical-Device QA Report & Internal Testing Readiness — Landsome Android

**Date:** 2026-12-16 (ISO 2026-W51)  
**Product:** Landsome Android (`com.ironanchor.landsome`) + Companion Web Moderator Console (`https://iron-anchor-web.vercel.app/moderation`) + Live API (`https://iron-anchor-api.vercel.app`)  
**Release Candidate:** `v1.0.0` (`versionCode = 1`), Play Console Release Name `AIA.01.0.003`  
**Android Branch / PR:** `fix/r8-release-startup-crash` ([PR #1](https://github.com/VSUKent/iron-anchor-android/pull/1), commit `886f7af`, built on `24a1b42`)

---

## 1. Build & Signing Artifact Evidence

| Artifact / Parameter | Verified Value |
|---|---|
| Application ID / Package | `com.ironanchor.landsome` |
| Version | `1.0.0` (`versionCode = 1`) |
| SDK Levels | `minSdk = 26`, `targetSdk = 36`, `compileSdk = 36` |
| Signed Release APK (`:app:assembleRelease`) | `2.67 MB` (full R8 + resource shrinking enabled) |
| Signed Release Bundle (`:app:bundleRelease`) | `app-release.aab` (`5.58 MB`; Play Console estimated install size `2.37 MB`, ~1s download) |
| Bundle SHA-256 | `02462FBD36E7D12106639C82E3AC9223BA62A79F5FE28125241D361CF9C90E71` |
| Upload Key SHA-1 (`release-key.p12`) | `7A:4F:A1:75:93:D7:F2:15:DD:3D:54:E9:0C:A1:F4:71:A4:14:AA:10` |
| Play App Signing Key SHA-1 (Classical) | `31:F9:79:BF:03:8D:80:09:A3:B0:EB:D6:A8:79:61:56:39:F2:2E:B1` |
| Unit Tests & Release Lint | `.\gradlew.bat :app:testDebugUnitTest :app:bundleRelease` — **BUILD SUCCESSFUL** (`lintVitalRelease` passed) |

### Google Cloud OAuth & Play Console Setup

- **Google Cloud (`landsome-517613`, OAuth Audience: `In production`, `External`):**
  - Registered **`Landsome Android Play Release`** (`com.ironanchor.landsome`, SHA-1 `31:F9:79:BF:03:8D:80:09:A3:B0:EB:D6:A8:79:61:56:39:F2:2E:B1`).
  - Registered **`Landsome Android Upload Key`** (`com.ironanchor.landsome`, SHA-1 `7A:4F:A1:75:93:D7:F2:15:DD:3D:54:E9:0C:A1:F4:71:A4:14:AA:10`).
  - Preserved existing `Landsome Web Auth` and `Landsome Android Debug` clients (4 OAuth 2.0 Client IDs total).
- **Google Play Console (`Landsome`, App ID `4972750457514478711`, Internal testing):**
  - Created and exclusively selected **`Landsome Internal Testers`** (**32 testers**, including instructor `rod.maniego23@gmail.com`, release owner `kentaseo073@gmail.com`, and CSIT 105 team/tester list).
  - Uploaded R8-fixed `app-release.aab` (`versionCode 1`, `1.0.0`), Release Name `AIA.01.0.003`, updated `<en-US>` release notes (470 chars).
  - Play Console pre-publish checks: **0 errors**, 1 standard non-blocking warning (native debug symbols not uploaded).
  - Published to Internal Testing; opt-in URL active (`You're a tester for com.ironanchor.landsome`).

---

## 2. Device Under Test

- **Model:** HONOR `LGN-LX2` (`HNLGN-QL`)
- **OS / API:** Android 15 (API 35)
- **Display:** `720x1610` (`320 dpi` physical / `272 dpi` override), edge-to-edge enforced
- **Install Method:** ADB streamed install of signed `app-release.apk` (`adb install -r`) with live `logcat` monitoring after every pass

---

## 3. Defect Log (Caught & Fixed Pre-Upload)

| ID | Severity | Defect | Root Cause | Fix & Regression Verification | Status |
|---|---|---|---|---|---|
| `DEF-001` | **Critical (Blocker)** | Signed release APK crashed immediately on `MainActivity.onCreate()` with `java.lang.IllegalAccessError: Class kotlin.sequences.d extended by class di1 is inaccessible` when initializing Coil / `kotlinx.coroutines.Dispatchers`. | AGP `9.5.3` experimental partial R8 `optimization { enable = true; packageScope = setOf("androidx.**", "kotlin.**", "kotlinx.**") }` repackaged `kotlin.sequences.SequencesKt___SequencesJvmKt` (`di1`) outside `kotlin.sequences` while leaving its package-private superclass `kotlin.sequences.SequencesKt__SequenceBuilderKt` (`kotlin.sequences.d`) inaccessible across package boundaries. | Replaced partial `packageScope` in `app/build.gradle.kts` with full R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) and explicit `app/proguard-rules.pro` keep rules for `org.osmdroid.**` and `kotlin.sequences.**` ([PR #1](https://github.com/VSUKent/iron-anchor-android/pull/1), commit `886f7af`). Rebuilt release APK shrank from `3.84 MB` to `2.67 MB`, cold-launched in `961 ms` on Android 15, and ran all 4 QA passes with **0 crashes**. | **Fixed & Verified** |

---

## 4. Physical-Device QA Execution Matrix

| Pass | Scenario | Result | Observed Evidence |
|---|---|---|---|
| **Pass 1 — Guest Discovery & UI** | Tarsier onboarding swipe/skip, Guest entry, Light/Dark theme toggle, Android 15 edge-to-edge padding | **PASS** | Clean status-bar & navigation-bar insets in Light & Dark modes; zero overlap or clipping. |
| **Pass 1 — Search, Filters & OSMDroid Map** | 92-barangay picker, Land Type, For Sale / For Rent, price range, listing detail & photo loading, seller-contact guest gate, OSMDroid Street & Esri Satellite fullscreen maximize/minimize | **PASS** | Live Baybay listings & photos loaded cleanly under R8; OSMDroid street/satellite tiles rendered and maximized cleanly; seller contact remained hidden for guests. |
| **Pass 2 — Google Sign-In & Buyer Cloud Sync** | Live Google Sign-In on signed release APK, direct seller contact unlock (Phone/Messenger), save Favorite, subscribe Barangay Alert, Updates Center "Check now" | **PASS** | Google Sign-In succeeded using newly registered `Landsome Android Upload Key` SHA-1; direct seller contact unlocked; Favorites, Alerts, and Updates synced cleanly. |
| **Pass 3 — Seller Posting & Denied Camera** | Switch to Seller mode, deny Camera runtime permission first, upload Gallery photo, set map pin + link, attach private `Other Proof` verification document, publish `Test Listing` (`Amguhan`, `₱2,000,000`, `50 hectare`, `For Sale`), submit test Fraud Report (`Misleading details`) | **PASS** | Camera permission denial handled gracefully without crash; listing, photo, private document (`doc_582306f6-6e2e-4a2b-b74d-81905b4d6d8e.jpg`), and fraud report synced to Supabase. |
| **Pass 3 — Web `/moderation` End-to-End** | Open `https://iron-anchor-web.vercel.app/moderation`, preview private 5-min Supabase Storage signed document URL, approve `Test Listing` (`QA verification check passed`), resolve open fraud report (`QA test report verified`) | **PASS** | `POST .../object/sign/listing-documents/...` returned `HTTP 200`; signed image preview rendered cleanly (`HTTP 200`, no `403`/`404`); `Pending Verification` decreased `2 → 1`, `Verified Listings` increased `3 → 4`; `Open Fraud Reports` decreased `1 → 0`. |
| **Pass 4 — Verification Sync & Cleanup** | Refresh Seller My Posts / Updates to verify `Verified` badge + moderator note synced back to Android, then delete `Test Listing` | **PASS** | `Verified` status and review note synced cleanly; `Test Listing` removed so production Baybay data stays clean for testers. |
| **Pass 4 — Physical Airplane Mode** | Enable physical Airplane Mode on device, trigger refresh/search, then disable Airplane Mode and retry | **PASS** | Friendly offline error surfaced with no crash; listings recovered cleanly on retry once connectivity returned. |
| **Pass 4 — Denied Notifications (Android 15)** | Run Updates "Check now" with `POST_NOTIFICATIONS` denied/disabled | **PASS** | Graceful in-app updates refresh without runtime crash or permission loop. |
| **Pass 4 — Per-Account Isolation & `DELETE` Account** | Sign out, sign into disposable test account, confirm no leaked favorites/contact details from primary account, run **Profile → Delete Account** (typed `DELETE`) | **PASS** | Complete per-account isolation confirmed; `delete-account` Edge Function wiped cloud account/storage and returned cleanly to signed-out state. |
| **Play-Signed Store Install** | Opt into Play Console Internal Testing URL, download `com.ironanchor.landsome` (`1.0.0`, `AIA.01.0.003`) from Google Play Store, and verify live launch & end-to-end app flows | **PASS** | Play-signed build installed from Google Play Internal Testing on HONOR LGN-LX2 (Android 15) and operated cleanly end-to-end, confirming `Landsome Android Play Release` SHA-1 (`31:F9:79:...`) and Play App Signing re-signing work in production. |
| **Logcat & Security Audit** | Inspect `adb logcat -b crash` and app-PID `*:W` / `*:E` logs across all 4 passes | **PASS** | **0 crashes**, **0 app-level errors**, and **0 leaked tokens, credentials, exact unpublished coordinates, or private document URLs** in device logs. |

---

## 5. Remaining Post-Publish Follow-Ups

- **External Tester Evaluation:** Collect ISO/IEC 25010 & 25019 responses from `Landsome Internal Testers` (32 testers) and triage any reported defects into `versionCode = 2` if needed before the ISO 2026-W51 weekly tag cutoff (Friday, 2026-12-18 17:00+).
