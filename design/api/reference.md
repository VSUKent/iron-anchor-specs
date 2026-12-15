# Iron Anchor API Reference

Version 1.0 API reference, based on `design/db-schema/v1.0.0.sql` and the current API routes. The server uses the envelope `{ "data": ..., "feedback": { "opCode": "IA-...", "message": "..." } }` for success and error responses.

## Authentication and access

- Bearer authentication (`Authorization: Bearer <token>`) verifies live Supabase JWTs against `SUPABASE_URL/auth/v1/user` and retains `SESSION_TOKENS_JSON` lookup for local/automated tests. Send `Authorization: Bearer <token>` for contributor, owner, participant, moderator, and administrator routes.
- Native Android also writes authenticated user records directly to Supabase PostgREST, Storage (`listing-photos`, private `listing-documents`), and the `delete-account` Edge Function under strict RLS (`v1.0.4`–`v1.0.6`).
- The API runs with the Supabase service key, which bypasses table RLS. Therefore handlers enforce user, role, ownership, active-parent, and participant checks before querying or writing.
- Browser requests that include `Origin` must also pass the web proxy key guard on Vercel. The Nuxt server route drops `Origin` and adds `X-Code-Name-Web-Proxy-Key`; native clients without an `Origin` use bearer authentication and role checks directly. CORS response headers are granted only to exact `CORS_ORIGINS` entries.
- `Idempotency-Key` is required on feature write routes. Sync writes are idempotent by row UUID and `updated_at`; client supplied actor columns are discarded or stamped by the server.
- Server identity `id` is never returned. Cross-device row identifiers are the table-specific UUID columns listed below.

## Response codes

| Code | Meaning |
| --- | --- |
| `IA-000` | Request completed; also the stored-winner result for a stale sync row |
| `IA-001` | Resource created |
| `IA-002` | Resource updated |
| `IA-003` | Resource archived/deleted |
| `IA-204` | Sync row applied |
| `IA-206` | Sync row skipped because a parent is missing |
| `IA-207` | Sync batch partially accepted; inspect per-row results |
| `IA-400` | Validation failed |
| `IA-401` | Sign-in is required |
| `IA-403` | Authenticated caller lacks access |
| `IA-404` | Resource or route not found |
| `IA-409` | Conflict |
| `IA-502` | Upstream data service unavailable |
| `IA-500` | Unexpected server error |

All row-level sync results also include an `opCode`. A stale write is not an error: the stored row is returned with `IA-000`.

## Routes

### Health, browse, and listings

| Method and path | Payload / query | Access and result |
| --- | --- | --- |
| `GET /api/health` | — | Public; performs one light barangay query. |
| `GET /api/listings` | `limit`, `offset`, `q`, `barangay_uuid`, `land_type_uuid`, `transaction_type`, `min_price`, `max_price`, `min_area`, `max_area` | Public, paged; reads `public_listing_search`, which contains coarsened location only. Supports server-side title search (`q`) and combined price + area range filters. |
| `GET /api/listings/<listing_uuid>` | — | Public limited listing data; private details are included for signed-in sessions. Exact coordinates and document paths are not included. |
| `GET /api/listings/compare?listing_uuid=<uuid>&listing_uuid=<uuid>` | 2–4 distinct IDs | Public; compares only rows in the public listing view. |
| `POST /api/listings` | `{title, exact_latitude, exact_longitude, barangay_uuid, land_type_uuid, area_value, area_unit, price, transaction_type, ...}`; optional `details` and `photos` | Signed-in owner; requires `Idempotency-Key`; creates listing and related location/details/photos under deterministic row UUIDs. |
| `PATCH /api/listings/<listing_uuid>` | Allowed listing fields: barangay/type, title, transaction, price, area, public coordinates, draft/active status | Listing owner; requires `Idempotency-Key`; moderation statuses are not owner-writable. `updated_at` is advanced on change. |
| `DELETE /api/listings/<listing_uuid>` | — | Owner; requires `Idempotency-Key`; soft-deletes with `archived_at` and `updated_at`. |
| `GET /api/barangays`, `GET /api/land-types` | `limit`, `offset` | Public active catalog rows. |
| `POST /api/listings/<listing_uuid>/documents` | `{document_type, storage_path}` | Listing owner; requires `Idempotency-Key`; path must be under `<listing_uuid>/`. |
| `GET /api/listings/<listing_uuid>/documents` | — | Listing owner or moderator/admin; document submitters can read their own metadata. Returns active rows. |
| `DELETE /api/listings/<listing_uuid>/documents/<document_uuid>` | — | Document submitter or moderator/admin; requires `Idempotency-Key`; archives the metadata row. |

