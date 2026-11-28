-- Forward migration 1.0.1: bounded, atomic row-level LWW for offline sync.
-- Apply after design/db-schema/v1.0.0.sql and before deploying the sync API.

begin;

create or replace function public.sync_merge_rows(
  _table_name text,
  _pk_column text,
  _insert_columns text[],
  _update_columns text[],
  _rows jsonb
)
returns table (outcome text, row_data jsonb)
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_item jsonb;
  v_row jsonb;
  v_cols text;
  v_select_cols text;
  v_set_cols text;
  v_query text;
  v_expected_pk text;
  v_row_count bigint;
begin
  v_expected_pk := case _table_name
    when 'profiles' then 'profile_uuid'
    when 'user_roles' then 'user_role_uuid'
    when 'barangays' then 'barangay_uuid'
    when 'land_types' then 'land_type_uuid'
    when 'listings' then 'listing_uuid'
    when 'listing_private_details' then 'listing_private_details_uuid'
    when 'listing_locations' then 'listing_location_uuid'
    when 'listing_photos' then 'listing_photo_uuid'
    when 'listing_documents' then 'listing_document_uuid'
    when 'listing_verifications' then 'listing_verification_uuid'
    when 'favorites' then 'favorite_uuid'
    when 'barangay_alerts' then 'barangay_alert_uuid'
    when 'inquiries' then 'inquiry_uuid'
    when 'inquiry_messages' then 'inquiry_message_uuid'
    when 'listing_reports' then 'listing_report_uuid'
    when 'moderation_actions' then 'moderation_action_uuid'
    when 'system_settings' then 'system_setting_uuid'
    else null
  end;
  if v_expected_pk is null or _pk_column <> v_expected_pk then
    raise exception 'Unknown sync table or key';
  end if;
  if jsonb_typeof(_rows) <> 'array' or jsonb_array_length(_rows) > 100 then
    raise exception 'Sync batch must contain at most 100 rows';
  end if;
  if exists (
    select 1 from unnest(coalesce(_insert_columns, array[]::text[]) || coalesce(_update_columns, array[]::text[])) as c(name)
    where c.name = 'id' or not exists (
      select 1 from information_schema.columns col
      where col.table_schema = 'public' and col.table_name = _table_name and col.column_name = c.name
    )
  ) then
    raise exception 'Invalid sync column';
  end if;

  select string_agg(format('%I', c), ',') into v_cols
  from (select distinct c from unnest(_insert_columns) as cols(c)) q;
  select string_agg(format('source.%I', c), ',') into v_select_cols
  from (select distinct c from unnest(_insert_columns) as cols(c)) q;
  select string_agg(format('%I = EXCLUDED.%I', c, c), ',') into v_set_cols
  from (select distinct c from unnest(_update_columns) as cols(c)) q;

  if coalesce(array_length(_insert_columns, 1), 0) = 0 then
    raise exception 'Sync insert columns are required';
  end if;
  if coalesce(array_length(_update_columns, 1), 0) = 0 then
    v_query := format(
      'insert into public.%I as target (%s) select %s from jsonb_populate_record(null::public.%I, $1) as source on conflict (%I) do nothing returning to_jsonb(target)',
      _table_name, v_cols, v_select_cols, _table_name, _pk_column
    );
  else
    v_query := format(
      'insert into public.%I as target (%s) select %s from jsonb_populate_record(null::public.%I, $1) as source on conflict (%I) do update set %s where (target.updated_at < excluded.updated_at or (excluded.archived_at is not null and target.archived_at is null and target.updated_at <= excluded.updated_at)) and (target.archived_at is null or excluded.archived_at is not null) returning to_jsonb(target)',
      _table_name, v_cols, v_select_cols, _table_name, _pk_column, v_set_cols
    );
  end if;

  for v_item in select value from jsonb_array_elements(_rows)
  loop
    v_row := null;
    begin
      execute v_query into v_row using v_item;
      get diagnostics v_row_count = row_count;
      if v_row_count > 0 then
        outcome := 'synced';
      else
        execute format('select to_jsonb(t) from public.%I as t where t.%I = ($1->>%L)::uuid', _table_name, _pk_column, _pk_column)
          into v_row using v_item;
        outcome := 'stored';
      end if;
    exception when others then
      v_row := null;
      outcome := 'invalid';
    end;
    row_data := v_row;
    return next;
  end loop;
end;
$$;

revoke all on function public.sync_merge_rows(text, text, text[], text[], jsonb) from public, anon, authenticated;
grant execute on function public.sync_merge_rows(text, text, text[], text[], jsonb) to service_role;

commit;
