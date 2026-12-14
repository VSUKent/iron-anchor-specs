-- Forward migration v1.0.4:
-- 1. Add seller contact columns to public.listing_private_details (gated by existing authenticated-only RLS).
-- 2. Allow public read URLs on storage bucket 'listing-photos' (listing-documents remains private;
--    INSERT and DELETE on listing-photos remain owner-only via Storage RLS).

begin;

alter table public.listing_private_details
  add column if not exists seller_display_name text,
  add column if not exists seller_phone text,
  add column if not exists seller_messenger text;

update storage.buckets
set public = true
where id = 'listing-photos';

grant select, insert, update on table public.listings to authenticated;
grant select, insert, update on table public.listing_locations to authenticated;
grant select, insert, update on table public.listing_private_details to authenticated;
grant select, insert, update on table public.listing_photos to authenticated;
grant select on table public.listing_verifications to authenticated;

drop policy if exists listing_photo_objects_select_owner on storage.objects;
create policy listing_photo_objects_select_owner
on storage.objects
for select
to authenticated
using (
  bucket_id = 'listing-photos'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
);

drop policy if exists listing_photo_objects_update_owner on storage.objects;
create policy listing_photo_objects_update_owner
on storage.objects
for update
to authenticated
using (
  bucket_id = 'listing-photos'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
)
with check (
  bucket_id = 'listing-photos'
  and exists (
    select 1
    from public.listings as l
    where storage.objects.name like (l.listing_uuid::text || '/%')
      and l.owner_uuid = (select auth.uid())
  )
);

commit;