### Account, favorites, alerts, and inquiry

| Method and path | Payload / query | Access and result |
| --- | --- | --- |
| `GET /api/profile` | — | Signed-in account’s profile only. |
| `PUT /api/profile` | `{display_name?, avatar_url?}` | Signed-in account; requires `Idempotency-Key`; actor identity comes from the session. |
| `GET /api/favorites` | `limit`, `offset` | Signed-in account’s favorites. |
| `POST /api/favorites` | `{items: [{listing_uuid}]}` | Signed-in account; requires `Idempotency-Key`; batch cap 50. |
| `DELETE /api/favorites/<listing_uuid>` | — | Signed-in owner; requires `Idempotency-Key`; archives the favorite. |
| `GET /api/alerts` | `limit`, `offset` | Signed-in account’s barangay alert subscriptions. |
| `POST /api/alerts` | `{items: [{barangay_uuid, is_enabled?}]}` | Signed-in account; requires `Idempotency-Key`; batch cap 50. |
| `DELETE /api/alerts/<barangay_uuid>` | — | Signed-in owner; requires `Idempotency-Key`; archives the subscription. |
| `GET /api/alerts/new-listings` | `since`, `limit`, `offset` | Signed-in account; returns newly published listings in enabled subscribed barangays. This is a pull feed, not a push notification. |
| `POST /api/inquiries` | `{listing_uuid, message?}` | Signed-in account; listing must be active and owned by someone else. Recipient is derived from the listing. |
| `GET /api/inquiries` | `limit`, `offset` | Signed-in sender/recipient; paged. |
| `PATCH /api/inquiries/<inquiry_uuid>` | `{status: "open" | "closed"}` | Inquiry participant; requires `Idempotency-Key`; updates `updated_at`. |
| `POST /api/inquiries/<inquiry_uuid>/messages` | `{body}` | Signed-in participant; thread must be open; requires `Idempotency-Key`. |
| `GET /api/inquiries/<inquiry_uuid>/messages` | `limit`, `offset` | Inquiry participant; paged. |
| `POST /api/reports` | `{listing_uuid, reason, description?}` | Signed-in reporter; only active listings; requires `Idempotency-Key`. |
| `GET /api/reports` | `limit`, `offset` | Moderator/admin queue. |

### Moderation and administration

| Method and path | Payload / query | Access and result |
| --- | --- | --- |
| `GET /api/moderation/listings` | `status`, `limit`, `offset` | Moderator/admin/system administrator queue. |
| `PATCH /api/moderation/listings/<listing_uuid>` | `{status: active\|hidden\|rejected\|removed\|closed}` | Moderator/admin; requires `Idempotency-Key`; logs moderation action. |
| `PATCH /api/moderation/listings/<listing_uuid>/verification` | `{status, moderator_note?}` | Moderator/admin; verified requires supporting document metadata; actor/review timestamps are server stamped. |
| `PATCH /api/moderation/reports/<report_uuid>` | `{status, resolution_note?}` | Moderator/admin; status is reviewing/resolved/dismissed; review actor/time are server stamped. |
| `POST /api/admin/barangays`, `POST /api/admin/land-types` | `{name, slug, is_active?}` | Administrator/system administrator; requires `Idempotency-Key`. |
| `PATCH /api/admin/barangays/<uuid>`, `PATCH /api/admin/land-types/<uuid>` | `{name?, slug?, is_active?}` | Administrator/system administrator; requires `Idempotency-Key`. |
| `GET /api/admin/settings` | `limit`, `offset` | Administrator/system administrator. |
| `PUT /api/admin/settings/<setting_key>` | `{setting_value}` | Administrator/system administrator; requires `Idempotency-Key`; updated actor is server stamped. |
| `GET /api/admin/metrics` | — | Administrator/system administrator; uses `get_admin_platform_metrics`; values below the schema’s threshold of 10 are returned as null. |
| `GET /api/admin/users/<user_uuid>/roles` | — | System administrator only. |
| `PUT /api/admin/users/<user_uuid>/roles/<role>` | `role` is system_administrator/administrator/moderator; no body | System administrator only; requires `Idempotency-Key`. |
| `DELETE /api/admin/users/<user_uuid>/roles/<role>` | — | System administrator only; requires `Idempotency-Key`; archives the role row. |

