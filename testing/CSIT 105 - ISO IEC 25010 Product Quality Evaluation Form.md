# Product Quality Evaluation Form — Landsome Android

**Model:** ISO/IEC 25010:2023 Product Quality  
**Target Product:** Landsome Android (`com.ironanchor.landsome`) — Iron Anchor Ecosystem  
**Baseline Evaluated:** v1.0.0 (`versionCode = 1`), commit `24a1b42` (latest tag `AIA.01.0.002`; upcoming internal-testing release `AIA.01.0.003`)  
**Supported Environment:** Android 8.0–16 (`minSdk = 26`, `targetSdk = 36`, `compileSdk = 36`), HTTPS API (`https://iron-anchor-api.vercel.app`), Supabase Auth/Storage/Edge Functions, OSMDroid & Esri map tiles, companion web legal/auth/moderation portal (`https://iron-anchor-web.vercel.app`)

This version is structured for direct conversion to Google Forms or similar form builders. Treat each `Q` item as one form question. Use the stated response type and options.

## Form Description

Thank you for conducting a technical product-quality evaluation of **Landsome Android (`com.ironanchor.landsome`)**, a local-first land marketplace for Baybay City, Leyte (92 barangays). Answer based on your actual inspection and testing of the stated release (`v1.0.0`, `versionCode 1`, commit `24a1b42`) under your observed device and network conditions. Responses are confidential and used only for CSIT 105 internal testing and quality improvement. **Do not record passwords, authentication tokens, Google/Supabase credentials, private signing keys, payment details, private land document URLs, exact unpublished parcel coordinates, or unnecessary personal information.**

## Standard Rating Question

Use this option set for every product-quality rating question:

- 5 — Excellent
- 4 — Very Good
- 3 — Good
- 2 — Needs Improvement
- 1 — Fail
- N/A — Not observed or not applicable

Use **Multiple choice** for rating questions so that respondents can select **N/A**. Make rating questions required unless the evaluator intentionally permits skipped items.

## Section 1: Evaluation Record

**Q01 — Project or product name**  
Response type: Short answer; Required: Yes  
Prompt: Enter `Landsome Android (com.ironanchor.landsome)` (or specify if evaluating alongside the web/API companions).

**Q02 — Version, release tag, or commit**  
Response type: Short answer; Required: Yes  
Prompt: Enter the exact build evaluated (for example: `v1.0.0 (versionCode 1) · commit 24a1b42 · AIA.01.0.003`).

**Q03 — Evaluation date**  
Response type: Date; Required: Yes

**Q04 — Evaluation conditions**  
Response type: Paragraph; Required: Yes  
Prompt: Record the Android device model or emulator profile, Android OS / API level (supported: API 26–36), network connection (Wi-Fi, mobile data, offline test), theme mode (Light/Dark), and account role tested (Guest, Signed-in Buyer/Renter, Landowner/Seller, or Repository/Code Reviewer).

## Section 2: Respondent Profile

**Q05 — Respondent name**  
Response type: Short answer; Required: No

**Q06 — Respondent group**  
Response type: Multiple choice; Required: Yes  
Options: CSIT/BSCS Student; Faculty; Staff; QA / Technical Tester; Developer; Other

**Q07 — Role or use context**  
Response type: Short answer; Required: Yes  
Prompt: State your evaluation role (for example: Mobile App Tester, Backend/API Reviewer, Security Reviewer, or Peer Technical Evaluator).

**Q08 — Experience with similar products**  
Response type: Multiple choice; Required: Yes  
Options: None; Limited; Moderate; Extensive

## Section 3: Functional Suitability

Description: Landsome Android provides functions that fulfill stated Baybay City land-discovery, seller-posting, verification, and privacy needs under the evaluation conditions.

**Q09 — Does Landsome Android provide the core MVP features required for Baybay City land discovery and posting (guest browse, 92-barangay search and filters, street/satellite map, Google and email sign-in, saved favorites, barangay alerts, seller posting with photos and private title/tax-declaration uploads, fraud reporting, direct phone/Messenger contact, and account deletion)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q10 — Do listing searches, barangay/land-type/transaction/price filters, pagination, map pins, verification status badges, and cloud-synced favorites/alerts produce accurate and complete results matching the live API?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q11 — Do the Buyer/Renter (`Home`, `Saved`, `Search`, `Profile`) and Seller/Landlord (`My Posts`, `Updates`, `Profile`) workflows help users complete their intended land-discovery or listing-management tasks?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 4: Performance Efficiency

