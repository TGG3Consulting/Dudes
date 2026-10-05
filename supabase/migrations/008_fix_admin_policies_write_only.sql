-- Fix: admin "for all" policies apply SELECT which queries profiles without GRANT.
-- Splitting into write-only policies: SELECT governed only by public read policy.

-- Grant authenticated role read on profiles (needed for admin subquery in write ops)
grant select on public.profiles to authenticated;

-- product_categories: write-only admin policies
drop policy if exists "Admin can manage categories" on public.product_categories;
create policy "Admin can insert categories" on public.product_categories
  for insert to authenticated
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "Admin can update categories" on public.product_categories
  for update to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "Admin can delete categories" on public.product_categories
  for delete to authenticated
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- products: write-only admin policies
drop policy if exists "Admin can manage products" on public.products;
create policy "Admin can insert products" on public.products
  for insert to authenticated
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "Admin can update products" on public.products
  for update to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "Admin can delete products" on public.products
  for delete to authenticated
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- orders: write-only admin policies
drop policy if exists "Admin can manage all orders" on public.orders;
create policy "Admin can update orders" on public.orders
  for update to authenticated
  using   (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
create policy "Admin can select all orders" on public.orders
  for select to authenticated
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- order_items: write-only admin policies
drop policy if exists "Admin can manage all order items" on public.order_items;
create policy "Admin can select all order items" on public.order_items
  for select to authenticated
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
