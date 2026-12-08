create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  signup_phone text := btrim(new.raw_user_meta_data ->> 'phone');
begin
  insert into public.profiles (id, full_name, phone, role)
  values (
    new.id,
    new.raw_user_meta_data ->> 'full_name',
    case when signup_phone ~ '^[+][1-9][0-9]{7,14}$' then signup_phone end,
    'client'
  );
  return new;
end;
$$;

-- Recover validated phone numbers for users whose signup had already created a
-- profile. Leave previously saved profile numbers intact.
update public.profiles as profile
set phone = btrim(account.raw_user_meta_data ->> 'phone')
from auth.users as account
where profile.id = account.id
  and account.deleted_at is null
  and nullif(btrim(profile.phone), '') is null
  and btrim(account.raw_user_meta_data ->> 'phone') ~ '^[+][1-9][0-9]{7,14}$';
