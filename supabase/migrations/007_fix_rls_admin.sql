-- Fix: admin "for all" policies caused anon to hit profiles permission check.
-- Adding "to authenticated" scopes these policies to authenticated users only,
-- so the anon role never evaluates the profiles subquery.

-- product_categories
drop policy if exists "Admin can manage categories" on public.product_categories;
create policy "Admin can manage categories" on public.product_categories
  for all
  to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- products
drop policy if exists "Admin can manage products" on public.products;
create policy "Admin can manage products" on public.products
  for all
  to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- orders
drop policy if exists "Admin can manage all orders" on public.orders;
create policy "Admin can manage all orders" on public.orders
  for all
  to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- order_items
drop policy if exists "Admin can manage all order items" on public.order_items;
create policy "Admin can manage all order items" on public.order_items
  for all
  to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
