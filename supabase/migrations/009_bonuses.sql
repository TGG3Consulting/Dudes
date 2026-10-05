-- Loyalty tiers
create table if not exists public.loyalty_tiers (
  id           uuid primary key default gen_random_uuid(),
  name         text not null,
  min_visits   int  not null default 0,
  bonus_percent numeric(5,2) not null default 0,
  description  text,
  color        text not null default '#9E9E9E',
  sort_order   int  not null default 0,
  created_at   timestamptz not null default now()
);

alter table public.loyalty_tiers enable row level security;
create policy "Anyone can read tiers" on public.loyalty_tiers for select using (true);
create policy "Admin can manage tiers" on public.loyalty_tiers
  for all to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

grant select on public.loyalty_tiers to anon, authenticated;

-- Add bonus fields to profiles
alter table public.profiles
  add column if not exists visit_count    int           not null default 0,
  add column if not exists bonus_balance  numeric(10,2) not null default 0;

-- Bonus transactions
create table if not exists public.bonus_transactions (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references auth.users(id) on delete cascade,
  amount      numeric(10,2) not null,
  type        text not null check (type in ('earned','redeemed','admin_adjustment','expired')),
  description text,
  created_at  timestamptz not null default now()
);

alter table public.bonus_transactions enable row level security;
create policy "Users view own transactions" on public.bonus_transactions
  for select using (auth.uid() = user_id);
create policy "Admin can manage transactions" on public.bonus_transactions
  for all to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "System can insert transactions" on public.bonus_transactions
  for insert to authenticated
  with check (auth.uid() = user_id);

grant select, insert on public.bonus_transactions to authenticated;

-- Seed: initial loyalty tiers
insert into public.loyalty_tiers (name, min_visits, bonus_percent, description, color, sort_order) values
  ('Bronze',   0,  3.0, 'Стартовый уровень. 3% бонусов с каждой услуги.',  '#CD7F32', 1),
  ('Silver',   5,  5.0, 'Серебряный клиент. 5% бонусов + приоритетная запись.', '#C0C0C0', 2),
  ('Gold',     10, 8.0, 'Золотой клиент. 8% бонусов + скидка 5% на товары.', '#FFD700', 3),
  ('Platinum', 20, 12.0,'Платиновый клиент. 12% бонусов + скидка 10% на всё.', '#E5E4E2', 4)
on conflict do nothing;
