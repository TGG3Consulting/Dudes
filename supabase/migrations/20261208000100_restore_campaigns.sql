alter table public.profiles
  add column if not exists preferred_language text not null default 'ru'
    check (preferred_language in ('hy', 'ru', 'en')),
  add column if not exists notif_promo boolean not null default false;
grant update (notif_promo, preferred_language) on public.profiles to authenticated;

-- Campaign audience and authorization rely on these managed fields.
create or replace function public.protect_campaign_profile_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if current_user in ('anon', 'authenticated') and not public.is_admin()
     and (new.role, new.visit_count, new.bonus_balance)
       is distinct from (old.role, old.visit_count, old.bonus_balance) then
    raise exception 'managed_profile_fields' using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_campaign_profile_fields on public.profiles;
create trigger protect_campaign_profile_fields
before update of role, visit_count, bonus_balance on public.profiles
for each row execute function public.protect_campaign_profile_fields();

-- Campaigns table
CREATE TABLE IF NOT EXISTS public.campaigns (
  id             uuid        PRIMARY KEY DEFAULT gen_random_uuid(),
  title          text        NOT NULL,
  body           text        NOT NULL,
  -- Audience filters
  filter_language  text      NOT NULL DEFAULT 'all'
                               CHECK (filter_language IN ('all', 'hy', 'ru', 'en')),
  filter_min_visits  integer NOT NULL DEFAULT 0,
  filter_max_visits  integer,                         -- NULL = no upper limit
  filter_min_bonus   integer NOT NULL DEFAULT 0,
  -- Status lifecycle
  status         text        NOT NULL DEFAULT 'draft'
                               CHECK (status IN ('draft', 'sending', 'sent', 'failed')),
  recipient_count integer,                            -- filled on send
  sent_at        timestamptz,
  created_at     timestamptz NOT NULL DEFAULT now(),
  created_by     uuid        REFERENCES public.profiles(id) ON DELETE SET NULL
);

alter table public.campaigns
  add column if not exists sending_started_at timestamptz,
  add column if not exists audience_prepared boolean not null default false,
  add column if not exists filter_user_ids uuid[];

alter table public.campaigns enable row level security;
revoke all on public.campaigns from public, anon, authenticated;
grant select, insert, delete on public.campaigns to authenticated;
grant update (title, body, filter_language, filter_min_visits, filter_max_visits,
              filter_min_bonus, filter_user_ids, status) on public.campaigns to authenticated;
grant select, update on public.campaigns to service_role;

drop policy if exists "Admins manage campaigns" on public.campaigns;
drop policy if exists "Admins read campaigns" on public.campaigns;
drop policy if exists "Admins create campaign drafts" on public.campaigns;
drop policy if exists "Admins edit campaign drafts" on public.campaigns;
drop policy if exists "Admins delete campaign drafts" on public.campaigns;
create policy "Admins read campaigns" on public.campaigns
  for select to authenticated using (public.is_admin());
create policy "Admins create campaign drafts" on public.campaigns
  for insert to authenticated with check (
    public.is_admin() and status = 'draft' and not audience_prepared
    and recipient_count is null and sent_at is null and sending_started_at is null
    and (created_by is null or created_by = auth.uid())
  );
create policy "Admins edit campaign drafts" on public.campaigns
  for update to authenticated using (public.is_admin() and status = 'draft')
  with check (public.is_admin() and status = 'draft');
create policy "Admins delete campaign drafts" on public.campaigns
  for delete to authenticated using (public.is_admin() and status = 'draft');

alter table public.notifications add column if not exists delivery_key uuid;
grant select (user_id, delivery_key), insert on public.notifications to service_role;
create unique index if not exists notifications_delivery_key_idx
  on public.notifications (user_id, delivery_key);

create or replace function public.count_dudes_campaign_recipients(
  p_language text, p_min_visits integer, p_max_visits integer,
  p_min_bonus integer, p_user_ids uuid[] default null
) returns integer
language sql
stable
set search_path = ''
as $$
  select count(*)::integer from public.profiles
  where public.is_admin() and role = 'client' and notif_promo
    and visit_count >= p_min_visits
    and (p_max_visits is null or visit_count <= p_max_visits)
    and bonus_balance >= p_min_bonus
    and (p_language = 'all' or preferred_language = p_language)
    and (p_user_ids is null or id = any(p_user_ids))
$$;

revoke all on function public.count_dudes_campaign_recipients(text, integer, integer, integer, uuid[]) from public, anon;
grant execute on function public.count_dudes_campaign_recipients(text, integer, integer, integer, uuid[]) to authenticated;

create table if not exists public.campaign_deliveries (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references public.campaigns(id) on delete cascade,
  batch_index integer not null,
  recipients uuid[] not null,
  state text not null default 'pending',
  push_id text,
  unique (campaign_id, batch_index)
);
alter table public.campaign_deliveries enable row level security;
revoke all on public.campaign_deliveries from public, anon, authenticated;
grant select, insert, update on public.campaign_deliveries to service_role;
grant select on public.campaign_deliveries to authenticated;
drop policy if exists "Admins read campaign delivery" on public.campaign_deliveries;
create policy "Admins read campaign delivery" on public.campaign_deliveries
  for select to authenticated using (public.is_admin());

create or replace view public.dudes_campaign_delivery_totals with (security_invoker = true) as
select campaign_id,
  sum(cardinality(recipients))::integer as audience,
  count(*) filter (where state = 'complete')::integer as completed_batches,
  count(*) filter (where push_id is not null)::integer as accepted_push_batches
from public.campaign_deliveries
group by campaign_id;
grant select on public.dudes_campaign_delivery_totals to authenticated;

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
    from public.profiles
    where role = 'client' and notif_promo
      and visit_count >= v_campaign.filter_min_visits
      and (v_campaign.filter_max_visits is null or visit_count <= v_campaign.filter_max_visits)
      and bonus_balance >= v_campaign.filter_min_bonus
      and (v_campaign.filter_language = 'all' or preferred_language = v_campaign.filter_language)
      and (v_campaign.filter_user_ids is null or id = any(v_campaign.filter_user_ids))
  ) as recipients
  group by chunk;
  update public.campaigns set audience_prepared = true where id = p_campaign_id;
end;
$$;

revoke all on function public.prepare_campaign_delivery(uuid) from public, anon, authenticated;
grant execute on function public.prepare_campaign_delivery(uuid) to service_role;

notify pgrst, 'reload schema';
