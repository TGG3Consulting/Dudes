-- Grant privileges so anon/authenticated roles can access shop tables via RLS
grant select on public.product_categories to anon, authenticated;
grant select on public.products to anon, authenticated;

grant select, insert on public.orders to authenticated;
grant select, insert on public.order_items to authenticated;

-- Admin full access
grant all on public.product_categories to authenticated;
grant all on public.products to authenticated;
grant all on public.orders to authenticated;
grant all on public.order_items to authenticated;
