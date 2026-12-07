alter table public.locations add column if not exists altegio_storage_id bigint;

grant select, insert, update, delete on public.locations to authenticated;

drop policy if exists "Admins manage locations" on public.locations;
create policy "Admins manage locations"
on public.locations
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());
