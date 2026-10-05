create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  location_id uuid references public.locations,
  altegio_record_id bigint,
  service_name text not null,
  staff_name text not null,
  datetime timestamptz not null,
  duration_minutes int,
  price decimal(10,2),
  status text not null default 'confirmed',
  created_at timestamptz not null default now()
);

alter table public.bookings enable row level security;

create policy "Users see own bookings"
  on public.bookings for select
  using (auth.uid() = user_id);

create policy "Users insert own bookings"
  on public.bookings for insert
  with check (auth.uid() = user_id);

create policy "Users update own bookings"
  on public.bookings for update
  using (auth.uid() = user_id);
