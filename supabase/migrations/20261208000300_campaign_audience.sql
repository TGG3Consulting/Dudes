-- Use the same profile selection for the admin preview and for delivery.
create or replace function public.dudes_campaign_matching_clients(
  p_language text, p_min_visits integer, p_max_visits integer,
  p_min_bonus integer, p_user_ids uuid[]
) returns table (id uuid, opted_in boolean)
language sql
stable
set search_path = ''
as $$
  select profile.id, profile.notif_promo
  from public.profiles profile
  where profile.role = 'client'
    and profile.visit_count >= p_min_visits
    and (p_max_visits is null or profile.visit_count <= p_max_visits)
    and profile.bonus_balance >= p_min_bonus
    and (p_language = 'all' or profile.preferred_language = p_language)
    and (p_user_ids is null or profile.id = any(p_user_ids))
$$;

revoke all on function public.dudes_campaign_matching_clients(text, integer, integer, integer, uuid[])
  from public, anon, authenticated, service_role;

create or replace function public.get_dudes_campaign_audience(
  p_language text, p_min_visits integer, p_max_visits integer,
  p_min_bonus integer, p_user_ids uuid[] default null
) returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'admin_required' using errcode = '42501';
  end if;
  return (select jsonb_build_object(
    'matching_clients', count(*)::integer,
    'push_recipients', (count(*) filter (where opted_in))::integer
  ) from public.dudes_campaign_matching_clients(
    p_language, p_min_visits, p_max_visits, p_min_bonus, p_user_ids
  ));
end
$$;

revoke all on function public.get_dudes_campaign_audience(text, integer, integer, integer, uuid[])
  from public, anon;
grant execute on function public.get_dudes_campaign_audience(text, integer, integer, integer, uuid[])
  to authenticated;

-- Builds that use the old count still get the number eligible for promotional delivery.
create or replace function public.count_dudes_campaign_recipients(
  p_language text, p_min_visits integer, p_max_visits integer,
  p_min_bonus integer, p_user_ids uuid[] default null
) returns integer
language sql
stable
set search_path = ''
as $$
  select (public.get_dudes_campaign_audience(
    p_language, p_min_visits, p_max_visits, p_min_bonus, p_user_ids
  )->>'push_recipients')::integer
$$;

create or replace function public.prepare_campaign_delivery(p_campaign_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_campaign public.campaigns%rowtype;
begin
  select * into v_campaign from public.campaigns where id = p_campaign_id for update;
  if not found then raise exception 'campaign_not_found'; end if;
  if v_campaign.audience_prepared then return; end if;
  if v_campaign.status <> 'sending' then raise exception 'campaign_not_sending'; end if;

  insert into public.campaign_deliveries (campaign_id, batch_index, recipients)
  select p_campaign_id, chunk, array_agg(id order by id)
  from (
    select id, (row_number() over (order by id) - 1) / 500 as chunk
    from public.dudes_campaign_matching_clients(
      v_campaign.filter_language, v_campaign.filter_min_visits,
      v_campaign.filter_max_visits, v_campaign.filter_min_bonus,
      v_campaign.filter_user_ids
    )
    where opted_in
  ) as recipients
  group by chunk;
  update public.campaigns set audience_prepared = true where id = p_campaign_id;
end;
$$;

revoke all on function public.prepare_campaign_delivery(uuid) from public, anon, authenticated;
grant execute on function public.prepare_campaign_delivery(uuid) to service_role;

notify pgrst, 'reload schema';