## Offline synchronization

All sync routes require a signed-in account and apply the per-table access rules below. Pulls include tombstones (`archived_at` set) when the table scope allows the account to see them. The schema policies exclude archived barangay and land-type rows from non-admin reads, so those tombstones do not reach ordinary accounts. `since` is an ISO-8601 timestamp and filters `updated_at >= since`; the inclusive bound can return duplicate rows at the page boundary, so clients should deduplicate by the table UUID. `limit` defaults to 20 and is 1–100; `offset` defaults to 0. Writes do not physically delete or unarchive rows.

- `GET /api/sync/<table>?limit=20&offset=0&since=<timestamp>` returns `{table, items, limit, offset, hasMore, since}` scoped to the current account.
- `POST /api/sync/<table>` accepts `{items: [row, ...]}` with at most 100 rows. Unknown/read-only columns are discarded. Actor and ownership fields are stamped from the authenticated session. The response includes one result per row: `synced`, `stored`, `orphan`, `invalid`, or `forbidden`, plus the row UUID, item `opCode`, and current stored row where available.
- `GET /api/sync/<table>/count` returns the total number of rows in the caller’s table scope, including tombstones.
- `GET /api/sync/full?limit=20&offset=0` is administrator/system-administrator only. It returns one page per registered table; `hasMore` is reported independently per table.

Last-write-wins uses `updated_at`: strictly newer values apply; older values return the stored row. If the timestamps tie, an archive wins over a live row. A client cannot restore an archived row. Missing parents are reported per row and skipped without failing the rest of the batch. The merge is performed by `sync_merge_rows` in migration `v1.0.1_sync_merge_rows.sql`; apply that migration before deploying the sync endpoint.

## Table registry and access

`id` is server-only and omitted. All table identifiers below are table-specific `*_uuid` keys. Sync write columns are the client allow-list; actor columns, review stamps, owner IDs, and generated identity values are server-controlled. Feature-only grants are limited to dedicated workflow routes.

