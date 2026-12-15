-- Forward migration v1.0.6:
-- 1. Harden exact-coordinate privacy on listing_locations (owner + moderator/admin only).
-- 2. Enable owner document uploads (private bucket 'listing-documents') and owner submission
--    of 'pending' verification status only when a supporting document row exists.
-- 3. Grant authenticated access (enforced by RLS) for favorites, barangay_alerts,
--    listing_reports, listing_documents, listing_verifications, moderation_actions, and user_roles.
-- 4. Add system_administrator-only role management RLS + list_platform_users_with_roles() RPC.
-- 5. Assign initial moderator + system_administrator roles to the project owner account.

begin;

-- 1. Tighten exact-coordinate privacy: buyers read coarsened coords from public_listing_search;
--    only the listing owner and moderators/admins read exact coordinates from listing_locations.
drop policy if exists listing_locations_read_members on public.listing_locations;
create policy listing_locations_read_members
on public.listing_locations
for select
to authenticated
using (
  exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_locations.listing_uuid
      and l.owner_uuid = (select auth.uid())
  )
  or public.has_platform_role('moderator')
  or public.has_platform_role('administrator')
  or public.has_platform_role('system_administrator')
);

-- 2. Listing documents: allow owners/moderators to soft-archive (UPDATE) their document rows
--    and enable owner SELECT + UPDATE on private storage bucket 'listing-documents' for upsert.
drop policy if exists listing_documents_update_owner_or_moderator on public.listing_documents;
create policy listing_documents_update_owner_or_moderator
on public.listing_documents
for update
to authenticated
using (
  submitted_by_uuid = (select auth.uid())
  or exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_documents.listing_uuid
      and l.owner_uuid = (select auth.uid())
  )
  or public.has_platform_role('moderator')
  or public.has_platform_role('administrator')
  or public.has_platform_role('system_administrator')
)
with check (
  submitted_by_uuid = (select auth.uid())
  or exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_documents.listing_uuid
      and l.owner_uuid = (select auth.uid())
  )
  or public.has_platform_role('moderator')
  or public.has_platform_role('administrator')
  or public.has_platform_role('system_administrator')
);

drop policy if exists listing_document_objects_select_owner on storage.objects;
create policy listing_document_objects_select_owner
on storage.objects
for select
to authenticated
using (
  bucket_id = 'listing-documents'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
);

drop policy if exists listing_document_objects_update_owner on storage.objects;
create policy listing_document_objects_update_owner
on storage.objects
for update
to authenticated
using (
  bucket_id = 'listing-documents'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
)
with check (
  bucket_id = 'listing-documents'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
);

-- 3. Listing verifications: allow listing owners to submit status = 'pending' ONLY when at least
--    one active supporting document exists, while blocking owners from setting verified/rejected.
drop policy if exists listing_verifications_insert_owner_pending on public.listing_verifications;
create policy listing_verifications_insert_owner_pending
on public.listing_verifications
for insert
to authenticated
with check (
  status = 'pending'
  and reviewed_by_uuid is null
  and reviewed_at is null
  and exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_verifications.listing_uuid
      and l.owner_uuid = (select auth.uid())
      and l.archived_at is null
  )
  and exists (
    select 1
    from public.listing_documents as d
    where d.listing_uuid = listing_verifications.listing_uuid
      and d.archived_at is null
  )
);

drop policy if exists listing_verifications_update_owner_pending on public.listing_verifications;
create policy listing_verifications_update_owner_pending
on public.listing_verifications
for update
to authenticated
using (
  status in ('unverified', 'pending', 'rejected')
  and exists (
    select 1
    from public.listings as l
    where l.listing_uuid = listing_verifications.listing_uuid
      and l.owner_uuid = (select auth.uid())
      and l.archived_at is null
  )
)
with check (
  status = 'pending'
  and reviewed_by_uuid is null
  and reviewed_at is null
  and exists (
    select 1
    from public.listing_documents as d
    where d.listing_uuid = listing_verifications.listing_uuid
      and d.archived_at is null
  )
);

-- 4. Tighten listings owner UPDATE so non-moderators can only set status to draft|active.
drop policy if exists listings_update_owner_or_moderator on public.listings;
create policy listings_update_owner_or_moderator
on public.listings
for update
to authenticated
using (
  owner_uuid = (select auth.uid())
  or public.has_platform_role('moderator')
  or public.has_platform_role('administrator')
  or public.has_platform_role('system_administrator')
)
with check (
  (
    owner_uuid = (select auth.uid())
    and status in ('draft', 'active')
  )
  or public.has_platform_role('moderator')
  or public.has_platform_role('administrator')
  or public.has_platform_role('system_administrator')
);

-- 5. System administrator role management RLS + safe RPC for /moderation Team Roles tab.
drop policy if exists user_roles_manage_sysadmin on public.user_roles;
create policy user_roles_manage_sysadmin
on public.user_roles
for all
to authenticated
using (public.has_platform_role('system_administrator'))
with check (public.has_platform_role('system_administrator'));

create or replace function public.list_platform_users_with_roles()
returns table (
  user_uuid uuid,
  email text,
  display_name text,
  roles text[],
  created_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not public.has_platform_role('system_administrator') then
    raise exception 'Forbidden: system_administrator role required';
  end if;

  return query
  select
    u.id as user_uuid,
    u.email::text as email,
    coalesce(
      p.display_name,
      u.raw_user_meta_data ->> 'full_name',
      u.raw_user_meta_data ->> 'name',
      split_part(u.email::text, '@', 1)
    )::text as display_name,
    coalesce(
      array_agg(distinct r.role) filter (where r.role is not null and r.archived_at is null),
      array[]::text[]
    ) as roles,
    u.created_at
  from auth.users as u
  left join public.profiles as p
    on p.user_uuid = u.id and p.archived_at is null
  left join public.user_roles as r
    on r.user_uuid = u.id and r.archived_at is null
  group by u.id, u.email, p.display_name, u.raw_user_meta_data, u.created_at
  order by u.created_at asc;
end;
$$;

revoke all on function public.list_platform_users_with_roles() from public, anon;
grant execute on function public.list_platform_users_with_roles() to authenticated;

-- 6. Explicit column/table grants for authenticated role (all row access gated by RLS above).
grant select, insert, update on table public.listing_documents to authenticated;
grant select, insert, update on table public.listing_verifications to authenticated;
grant select, insert, update on table public.favorites to authenticated;
grant select, insert, update on table public.barangay_alerts to authenticated;
grant select, insert, update on table public.listing_reports to authenticated;
grant select, insert on table public.moderation_actions to authenticated;
grant select, insert, update on table public.user_roles to authenticated;

-- 7. Assign initial moderator + system_administrator roles to the project owner account
--    (idempotent if the user exists in auth.users).
insert into public.user_roles (user_uuid, role)
select u.id, v.role
from auth.users as u
cross join (values ('moderator'), ('system_administrator')) as v(role)
where lower(u.email) = 'kentaseo073@gmail.com'
  and not exists (
    select 1
    from public.user_roles as existing
    where existing.user_uuid = u.id
      and existing.role = v.role
      and existing.archived_at is null
  );

commit;
