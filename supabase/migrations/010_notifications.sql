-- In-app notifications store
create table if not exists public.notifications (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references auth.users(id) on delete cascade,
  title       text not null,
  body        text not null,
  type        text not null check (type in ('booking_reminder','order_status','promo','bonus','system')),
  data        jsonb not null default '{}',
  is_read     bool not null default false,
  created_at  timestamptz not null default now()
);

alter table public.notifications enable row level security;

create policy "Users view own notifications" on public.notifications
  for select using (auth.uid() = user_id);
create policy "Users mark own read" on public.notifications
  for update to authenticated
  using   (auth.uid() = user_id)
  with check (auth.uid() = user_id);
create policy "Admin can manage notifications" on public.notifications
  for all to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

grant select, update on public.notifications to authenticated;

-- Function called by DB trigger (order status change) to invoke Edge Function
create or replace function public.notify_order_status_change()
returns trigger language plpgsql security definer as $$
begin
  -- Only fire when status actually changes
  if old.status is distinct from new.status then
    perform net.http_post(
      url    := current_setting('app.supabase_url') || '/functions/v1/send-notification',
      body   := json_build_object(
        'user_id', new.user_id,
        'type',    'order_status',
        'title',   'Статус заказа изменён',
        'body',    'Ваш заказ теперь: ' || new.status,
        'data',    json_build_object('route', '/orders/' || new.id, 'order_id', new.id)
      )::text::jsonb,
      headers := json_build_object(
        'Content-Type',  'application/json',
        'Authorization', 'Bearer ' || current_setting('app.supabase_service_role_key')
      )::jsonb
    );
  end if;
  return new;
end;
$$;

create trigger on_order_status_changed
  after update on public.orders
  for each row execute function public.notify_order_status_change();
