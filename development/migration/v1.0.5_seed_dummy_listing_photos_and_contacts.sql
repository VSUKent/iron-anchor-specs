-- Forward migration v1.0.5:
-- 1. Rename the 2 seeded dummy titles from 'Lease' to 'Rent' (For Sale / For Rent policy).
-- 2. Add sample Baybay City landowner contact details on listing_private_details (authenticated RLS).
-- 3. Link all 10 uploaded dummy land photos (2 per dummy listing) in public.listing_photos.

begin;

update public.listings
set title = 'Commercial Roadfront Lot for Rent in Poblacion'
where listing_uuid = '44444444-4444-4444-8444-000000000003';

update public.listings
set title = 'Upland Vegetable & Abaca Parcel for Annual Rent'
where listing_uuid = '44444444-4444-4444-8444-000000000004';

update public.listing_private_details
set seller_display_name = 'Mang Ernesto Alcaraz',
    seller_phone = '+639170000101',
    seller_messenger = 'm.me/landsome.guadalupe.farm'
where listing_uuid = '44444444-4444-4444-8444-000000000001';

update public.listing_private_details
set seller_display_name = 'Elena Villamor',
    seller_phone = '+639170000102',
    seller_messenger = 'm.me/landsome.pangasugan.lots'
where listing_uuid = '44444444-4444-4444-8444-000000000002';

update public.listing_private_details
set seller_display_name = 'Ramon Cordero',
    seller_phone = '+639170000103',
    seller_messenger = 'm.me/landsome.poblacion.commercial'
where listing_uuid = '44444444-4444-4444-8444-000000000003';

update public.listing_private_details
set seller_display_name = 'Nena Magbanua',
    seller_phone = '+639170000104',
    seller_messenger = 'm.me/landsome.gaas.upland'
where listing_uuid = '44444444-4444-4444-8444-000000000004';

update public.listing_private_details
set seller_display_name = 'Danilo Sabandal',
    seller_phone = '+639170000105',
    seller_messenger = 'm.me/landsome.candadam.coastal'
where listing_uuid = '44444444-4444-4444-8444-000000000005';

update public.listing_photos set storage_path = '44444444-4444-4444-8444-000000000001/01_cover.jpg' where listing_photo_uuid = '55555555-5555-4555-8555-000000000001';
update public.listing_photos set storage_path = '44444444-4444-4444-8444-000000000002/02_cover.jpg' where listing_photo_uuid = '55555555-5555-4555-8555-000000000002';
update public.listing_photos set storage_path = '44444444-4444-4444-8444-000000000003/03_cover.jpg' where listing_photo_uuid = '55555555-5555-4555-8555-000000000003';
update public.listing_photos set storage_path = '44444444-4444-4444-8444-000000000004/04_cover.jpg' where listing_photo_uuid = '55555555-5555-4555-8555-000000000004';
update public.listing_photos set storage_path = '44444444-4444-4444-8444-000000000005/05_cover.jpg' where listing_photo_uuid = '55555555-5555-4555-8555-000000000005';

insert into public.listing_photos (listing_photo_uuid, listing_uuid, storage_path, caption, display_order)
values
  ('55555555-5555-4555-8555-000000000011', '44444444-4444-4444-8444-000000000001', '44444444-4444-4444-8444-000000000001/01_view2.jpg', 'Irrigated rice paddy and coconut boundary view', 1),
  ('55555555-5555-4555-8555-000000000012', '44444444-4444-4444-8444-000000000002', '44444444-4444-4444-8444-000000000002/02_view2.jpg', 'Wide grassy lot view toward Mt. Pangasugan', 1),
  ('55555555-5555-4555-8555-000000000013', '44444444-4444-4444-8444-000000000003', '44444444-4444-4444-8444-000000000003/03_view2.jpg', 'Baybay City Poblacion highway corridor aerial view', 1),
  ('55555555-5555-4555-8555-000000000014', '44444444-4444-4444-8444-000000000004', '44444444-4444-4444-8444-000000000004/04_view2.jpg', 'Upland hillside cultivation view', 1),
  ('55555555-5555-4555-8555-000000000015', '44444444-4444-4444-8444-000000000005', '44444444-4444-4444-8444-000000000005/05_view2.jpg', 'Gravel access road and palm-shaded beachfront view', 1)
on conflict (listing_photo_uuid) do update
set storage_path = excluded.storage_path,
    caption = excluded.caption,
    display_order = excluded.display_order,
    archived_at = null;

commit;