Description: Landsome Android performs within expected response time, smoothness, and device resource limits.

**Q12 — Do listing feed loads, filtered searches, detail screens, photo gallery loads, map tile rendering, and cloud sync operations respond within an acceptable time?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q13 — Does the app use Android memory, storage, battery, and main-thread UI resources efficiently (including bounded Coil image caching, bounded OSMDroid tile caching, and off-main-thread persistence without noticeable frame drops)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q14 — Does the app handle browsing, filtering, and paging across all 92 Baybay City barangays, multi-photo listings, and document uploads (up to 20 MB) without slowdown or memory crashes?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 5: Compatibility

Description: Landsome Android works correctly with required Android services, backend APIs, map providers, and companion web pages.

**Q15 — Does Landsome Android interoperate correctly with Android Credential Manager (Google Sign-In), Supabase Auth/Storage/Edge Functions, OSMDroid street and Esri satellite maps, camera/gallery `FileProvider`, and external Phone/Messenger/web links?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q16 — Does the app exchange and parse `{data, feedback}` JSON envelopes, catalog UUIDs, listing photos, and verification states accurately with `iron-anchor-api.vercel.app` and Supabase?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 6: Usability

Description: Users can interact with Landsome Android effectively, efficiently, and satisfactorily.

**Q17 — Are the app's Baybay City focus, Tarsier onboarding slides, Guest vs. Signed-In boundaries, and Verification badge meanings immediately clear?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q18 — Is the app easy to learn for first-time buyers, renters, and landowners (including switching between Buyer and Seller modes and using the Updates center)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q19 — Are the bottom navigation bars, 92-barangay picker, maximizable fullscreen map controls, and listing editor easy to navigate and operate?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q20 — Does the app prevent or help users correct input errors cleanly (for example: min/max price validation, required active-listing fields, map link validation, 20 MB document limit, and typed `DELETE` confirmation for account deletion)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q21 — Is the Landsome v3 interface (Warm Cream/White light mode, full Dark mode toggle, typography, iconography, badges, and empty/loading/error states) clear, uncluttered, and visually appropriate?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q22 — Can users across different display sizes, font scales, and themes (Light/Dark/System) use interactive controls and edge-to-edge layouts without text clipping or status-bar overlap?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 7: Reliability

Description: Landsome Android performs intended functions consistently and recovers cleanly from interruptions or network issues.

**Q23 — Does the app run consistently across Buyer, Seller, Auth, Map, and Profile flows without crashes, freezes, or unhandled exceptions?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q24 — Are live listings, catalogs, authentication, and storage media reliably reachable when connected to the network under normal conditions?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q25 — Does the app continue functioning gracefully despite minor faults (such as missing listing photos, malformed API responses, unavailable map tiles, or offline/slow network states with clear retry prompts)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q26 — Does the app preserve state and recover cleanly after screen rotation, Activity recreation, backgrounding, or temporary network interruption?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 8: Security

Description: Landsome Android protects landowner/buyer information, tokens, and private title documents while enforcing access boundaries.

**Q27 — Are private land details, seller contact info, exact coordinates, and uploaded title/tax-declaration documents (`listing-documents`) protected from unauthorized guest or third-party access?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q28 — Are listings, favorites, alerts, verification statuses, and user accounts protected from unauthorized modification (including owner-scoped writes and moderator-only verification changes)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q29 — Does the ecosystem record security- and trust-relevant actions appropriately (such as fraud reports, moderation verification decisions, and confirmed server-side account deletion)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q30 — Can listing ownership, report submissions, verification reviews, and per-account workspace boundaries (ensuring no cross-account contact/data leakage on sign-out or account switch) be traced accurately without exposing unnecessary personal trails?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q31 — Does the app verify user identities and safeguard credentials properly (HTTPS-only API calls, live Google/Supabase JWT auth, `AndroidKeystoreTokenVault` AES/GCM token encryption, Auto Backup/device-transfer exclusions for tokens and documents, and typed `DELETE` confirmation)?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 9: Maintainability