| Table | UUID key | Parent UUIDs | Read scope | Sync insert/update allow-list | Feature-only write allow-list |
|---|---|---|---|---|---|
| `profiles` | `profile_uuid` | none | own rows | profile_uuid, display_name, avatar_url, created_at, updated_at, archived_at / display_name, avatar_url, updated_at, archived_at | none |
| `user_roles` | `user_role_uuid` | none | own rows; administrator roles may read all | none / none | user_role_uuid, user_uuid, role, created_at, updated_at, archived_at / archived_at, updated_at; system administrator |
| `barangays` | `barangay_uuid` | none | active, non-archived catalog rows; administrator roles may read all | barangay_uuid, name, slug, is_active, created_at, updated_at, archived_at / name, slug, is_active, updated_at, archived_at | none |
| `land_types` | `land_type_uuid` | none | active, non-archived catalog rows; administrator roles may read all | land_type_uuid, name, slug, is_active, created_at, updated_at, archived_at / name, slug, is_active, updated_at, archived_at | none |
| `listings` | `listing_uuid` | `barangay_uuid` -> `barangays`, `land_type_uuid` -> `land_types` | active listings plus own rows; moderator/admin roles may read all | listing_uuid, barangay_uuid, land_type_uuid, title, transaction_type, price, price_period, area_value, area_unit, public_latitude, public_longitude, status, created_at, updated_at, archived_at / barangay_uuid, land_type_uuid, title, transaction_type, price, price_period, area_value, area_unit, public_latitude, public_longitude, status, updated_at, archived_at | none / status, updated_at; moderator/admin |
| `listing_private_details` | `listing_private_details_uuid` | `listing_uuid` -> `listings` | children of active public or own listings; moderator/admin roles may read all | listing_private_details_uuid, listing_uuid, description, road_access, water_source, has_electricity, terrain, crops_or_trees, created_at, updated_at, archived_at / listing_uuid, description, road_access, water_source, has_electricity, terrain, crops_or_trees, updated_at, archived_at | none |
| `listing_locations` | `listing_location_uuid` | `listing_uuid` -> `listings` | children of active public or own listings; moderator/admin roles may read all | listing_location_uuid, listing_uuid, exact_latitude, exact_longitude, created_at, updated_at, archived_at / listing_uuid, exact_latitude, exact_longitude, updated_at, archived_at | none |
| `listing_photos` | `listing_photo_uuid` | `listing_uuid` -> `listings` | children of active public or own listings; moderator/admin roles may read all | listing_photo_uuid, listing_uuid, storage_path, caption, display_order, created_at, updated_at, archived_at / listing_uuid, storage_path, caption, display_order, updated_at, archived_at | none |
| `listing_documents` | `listing_document_uuid` | `listing_uuid` -> `listings` | submitted documents and own listings; moderator/admin roles may read all | listing_document_uuid, listing_uuid, document_type, storage_path, created_at, updated_at, archived_at / updated_at, archived_at | none |
| `listing_verifications` | `listing_verification_uuid` | `listing_uuid` -> `listings` | children of active public or own listings; moderator/admin roles may read all | listing_verification_uuid, listing_uuid, status, moderator_note, created_at, updated_at, archived_at / status, moderator_note, updated_at, archived_at | none |
| `favorites` | `favorite_uuid` | `listing_uuid` -> `listings` | own rows | favorite_uuid, listing_uuid, created_at, updated_at, archived_at / updated_at, archived_at | none |
| `barangay_alerts` | `barangay_alert_uuid` | `barangay_uuid` -> `barangays` | own rows | barangay_alert_uuid, barangay_uuid, is_enabled, created_at, updated_at, archived_at / barangay_uuid, is_enabled, updated_at, archived_at | none |
| `inquiries` | `inquiry_uuid` | `listing_uuid` -> `listings` | sender or recipient; moderator/admin roles may read all | inquiry_uuid, listing_uuid, created_at, updated_at, archived_at / status, updated_at, archived_at | none |
| `inquiry_messages` | `inquiry_message_uuid` | `inquiry_uuid` -> `inquiries` | messages under an inquiry the caller may read; moderator/admin roles may read all | inquiry_message_uuid, inquiry_uuid, body, created_at, updated_at, archived_at / none | none |
| `listing_reports` | `listing_report_uuid` | `listing_uuid` -> `listings` | reporter rows; moderator/admin roles may read all | listing_report_uuid, listing_uuid, reason, description, created_at, updated_at, archived_at / none | none / status, resolution_note, updated_at, archived_at; moderator/admin |
| `moderation_actions` | `moderation_action_uuid` | `listing_uuid` -> `listings`, `listing_report_uuid` -> `listing_reports` | moderator, administrator, or system administrator | none / none | moderation_action_uuid, listing_uuid, listing_report_uuid, action, note, created_at, updated_at / none; moderator/admin |
| `system_settings` | `system_setting_uuid` | none | administrator or system administrator | system_setting_uuid, setting_key, setting_value, created_at, updated_at, archived_at / setting_key, setting_value, updated_at, archived_at | none |

## Schema-declared supporting behavior

- Active listings require complete core fields, a public coarsened map pin, and at least one active photo; exact coordinates remain in `listing_locations`.
- Listing verification status is moderator-controlled. Verified status requires a live supporting document; review actor/time are server-generated.
- Reports, inquiries, and inquiry messages use the schema status enums; status transitions available through the implemented API are documented above.
- Metrics are aggregated by the database function and suppress values below 10.
- Storage buckets: `listing-photos` allows public reads for active listing photos while restricting uploads/deletes to listing owners; `listing-documents` remains strictly private (owner upload + owner/moderator read via short-lived signed URLs on `/moderation`).
- Server-side account deletion is provided by the Supabase Edge Function `POST /functions/v1/delete-account` (`verify_jwt: true`), which archives user records, deletes owned storage objects, and removes the Supabase Auth user.
