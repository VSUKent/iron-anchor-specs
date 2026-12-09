-- Forward migration 1.0.2: grant SELECT on public listing views to service_role.
-- Apply after design/db-schema/v1.0.0.sql so server-side PostgREST queries using
-- the service_role key can read public_listing_search and public_listing_photos.

begin;

grant select on public.public_listing_search, public.public_listing_photos to service_role;

commit;