Description: Landsome Android can be analyzed, modified, tested, and improved efficiently. Use this section for technical evaluators who inspect the repository (`iron-anchor-android`) or development records (`HANDOFF.md`, `iron-anchor-specs`); select **N/A** if evaluating the installed app only.

**Q32 — Is the Kotlin Jetpack Compose codebase cleanly modularized (`data/`, `ui/app/`, `ui/auth/`, `ui/buyer/`, `ui/seller/`, `ui/components/`, `ui/theme/`) so one feature can be updated without breaking unrelated screens?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q33 — Are reusable UI components, design tokens, validators, and repository/sync helpers (`ListingCardComponents`, `LiveBaybayMap`, `MapLinkValidator`, `ListingApiContract`) cleanly structured for reuse?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q34 — Do repository structure, safe error envelopes (`IA-*` opCodes), commit history, and `HANDOFF.md` make it straightforward to diagnose defects and assess changes?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q35 — Can the Android project (pinned Gradle 9.6.0 wrapper, version catalog, Kotlin 2.2.10, Compose BOM, externalized signing/config properties) be built and updated with manageable effort?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q36 — Can Landsome Android be verified systematically against requirements using its automated unit tests (`testDebugUnitTest` — 23 tests), instrumented Compose UI tests (`ListingsJourneyTest`), and release lint checks?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 10: Portability

Description: Landsome Android can be installed, updated, operated, and uninstalled cleanly across supported Android devices.

**Q37 — Does Landsome Android run consistently across supported Android versions (`minSdk 26` / Android 8.0 through `targetSdk 36` / Android 16) and common phone screen sizes?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q38 — Is the signed Android App Bundle (`app-release.aab`) easy to install via Google Play Internal Testing, update in-place without losing settings, and uninstall cleanly?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

**Q39 — Can Landsome Android replace informal Baybay City land-listing workflows (social media posts, spreadsheets, roadside ads) or be uninstalled/replaced cleanly without trapping user data?**  
Response type: Multiple choice; Required: Yes; Options: Use the Standard Rating Question option set.

## Section 11: Comments and Summary

**Q40 — Most important strength**  
Response type: Paragraph; Required: No

**Q41 — Most important improvement**  
Response type: Paragraph; Required: No

**Q42 — Observed risks or defects**  
Response type: Paragraph; Required: No  
Prompt: Include screen name, steps to reproduce, and device/OS if reporting a bug. Do not paste tokens, passwords, or private document URLs.

**Q43 — Additional comments**  
Response type: Paragraph; Required: No

---

## Specialization Summary

- **Preserved Structure:** All 11 sections, all 43 question IDs (`Q01`–`Q43`), all response types, required/optional flags, and the exact Standard Rating Question option set (`5`–`1` + `N/A`) are preserved 1:1 for direct Google Forms conversion.
- **Removed Questions:** None (`0` removed).
- **Added Questions:** None (`0` added).
- **Refined Questions:** `Q01`–`Q04`, `Q06`–`Q07`, `Q09`–`Q39`, and `Q42` were specialized to reflect verified `Landsome Android` (`com.ironanchor.landsome`, v1.0.0, `versionCode 1`, commit `24a1b42`) capabilities, API/Supabase contracts, security controls, and test evidence. Features intentionally absent from the current implementation (in-app chat, payment processing, runtime GPS permission) were excluded so nothing is invented.
- **Conditionally Unevaluable (`N/A`) Items:**
  - `Q32`–`Q36` (Section 9: Maintainability) require inspecting the `iron-anchor-android` repository and `HANDOFF.md`; evaluators testing only the Google Play Internal Testing binary should select `N/A`.
  - `Q29`–`Q30` (moderation/audit traceability) may be rated `N/A` if the evaluator does not test fraud reporting or the companion `/moderation` web console.
  - `Q39` (Replaceability) may be rated `N/A` if the evaluator has no prior land-listing tool to compare against.
