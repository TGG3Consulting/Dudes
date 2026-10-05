-- Migration 017: визит — это запись, а не побочный эффект начисления бонуса.
-- Заменяет confirm_visit из 016. Применять после 016.
--
-- Что лечит:
--  1. Повторное подтверждение одного и того же визита: 016 не помечала запись,
--     поэтому бонусы и visit_count можно было начислить дважды и больше.
--  2. Неявка: нигде не сохранялась — макет D-06 показывает «Не пришёл · без бонусов»,
--     а взять этот статус было негде.
--  3. Визит с нулевым бонусом не попадал в историю: история читалась из
--     bonus_transactions WHERE type='earned'.
--  4. Списание больше баланса молча обрезалось GREATEST(...,0).
--  5. Админ не мог обновить чужую запись: на bookings был только
--     "Users update own bookings" (auth.uid() = user_id).

-- 1. Визит как поля записи
alter table public.bookings
  add column if not exists visit_status       text not null default 'pending',
  add column if not exists visit_confirmed_at timestamptz,
  add column if not exists visit_amount       numeric(10,2),
  add column if not exists bonus_earned       numeric(10,2) not null default 0,
  add column if not exists bonus_spent        numeric(10,2) not null default 0;

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'bookings_visit_status_chk') then
    alter table public.bookings
      add constraint bookings_visit_status_chk
      check (visit_status in ('pending','completed','no_show'));
  end if;
end $$;

create index if not exists bookings_visit_status_idx
  on public.bookings (visit_status, datetime desc);

-- 2. Админ видит и правит любую запись
drop policy if exists "admin_all_bookings"    on public.bookings;
drop policy if exists "admin_update_bookings" on public.bookings;
create policy "admin_all_bookings"    on public.bookings for select using (public.is_admin());
create policy "admin_update_bookings" on public.bookings for update using (public.is_admin());

-- 3. confirm_visit по booking_id, идемпотентно
drop function if exists public.confirm_visit(uuid, text, numeric, numeric);

create or replace function public.confirm_visit(
  p_booking_id    uuid,
  p_amount        numeric,
  p_earn_amount   numeric default 0,
  p_deduct_amount numeric default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user    uuid;
  v_status  text;
  v_desc    text;
  v_balance numeric;
begin
  if not public.is_admin() then
    return jsonb_build_object('error', 'unauthorized');
  end if;
  if p_earn_amount < 0 or p_deduct_amount < 0 or p_amount < 0 then
    return jsonb_build_object('error', 'negative_amount');
  end if;

  select user_id, visit_status, service_name
    into v_user, v_status, v_desc
    from public.bookings
   where id = p_booking_id
     for update;

  if v_user is null then
    return jsonb_build_object('error', 'booking_not_found');
  end if;
  if v_status <> 'pending' then
    return jsonb_build_object('error', 'already_processed', 'visit_status', v_status);
  end if;

  select bonus_balance into v_balance
    from public.profiles where id = v_user for update;

  if p_deduct_amount > coalesce(v_balance, 0) then
    return jsonb_build_object('error', 'insufficient_bonuses', 'balance', coalesce(v_balance, 0));
  end if;

  update public.bookings
     set visit_status       = 'completed',
         visit_confirmed_at = now(),
         visit_amount       = p_amount,
         bonus_earned       = p_earn_amount,
         bonus_spent        = p_deduct_amount,
         status             = 'completed'
   where id = p_booking_id;

  update public.profiles
     set visit_count   = visit_count + 1,
         bonus_balance  = bonus_balance + p_earn_amount - p_deduct_amount
   where id = v_user;

  if p_earn_amount > 0 then
    insert into public.bonus_transactions (user_id, amount, type, description)
    values (v_user, p_earn_amount, 'earned', v_desc);
  end if;

  if p_deduct_amount > 0 then
    insert into public.bonus_transactions (user_id, amount, type, description)
    values (v_user, -p_deduct_amount, 'redeemed', 'Списание при оплате визита');
  end if;

  return jsonb_build_object('success', true, 'visit_status', 'completed');
end;
$$;

grant execute on function public.confirm_visit(uuid, numeric, numeric, numeric) to authenticated;

-- 4. Неявка — тоже результат визита, а не пустой pop()
create or replace function public.mark_no_show(p_booking_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_status text;
begin
  if not public.is_admin() then
    return jsonb_build_object('error', 'unauthorized');
  end if;

  select visit_status into v_status
    from public.bookings where id = p_booking_id for update;

  if v_status is null then
    return jsonb_build_object('error', 'booking_not_found');
  end if;
  if v_status <> 'pending' then
    return jsonb_build_object('error', 'already_processed', 'visit_status', v_status);
  end if;

  update public.bookings
     set visit_status       = 'no_show',
         visit_confirmed_at = now(),
         status             = 'no_show'
   where id = p_booking_id;

  return jsonb_build_object('success', true, 'visit_status', 'no_show');
end;
$$;

grant execute on function public.mark_no_show(uuid) to authenticated;
