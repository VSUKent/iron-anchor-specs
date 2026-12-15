-- Forward migration v1.0.7:
-- 1. Add optional private map_link column to public.listing_private_details (authenticated-only RLS)
--    with HTTPS URL validation and explicit authenticated column grants.
-- 2. Extend owner listing_verifications UPDATE RLS so sellers editing/removing credentials
--    can transition their own listing to:
--      - 'pending' (only when >= 1 active listing_documents row exists), or
--      - 'unverified' (only when 0 active listing_documents rows exist),
--    including downgrading a previously 'verified' listing when its proof changes, while still
--    strictly blocking owners from setting 'verified' or 'rejected'.

begin;

-- 1. Optional detailed map link on listing_private_details
alter table public.listing_private_details
  add column if not exists map_link text;

alter table public.listing_private_details
  drop constraint if exists listing_private_details_map_link_https_chk;

alter table public.listing_private_details
  add constraint listing_private_details_map_link_https_chk
  check (
    map_link is null
    or (
      length(map_link) <= 2048
      and map_link ~* '^https://[^[:space:]]+$'
    )
  );

grant select (map_link), insert (map_link), update (map_link)
  on public.listing_private_details to authenticated;

-- 2. Owner smart auto-status RLS for credential add/remove on listing_verifications
drop policy if exists listing_verifications_update_owner_pending on public.listing_verifications;
create policy listing_verifications_update_owner_pending
on public.listing_verifications
for update
to authenticated
using (
  status in ('unverified', 'pending', 'rejected', 'verified')
  and exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_verifications.listing_uuid
      and l.owner_uuid = (select auth.uid())
      and l.archived_at is null
  )
)
with check (
  reviewed_by_uuid is null
  and reviewed_at is null
  and moderator_note is null
  and exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_verifications.listing_uuid
      and l.owner_uuid = (select auth.uid())
      and l.archived_at is null
  )
  and (
    (
      status = 'pending'
      and exists (
        select 1
        from public.listing_documents as d
        where d.listing_uuid = listing_verifications.listing_uuid
          and d.archived_at is null
      )
    )
    or (
      status = 'unverified'
      and not exists (
        select 1
        from public.listing_documents as d
        where d.listing_uuid = listing_verifications.listing_uuid
          and d.archived_at is null
      )
    )
  )
);

commit;
